#!/bin/bash

# --- Configuration Variables ---
PROJECT_ID="[PROJECT_ID]"  # Replace with your actual Project ID
REGION="us-central1"           # Choose your desired region
IMAGE_NAME="dropout-predictor"
SERVICE_NAME="dropout-api"
IMAGE_TAG="${REGION}-docker.pkg.dev/${PROJECT_ID}/${IMAGE_NAME}:v1"

# --- 1. Set the correct GCP Project ---
echo "Setting current project to ${PROJECT_ID}"
gcloud config set project ${PROJECT_ID}

# --- 2. Enable APIs (Idempotent - safe to run multiple times) ---
echo "Enabling necessary APIs..."
gcloud services enable run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com

# --- 3. Create Artifact Registry Repository (Idempotent) ---
echo "Creating Docker repository: ${IMAGE_NAME}"
gcloud artifacts repositories create ${IMAGE_NAME} \
    --repository-format=docker \
    --location=${REGION} \
    --description="Docker repo for ML services" || true # `|| true` ignores error if repo already exists

# --- 4. Build and Push the Docker Image ---
echo "Building and pushing Docker image: ${IMAGE_TAG}"
gcloud builds submit --tag ${IMAGE_TAG} --verbosity=debug .

# --- 5. Deploy to Google Cloud Run ---
echo "Deploying service ${SERVICE_NAME} to Cloud Run..."
gcloud run deploy ${SERVICE_NAME} \
    --image ${IMAGE_TAG} \
    --platform managed \
    --region ${REGION} \
    --memory 512Mi \
    --cpu 1 \
    --allow-unauthenticated \
    --min-instances 0 \
    --max-instances 2 \
    --quiet

# --- 6. Output URL ---
echo "Deployment Complete."
gcloud run services describe ${SERVICE_NAME} \
    --platform managed \
    --region ${REGION} \
    --format 'value(status.url)'