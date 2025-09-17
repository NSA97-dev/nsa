#!/bin/bash
set -e

BACKEND_HOST=backend
BACKEND_PORT=8080

echo "Waiting for backend ($BACKEND_HOST:$BACKEND_PORT)..."

# Ждём, пока backend станет доступен
until nc -z "$BACKEND_HOST" "$BACKEND_PORT"; do
  echo "Backend is not ready yet. Sleeping 2 seconds..."
  sleep 2
done

echo "Backend is up! Starting Nginx..."
exec nginx -g 'daemon off;'
