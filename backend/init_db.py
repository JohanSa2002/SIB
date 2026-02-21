"""Script to initialize database and create all tables."""
from app.core.database import init_db

if __name__ == "__main__":
    print("Creating database tables...")
    init_db()
    print("Database tables created successfully!")
