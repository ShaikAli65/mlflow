#!/usr/bin/env bash

set -euo pipefail

IMAGE_TAG="mlflow-train-local:1"
JOB_NAME="mlflow-train"
CLUSTER_CONTEXT="$(kubectl config current-context)"

if [[ "${CLUSTER_CONTEXT}" != kind-* ]]; then
  echo "Current kubectl context is not a Kind cluster: ${CLUSTER_CONTEXT}" >&2
  exit 1
fi

CLUSTER_NAME="${CLUSTER_CONTEXT#kind-}"

docker build -t "${IMAGE_TAG}" -f infra/train/Dockerfile .
kind load docker-image "${IMAGE_TAG}" --name "${CLUSTER_NAME}"

kubectl delete job "${JOB_NAME}" -n mlops --ignore-not-found
kubectl apply -f infra/k8s/train-job.yaml
kubectl wait --for=condition=complete "job/${JOB_NAME}" -n mlops --timeout=600s
kubectl logs "job/${JOB_NAME}" -n mlops
