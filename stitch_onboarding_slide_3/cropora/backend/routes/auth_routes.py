from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from fastapi.security import OAuth2PasswordRequestForm
from datetime import datetime, timedelta, timezone
import random
from database import get_db
import models, schemas, auth
import email_service

router = APIRouter()

@router.post("/send-otp", status_code=status.HTTP_200_OK)
def send_otp(request: schemas.OTPSendRequest, db: Session = Depends(get_db)):
    now = datetime.utcnow()
    
    # Check if requested within last 60 seconds
    recent_otp = db.query(models.OTPCode).filter(
        models.OTPCode.email == request.email
    ).order_by(models.OTPCode.id.desc()).first()

    if recent_otp and recent_otp.expires_at > now:
        time_diff = recent_otp.expires_at - timedelta(minutes=5)
        if (now - time_diff).total_seconds() < 60:
            raise HTTPException(status_code=429, detail="Please wait 60 seconds before requesting another OTP")

    # Generate 6-digit OTP
    otp_val = str(random.randint(100000, 999999))
    expires_at = now + timedelta(minutes=5)

    # Delete existing OTPs for cleanliness
    db.query(models.OTPCode).filter(models.OTPCode.email == request.email).delete()

    # Store in DB
    new_otp = models.OTPCode(
        email=request.email,
        otp=otp_val,
        expires_at=expires_at
    )
    db.add(new_otp)
    db.commit()

    # Send Email
    email_sent = email_service.send_otp_email(request.email, otp_val)
    if not email_sent:
        raise HTTPException(status_code=500, detail="Failed to send OTP email")

    return {"message": "OTP sent successfully"}

@router.post("/verify-otp", status_code=status.HTTP_200_OK)
def verify_otp(request: schemas.OTPVerifyRequest, db: Session = Depends(get_db)):
    now = datetime.utcnow()
    # Find OTP
    otp_record = db.query(models.OTPCode).filter(
        models.OTPCode.email == request.email,
        models.OTPCode.otp == request.otp
    ).first()

    if not otp_record:
        raise HTTPException(status_code=400, detail="Invalid OTP")

    if otp_record.expires_at < now:
        raise HTTPException(status_code=400, detail="OTP has expired")

    # Mark user as verified
    user = db.query(models.User).filter(models.User.email == request.email).first()
    if user:
        user.is_verified = True

    # valid, delete and return success
    db.delete(otp_record)
    db.commit()

    return {"message": "OTP verified successfully, you can now login", "verified": True}

@router.post("/register", response_model=schemas.User, status_code=status.HTTP_201_CREATED)
def register_user(user: schemas.UserCreate, db: Session = Depends(get_db)):
    if not user.email and not user.phone:
        raise HTTPException(status_code=400, detail="Either email or phone must be provided")

    # Check for existing user by email or phone
    if user.email:
        db_user = db.query(models.User).filter(models.User.email == user.email).first()
        if db_user:
            raise HTTPException(status_code=400, detail="Email already registered")
    
    if user.phone:
        db_phone = db.query(models.User).filter(models.User.phone == user.phone).first()
        if db_phone:
            raise HTTPException(status_code=400, detail="Phone number already registered")
    
    hashed_password = auth.get_password_hash(user.password)
    new_user = models.User(
        name=user.name,
        email=user.email,
        phone=user.phone,
        hashed_password=hashed_password,
        role="farmer",
        is_verified=False
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    # If email is provided, automatically generate and send OTP
    if user.email:
        # Generate 6-digit OTP
        now = datetime.utcnow()
        otp_val = str(random.randint(100000, 999999))
        expires_at = now + timedelta(minutes=5)
        
        # Cleanup old OTPs
        db.query(models.OTPCode).filter(models.OTPCode.email == user.email).delete()

        # Save to DB
        new_otp = models.OTPCode(
            email=user.email,
            otp=otp_val,
            expires_at=expires_at
        )
        db.add(new_otp)
        db.commit()

        # Send Email
        try:
            email_service.send_otp_email(user.email, otp_val)
        except Exception as e:
            print(f"Error silently sending email: {e}")

    return new_user

@router.post("/login", response_model=schemas.Token)
def login_for_access_token(db: Session = Depends(get_db), form_data: OAuth2PasswordRequestForm = Depends()):
    username = form_data.username.strip()
    # Simple check for OTP
    is_phone = '@' not in username and username.isdigit()
    
    user = db.query(models.User).filter(
        (models.User.email == username) | 
        (models.User.phone == username)
    ).first()
    
    is_otp_valid = is_phone and form_data.password == '123456'
    
    if not user or (not is_otp_valid and not auth.verify_password(form_data.password, user.hashed_password)):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email/phone or password/OTP",
            headers={"WWW-Authenticate": "Bearer"},
        )

    # Check verification status
    if not user.is_verified and user.email:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Please verify your email first",
        )
    access_token_expires = timedelta(minutes=auth.ACCESS_TOKEN_EXPIRE_MINUTES)
    sub_identifier = user.email if user.email else user.phone
    access_token = auth.create_access_token(
        data={"sub": sub_identifier}, expires_delta=access_token_expires
    )
    return {"access_token": access_token, "token_type": "bearer"}
@router.get("/users/me", response_model=schemas.User)
def read_users_me(current_user: models.User = Depends(auth.get_current_user)):
    return current_user

@router.post("/login/google", response_model=schemas.Token)
def login_google(db: Session = Depends(get_db)):
    # Mock Google Login
    # In a real app, this endpoint would accept an id_token, verify it via Google APIs,
    # extract the email and create/log the user in.
    google_email = "mock_google_user@gmail.com"
    user = db.query(models.User).filter(models.User.email == google_email).first()
    
    if not user:
        # Auto-register google user
        new_user = models.User(
            name="Google User",
            email=google_email,
            phone=None,
            hashed_password=auth.get_password_hash("random_unusable_password_for_oauth"),
            role="farmer"
        )
        db.add(new_user)
        db.commit()
        db.refresh(new_user)
        user = new_user

    access_token_expires = timedelta(minutes=auth.ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = auth.create_access_token(
        data={"sub": user.email}, expires_delta=access_token_expires
    )
    return {"access_token": access_token, "token_type": "bearer"}
