import urllib.request
import urllib.parse
import json
import sqlite3

base_url = "http://127.0.0.1:8000"

def test_api():
    print("1. Testing Registration...")
    reg_data = json.dumps({
        "name": "Test Farmer",
        "email": "farmer@cropora.com",
        "phone": "555-0199",
        "password": "securepassword123",
        "role": "farmer"
    }).encode('utf-8')
    req1 = urllib.request.Request(f"{base_url}/register", data=reg_data, headers={'Content-Type': 'application/json'})
    try:
        res1 = urllib.request.urlopen(req1)
        print("Register status:", res1.getcode())
    except urllib.error.HTTPError as e:
        print("Register failed:", e.code, e.read().decode())

    print("\n1.5 Fetching OTP from DB and Verifying...")
    try:
        conn = sqlite3.connect("cropora.db")
        cursor = conn.cursor()
        cursor.execute("SELECT otp FROM otp_codes WHERE email = 'farmer@cropora.com' ORDER BY id DESC LIMIT 1")
        result = cursor.fetchone()
        conn.close()

        if result:
            otp = result[0]
            print(f"Extracted OTP: {otp}")

            verify_data = json.dumps({
                "email": "farmer@cropora.com",
                "otp": otp
            }).encode('utf-8')
            req_verify = urllib.request.Request(f"{base_url}/verify-otp", data=verify_data, headers={'Content-Type': 'application/json'})
            res_verify = urllib.request.urlopen(req_verify)
            print("Verify status:", res_verify.getcode())
            print("Verify Response:", json.loads(res_verify.read().decode()))
        else:
            print("Failed to find OTP in database")
            return
    except Exception as e:
        print("Verification failed:", e)
        return

    print("\n2. Testing Login...")
    login_data = urllib.parse.urlencode({
        "username": "farmer@cropora.com", 
        "password": "securepassword123"
    }).encode('utf-8')
    req2 = urllib.request.Request(f"{base_url}/login", data=login_data, headers={'Content-Type': 'application/x-www-form-urlencoded'})
    try:
        res2 = urllib.request.urlopen(req2)
        print("Login status:", res2.getcode())
        token_data = json.loads(res2.read().decode())
        token = token_data['access_token']
        print("Got token!")
    except urllib.error.HTTPError as e:
        print("Login failed:", e.code, e.read().decode())
        return

    print("\n3. Testing Soil Analysis...")
    soil_data = json.dumps({
        "nitrogen": 45.0,
        "phosphorus": 30.0,
        "potassium": 82.0,
        "ph": 6.8,
        "temperature": 24.5,
        "humidity": 65.0,
        "rainfall": 205.4,
        "location": "Test Farm, CA"
    }).encode('utf-8')
    req3 = urllib.request.Request(f"{base_url}/analyze", data=soil_data, headers={
        'Content-Type': 'application/json',
        'Authorization': f'Bearer {token}'
    })
    try:
        res3 = urllib.request.urlopen(req3)
        print("Analyze status:", res3.getcode())
        print("Analysis Result:", json.loads(res3.read().decode()))
    except urllib.error.HTTPError as e:
        print("Analyze failed:", e.code, e.read().decode())

if __name__ == "__main__":
    test_api()
