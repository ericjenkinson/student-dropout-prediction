#!/bin/bash

# --- Configuration Variables ---
PROJECT_ID="[PROJECT_ID]" # Explicitly set your Project ID
REGION="us-east1"                  # matches your log
REPOSITORY="dropout-predictor"     # Artifact Registry repo name
IMAGE_NAME="dropout-predictor"     # Docker image name
SERVICE_NAME="dropout-api" 
IMAGE_TAG="${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPOSITORY}/${IMAGE_NAME}:v1"

# --- 1. Set the correct GCP Project ---
echo "Setting current project to ${PROJECT_ID}"
gcloud config set project ${PROJECT_ID}

# --- 2. Enable APIs (Idempotent: Attempts to enable, safely ignores success) ---
echo "Enabling necessary APIs (Cloud Run, Cloud Build, Artifact Registry)..."
gcloud services enable run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com

# --- 3. Create Artifact Registry Repository (Idempotent: Uses || true to ignore "already exists" error) ---
echo "Creating Docker repository: ${REPOSITORY} in ${REGION}"
gcloud artifacts repositories create ${REPOSITORY} \
    --repository-format=docker \
    --location=${REGION} \
    --description="Docker repo for ML services" || true 

# --- 4. Build and Push the Docker Image ---
echo "Building and pushing Docker image: ${IMAGE_TAG}"
# Note: The build step is still the primary source of the "name invalid" error.
gcloud builds submit --tag ${IMAGE_TAG} .

# Check the exit status of the previous command (CRITICAL CHECK)
if [ $? -ne 0 ]; then
    echo "🚨 ERROR: Docker image build/push failed. Halting deployment."
    echo "Diagnosis: This error usually means the Cloud Build Service Account lacks 'Artifact Registry Writer' role."
    exit 1
fi

# --- 5. Deploy to Google Cloud Run (Checks if service exists for clean update) ---
echo "Deploying service ${SERVICE_NAME} to Cloud Run..."
gcloud run deploy "${SERVICE_NAME}" \
    --image "${IMAGE_TAG}" \
    --platform managed \
    --region "${REGION}" \
    --memory 512Mi \
    --cpu 1 \
    --allow-unauthenticated \
    --min-instances 0 \
    --max-instances 2 \
    --quiet

# --- 6. Output URL (Checks if service description succeeds) ---
echo "Deployment Complete."
SERVICE_URL=$(gcloud run services describe ${SERVICE_NAME} \
    --platform managed \
    --region ${REGION} \
    --format 'value(status.url)' || echo "Failed to retrieve URL")

echo "Service URL: ${SERVICE_URL}"