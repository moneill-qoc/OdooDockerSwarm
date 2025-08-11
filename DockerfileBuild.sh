#!/bin/bash

# Prompt user for GitHub username and token
read -p "Enter your GitHub username: " GITHUB_USER
read -sp "Enter your GitHub Personal Access Token: " GITHUB_TOKEN
echo ""

# Prompt for image name and tag
read -p "Enter Docker image name [default: odoo-enterprise]: " IMAGE_NAME
IMAGE_NAME=${IMAGE_NAME:-odoo-enterprise}

read -p "Enter image tag [default: 18-node-demo]:" IMAGE_TAG
IMAGE_TAG=${IMAGE_TAG:-18-node-demo}

# Run Docker build with build arguments
docker build \
  --build-arg GITHUB_USER="$GITHUB_USER" \
  --build-arg GITHUB_TOKEN="$GITHUB_TOKEN" \
  -t "$IMAGE_NAME:$IMAGE_TAG" \
  .

# Build status
if [ $? -eq 0 ]; then
  echo "✅ Docker image '$IMAGE_NAME:$IMAGE_TAG' built successfully."
else
  echo "❌ Docker build failed."
fi

