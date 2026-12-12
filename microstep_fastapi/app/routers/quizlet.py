import random
from typing import Annotated, Literal
from fastapi import APIRouter, Depends, File, Form, HTTPException, Query, UploadFile, status
from sqlalchemy import func, or_, select
from sqlalchemy.orm import Session, joinedload

from app.core.config import settings
from app.core.database import get_db
from app.core.deps import get_current_user, get_optional_user
from app.models.quizlet import (
    FavoriteTerm,
    FlashcardTerm,
    Folder,
    QuizletSessionResult,
    StudyModule,
    UserSavedFolder,
    UserTermProgress,
)
from app.models.user import User
from app.schemas.quizlet import (
    FavoriteToggleResponse,
    FolderCreateRequest,
    FolderDetailResponse,
    FolderResponse,
    FolderUpdateRequest,
    ModuleCreateRequest,
    ModuleDetailResponse,
    ModuleSummaryResponse,
    ModuleUpdateRequest,
    QuizletSessionSubmitRequest,
    QuizletSessionSubmitResponse,
    SmartImportCommitRequest,
    SmartImportCreateModuleRequest,
    SmartImportPreviewRequest,
    SmartImportPreviewResponse,
    TermCreateInput,
    TermResponse,
    TermStatusUpdateRequest,
    TermUpdateInput,
)
from app.services.gamification import (
    award_user_xp,
    compute_module_mastery,
    record_flashcard_mistakes,
    record_study_activity,
    upsert_term_mastery,
)
from app.services.smart_import import parse_smart_import_text

router = APIRouter(tags=["Quizlet Folders, Modules & Flashcards"])


def _ensure_folder_visible(folder: Folder | None, user: User | None) -> Folder:
    if folder is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Папка не найдена.")
    if not folder.is_public and (user is None or folder.owner_id != user.id):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Эта папка является приватной.")
    return folder


def _ensure_module_visible(module: StudyModule | None, user: User | None) -> StudyModule:
    if module is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Модуль не найден.")
    if not module.is_public and (user is None or module.owner_id != user.id):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Этот модуль является приватным.")
    return module


def _build_folder_response(
    db: Session,
    folder: Folder,
    saved_ids: set[str],
) -> FolderResponse:
    modules_count = int(
        db.scalar(select(func.count(StudyModule.id)).where(StudyModule.folder_id == folder.id)) or 0
    )
    terms_count = int(
        db.scalar(select(func.coalesce(func.sum(StudyModule.terms_count), 0)).where(StudyModule.folder_id == folder.id))
        or 0
    )
    return FolderResponse(
        id=folder.id,
        owner_id=folder.owner_id,
        owner_name=folder.owner.display_name if folder.owner else "User",
        title=folder.title,
        description=folder.description,
        color_hex=folder.color_hex or "#0D9488",
        icon_name=folder.icon_name or "folder",
        is_public=folder.is_public,
        is_saved=folder.id in saved_ids,
        modules_count=modules_count,
        terms_count=terms_count,
        created_at=folder.created_at,
    )


def _build_module_summary(
    db: Session,
    module: StudyModule,
    user: User | None,
    fav_count: int = 0,
) -> ModuleSummaryResponse:
    return ModuleSummaryResponse(
        id=module.id,
        owner_id=module.owner_id,
        owner_name=module.owner.display_name if module.owner else "User",
        folder_id=module.folder_id,
        title=module.title,
        description=module.description,
        is_public=module.is_public,
        terms_count=module.terms_count,
        favorites_count=fav_count,
        mastery=compute_module_mastery(db, module, user),
        created_at=module.created_at,
    )


# ---------------------------------------------------------------------------
# FOLDERS
# ---------------------------------------------------------------------------
@router.get("/folders", response_model=list[FolderResponse])
def list_folders(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User | None, Depends(get_optional_user)],
    tab: Literal["my", "public"] = "public",
    q: str | None = Query(default=None, max_length=120),
) -> list[FolderResponse]:
    saved_ids: set[str] = set()
    if current_user is not None:
        saved_ids = set(
            db.scalars(select(UserSavedFolder.folder_id).where(UserSavedFolder.user_id == current_user.id))
        )

    stmt = select(Folder).options(joinedload(Folder.owner))
    if tab == "my":
        if current_user is None:
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Требуется авторизация.")
        if saved_ids:
            stmt = stmt.where(
                or_(
                    Folder.owner_id == current_user.id,
                    (Folder.id.in_(saved_ids) & Folder.is_public.is_(True)),
                )
            )
        else:
            stmt = stmt.where(Folder.owner_id == current_user.id)
    else:
        stmt = stmt.where(Folder.is_public.is_(True))

    if q and q.strip():
        pattern = f"%{q.strip()}%"
        stmt = stmt.where(or_(Folder.title.ilike(pattern), Folder.description.ilike(pattern)))

    folders = list(db.scalars(stmt.order_by(Folder.created_at.desc())).unique())
    return [_build_folder_response(db, f, saved_ids) for f in folders]


@router.post("/folders", response_model=FolderResponse, status_code=status.HTTP_201_CREATED)
def create_folder(
    payload: FolderCreateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> FolderResponse:
    folder = Folder(
        owner_id=current_user.id,
        title=payload.title.strip(),
        description=payload.description.strip(),
        color_hex=payload.color_hex.strip() or "#0D9488",
        icon_name=payload.icon_name.strip() or "folder",
        is_public=payload.is_public,
    )
    db.add(folder)
    db.commit()
    folder = db.scalar(select(Folder).options(joinedload(Folder.owner)).where(Folder.id == folder.id))
    return _build_folder_response(db, folder, set())


@router.get("/folders/{folder_id}", response_model=FolderDetailResponse)
def get_folder_detail(
    folder_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User | None, Depends(get_optional_user)],
) -> FolderDetailResponse:
    folder = db.scalar(select(Folder).options(joinedload(Folder.owner)).where(Folder.id == folder_id))
    folder = _ensure_folder_visible(folder, current_user)

    saved_ids: set[str] = set()
    if current_user is not None:
        saved_ids = set(
            db.scalars(
                select(UserSavedFolder.folder_id).where(
                    UserSavedFolder.user_id == current_user.id,
                    UserSavedFolder.folder_id == folder.id,
                )
            )
        )

    mod_stmt = select(StudyModule).options(joinedload(StudyModule.owner)).where(StudyModule.folder_id == folder.id)
    if current_user is None or folder.owner_id != current_user.id:
        mod_stmt = mod_stmt.where(StudyModule.is_public.is_(True))
    modules = list(db.scalars(mod_stmt.order_by(StudyModule.created_at.desc())).unique())

    fav_counts: dict[str, int] = {}
    if current_user is not None and modules:
        rows = db.execute(
            select(FavoriteTerm.module_id, func.count(FavoriteTerm.id))
            .where(
                FavoriteTerm.user_id == current_user.id,
                FavoriteTerm.module_id.in_([m.id for m in modules]),
            )
            .group_by(FavoriteTerm.module_id)
        ).all()
        fav_counts = {r[0]: int(r[1]) for r in rows}

    base = _build_folder_response(db, folder, saved_ids)
    return FolderDetailResponse(
        **base.model_dump(),
        modules=[_build_module_summary(db, m, current_user, fav_counts.get(m.id, 0)) for m in modules],
    )


@router.patch("/folders/{folder_id}", response_model=FolderResponse)
def update_folder(
    folder_id: str,
    payload: FolderUpdateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> FolderResponse:
    folder = db.scalar(select(Folder).options(joinedload(Folder.owner)).where(Folder.id == folder_id))
    if folder is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Папка не найдена.")
    if folder.owner_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Редактировать папку может только владелец.")

    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(folder, field, value.strip() if isinstance(value, str) else value)
    db.commit()
    db.refresh(folder)
    return _build_folder_response(db, folder, set())


@router.delete("/folders/{folder_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_folder(
    folder_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> None:
    folder = db.get(Folder, folder_id)
    if folder is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Папка не найдена.")
    if folder.owner_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Удалить папку может только владелец.")
    db.delete(folder)
    db.commit()


@router.post("/folders/{folder_id}/save", response_model=FolderResponse)
def save_public_folder(
    folder_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> FolderResponse:
    folder = db.scalar(select(Folder).options(joinedload(Folder.owner)).where(Folder.id == folder_id))
    folder = _ensure_folder_visible(folder, current_user)

    existing = db.scalar(
        select(UserSavedFolder).where(
            UserSavedFolder.user_id == current_user.id,
            UserSavedFolder.folder_id == folder.id,
        )
    )
    if existing is None:
        db.add(UserSavedFolder(user_id=current_user.id, folder_id=folder.id))
        db.commit()

    return _build_folder_response(db, folder, {folder.id})


@router.delete("/folders/{folder_id}/save", status_code=status.HTTP_204_NO_CONTENT)
def unsave_public_folder(
    folder_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> None:
    existing = db.scalar(
        select(UserSavedFolder).where(
            UserSavedFolder.user_id == current_user.id,
            UserSavedFolder.folder_id == folder_id,
        )
    )
    if existing is not None:
        db.delete(existing)
        db.commit()


# ---------------------------------------------------------------------------
# MODULES & FLASHCARD TERMS
# ---------------------------------------------------------------------------
@router.get("/modules", response_model=list[ModuleSummaryResponse])
def list_modules(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User | None, Depends(get_optional_user)],
    folder_id: str | None = None,
    mine_only: bool = False,
    q: str | None = Query(default=None, max_length=120),
) -> list[ModuleSummaryResponse]:
    stmt = select(StudyModule).options(joinedload(StudyModule.owner))
    if mine_only:
        if current_user is None:
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Требуется авторизация.")
        stmt = stmt.where(StudyModule.owner_id == current_user.id)
    elif current_user is not None:
        stmt = stmt.where(or_(StudyModule.is_public.is_(True), StudyModule.owner_id == current_user.id))
    else:
        stmt = stmt.where(StudyModule.is_public.is_(True))

    if folder_id:
        stmt = stmt.where(StudyModule.folder_id == folder_id)
    if q and q.strip():
        pattern = f"%{q.strip()}%"
        stmt = stmt.where(or_(StudyModule.title.ilike(pattern), StudyModule.description.ilike(pattern)))

    modules = list(db.scalars(stmt.order_by(StudyModule.created_at.desc())).unique())
    fav_counts: dict[str, int] = {}
    if current_user is not None and modules:
        rows = db.execute(
            select(FavoriteTerm.module_id, func.count(FavoriteTerm.id))
            .where(
                FavoriteTerm.user_id == current_user.id,
                FavoriteTerm.module_id.in_([m.id for m in modules]),
            )
            .group_by(FavoriteTerm.module_id)
        ).all()
        fav_counts = {r[0]: int(r[1]) for r in rows}

    return [_build_module_summary(db, m, current_user, fav_counts.get(m.id, 0)) for m in modules]


@router.post("/modules", response_model=ModuleDetailResponse, status_code=status.HTTP_201_CREATED)
def create_module(
    payload: ModuleCreateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> ModuleDetailResponse:
    if payload.folder_id:
        folder = db.get(Folder, payload.folder_id)
        if folder is None or folder.owner_id != current_user.id:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Указанная папка не найдена или принадлежит другому пользователю.",
            )

    module = StudyModule(
        owner_id=current_user.id,
        folder_id=payload.folder_id,
        title=payload.title.strip(),
        description=payload.description.strip(),
        is_public=payload.is_public,
        terms_count=len(payload.terms),
    )
    db.add(module)
    db.flush()

    created_terms: list[FlashcardTerm] = []
    for idx, t in enumerate(payload.terms, start=1):
        term_row = FlashcardTerm(
            module_id=module.id,
            term=t.term.strip(),
            definition=t.definition.strip(),
            image_url=t.image_url,
            order_index=idx,
        )
        db.add(term_row)
        created_terms.append(term_row)

    current_user.last_active_type = "module"
    current_user.last_active_id = module.id
    db.commit()
    db.refresh(module)
    for t_row in created_terms:
        db.refresh(t_row)

    return ModuleDetailResponse(
        id=module.id,
        owner_id=module.owner_id,
        owner_name=current_user.display_name,
        folder_id=module.folder_id,
        title=module.title,
        description=module.description,
        is_public=module.is_public,
        terms_count=module.terms_count,
        favorites_count=0,
        mastery=compute_module_mastery(db, module, current_user),
        created_at=module.created_at,
        terms=[
            TermResponse(
                id=t_row.id,
                module_id=module.id,
                term=t_row.term,
                definition=t_row.definition,
                image_url=t_row.image_url,
                order_index=t_row.order_index,
                is_favorite=False,
                mastery_status="new",
                created_at=t_row.created_at,
            )
            for t_row in created_terms
        ],
    )


@router.get("/modules/{module_id}", response_model=ModuleDetailResponse)
def get_module_detail(
    module_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User | None, Depends(get_optional_user)],
    only_favorites: bool = False,
    shuffle: bool = False,
) -> ModuleDetailResponse:
    module = db.scalar(
        select(StudyModule)
        .options(joinedload(StudyModule.owner), joinedload(StudyModule.terms))
        .where(StudyModule.id == module_id)
    )
    module = _ensure_module_visible(module, current_user)

    favorite_term_ids: set[str] = set()
    status_map: dict[str, str] = {}
    if current_user is not None:
        favorite_term_ids = set(
            db.scalars(
                select(FavoriteTerm.term_id).where(
                    FavoriteTerm.user_id == current_user.id,
                    FavoriteTerm.module_id == module.id,
                )
            )
        )
        prog_rows = db.scalars(
            select(UserTermProgress).where(
                UserTermProgress.user_id == current_user.id,
                UserTermProgress.module_id == module.id,
            )
        )
        status_map = {p.term_id: p.status for p in prog_rows}
        current_user.last_active_type = "module"
        current_user.last_active_id = module.id
        db.commit()

    terms_list = list(module.terms)
    if only_favorites:
        terms_list = [t for t in terms_list if t.id in favorite_term_ids]
    if shuffle:
        random.shuffle(terms_list)

    return ModuleDetailResponse(
        id=module.id,
        owner_id=module.owner_id,
        owner_name=module.owner.display_name if module.owner else "User",
        folder_id=module.folder_id,
        title=module.title,
        description=module.description,
        is_public=module.is_public,
        terms_count=module.terms_count,
        favorites_count=len(favorite_term_ids),
        mastery=compute_module_mastery(db, module, current_user),
        created_at=module.created_at,
        terms=[
            TermResponse(
                id=t.id,
                module_id=t.module_id,
                term=t.term,
                definition=t.definition,
                image_url=t.image_url,
                order_index=t.order_index,
                is_favorite=t.id in favorite_term_ids,
                mastery_status=status_map.get(t.id, "new"),  # type: ignore[arg-type]
                created_at=t.created_at,
            )
            for t in terms_list
        ],
    )


@router.patch("/modules/{module_id}", response_model=ModuleSummaryResponse)
def update_module(
    module_id: str,
    payload: ModuleUpdateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> ModuleSummaryResponse:
    module = db.scalar(select(StudyModule).options(joinedload(StudyModule.owner)).where(StudyModule.id == module_id))
    if module is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Модуль не найден.")
    if module.owner_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Редактировать модуль может только владелец.")

    updates = payload.model_dump(exclude_unset=True)
    if "folder_id" in updates and updates["folder_id"]:
        folder = db.get(Folder, updates["folder_id"])
        if folder is None or folder.owner_id != current_user.id:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Некорректная папка.")

    for field, value in updates.items():
        setattr(module, field, value.strip() if isinstance(value, str) and field != "folder_id" else value)

    db.commit()
    db.refresh(module)
    fav_count = int(
        db.scalar(
            select(func.count(FavoriteTerm.id)).where(
                FavoriteTerm.user_id == current_user.id,
                FavoriteTerm.module_id == module.id,
            )
        )
        or 0
    )
    return _build_module_summary(db, module, current_user, fav_count)


@router.delete("/modules/{module_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_module(
    module_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> None:
    module = db.get(StudyModule, module_id)
    if module is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Модуль не найден.")
    if module.owner_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Удалить модуль может только владелец.")
    db.delete(module)
    db.commit()


@router.post("/modules/{module_id}/terms", response_model=TermResponse, status_code=status.HTTP_201_CREATED)
def add_term_to_module(
    module_id: str,
    payload: TermCreateInput,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> TermResponse:
    module = db.get(StudyModule, module_id)
    if module is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Модуль не найден.")
    if module.owner_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Добавлять слова может только владелец.")

    next_idx = module.terms_count + 1
    term_row = FlashcardTerm(
        module_id=module.id,
        term=payload.term.strip(),
        definition=payload.definition.strip(),
        image_url=payload.image_url,
        order_index=next_idx,
    )
    db.add(term_row)
    module.terms_count += 1
    db.commit()
    db.refresh(term_row)

    return TermResponse(
        id=term_row.id,
        module_id=module.id,
        term=term_row.term,
        definition=term_row.definition,
        image_url=term_row.image_url,
        order_index=term_row.order_index,
        is_favorite=False,
        mastery_status="new",
        created_at=term_row.created_at,
    )


@router.patch("/modules/{module_id}/terms/{term_id}", response_model=TermResponse)
def update_term(
    module_id: str,
    term_id: str,
    payload: TermUpdateInput,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> TermResponse:
    module = db.get(StudyModule, module_id)
    if module is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Модуль не найден.")
    if module.owner_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Редактировать слова может только владелец.")

    term_row = db.scalar(
        select(FlashcardTerm).where(FlashcardTerm.id == term_id, FlashcardTerm.module_id == module.id)
    )
    if term_row is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Термин не найден.")

    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(term_row, field, value.strip() if isinstance(value, str) else value)

    db.commit()
    db.refresh(term_row)
    is_fav = (
        db.scalar(
            select(FavoriteTerm.id).where(
                FavoriteTerm.user_id == current_user.id,
                FavoriteTerm.term_id == term_row.id,
            )
        )
        is not None
    )
    prog = db.scalar(
        select(UserTermProgress).where(
            UserTermProgress.user_id == current_user.id,
            UserTermProgress.term_id == term_row.id,
        )
    )
    return TermResponse(
        id=term_row.id,
        module_id=module.id,
        term=term_row.term,
        definition=term_row.definition,
        image_url=term_row.image_url,
        order_index=term_row.order_index,
        is_favorite=is_fav,
        mastery_status=(prog.status if prog else "new"),  # type: ignore[arg-type]
        created_at=term_row.created_at,
    )


@router.patch("/modules/{module_id}/terms/{term_id}/status", response_model=TermResponse)
def update_term_mastery_status(
    module_id: str,
    term_id: str,
    payload: TermStatusUpdateRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> TermResponse:
    """v9: updates a word's 3-color mastery status ('new' | 'learning' | 'mastered') for the user."""
    module = _ensure_module_visible(db.get(StudyModule, module_id), current_user)
    term_row = db.scalar(
        select(FlashcardTerm).where(FlashcardTerm.id == term_id, FlashcardTerm.module_id == module.id)
    )
    if term_row is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Термин не найден.")

    upsert_term_mastery(
        db,
        user_id=current_user.id,
        module_id=module.id,
        term_id=term_row.id,
        new_status=payload.status,
    )
    db.commit()

    is_fav = (
        db.scalar(
            select(FavoriteTerm.id).where(
                FavoriteTerm.user_id == current_user.id,
                FavoriteTerm.term_id == term_row.id,
            )
        )
        is not None
    )
    return TermResponse(
        id=term_row.id,
        module_id=module.id,
        term=term_row.term,
        definition=term_row.definition,
        image_url=term_row.image_url,
        order_index=term_row.order_index,
        is_favorite=is_fav,
        mastery_status=payload.status,
        created_at=term_row.created_at,
    )


@router.delete("/modules/{module_id}/terms/{term_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_term(
    module_id: str,
    term_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> None:
    module = db.get(StudyModule, module_id)
    if module is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Модуль не найден.")
    if module.owner_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Удалять слова может только владелец.")

    term_row = db.scalar(
        select(FlashcardTerm).where(FlashcardTerm.id == term_id, FlashcardTerm.module_id == module.id)
    )
    if term_row is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Термин не найден.")

    db.delete(term_row)
    module.terms_count = max(0, module.terms_count - 1)
    db.commit()


@router.post("/modules/{module_id}/terms/{term_id}/favorite", response_model=FavoriteToggleResponse)
def toggle_favorite_term(
    module_id: str,
    term_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> FavoriteToggleResponse:
    module = _ensure_module_visible(db.get(StudyModule, module_id), current_user)
    term_row = db.scalar(
        select(FlashcardTerm).where(FlashcardTerm.id == term_id, FlashcardTerm.module_id == module.id)
    )
    if term_row is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Термин не найден.")

    existing = db.scalar(
        select(FavoriteTerm).where(
            FavoriteTerm.user_id == current_user.id,
            FavoriteTerm.term_id == term_row.id,
        )
    )
    if existing is not None:
        db.delete(existing)
        db.commit()
        return FavoriteToggleResponse(term_id=term_row.id, module_id=module.id, is_favorite=False)

    db.add(FavoriteTerm(user_id=current_user.id, module_id=module.id, term_id=term_row.id))
    db.commit()
    return FavoriteToggleResponse(term_id=term_row.id, module_id=module.id, is_favorite=True)


# ---------------------------------------------------------------------------
# SMART IMPORT (PASTE TEXT OR .TXT/.CSV FILE WITH CUSTOM DELIMITER e.g. [niko])
# ---------------------------------------------------------------------------
@router.post("/modules/smart-import/preview", response_model=SmartImportPreviewResponse)
def preview_smart_import_text(payload: SmartImportPreviewRequest) -> SmartImportPreviewResponse:
    return parse_smart_import_text(
        raw_text=payload.raw_text,
        term_delimiter=payload.term_delimiter,
        card_delimiter=payload.card_delimiter,
        smart_cleanup=payload.smart_cleanup,
    )


@router.post("/modules/smart-import/preview-file", response_model=SmartImportPreviewResponse)
async def preview_smart_import_file(
    file: Annotated[UploadFile, File(...)],
    term_delimiter: Annotated[str, Form()] = "[niko]",
    card_delimiter: Annotated[str, Form()] = "\n",
    smart_cleanup: Annotated[bool, Form()] = True,
) -> SmartImportPreviewResponse:
    raw_bytes = await file.read()
    try:
        decoded_text = raw_bytes.decode("utf-8-sig")
    except UnicodeDecodeError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Файл должен быть в кодировке UTF-8 (.txt или .csv).",
        ) from exc
    return parse_smart_import_text(
        raw_text=decoded_text,
        term_delimiter=term_delimiter,
        card_delimiter=card_delimiter,
        smart_cleanup=smart_cleanup,
    )


def _create_module_from_preview(
    db: Session,
    current_user: User,
    *,
    title: str,
    description: str,
    folder_id: str | None,
    is_public: bool,
    preview: SmartImportPreviewResponse,
) -> ModuleDetailResponse:
    if preview.parsed_count == 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Не удалось распознать ни одной карточки с указанным разделителем.",
        )
    if folder_id:
        folder = db.get(Folder, folder_id)
        if folder is None or folder.owner_id != current_user.id:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Указанная папка не найдена или принадлежит другому пользователю.",
            )

    module = StudyModule(
        owner_id=current_user.id,
        folder_id=folder_id,
        title=title.strip(),
        description=description.strip(),
        is_public=is_public,
        terms_count=len(preview.cards),
    )
    db.add(module)
    db.flush()

    for idx, item in enumerate(preview.cards, start=1):
        db.add(
            FlashcardTerm(
                module_id=module.id,
                term=item.term,
                definition=item.definition,
                order_index=idx,
            )
        )

    current_user.last_active_type = "module"
    current_user.last_active_id = module.id
    db.commit()
    return get_module_detail(module_id=module.id, db=db, current_user=current_user)


@router.post("/modules/smart-import/create", response_model=ModuleDetailResponse, status_code=status.HTTP_201_CREATED)
def create_module_via_smart_import(
    payload: SmartImportCreateModuleRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> ModuleDetailResponse:
    preview = parse_smart_import_text(
        raw_text=payload.raw_text,
        term_delimiter=payload.term_delimiter,
        card_delimiter=payload.card_delimiter,
        smart_cleanup=payload.smart_cleanup,
    )
    return _create_module_from_preview(
        db,
        current_user,
        title=payload.title,
        description=payload.description,
        folder_id=payload.folder_id,
        is_public=payload.is_public,
        preview=preview,
    )


@router.post("/modules/smart-import/create-file", response_model=ModuleDetailResponse, status_code=status.HTTP_201_CREATED)
async def create_module_via_smart_import_file(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
    file: Annotated[UploadFile, File(...)],
    title: Annotated[str, Form(min_length=1, max_length=200)],
    description: Annotated[str, Form()] = "",
    folder_id: Annotated[str | None, Form()] = None,
    is_public: Annotated[bool, Form()] = False,
    term_delimiter: Annotated[str, Form()] = "[niko]",
    card_delimiter: Annotated[str, Form()] = "\n",
    smart_cleanup: Annotated[bool, Form()] = True,
) -> ModuleDetailResponse:
    raw_bytes = await file.read()
    try:
        decoded_text = raw_bytes.decode("utf-8-sig")
    except UnicodeDecodeError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Файл должен быть в кодировке UTF-8 (.txt или .csv).",
        ) from exc

    preview = parse_smart_import_text(
        raw_text=decoded_text,
        term_delimiter=term_delimiter,
        card_delimiter=card_delimiter,
        smart_cleanup=smart_cleanup,
    )
    return _create_module_from_preview(
        db,
        current_user,
        title=title,
        description=description,
        folder_id=folder_id or None,
        is_public=is_public,
        preview=preview,
    )


def _apply_smart_import_to_module(
    db: Session,
    module: StudyModule,
    preview: SmartImportPreviewResponse,
    replace_existing: bool,
) -> list[FlashcardTerm]:
    if preview.parsed_count == 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Не удалось распознать ни одной карточки с указанным разделителем.",
        )

    if replace_existing:
        for old_t in list(module.terms):
            db.delete(old_t)
        db.flush()
        start_idx = 1
    else:
        start_idx = module.terms_count + 1

    added_rows: list[FlashcardTerm] = []
    for offset_idx, item in enumerate(preview.cards):
        row = FlashcardTerm(
            module_id=module.id,
            term=item.term,
            definition=item.definition,
            order_index=start_idx + offset_idx,
        )
        db.add(row)
        added_rows.append(row)

    db.flush()
    module.terms_count = int(
        db.scalar(select(func.count(FlashcardTerm.id)).where(FlashcardTerm.module_id == module.id)) or 0
    )
    db.commit()
    return added_rows


@router.post("/modules/{module_id}/smart-import", response_model=ModuleDetailResponse)
def commit_smart_import_text(
    module_id: str,
    payload: SmartImportCommitRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> ModuleDetailResponse:
    module = db.scalar(
        select(StudyModule)
        .options(joinedload(StudyModule.owner), joinedload(StudyModule.terms))
        .where(StudyModule.id == module_id)
    )
    if module is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Модуль не найден.")
    if module.owner_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Импортировать слова может только владелец.")

    preview = parse_smart_import_text(
        raw_text=payload.raw_text,
        term_delimiter=payload.term_delimiter,
        card_delimiter=payload.card_delimiter,
        smart_cleanup=payload.smart_cleanup,
    )
    _apply_smart_import_to_module(db, module, preview, payload.replace_existing)
    return get_module_detail(module_id=module.id, db=db, current_user=current_user)


@router.post("/modules/{module_id}/smart-import-file", response_model=ModuleDetailResponse)
async def commit_smart_import_file(
    module_id: str,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
    file: Annotated[UploadFile, File(...)],
    term_delimiter: Annotated[str, Form()] = "[niko]",
    card_delimiter: Annotated[str, Form()] = "\n",
    replace_existing: Annotated[bool, Form()] = False,
    smart_cleanup: Annotated[bool, Form()] = True,
) -> ModuleDetailResponse:
    module = db.scalar(
        select(StudyModule)
        .options(joinedload(StudyModule.owner), joinedload(StudyModule.terms))
        .where(StudyModule.id == module_id)
    )
    if module is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Модуль не найден.")
    if module.owner_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Импортировать слова может только владелец.")

    raw_bytes = await file.read()
    try:
        decoded_text = raw_bytes.decode("utf-8-sig")
    except UnicodeDecodeError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Файл должен быть в кодировке UTF-8 (.txt или .csv).",
        ) from exc

    preview = parse_smart_import_text(
        raw_text=decoded_text,
        term_delimiter=term_delimiter,
        card_delimiter=card_delimiter,
        smart_cleanup=smart_cleanup,
    )
    _apply_smart_import_to_module(db, module, preview, replace_existing)
    return get_module_detail(module_id=module.id, db=db, current_user=current_user)


# ---------------------------------------------------------------------------
# QUIZLET STUDY MODE SESSIONS (FLASHCARDS / LEARN / MATCH)
# ---------------------------------------------------------------------------
@router.post("/modules/{module_id}/sessions", response_model=QuizletSessionSubmitResponse)
def submit_quizlet_study_session(
    module_id: str,
    payload: QuizletSessionSubmitRequest,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> QuizletSessionSubmitResponse:
    module = _ensure_module_visible(db.get(StudyModule, module_id), current_user)

    session_row = QuizletSessionResult(
        user_id=current_user.id,
        module_id=module.id,
        mode=payload.mode,
        only_favorites=payload.only_favorites,
        total_cards=payload.total_cards,
        learned_count=payload.learned_count,
        mistakes_count=payload.mistakes_count,
        hard_term_ids=payload.hard_term_ids,
        duration_seconds=payload.duration_seconds,
    )
    db.add(session_row)

    valid_module_term_ids = set(
        db.scalars(select(FlashcardTerm.id).where(FlashcardTerm.module_id == module.id))
    )
    for tid in payload.mastered_term_ids:
        if tid in valid_module_term_ids:
            upsert_term_mastery(
                db, user_id=current_user.id, module_id=module.id, term_id=tid, new_status="mastered"
            )
    for tid in payload.learning_term_ids:
        if tid in valid_module_term_ids:
            upsert_term_mastery(
                db, user_id=current_user.id, module_id=module.id, term_id=tid, new_status="learning"
            )

    hard_terms: list[TermResponse] = []
    if payload.hard_term_ids:
        fav_ids = set(
            db.scalars(
                select(FavoriteTerm.term_id).where(
                    FavoriteTerm.user_id == current_user.id,
                    FavoriteTerm.module_id == module.id,
                )
            )
        )
        rows = list(
            db.scalars(
                select(FlashcardTerm).where(
                    FlashcardTerm.module_id == module.id,
                    FlashcardTerm.id.in_(payload.hard_term_ids),
                )
            )
        )
        for t in rows:
            upsert_term_mastery(
                db,
                user_id=current_user.id,
                module_id=module.id,
                term_id=t.id,
                new_status="learning",
                is_mistake=True,
            )
        record_flashcard_mistakes(db, user_id=current_user.id, module_id=module.id, terms=rows)

        hard_terms = [
            TermResponse(
                id=t.id,
                module_id=t.module_id,
                term=t.term,
                definition=t.definition,
                image_url=t.image_url,
                order_index=t.order_index,
                is_favorite=t.id in fav_ids,
                mastery_status="learning",
                created_at=t.created_at,
            )
            for t in rows
        ]

    xp_awarded = settings.quizlet_session_xp
    level_info, leveled_up = award_user_xp(current_user, xp_awarded)
    minutes_spent = max(1, round(payload.duration_seconds / 60))
    streak_bonus = record_study_activity(
        db,
        current_user,
        cards_delta=payload.total_cards,
        minutes_delta=minutes_spent,
        xp_earned_delta=xp_awarded,
    )
    current_user.last_active_type = "module"
    current_user.last_active_id = module.id

    db.flush()
    mastery = compute_module_mastery(db, module, current_user)
    db.commit()
    db.refresh(session_row)
    db.refresh(current_user)

    return QuizletSessionSubmitResponse(
        session_id=session_row.id,
        learned_count=session_row.learned_count,
        mistakes_count=session_row.mistakes_count,
        hard_terms=hard_terms,
        mastery=mastery,
        xp_awarded=xp_awarded,
        new_xp_total=level_info.xp_total,
        level=level_info.level,
        leveled_up=leveled_up,
        streak_bonus_awarded=streak_bonus,
        current_streak=current_user.current_streak,
        coins_balance=current_user.coins_balance,
    )
