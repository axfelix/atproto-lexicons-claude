#!/usr/bin/env bash
# lex_setup.sh — Install and build AT Protocol Lexicons for a project.
#
# Usage:
#   lex_setup.sh <project_dir> <lexicon1> [lexicon2 ...] [--import-ext <ext>] [--override]
#
# Examples:
#   lex_setup.sh ./my-bot app.bsky.feed.post
#   lex_setup.sh ./my-feed app.bsky.feed.describeFeedGenerator app.bsky.feed.getFeedSkeleton
#   lex_setup.sh ./my-nextjs-app xyz.statusphere.status --import-ext ""
#   lex_setup.sh ./my-project app.bsky.notification.listNotifications --override

set -euo pipefail

# ── Argument parsing ─────────────────────────────────────────────────────────

IMPORT_EXT=""
IMPORT_EXT_SET=false
OVERRIDE=false
PROJECT_DIR=""
LEXICONS=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --import-ext)
      IMPORT_EXT="$2"
      IMPORT_EXT_SET=true
      shift 2
      ;;
    --override)
      OVERRIDE=true
      shift
      ;;
    -*)
      echo "Unknown flag: $1" >&2
      exit 1
      ;;
    *)
      if [[ -z "$PROJECT_DIR" ]]; then
        PROJECT_DIR="$1"
      else
        LEXICONS+=("$1")
      fi
      shift
      ;;
  esac
done

if [[ -z "$PROJECT_DIR" ]] || [[ ${#LEXICONS[@]} -eq 0 ]]; then
  echo "Usage: lex_setup.sh <project_dir> <lexicon1> [lexicon2 ...] [--import-ext <ext>] [--override]"
  exit 1
fi

PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"

# ── Prerequisite checks ─────────────────────────────────────────────────────

if ! command -v node &>/dev/null; then
  echo "ERROR: Node.js is not installed. Install Node.js 18+ first." >&2
  exit 1
fi

if ! command -v lex &>/dev/null; then
  echo "ℹ️  lex CLI not found globally. Installing @atproto/lex..."
  npm install -g @atproto/lex
fi

if ! command -v lex &>/dev/null; then
  echo "ERROR: Failed to install @atproto/lex globally." >&2
  echo "Try: npm install -g @atproto/lex" >&2
  exit 1
fi

# ── Detect project type for --importExt ──────────────────────────────────────

detect_import_ext() {
  local dir="$1"

  # Next.js → --importExt=""
  if [[ -f "$dir/next.config.js" ]] || [[ -f "$dir/next.config.mjs" ]] || [[ -f "$dir/next.config.ts" ]]; then
    echo ""
    return
  fi

  # Check tsconfig.json
  if [[ -f "$dir/tsconfig.json" ]]; then
    local module_type
    module_type=$(node -e "
      try {
        const ts = JSON.parse(require('fs').readFileSync('$dir/tsconfig.json','utf8'));
        const m = (ts.compilerOptions?.module || '').toLowerCase();
        const mr = (ts.compilerOptions?.moduleResolution || '').toLowerCase();
        if (mr === 'bundler') { process.stdout.write('bundler'); }
        else if (mr === 'node16' || mr === 'nodenext') { process.stdout.write('esm'); }
        else if (m.includes('esnext') || m.includes('es20')) { process.stdout.write('esm'); }
        else { process.stdout.write('unknown'); }
      } catch { process.stdout.write('unknown'); }
    " 2>/dev/null || echo "unknown")

    case "$module_type" in
      bundler) echo ""; return ;;
      esm)     echo ".js"; return ;;
    esac
  fi

  # Check package.json "type" field
  if [[ -f "$dir/package.json" ]]; then
    local pkg_type
    pkg_type=$(node -e "
      try {
        const p = JSON.parse(require('fs').readFileSync('$dir/package.json','utf8'));
        process.stdout.write(p.type || 'commonjs');
      } catch { process.stdout.write('unknown'); }
    " 2>/dev/null || echo "unknown")

    if [[ "$pkg_type" == "module" ]]; then
      echo ".js"
      return
    fi
  fi

  # Default: .js (safest for modern TS)
  echo ".js"
}

if [[ "$IMPORT_EXT_SET" == false ]]; then
  IMPORT_EXT=$(detect_import_ext "$PROJECT_DIR")
  IMPORT_EXT_SET=true
  echo "ℹ️  Auto-detected --importExt=\"$IMPORT_EXT\" from project config"
fi

# ── Install lexicons ────────────────────────────────────────────────────────

echo ""
echo "📦 Installing lexicons in $PROJECT_DIR..."
cd "$PROJECT_DIR"

for lex_name in "${LEXICONS[@]}"; do
  echo "   → lex install $lex_name"
  lex install "$lex_name"
done

# ── Build lexicons ──────────────────────────────────────────────────────────

echo ""
echo "🔨 Building lexicon types..."

BUILD_CMD="lex build"
if [[ "$IMPORT_EXT_SET" == true ]]; then
  BUILD_CMD="$BUILD_CMD --importExt=\"$IMPORT_EXT\""
fi
if [[ "$OVERRIDE" == true ]]; then
  BUILD_CMD="$BUILD_CMD --override"
fi

echo "   → $BUILD_CMD"
eval "$BUILD_CMD"

echo ""
echo "✅ Done! Lexicon types generated."
echo "   JSON schemas: lib/lexicons/"
echo "   TS types:     src/lexicons/"
echo ""
echo "Import in your code:"
for lex_name in "${LEXICONS[@]}"; do
  ns=$(echo "$lex_name" | cut -d. -f1)
  echo "   import * as $ns from './lexicons/$ns.js'"
done | sort -u
