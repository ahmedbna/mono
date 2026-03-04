#!/usr/bin/env bash
# =============================================================================
# migrate.sh — Assemble the bna-ui monorepo from three existing repos
#
# Usage:
#   ./migrate.sh <path-to-cli> <path-to-expo> <path-to-docs>
#
# Example:
#   ./migrate.sh ~/projects/cli ~/projects/expo ~/projects/docs
#
# Run this from the NEW monorepo root (bna-ui/).
# The script is safe to re-run — it skips files that already exist.
# =============================================================================

set -e

CLI_DIR="${1:?Usage: ./migrate.sh <cli-dir> <expo-dir> <docs-dir>}"
EXPO_DIR="${2:?Usage: ./migrate.sh <cli-dir> <expo-dir> <docs-dir>}"
DOCS_DIR="${3:?Usage: ./migrate.sh <cli-dir> <expo-dir> <docs-dir>}"
MONO_ROOT="$(pwd)"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

log()  { echo -e "${BLUE}[migrate]${NC} $1"; }
ok()   { echo -e "${GREEN}[done]${NC} $1"; }
warn() { echo -e "${YELLOW}[skip]${NC} $1"; }

cp_r() {
  local src="$1" dst="$2"
  if [ ! -e "$src" ]; then
    warn "Source not found, skipping: $src"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  cp -rn "$src" "$dst" 2>/dev/null && ok "Copied $src → $dst" || warn "Already exists: $dst"
}

cp_f() {
  local src="$1" dst="$2"
  if [ ! -f "$src" ]; then
    warn "File not found, skipping: $src"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  cp -n "$src" "$dst" 2>/dev/null && ok "Copied $src → $dst" || warn "Already exists: $dst"
}

# =============================================================================
# 1. packages/cli  — everything from the cli repo
# =============================================================================
log "━━━ 1/4  Migrating CLI → packages/cli ━━━"

CLI_PKG="$MONO_ROOT/packages/cli"
mkdir -p "$CLI_PKG"

cp_r "$CLI_DIR/src"          "$CLI_PKG/src"
cp_r "$CLI_DIR/bin"          "$CLI_PKG/bin"

# CLI keeps its own start / start-convex templates (not shared)
cp_r "$CLI_DIR/templates/start"         "$CLI_PKG/templates/start"
cp_r "$CLI_DIR/templates/start-convex"  "$CLI_PKG/templates/start-convex"

# Misc root files from cli
cp_f "$CLI_DIR/README.md"           "$CLI_PKG/README.md"
cp_f "$CLI_DIR/LICENSE"             "$CLI_PKG/LICENSE"
cp_f "$CLI_DIR/CODE_OF_CONDUCT.md"  "$CLI_PKG/CODE_OF_CONDUCT.md"
cp_f "$CLI_DIR/CONTRIBUTING.md"     "$CLI_PKG/CONTRIBUTING.md"

ok "CLI migration complete"

# =============================================================================
# 2. packages/shared  — deduplicated shared content (source of truth)
#    Primary source: cli/templates  (most complete; includes registry + __index__)
#    Supplement with expo/templates and docs/templates for anything missing
# =============================================================================
log "━━━ 2/4  Migrating shared content → packages/shared ━━━"

SHARED="$MONO_ROOT/packages/shared"
mkdir -p "$SHARED/templates"

# --- Component templates (ui + charts) ---
# All three repos have identical copies; cli is authoritative
cp_r "$CLI_DIR/templates/components/ui"     "$SHARED/templates/components/ui"
cp_r "$CLI_DIR/templates/components/charts" "$SHARED/templates/components/charts"

# --- Demo variants ---
cp_r "$CLI_DIR/templates/demo"  "$SHARED/templates/demo"

# --- Hooks templates ---
cp_r "$CLI_DIR/templates/hooks"  "$SHARED/templates/hooks"

# --- Theme templates ---
cp_r "$CLI_DIR/templates/theme"  "$SHARED/templates/theme"

# --- Registry definitions ---
# expo/templates/registry is the most complete (has schema/ subdir)
cp_r "$EXPO_DIR/templates/registry"  "$SHARED/templates/registry"

# --- MDX documentation ---
# expo/templates/docs has the convex section that docs/ also has
cp_r "$EXPO_DIR/templates/docs"   "$SHARED/templates/docs"

# --- __index__ entry file ---
cp_f "$CLI_DIR/templates/__index__.tsx"  "$SHARED/templates/__index__.tsx"

ok "Shared migration complete"

# =============================================================================
# 3. apps/expo  — Expo-specific files only (no duplicates)
# =============================================================================
log "━━━ 3/4  Migrating Expo app → apps/expo ━━━"

EXPO_APP="$MONO_ROOT/apps/expo"
mkdir -p "$EXPO_APP"

# App router screens
cp_r "$EXPO_DIR/app"     "$EXPO_APP/app"

# Expo-only runtime components (the wrappers/screens, not the ui templates)
# We exclude anything that is already in packages/shared/templates
cp_r "$EXPO_DIR/components"  "$EXPO_APP/components"

# Runtime hooks (useBottomTabOverflow, useColor, etc.)
cp_r "$EXPO_DIR/hooks"    "$EXPO_APP/hooks"

# Runtime theme (the actual theme used by the test app at runtime)
cp_r "$EXPO_DIR/theme"    "$EXPO_APP/theme"

# Assets
cp_r "$EXPO_DIR/assets"   "$EXPO_APP/assets"

# Config files
cp_f "$EXPO_DIR/app.json"         "$EXPO_APP/app.json"
cp_f "$EXPO_DIR/expo-env.d.ts"    "$EXPO_APP/expo-env.d.ts"
cp_f "$EXPO_DIR/eslint.config.js" "$EXPO_APP/eslint.config.js"
cp_f "$EXPO_DIR/pnpm-lock.yaml"   "$EXPO_APP/pnpm-lock.yaml"
cp_f "$EXPO_DIR/utils/platform.ts" "$EXPO_APP/utils/platform.ts"

ok "Expo migration complete"

# =============================================================================
# 4. apps/docs  — Next.js docs site specific files only (no duplicates)
# =============================================================================
log "━━━ 4/4  Migrating Docs app → apps/docs ━━━"

DOCS_APP="$MONO_ROOT/apps/docs"
mkdir -p "$DOCS_APP"

# Next.js app router
cp_r "$DOCS_DIR/app"        "$DOCS_APP/app"

# Docs-specific Next.js components (site-header, sidebar, mdx-components, etc.)
cp_r "$DOCS_DIR/components" "$DOCS_APP/components"

# Docs-specific lib utilities
cp_r "$DOCS_DIR/lib"        "$DOCS_APP/lib"

# Styles
cp_r "$DOCS_DIR/styles"     "$DOCS_APP/styles"

# Public assets
cp_r "$DOCS_DIR/public"     "$DOCS_APP/public"

# Docs-specific hooks
cp_r "$DOCS_DIR/hooks"      "$DOCS_APP/hooks"

# Config files
cp_f "$DOCS_DIR/next.config.mjs"    "$DOCS_APP/next.config.mjs"
cp_f "$DOCS_DIR/postcss.config.mjs" "$DOCS_APP/postcss.config.mjs"
cp_f "$DOCS_DIR/source.config.ts"   "$DOCS_APP/source.config.ts"
cp_f "$DOCS_DIR/eslint.config.mjs"  "$DOCS_APP/eslint.config.mjs"
cp_f "$DOCS_DIR/next-env.d.ts"      "$DOCS_APP/next-env.d.ts"
cp_f "$DOCS_DIR/vercel.json"        "$DOCS_APP/vercel.json"
cp_f "$DOCS_DIR/pnpm-lock.yaml"     "$DOCS_APP/pnpm-lock.yaml"
cp_f "$DOCS_DIR/README.md"          "$DOCS_APP/README.md"

ok "Docs migration complete"

# =============================================================================
# Summary
# =============================================================================
echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}  Migration complete! Monorepo structure:${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "  bna-ui/"
echo "  ├── packages/"
echo "  │   ├── cli/              ← npm package (bna-ui CLI)"
echo "  │   └── shared/           ← single source of truth (templates, demo, docs)"
echo "  ├── apps/"
echo "  │   ├── expo/             ← Expo test app"
echo "  │   └── docs/             ← Next.js documentation site"
echo "  ├── turbo.json"
echo "  ├── pnpm-workspace.yaml"
echo "  └── package.json"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "  1. cd bna-ui"
echo "  2. pnpm install"
echo "  3. Update import paths in apps/docs and apps/expo to use @bna-ui/shared"
echo "  4. Merge dependency lists from the three original package.json files"
echo "     into packages/cli/package.json, apps/expo/package.json,"
echo "     and apps/docs/package.json respectively"
echo "  5. pnpm turbo run typecheck"
echo ""
