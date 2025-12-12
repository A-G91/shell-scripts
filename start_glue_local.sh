#!/usr/bin/env zsh
set -euo pipefail

# -----------------------------
# Derive container name from CWD
# -----------------------------
PROJECT_NAME="${PWD:t}"         # zsh shorthand for basename "$PWD"
CONTAINER_NAME="glue-${PROJECT_NAME}"
IMAGE="amazon/aws-glue-libs:glue_libs_4.0.0_image_01"

# -----------------------------
# Check if container is already running
# -----------------------------
if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
  print "already running: ${CONTAINER_NAME}"
  exit 0
fi

# -----------------------------
# Check if container exists but is stopped
# -----------------------------
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
  print "Starting existing container ${CONTAINER_NAME}..."
  docker start "${CONTAINER_NAME}"
  exit 0
fi

# -----------------------------
# Start a new Glue container
# -----------------------------
print "Starting new container '${CONTAINER_NAME}'..."
docker run -d \
  --name "${CONTAINER_NAME}" \
  -v "${PWD}:/home/glue/scripts" \
  "${IMAGE}" \
  tail -f /dev/null

print "Glue container '${CONTAINER_NAME}' started."
