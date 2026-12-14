import os
import sqlite3
from pathlib import Path

from dotenv import load_dotenv
from sqlalchemy import create_engine, inspect, text
from sqlalchemy.engine import URL

from main import Base, User

load_dotenv()

# Build the connection safely, including passwords with special characters.
database_url = URL.create(
    drivername="postgresql+psycopg",
    username=os.environ["DB_USER"],
    password=os.environ["DB_PASSWORD"],
    host=os.getenv("DB_HOST", "localhost"),
    port=int(os.getenv("DB_PORT", "5432")),
    database=os.environ["DB_NAME"],
)

sqlite_path = Path(__file__).resolve().parent / "auth_users.db"
sqlite_uri = f"{sqlite_path.as_uri()}?mode=ro"

engine = create_engine(database_url, pool_pre_ping=True)

try:
    # Refuse to overwrite any existing PostgreSQL users table.
    if inspect(engine).has_table("users"):
        raise RuntimeError(
            "PostgreSQL already has a users table. "
            "No changes were made; inspect it before continuing."
        )

    # Read existing accounts without modifying the SQLite database.
    with sqlite3.connect(sqlite_uri, uri=True) as source:
        source.row_factory = sqlite3.Row
        integrity = source.execute("PRAGMA integrity_check").fetchone()[0]
        if integrity != "ok":
            raise RuntimeError(f"SQLite integrity check failed: {integrity}")

        rows = source.execute(
            """
            SELECT id, username, password_hash, role, hostel_id, is_active
            FROM users
            ORDER BY id
            """
        ).fetchall()

    if not rows:
        raise RuntimeError("No SQLite users found. Migration cancelled.")

    # Create tables from the existing SQLAlchemy models.
    Base.metadata.create_all(engine)

    # Copy IDs and password hashes unchanged in a single transaction.
    with engine.begin() as connection:
        for row in rows:
            connection.execute(
                User.__table__.insert().values(
                    id=row["id"],
                    username=row["username"],
                    password_hash=row["password_hash"],
                    role=row["role"],
                    hostel_id=row["hostel_id"],
                    is_active=bool(row["is_active"]),
                )
            )

        # Align PostgreSQL's generated ID sequence with the copied IDs.
        connection.execute(
            text(
                """
                SELECT setval(
                    pg_get_serial_sequence('users', 'id'),
                    COALESCE((SELECT MAX(id) FROM users), 1),
                    EXISTS (SELECT 1 FROM users)
                )
                """
            )
        )

    # Verify counts and display safe account metadata only.
    with engine.connect() as connection:
        migrated = connection.execute(
            text(
                """
                SELECT id, username, role, hostel_id, is_active
                FROM users
                ORDER BY id
                """
            )
        ).all()

    print("Migration completed successfully.")
    print(f"Accounts migrated: {len(migrated)}")
    for account in migrated:
        print(
            f"ID={account.id}, username={account.username}, "
            f"role={account.role}, hostel_id={account.hostel_id}, "
            f"active={account.is_active}"
        )

except Exception:
    print("Migration failed. Review the error above.")
    raise
finally:
    engine.dispose()