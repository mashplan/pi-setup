#!/usr/bin/env bash
set -euo pipefail

# Sync skills from mattpocock/skills upstream into pi_setup/skills/
#
# Usage:
#   ./scripts/sync-skills.sh
#
# Safety: aborts if there are uncommitted changes in the pi_setup repo.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SOURCE_DIR="$HOME/Develop/mattpocock/skills/skills"
TARGET_DIR="$REPO_ROOT/skills"

echo "🔍 Checking for uncommitted changes in $REPO_ROOT..."

cd "$REPO_ROOT"

if ! git diff --quiet HEAD 2>/dev/null || ! git diff --cached --quiet HEAD 2>/dev/null; then
    echo ""
    echo "❌ ABORT: Uncommitted changes detected in pi_setup repo."
    echo ""
    echo "Please commit or stash your changes before syncing:"
    echo "  cd $REPO_ROOT"
    echo "  git status"
    echo "  git add -A && git commit -m '...'"
    echo ""
    exit 1
fi

if [ ! -d "$SOURCE_DIR" ]; then
    echo "❌ Source directory not found: $SOURCE_DIR"
    echo "   Make sure mattpocock/skills is cloned at ~/Develop/mattpocock/skills"
    exit 1
fi

echo "✅ Working tree is clean."
echo ""
echo "🔄 Syncing from mattpocock/skills..."
echo "   Source: $SOURCE_DIR"
echo "   Target: $TARGET_DIR"
echo ""

# Sync with delete (removes skills deleted upstream), preserve our custom additions
rsync -av --delete "$SOURCE_DIR/" "$TARGET_DIR/"

echo ""
echo "📊 Changes since last sync:"
git status --short

echo ""
echo "✅ Sync complete!"
echo ""
echo "Next steps:"
echo "  1. Review changes: git diff"
echo "  2. Commit:        git add -A && git commit -m 'Sync skills from mattpocock/skills@<commit>'"
echo "  3. Push:          git push origin main"
echo ""
