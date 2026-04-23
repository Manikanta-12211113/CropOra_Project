from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from database import engine, Base
from routes import auth_routes, api_routes
import uvicorn
import ml # Ensure model trains on startup if missing

# Create database tables
Base.metadata.create_all(bind=engine)

app = FastAPI(title="CropOra API", version="1.0.0")

# Setup CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], # For production, restrict this
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(auth_routes.router, tags=["auth"])
app.include_router(api_routes.router, tags=["api"])

@app.get("/")
def read_root():
    return {"message": "Welcome to CropOra API!"}

if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
