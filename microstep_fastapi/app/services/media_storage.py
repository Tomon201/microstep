import hashlib
from pathlib import Path
import time
import uuid
from fastapi import HTTPException, UploadFile, status
import httpx

from app.core.config import settings

ALLOWED_IMAGE_TYPES = {
    "image/jpeg": ".jpg",
    "image/jpg": ".jpg",
    "image/png": ".png",
    "image/webp": ".webp",
    "image/gif": ".gif",
}
EXT_TO_MIME = {
    ".jpg": "image/jpeg",
    ".jpeg": "image/jpeg",
    ".png": "image/png",
    ".webp": "image/webp",
    ".gif": "image/gif",
}
MAX_IMAGE_BYTES = 8 * 1024 * 1024  # 8 MB


async def upload_image_media(
    file: UploadFile,
    folder: str = "general",
    base_url: str = "http://localhost:8000",
) -> tuple[str, str]:
    """Uploads image to Cloudinary (or local_uploads fallback in local dev). Returns (url, provider)."""
    content_type = (file.content_type or "").lower()
    if content_type not in ALLOWED_IMAGE_TYPES:
        ext_guess = Path(file.filename or "").suffix.lower()
        content_type = EXT_TO_MIME.get(ext_guess, content_type)
    if content_type not in ALLOWED_IMAGE_TYPES:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Поддерживаются только изображения форматов JPEG, PNG, WEBP или GIF.",
        )

    raw_bytes = await file.read()
    if not raw_bytes:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Загруженный файл пуст.",
        )
    if len(raw_bytes) > MAX_IMAGE_BYTES:
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail="Размер изображения не должен превышать 8 МБ.",
        )

    safe_folder = "".join(ch for ch in folder if ch.isalnum() or ch in {"_", "-"}) or "general"

    if settings.is_cloudinary_configured:
        url = await _upload_to_cloudinary(
            raw_bytes=raw_bytes,
            filename=file.filename or f"upload{ALLOWED_IMAGE_TYPES[content_type]}",
            content_type=content_type,
            folder=f"microstep/{safe_folder}",
        )
        return url, "cloudinary"

    # Local dev fallback when Cloudinary keys are not set yet
    target_dir: Path = settings.local_uploads_dir / safe_folder
    target_dir.mkdir(parents=True, exist_ok=True)
    ext = ALLOWED_IMAGE_TYPES[content_type]
    filename = f"{uuid.uuid4().hex}{ext}"
    (target_dir / filename).write_bytes(raw_bytes)
    clean_base = base_url.rstrip("/")
    return f"{clean_base}/local-media/{safe_folder}/{filename}", "local"


async def _upload_to_cloudinary(
    *,
    raw_bytes: bytes,
    filename: str,
    content_type: str,
    folder: str,
) -> str:
    timestamp = str(int(time.time()))
    params_to_sign = f"folder={folder}&timestamp={timestamp}{settings.cloudinary_api_secret}"
    signature = hashlib.sha1(params_to_sign.encode("utf-8")).hexdigest()

    endpoint = f"https://api.cloudinary.com/v1_1/{settings.cloudinary_cloud_name}/image/upload"
    data = {
        "api_key": settings.cloudinary_api_key,
        "timestamp": timestamp,
        "folder": folder,
        "signature": signature,
    }
    files = {"file": (filename, raw_bytes, content_type)}

    try:
        async with httpx.AsyncClient(timeout=30.0) as client:
            resp = await client.post(endpoint, data=data, files=files)
            resp.raise_for_status()
            payload = resp.json()
    except httpx.HTTPError as exc:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="Не удалось загрузить изображение в облако. Попробуйте позже.",
        ) from exc

    secure_url = payload.get("secure_url")
    if not secure_url:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="Облачное хранилище не вернуло ссылку на изображение.",
        )
    # Apply automatic Cloudinary compression & format optimization
    return secure_url.replace("/upload/", "/upload/q_auto,f_auto/", 1)
