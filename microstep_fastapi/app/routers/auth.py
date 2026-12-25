import secrets
from typing import Annotated
import uuid
from fastapi import APIRouter, Depends, HTTPException, status
import jwt
from sqlalchemy import or_, select
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import get_db
from app.core.deps import get_current_user
from app.core.security import (
    create_access_token,
    create_password_reset_token,
    create_refresh_token,
    decode_token,
    hash_password,
    verify_password,
)
from app.models.user import CoinTransaction, User
from app.schemas.auth import (
    AuthTokensResponse,
    BindEmailRequest,
    ChangePasswordRequest,
    ForgotPasswordRequest,
    LoginRequest,
    RefreshTokenRequest,
    RegisterRequest,
    ResetPasswordRequest,
    UserSummaryResponse,
)

router = APIRouter(prefix="/auth", tags=["Auth"])


@router.post("/register", response_model=AuthTokensResponse, status_code=status.HTTP_201_CREATED)
def register_user(
    payload: RegisterRequest,
    db: Annotated[Session, Depends(get_db)],
) -> AuthTokensResponse:
    username_clean = payload.username.strip().lower()
    existing = db.scalar(select(User).where(User.username == username_clean))
    if existing is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Пользователь с таким логином уже существует.",
        )

    if payload.email:
        email_taken = db.scalar(select(User).where(User.email == payload.email))
        if email_taken is not None:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="Этот email уже привязан к другому аккаунту.",
            )

    user = User(
        username=username_clean,
        password_hash=hash_password(payload.password),
        display_name=(payload.display_name or payload.username).strip(),
        email=payload.email,
        coins_balance=settings.welcome_bonus_coins,
    )
    db.add(user)
    db.flush()

    if settings.welcome_bonus_coins > 0:
        db.add(
            CoinTransaction(
                user_id=user.id,
                amount=settings.welcome_bonus_coins,
                tx_type="welcome_bonus",
                description="Стартовый бонус при регистрации",
            )
        )

    db.commit()
    db.refresh(user)

    return AuthTokensResponse(
        access_token=create_access_token(user.id),
        refresh_token=create_refresh_token(user.id),
        user=UserSummaryResponse.model_validate(user),
    )


@router.post("/login", response_model=AuthTokensResponse)
def login_user(
    payload: LoginRequest,
    db: Annotated[Session, Depends(get_db)],
) -> AuthTokensResponse:
    ident = payload.username.strip().lower()
    user = db.scalar(select(User).where(or_(User.username == ident, User.email == ident)))
    if user is None or not verify_password(payload.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Неверный логин или пароль.",
        )

    return AuthTokensResponse(
        access_token=create_access_token(user.id),
        refresh_token=create_refresh_token(user.id),
        user=UserSummaryResponse.model_validate(user),
    )


@router.post("/guest", response_model=AuthTokensResponse, status_code=status.HTTP_201_CREATED)
def guest_login(
    db: Annotated[Session, Depends(get_db)],
) -> AuthTokensResponse:
    guest_username = f"guest_{uuid.uuid4().hex[:10]}"
    user = User(
        username=guest_username,
        password_hash=hash_password(secrets.token_urlsafe(16)),
        display_name="Гость",
        is_guest=True,
        coins_balance=settings.welcome_bonus_coins,
    )
    db.add(user)
    db.flush()

    if settings.welcome_bonus_coins > 0:
        db.add(
            CoinTransaction(
                user_id=user.id,
                amount=settings.welcome_bonus_coins,
                tx_type="welcome_bonus",
                description="Стартовый бонус гостя",
            )
        )

    db.commit()
    db.refresh(user)
    return AuthTokensResponse(
        access_token=create_access_token(user.id),
        refresh_token=create_refresh_token(user.id),
        user=UserSummaryResponse.model_validate(user),
    )


@router.post("/refresh", response_model=AuthTokensResponse)
def refresh_tokens(
    payload: RefreshTokenRequest,
    db: Annotated[Session, Depends(get_db)],
) -> AuthTokensResponse:
    try:
        decoded = decode_token(payload.refresh_token, expected_type="refresh")
    except jwt.InvalidTokenError as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Недействительный или истёкший refresh-токен.",
        ) from exc

    user = db.get(User, decoded["sub"])
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Пользователь не найден.",
        )

    return AuthTokensResponse(
        access_token=create_access_token(user.id),
        refresh_token=create_refresh_token(user.id),
        user=UserSummaryResponse.model_validate(user),
    )


@router.get("/me", response_model=UserSummaryResponse)
def get_me(current_user: Annotated[User, Depends(get_current_user)]) -> UserSummaryResponse:
    return UserSummaryResponse.model_validate(current_user)


@router.post("/bind-email", response_model=UserSummaryResponse)
def bind_email(
    payload: BindEmailRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> UserSummaryResponse:
    taken = db.scalar(select(User).where(User.email == payload.email, User.id != current_user.id))
    if taken is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Этот email уже используется другим пользователем.",
        )
    if payload.username:
        username_clean = payload.username.strip().lower()
        username_taken = db.scalar(
            select(User).where(User.username == username_clean, User.id != current_user.id)
        )
        if username_taken is not None:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="Пользователь с таким логином уже существует.",
            )
        current_user.username = username_clean
    if payload.password:
        current_user.password_hash = hash_password(payload.password)
    if payload.display_name is not None and payload.display_name.strip():
        current_user.display_name = payload.display_name.strip()

    current_user.email = payload.email
    if current_user.is_guest:
        current_user.is_guest = False
    db.commit()
    db.refresh(current_user)
    return UserSummaryResponse.model_validate(current_user)


@router.post("/forgot-password")
def forgot_password(
    payload: ForgotPasswordRequest,
    db: Annotated[Session, Depends(get_db)],
) -> dict:
    email_clean = payload.email.strip().lower()
    user = db.scalar(select(User).where(User.email == email_clean))
    response: dict[str, str] = {
        "message": "Если аккаунт с таким email существует, инструкция по сбросу пароля отправлена."
    }
    if user is not None and settings.app_env == "development":
        response["debug_reset_token"] = create_password_reset_token(user.id)
    return response


@router.post("/reset-password")
def reset_password(
    payload: ResetPasswordRequest,
    db: Annotated[Session, Depends(get_db)],
) -> dict[str, str]:
    try:
        decoded = decode_token(payload.reset_token, expected_type="password_reset")
    except jwt.InvalidTokenError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Недействительный или просроченный токен сброса пароля.",
        ) from exc

    user = db.get(User, decoded["sub"])
    if user is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Пользователь не найден.")

    user.password_hash = hash_password(payload.new_password)
    db.commit()
    return {"message": "Пароль успешно обновлён."}


@router.post("/change-password")
def change_password(
    payload: ChangePasswordRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> dict[str, str]:
    if current_user.is_guest:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Гостевому аккаунту сначала нужно зарегистрироваться.",
        )
    if not verify_password(payload.current_password, current_user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Неверный текущий пароль.",
        )
    if payload.current_password == payload.new_password:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Новый пароль должен отличаться от текущего.",
        )

    current_user.password_hash = hash_password(payload.new_password)
    db.commit()
    return {"message": "Пароль успешно изменён."}
