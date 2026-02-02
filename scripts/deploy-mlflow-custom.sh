#!/usr/bin/env bash

set -euo pipefail

IMAGE_TAG="mlflow-local:2.22.4"
DB_NAME="mlflow_custom"
CLUSTER_CONTEXT="$(kubectl config current-context)"

if [[ "${CLUSTER_CONTEXT}" != kind-* ]]; then
  echo "Current kubectl context is not a Kind cluster: ${CLUSTER_CONTEXT}" >&2
  exit 1
fi

CLUSTER_NAME="${CLUSTER_CONTEXT#kind-}"

docker build -t "${IMAGE_TAG}" -f infra/mlflow/Dockerfile .
kind load docker-image "${IMAGE_TAG}" --name "${CLUSTER_NAME}"

if ! kubectl exec -n mlops postgres-postgresql-0 -- env PGPASSWORD=mlflowpass123 \
  psql -U mlflow -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='${DB_NAME}'" | grep -q 1; then
  kubectl exec -n mlops postgres-postgresql-0 -- env PGPASSWORD=mlflowpass123 \
    psql -U mlflow -d postgres -c "CREATE DATABASE ${DB_NAME} OWNER mlflow;"
fi

if helm status mlflow -n mlops >/dev/null 2>&1; then
  helm uninstall mlflow -n mlops
fi

kubectl apply -f infra/k8s/mlflow-tracking.yaml
kubectl rollout restart deployment/mlflow-tracking -n mlops
kubectl rollout status deployment/mlflow-tracking -n mlops --timeout=300s
