from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session, joinedload
from typing import List
from database import get_db
import models, schemas, auth, ml, chatbot
import json

router = APIRouter()

@router.post("/analyze", response_model=schemas.AnalysisResponse)
def analyze_soil(
    soil_data: schemas.SoilRecordCreate, 
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    # 1. Save soil record
    db_soil = models.SoilRecord(
        **soil_data.dict(),
        user_id=current_user.id
    )
    db.add(db_soil)
    db.commit()
    db.refresh(db_soil)

    # 2. Run ML prediction
    crop, confidence, fertilizer, quantity, timeline, organic, alternatives, f_score, f_status = ml.predict_crop(
        soil_data.nitrogen,
        soil_data.phosphorus,
        soil_data.potassium,
        soil_data.temperature,
        soil_data.humidity,
        soil_data.ph,
        soil_data.rainfall
    )

    # 3. Create a Report record
    fertilizer_plan_json = json.dumps({
        "fertilizer": fertilizer,
        "quantity": quantity,
        "timeline": timeline,
        "organic_alternative": organic,
        "fertility_score": f_score,
        "fertility_status": f_status
    })
    
    db_report = models.Report(
        user_id=current_user.id,
        soil_id=db_soil.id,
        recommended_crop=crop,
        fertilizer_plan=fertilizer_plan_json,
        confidence=confidence
    )
    db.add(db_report)
    db.commit()
    db.refresh(db_report)

    # 4. Return result
    return schemas.AnalysisResponse(
        crop=crop,
        confidence=confidence,
        fertilizer=fertilizer,
        quantity=quantity,
        timeline=timeline,
        organic_alternative=organic,
        report_id=db_report.id,
        alternatives=alternatives,
        fertility_score=f_score,
        fertility_status=f_status
    )

@router.get("/reports", response_model=List[schemas.Report])
def get_reports(
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    reports = db.query(models.Report)\
        .options(joinedload(models.Report.soil_record))\
        .filter(models.Report.user_id == current_user.id)\
        .order_by(models.Report.created_at.desc())\
        .all()
    return reports

import asyncio

@router.post("/chat", response_model=schemas.ChatResponse)
async def chat_interaction(
    request: schemas.ChatRequest,
    current_user: models.User = Depends(auth.get_current_user)
):
    """AI Agronomist chatbot endpoint powered by Google Gemini + local knowledge base."""
    try:
        # Get language from request (user's selected language for response)
        language = request.language if request.language else "English"
        
        # Call AI chatbot (uses Gemini if API key is set, else rich local knowledge base)
        reply = chatbot.get_ai_reply(
            message=request.message,
            language=language
        )
        
        return schemas.ChatResponse(reply=reply)
    
    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Chatbot error: {str(e)}"
        )

import httpx

@router.get("/weather")
async def get_weather(lat: float, lng: float, current_user: models.User = Depends(auth.get_current_user)):
    url = f"https://api.open-meteo.com/v1/forecast?latitude={lat}&longitude={lng}&current=temperature_2m,relative_humidity_2m,precipitation&timezone=auto"
    async with httpx.AsyncClient() as client:
        try:
            resp = await client.get(url)
            resp.raise_for_status()
            data = resp.json()
            current = data.get("current", {})
            return {
                "temperature": current.get("temperature_2m", 24.5),
                "humidity": current.get("relative_humidity_2m", 65.0),
                "rainfall": current.get("precipitation", 0.0) # NOTE: precipitation is usually hourly, we might just multiply it or leave it as a mock indicator
            }
        except Exception as e:
            # Fallback
            return {
                "temperature": 24.5,
                "humidity": 65.0,
                "rainfall": 205.4,
                "error": str(e)
            }
