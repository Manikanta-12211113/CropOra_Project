import sys
import os

# Ensure the script can import local modules 
from database import SessionLocal
import models
import auth

db = SessionLocal()

# Admin credentials
admin_email = "admin@cropora.com"
admin_password = "adminpassword123"

admin = db.query(models.User).filter(models.User.email == admin_email).first()

if not admin:
    new_admin = models.User(
        name="Administrator",
        email=admin_email,
        phone="000-000-0000",
        hashed_password=auth.get_password_hash(admin_password),
        role="admin"
    )
    db.add(new_admin)
    db.commit()
    print(f"Success! Admin user created with email: {admin_email} and password: {admin_password}")
else:
    print(f"Admin user already exists with email: {admin_email}")

db.close()
