#!/usr/bin/env bash

set -euo pipefail

CLUSTER_NAME="demo"
NAMESPACE="demo"
RELEASE_NAME="demo"

IMAGE_NAME="eb-devops-service"
IMAGE_TAG="1.0"
IMAGE="${IMAGE_NAME}:${IMAGE_TAG}"

echo "========== Enterprise Bot DevOps Setup =========="

# -----------------------------------------------------------------------------
# Create or reuse Kind cluster
# -----------------------------------------------------------------------------
if ! kind get clusters | grep -q "^${CLUSTER_NAME}$"; then
    echo "Creating Kind cluster '${CLUSTER_NAME}'..."
    kind create cluster --name "${CLUSTER_NAME}"
else
    echo "Kind cluster '${CLUSTER_NAME}' already exists."
fi

# -----------------------------------------------------------------------------
# Install ingress-nginx
# -----------------------------------------------------------------------------
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx >/dev/null 2>&1 || true
helm repo update

kubectl create namespace ingress-nginx --dry-run=client -o yaml | kubectl apply -f -

helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
    --namespace ingress-nginx \
    --wait

# -----------------------------------------------------------------------------
# Build Docker image
# -----------------------------------------------------------------------------
echo "Building Docker image..."

docker build \
    -t "${IMAGE}" \
    ./service

# -----------------------------------------------------------------------------
# Load image into Kind
# -----------------------------------------------------------------------------
echo "Loading image into Kind..."

kind load docker-image "${IMAGE}" \
    --name "${CLUSTER_NAME}"

# -----------------------------------------------------------------------------
# Create application namespace
# -----------------------------------------------------------------------------
kubectl create namespace "${NAMESPACE}" \
    --dry-run=client \
    -o yaml | kubectl apply -f -

# -----------------------------------------------------------------------------
# Deploy Helm chart
# -----------------------------------------------------------------------------
echo "Deploying Helm chart..."

helm upgrade --install "${RELEASE_NAME}" ./chart \
    --namespace "${NAMESPACE}" \
    --wait

echo
echo "==========================================="
echo "Deployment completed successfully."
echo "==========================================="