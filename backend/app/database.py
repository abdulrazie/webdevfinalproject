"""
BP Tech Inventory Management System
[MEMBER 1: Backend and Database Developer]
Database engine, session factory, and base model declaration.
Supports PostgreSQL (production) with automatic SQLite fallback for local testing.
"""

from sqlalchemy import create_engine, event
from sqlalchemy.orm import declarative_base, sessionmaker
from app.config import DATABASE_URL

# Normalize postgres:// -> postgresql:// for SQLAlchemy 2.0 compatibility
db_url = DATABASE_URL
if db_url.startswith("postgres://"):
    db_url = db_url.replace("postgres://", "postgresql://", 1)

# Connect args needed for SQLite thread compatibility; empty for PostgreSQL
connect_args = {}
if db_url.startswith("sqlite"):
    connect_args = {"check_same_thread": False}

engine = create_engine(
    db_url,
    connect_args=connect_args,
    pool_pre_ping=True,
    echo=False
)

if not db_url.startswith("sqlite"):
    @event.listens_for(engine, "connect")
    def _set_pg_search_path(dbapi_connection, connection_record):
        cursor = dbapi_connection.cursor()
        cursor.execute("CREATE SCHEMA IF NOT EXISTS public")
        cursor.execute("SET search_path TO public")
        cursor.close()
        dbapi_connection.commit()

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base = declarative_base()


def get_db():
    """FastAPI dependency to yield database session and ensure clean closure."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
