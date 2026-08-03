#!/bin/bash
set -e


echo "================================="
echo "Waiting database..."
echo "================================="

sleep 5


echo "================================="
echo "Running migrations..."
echo "================================="

alembic upgrade head


echo "================================="
echo "Creating admin user..."
echo "================================="


python - <<'PY'

import asyncio
import os

from sqlalchemy import select

from app.db.session import async_session_factory
from app.db.models import User, UserRole
from app.services.auth_service import hash_password


async def main():

    username = os.getenv("ADMIN_USERNAME", "admin")
    password = os.getenv(
        "ADMIN_PASSWORD",
        "Admin@2026Secure"
    )


    async with async_session_factory() as session:

        result = await session.execute(
            select(User).where(
                User.username == username
            )
        )

        user = result.scalar_one_or_none()


        if user:
            print(f"User {username} already exists")
            return


        admin = User(
            username=username,
            password_hash=hash_password(password),
            role=UserRole.ADMIN.value,
            is_active=True
        )


        session.add(admin)

        await session.commit()


        print(f"Admin user {username} created successfully")


asyncio.run(main())

PY



echo "================================="
echo "Starting FastAPI..."
echo "================================="


exec uvicorn app.main:app \
--host 0.0.0.0 \
--port 8000
