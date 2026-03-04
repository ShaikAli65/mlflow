#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE_FILE="$ROOT_DIR/infra/kind/cluster.yaml"

ROLL_NO="${1:-${ROLL_NO:-}}"
if [[ -z "$ROLL_NO" ]]; then
  echo "Usage: $0 <roll-no>"
  echo "or set env var: ROLL_NO=<roll-no> $0"
  exit 1
fi

if ! command -v kind >/dev/null 2>&1; then
  echo "Error: 'kind' command not found."
  echo "Install guide: https://kind.sigs.k8s.io/docs/user/quick-start/"
  exit 1
fi

if ! command -v kubectl >/dev/null 2>&1; then
  echo "Error: 'kubectl' command not found."
  exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "Error: 'docker' command not found."
  exit 1
fi

CLUSTER_NAME="mlops-$ROLL_NO"
TMP_CONFIG="$(mktemp)"
trap 'rm -f "$TMP_CONFIG"' EXIT

sed "s/MLFLOW_CLUSTER_NAME/$CLUSTER_NAME/g" "$TEMPLATE_FILE" > "$TMP_CONFIG"

if kind get clusters | grep -qx "$CLUSTER_NAME"; then
  echo "Kind cluster '$CLUSTER_NAME' already exists."
else
  echo "Creating Kind cluster: $CLUSTER_NAME"
  kind create cluster --name "$CLUSTER_NAME" --config "$TMP_CONFIG" --wait 120s
fi

echo "Creating namespaces: mlops, observability"
kubectl create namespace mlops --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace observability --dry-run=client -o yaml | kubectl apply -f -

echo "Cluster status:"
kubectl cluster-info --context "kind-$CLUSTER_NAME"
kubectl get nodes -o wide

echo
echo "Done. Context: kind-$CLUSTER_NAME"
