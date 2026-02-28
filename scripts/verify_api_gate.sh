#!/usr/bin/env bash
set -e

BASE="${GITHUB_BASE_REF:-main}"
git fetch origin "$BASE" --depth=1 >/dev/null 2>&1 || true

CHANGED=$(git diff --name-only "origin/$BASE"...HEAD)

# Si tocan rutas típicas de API, exige OpenAPI actualizado
API_TOUCH=$(echo "$CHANGED" | egrep -i '(^src/api/|^app/api/|routes|controllers|endpoints)' || true)

if [ -n "$API_TOUCH" ]; then
  HAS_OPENAPI=$(echo "$CHANGED" | egrep -i '^docs/api/openapi\.yml$' || true)
  if [ -z "$HAS_OPENAPI" ]; then
    echo "❌ API Gate: Cambiaste API pero no actualizaste docs/api/openapi.yml"
    exit 1
  fi
fi

echo "✅ API Gate OK"
