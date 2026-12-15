$ErrorActionPreference = "Stop"
Set-Location "F:\anti gravity\pai-assistant\backend"
& ".\.venv\Scripts\alembic.exe" upgrade head
& ".\.venv\Scripts\python.exe" -c "from app.database.session import SessionLocal; from app.database.seed import seed_database; db=SessionLocal(); print(seed_database(db)); db.close()"
