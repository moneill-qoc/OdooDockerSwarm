#!/bin/bash

# Check if the node is already part of a swarm
SWARM_STATUS=$(docker info --format '{{.Swarm.LocalNodeState}}')

if [ "$SWARM_STATUS" != "active" ]; then
  echo "Docker Swarm not initialized. Initializing now..."
  docker swarm init
  if [ $? -ne 0 ]; then
    echo "Failed to initialize Docker Swarm."
    exit 1
  else
    echo "Docker Swarm initialized."
  fi
else
  echo "Docker Swarm already initialized."
fi

# Function to (re)create a Docker secret
create_or_update_secret() {
  SECRET_NAME=$1
  SECRET_FILE=$2

  if docker secret inspect "$SECRET_NAME" &>/dev/null; then
    echo "Secret $SECRET_NAME already exists. Updating it..."
    docker secret rm "$SECRET_NAME"
    if [ $? -ne 0 ]; then
      echo "Failed to remove secret $SECRET_NAME"
      exit 1
    fi
  else
    echo "Creating secret $SECRET_NAME..."
  fi

  docker secret create "$SECRET_NAME" "$SECRET_FILE"
  if [ $? -ne 0 ]; then
    echo "Failed to create secret $SECRET_NAME"
    exit 1
  fi
}

# Update or create secrets
create_or_update_secret postgres_pg_password postgres_pg_pass
create_or_update_secret odoo_pg_password odoo_pg_pass

