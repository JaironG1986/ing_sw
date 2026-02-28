#!/usr/bin/env bash
set -e

BASE="${GITHUB_BASE_REF:-main}"
git fetch origin "$BASE" --depth=1 >/dev/null 2>&1 || true

CHANGED=$(git diff --name-only "origin/$BASE"...HEAD)

# Define qué rutas consideras "cambio arquitectónico"
ARCH_TOUCH=$(echo "$CHANGED" | egrep -i '(^src/|^app/|^services/|^infra/|^docker-compose.yml|^k8s/|^terraform/)' || true)

if [ -n "$ARCH_TOUCH" ]; then
  HAS_ADR=$(echo "$CHANGED" | egrep -i '^docs/adr/' || true)
  HAS_C4=$(echo "$CHANGED" | egrep -i '^docs/c4/' || true)

  if [ -z "$HAS_ADR" ] || [ -z "$HAS_C4" ]; then
    echo "❌ Architecture Gate: Este PR toca arquitectura pero falta ADR y/o C4."
    echo "   - Agrega/actualiza /docs/adr/..."
    echo "   - Actualiza /docs/c4/..."
    exit 1
  fi
fi

echo "✅ Architecture Gate OK"
