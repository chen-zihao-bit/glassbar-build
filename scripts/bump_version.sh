#!/usr/bin/env bash
# Bump the project version across VERSION, pubspec.yaml, and CHANGELOG.md.
#
# Usage:
#   ./scripts/bump_version.sh 1.2.3
#
# - Writes 1.2.3 to VERSION
# - Sets pubspec.yaml "version: 1.2.3+N" (increments the build number N)
# - Inserts a dated "## [1.2.3] - YYYY-MM-DD" section into CHANGELOG.md
#
# Runs on Git Bash (Windows), macOS, and Linux. Requires bash + sed + date.

set -euo pipefail

if [ "${1:-}" = "" ]; then
  echo "Usage: $0 <version>   e.g. $0 1.2.3" >&2
  exit 1
fi

NEW_VERSION="$1"

# Validate semantic version MAJOR.MINOR.PATCH.
if ! printf '%s' "$NEW_VERSION" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; then
  echo "Error: version must be MAJOR.MINOR.PATCH (e.g. 1.2.3)" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

TODAY="$(date +%Y-%m-%d)"

# --- VERSION ---
printf '%s\n' "$NEW_VERSION" > VERSION
echo "Updated VERSION -> $NEW_VERSION"

# --- pubspec.yaml (increment build number) ---
if [ -f pubspec.yaml ]; then
  CURRENT_BUILD="$(grep -E '^version:' pubspec.yaml | sed -E 's/.*\+([0-9]+).*/\1/' || true)"
  if printf '%s' "$CURRENT_BUILD" | grep -Eq '^[0-9]+$'; then
    NEXT_BUILD=$((CURRENT_BUILD + 1))
  else
    NEXT_BUILD=1
  fi
  # Portable in-place edit (works with both GNU and BSD sed via temp file).
  sed -E "s/^version:.*/version: ${NEW_VERSION}+${NEXT_BUILD}/" pubspec.yaml > pubspec.yaml.tmp
  mv pubspec.yaml.tmp pubspec.yaml
  echo "Updated pubspec.yaml -> version: ${NEW_VERSION}+${NEXT_BUILD}"
else
  echo "Warning: pubspec.yaml not found — skipping."
fi

# --- CHANGELOG.md ---
if [ -f CHANGELOG.md ]; then
  if grep -q "## \[${NEW_VERSION}\]" CHANGELOG.md; then
    echo "CHANGELOG already has a section for ${NEW_VERSION} — skipping insert."
  else
    NEW_SECTION="## [${NEW_VERSION}] - ${TODAY}\n\n### Added\n\n### Changed\n\n### Fixed\n"
    # Insert the new section immediately before the first existing release
    # section, or after the Unreleased block if present.
    if grep -q "## \[Unreleased\]" CHANGELOG.md; then
      awk -v sect="$NEW_SECTION" '
        BEGIN { inserted=0 }
        /^## \[/ && !/Unreleased/ && inserted==0 {
          printf "%s\n", sect; inserted=1
        }
        { print }
        END { if (inserted==0) printf "\n%s\n", sect }
      ' CHANGELOG.md > CHANGELOG.md.tmp
      mv CHANGELOG.md.tmp CHANGELOG.md
      echo "Inserted CHANGELOG section for ${NEW_VERSION}"
    else
      printf '\n%b\n' "$NEW_SECTION" >> CHANGELOG.md
      echo "Appended CHANGELOG section for ${NEW_VERSION}"
    fi
  fi
else
  echo "Warning: CHANGELOG.md not found — skipping."
fi

echo ""
echo "Done. Next steps:"
echo "  git add VERSION pubspec.yaml CHANGELOG.md"
echo "  git commit -m \"Release v${NEW_VERSION}\""
echo "  git tag v${NEW_VERSION}"
echo "  git push origin main --tags"
