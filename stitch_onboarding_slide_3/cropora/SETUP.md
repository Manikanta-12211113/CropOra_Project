# CropOra Email OTP Verification Setup

This document explains how to set up and run the newly added Email OTP Verification feature.

## 1. Environment Variables (.env)

The email service uses Gmail's SMTP server to send OTPs. You need to configure a Gmail account to act as the sender.

1. Navigate to your `backend` folder.
2. Copy the `.env.example` file to create a `.env` file:
   ```bash
   cp .env.example .env
   ```
3. Open `.env` and configure your credentials:
   - `EMAIL_USER`: Your Gmail address (e.g., `your.email@gmail.com`).
   - `EMAIL_PASS`: **DO NOT** use your regular Gmail password. You must generate a **16-character App Password**.

### Generating an App Password in Gmail
1. Go to your [Google Account](https://myaccount.google.com/).
2. Select **Security** on the left panel.
3. Under "How you sign in to Google," ensure **2-Step Verification** is turned **ON**.
4. In the search bar at the top, search for **App passwords**.
5. Select the app name (e.g., "CropOra Backend") and click Create.
6. Copy the generated 16-character password (without spaces) and paste it into `EMAIL_PASS` in your `.env` file.

## 2. Updated Python Dependencies

The backend now uses `python-dotenv` to safely load environment variables.

1. Activate your virtual environment:
   ```bash
   # Windows
   .\venv\Scripts\activate
   # Linux/Mac
   source venv/bin/activate
   ```
2. Install the updated requirements:
   ```bash
   pip install -r requirements.txt
   ```

## 3. Database Migration

A new `otp_codes` table has been added to SQLAlchemy `models.py`. Since FastAPI uses `Base.metadata.create_all(bind=engine)` in `main.py`, the new table will be automatically created in the SQLite database (`cropora.db`) upon restarting the server, as long as you're using SQLite.

1. Start your backend server:
   ```bash
   uvicorn main:app --reload
   ```

## 4. Running the Flutter App

No extra packages were needed for the Flutter app. 
- Run the Flutter app as usual.
- On the "Register" screen, entering a valid email and hitting "Sign Up / Send OTP" will now trigger an email.
- You'll be navigated to the OTP verification screen where you enter the 6 digits you received.
- Upon successful verification, your user profile will be created.
