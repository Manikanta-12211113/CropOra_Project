from pydantic import BaseModel, EmailStr
from typing import Optional, List
from datetime import datetime

class UserBase(BaseModel):
    name: str
    email: Optional[EmailStr] = None
    phone: Optional[str] = None

    @classmethod
    def validate_identifier(cls, values):
        if not values.get('email') and not values.get('phone'):
            raise ValueError('Either email or phone must be provided')
        return values

class UserCreate(UserBase):
    password: str
    role: str = "farmer"

class User(UserBase):
    id: int
    role: str
    created_at: datetime

    class Config:
        from_attributes = True

class Token(BaseModel):
    access_token: str
    token_type: str

class TokenData(BaseModel):
    email: Optional[str] = None

class SoilRecordBase(BaseModel):
    nitrogen: float
    phosphorus: float
    potassium: float
    ph: float
    temperature: float
    humidity: float
    rainfall: float
    location: Optional[str] = None

class SoilRecordCreate(SoilRecordBase):
    pass

class SoilRecord(SoilRecordBase):
    id: int
    user_id: int
    created_at: datetime

    class Config:
        from_attributes = True

class ReportBase(BaseModel):
    recommended_crop: str
    fertilizer_plan: str
    confidence: Optional[float] = None

class ReportCreate(ReportBase):
    soil_id: int

class Report(ReportBase):
    id: int
    user_id: int
    soil_id: int
    created_at: datetime
    soil_record: Optional[SoilRecord] = None

    class Config:
        from_attributes = True

class CropAlternative(BaseModel):
    crop: str
    confidence: float

class AnalysisResponse(BaseModel):
    crop: str
    confidence: float
    fertilizer: str
    quantity: str
    timeline: str
    organic_alternative: str
    report_id: int
    alternatives: List[CropAlternative]
    fertility_score: int
    fertility_status: str

class OTPSendRequest(BaseModel):
    email: EmailStr

class OTPVerifyRequest(BaseModel):
    email: EmailStr
    otp: str

class ChatRequest(BaseModel):
    message: str
    language: str = "English"

class ChatResponse(BaseModel):
    reply: str
