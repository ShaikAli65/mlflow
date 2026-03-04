import json
import os
from pathlib import Path

import joblib
import mlflow
import mlflow.sklearn
import numpy as np
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import accuracy_score, mean_squared_error
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from ucimlrepo import fetch_ucirepo

DATASET_ID = 186
TEST_SIZE = 0.3
RANDOM_STATE = 42
N_ESTIMATORS = 300
MAX_DEPTH = 10
TRACKING_URI = os.getenv("MLFLOW_TRACKING_URI", "http://127.0.0.1:5000")
EXPERIMENT_NAME = os.getenv("MLFLOW_EXPERIMENT_NAME", "wine-quality-rf")
RUN_NAME = os.getenv("MLFLOW_RUN_NAME", "baseline-rf")
OUTPUT_DIR = Path("output")


def main() -> None:
    mlflow.set_tracking_uri(TRACKING_URI)
    mlflow.set_experiment(EXPERIMENT_NAME)

    wine = fetch_ucirepo(id=DATASET_ID)
    X = wine.data.features
    y = wine.data.targets.values.ravel()

    X_train, X_test, y_train, y_test = train_test_split(
        X,
        y,
        test_size=TEST_SIZE,
        random_state=RANDOM_STATE,
    )

    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)

    model = RandomForestRegressor(
        n_estimators=N_ESTIMATORS,
        max_depth=MAX_DEPTH,
        random_state=RANDOM_STATE,
    )
    model.fit(X_train_scaled, y_train)

    preds = model.predict(X_test_scaled)
    pred_classes = np.rint(preds).astype(int)
    pred_classes = np.clip(pred_classes, int(y.min()), int(y.max()))

    mse = mean_squared_error(y_test, preds)
    accuracy = accuracy_score(y_test.astype(int), pred_classes)

    print(f"MSE: {mse}")
    print(f"accuracy: {accuracy}")

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    joblib.dump(model, OUTPUT_DIR / "model.joblib")
    joblib.dump(scaler, OUTPUT_DIR / "scaler.joblib")

    results = {
        "mse": mse,
        "accuracy": accuracy,
    }
    with open(OUTPUT_DIR / "results.json", "w", encoding="utf-8") as file:
        json.dump(results, file, indent=4)

    with mlflow.start_run(run_name=RUN_NAME):
        mlflow.set_tags(
            {
                "project": "mlops-mlflow-kind",
                "model_type": "RandomForestRegressor",
                "dataset": "ucimlrepo-186",
            }
        )
        mlflow.log_params(
            {
                "dataset_id": DATASET_ID,
                "test_size": TEST_SIZE,
                "random_state": RANDOM_STATE,
                "n_estimators": N_ESTIMATORS,
                "max_depth": MAX_DEPTH,
                "train_rows": len(X_train),
                "test_rows": len(X_test),
                "feature_count": X.shape[1],
            }
        )
        mlflow.log_metrics(
            {
                "mse": mse,
                "accuracy": accuracy,
            }
        )
        mlflow.log_artifacts(str(OUTPUT_DIR), artifact_path="artifacts")
        mlflow.sklearn.log_model(model, artifact_path="model")


if __name__ == "__main__":
    main()
