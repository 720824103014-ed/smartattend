import os
from contextlib import asynccontextmanager
from datetime import datetime, timedelta, timezone
from typing import Annotated, Literal

import jwt
from dotenv import load_dotenv
from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from jwt.exceptions import InvalidTokenError
from pwdlib import PasswordHash
from pydantic import BaseModel, Field
from sqlalchemy import Boolean, Integer, String, create_engine, select
from sqlalchemy.orm import DeclarativeBase, Mapped, Session, mapped_column, sessionmaker

load_dotenv()

JWT_SECRET = os.getenv("JWT_SECRET", "")
JWT_ALGORITHM = os.getenv("JWT_ALGORITHM", "HS256")
TOKEN_MINUTES = int(os.getenv("ACCESS_TOKEN_MINUTES", "30"))

if len(JWT_SECRET) < 32:
    raise RuntimeError(
        "Set JWT_SECRET in .env to a securely generated secret "
        "of at least 32 characters."
    )

if JWT_ALGORITHM != "HS256":
    raise RuntimeError("This starter implementation supports HS256 only.")

DATABASE_URL = "sqlite:///./auth_users.db"
engine = create_engine(
    DATABASE_URL,
    connect_args={"check_same_thread": False},
)
SessionLocal = sessionmaker(
    bind=engine,
    autoflush=False,
    expire_on_commit=False,
)


class Base(DeclarativeBase):
    pass


class User(Base):
    __tablename__ = "users"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    username: Mapped[str] = mapped_column(String(50), unique=True, index=True)
    password_hash: Mapped[str] = mapped_column(String(255))
    role: Mapped[str] = mapped_column(String(20))
    hostel_id: Mapped[int | None] = mapped_column(Integer, nullable=True)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)


password_hasher = PasswordHash.recommended()
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/login")

Role = Literal["admin", "warden", "student"]


class UserCreate(BaseModel):
    username: str = Field(min_length=3, max_length=50)
    password: str = Field(min_length=12, max_length=128)
    role: Role
    hostel_id: int | None = Field(default=None, ge=1)


class UserInfo(BaseModel):
    id: int
    username: str
    role: Role
    hostel_id: int | None
    is_active: bool


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    expires_in: int


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


DBSession = Annotated[Session, Depends(get_db)]


def user_info(user: User) -> UserInfo:
    return UserInfo(
        id=user.id,
        username=user.username,
        role=user.role,
        hostel_id=user.hostel_id,
        is_active=user.is_active,
    )


def create_access_token(user: User) -> str:
    now = datetime.now(timezone.utc)
    payload = {
        "sub": str(user.id),
        "username": user.username,
        "role": user.role,
        "hostel_id": user.hostel_id,
        "iat": now,
        "exp": now + timedelta(minutes=TOKEN_MINUTES),
    }
    return jwt.encode(payload, JWT_SECRET, algorithm=JWT_ALGORITHM)


def get_current_user(
    token: Annotated[str, Depends(oauth2_scheme)],
    db: DBSession,
) -> User:
    credentials_error = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Invalid or expired access token",
        headers={"WWW-Authenticate": "Bearer"},
    )

    try:
        payload = jwt.decode(
            token,
            JWT_SECRET,
            algorithms=[JWT_ALGORITHM],
            options={"require": ["sub", "exp", "iat"]},
        )
        user_id = int(payload["sub"])
    except (InvalidTokenError, ValueError, KeyError, TypeError):
        raise credentials_error

    user = db.get(User, user_id)
    if user is None or not user.is_active:
        raise credentials_error

    return user


CurrentUser = Annotated[User, Depends(get_current_user)]


def require_roles(*roles: str):
    def role_checker(user: CurrentUser) -> User:
        if user.role not in roles:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="You do not have permission to access this resource",
            )
        return user

    return role_checker


def create_initial_user(
    db: Session,
    username: str,
    password: str,
    role: Role,
    hostel_id: int | None = None,
) -> None:
    if not username or not password:
        return

    existing = db.scalar(select(User).where(User.username == username))
    if existing:
        return

    db.add(
        User(
            username=username,
            password_hash=password_hasher.hash(password),
            role=role,
            hostel_id=hostel_id,
            is_active=True,
        )
    )


@asynccontextmanager
async def lifespan(app: FastAPI):
    Base.metadata.create_all(engine)

    with SessionLocal() as db:
        create_initial_user(
            db,
            os.getenv("ADMIN_USERNAME", ""),
            os.getenv("ADMIN_PASSWORD", ""),
            "admin",
        )

        warden_hostel = os.getenv("WARDEN_HOSTEL_ID", "")
        warden_hostel_id = int(warden_hostel) if warden_hostel else None

        if warden_hostel_id is not None:
            create_initial_user(
                db,
                os.getenv("WARDEN_USERNAME", ""),
                os.getenv("WARDEN_PASSWORD", ""),
                "warden",
                warden_hostel_id,
            )

        db.commit()

    yield


app = FastAPI(
    title="Hostel Food Face System API",
    version="1.0.0",
    lifespan=lifespan,
)


@app.get("/")
def root():
    return {
        "message": "Hostel Food Face System API is running",
        "docs": "/docs",
    }


@app.post("/auth/login", response_model=TokenResponse)
def login(
    form: Annotated[OAuth2PasswordRequestForm, Depends()],
    db: DBSession,
):
    user = db.scalar(select(User).where(User.username == form.username))

    # Use the same public error for unknown users and incorrect passwords.
    if user is None or not password_hasher.verify(
        form.password,
        user.password_hash if user else password_hasher.hash(
            "invalid-password-placeholder"
        ),
    ):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect username or password",
            headers={"WWW-Authenticate": "Bearer"},
        )

    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Account is disabled",
        )

    return TokenResponse(
        access_token=create_access_token(user),
        expires_in=TOKEN_MINUTES * 60,
    )


@app.get("/auth/me", response_model=UserInfo)
def who_am_i(user: CurrentUser):
    return user_info(user)


@app.get("/admin/users", response_model=list[UserInfo])
def list_users(
    user: Annotated[User, Depends(require_roles("admin"))],
    db: DBSession,
):
    return [user_info(item) for item in db.scalars(select(User)).all()]


@app.post(
    "/admin/users",
    response_model=UserInfo,
    status_code=status.HTTP_201_CREATED,
)
def create_user(
    request: UserCreate,
    admin: Annotated[User, Depends(require_roles("admin"))],
    db: DBSession,
):
    if request.role == "warden" and request.hostel_id is None:
        raise HTTPException(
            status_code=400,
            detail="A warden must be assigned a hostel_id",
        )

    if request.role != "warden" and request.hostel_id is not None:
        raise HTTPException(
            status_code=400,
            detail="Only wardens may be assigned a hostel_id",
        )

    username = request.username.strip()
    if not username:
        raise HTTPException(status_code=400, detail="Username is required")

    existing = db.scalar(select(User).where(User.username == username))
    if existing:
        raise HTTPException(status_code=409, detail="Username already exists")

    new_user = User(
        username=username,
        password_hash=password_hasher.hash(request.password),
        role=request.role,
        hostel_id=request.hostel_id,
        is_active=True,
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)
    return user_info(new_user)


@app.get("/admin/summary")
def admin_summary(
    admin: Annotated[User, Depends(require_roles("admin"))],
):
    return {
        "message": "Admin authentication and role check successful",
        "username": admin.username,
        "role": admin.role,
    }


@app.get("/warden/summary")
def warden_summary(
    warden: Annotated[User, Depends(require_roles("warden"))],
):
    return {
        "message": "Warden authentication and role check successful",
        "username": warden.username,
        "role": warden.role,
        "hostel_id": warden.hostel_id,
    }


@app.get("/student/me")
def student_profile(
    student: Annotated[User, Depends(require_roles("student"))],
):
    return {
        "message": "Student role verified",
        "username": student.username,
    }
