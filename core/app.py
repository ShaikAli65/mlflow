from pathlib import Path

import joblib
import numpy as np
from fastapi import FastAPI
from pydantic import BaseModel


NAME = "Ali Shaik"
ROLL_NO = "2022BCS0118"
MODEL_PATH = Path("..", "output", "model.joblib")
SCALER_PATH = Path("..", "output", "scaler.joblib")

FEATURE_ORDER = [
    "fixed_acidity",
    "volatile_acidity",
    "citric_acid",
    "residual_sugar",
    "chlorides",
    "free_sulfur_dioxide",
    "total_sulfur_dioxide",
    "density",
    "pH",
    "sulphates",
    "alcohol",
]


class QualityRequest(BaseModel):
    fixed_acidity: float = 7.4
    volatile_acidity: float = 0.7
    citric_acid: float = 0.0
    residual_sugar: float = 1.9
    chlorides: float = 0.076
    free_sulfur_dioxide: float = 11.0
    total_sulfur_dioxide: float = 34.0
    density: float = 0.9978
    pH: float = 3.51
    sulphates: float = 0.56
    alcohol: float = 9.4


app = FastAPI(title="Lab4 Wine Quality Service")

model = joblib.load(MODEL_PATH)
scaler = joblib.load(SCALER_PATH)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.post("/predict")
def predict(payload: QualityRequest) -> dict[str, int | str]:
    values = np.array([[getattr(payload, feature) for feature in FEATURE_ORDER]])
    scaled_values = scaler.transform(values)
    prediction = model.predict(scaled_values)[0]

    return {
        "name": NAME,
        "roll_no": ROLL_NO,
        "wine_quality": int(round(prediction)),
    }
