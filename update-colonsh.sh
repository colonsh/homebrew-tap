#!/usr/bin/env bash
set -euo pipefail

FORMULA="Formula/colonsh.rb"
REPO="stephenbaidu/colonsh"

# ── Colours ──────────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

info()    { echo -e "${CYAN}  →${RESET} $*"; }
success() { echo -e "${GREEN}  ✓${RESET} $*"; }
warn()    { echo -e "${YELLOW}  !${RESET} $*"; }
error()   { echo -e "${RED}  ✗${RESET} $*" >&2; exit 1; }
header()  { echo -e "\n${BOLD}$*${RESET}"; }

# ── Step 1: version ───────────────────────────────────────────────────────────
header "colonsh Homebrew formula updater"

if [[ $# -ge 1 ]]; then
  VERSION="$1"
else
  # Read current version from formula
  CURRENT=$(grep -o 'v[0-9]\+\.[0-9]\+\.[0-9]\+' "$FORMULA" | head -1)
  echo -e "  Current formula version: ${YELLOW}${CURRENT}${RESET}"
  read -rp "  Enter new version (e.g. v0.0.5): " VERSION
fi

# Normalise: strip leading 'v' for semver checks, keep full tag for URLs
VERSION="${VERSION#v}"
TAG="v${VERSION}"

if ! [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  error "Invalid version format '${VERSION}'. Expected: 0.0.0"
fi

# ── Step 2: confirm ───────────────────────────────────────────────────────────
header "About to update formula"
info "Repo   : ${REPO}"
info "Tag    : ${TAG}"
info "Formula: ${FORMULA}"
echo
read -rp "  Proceed? [Y/n] " CONFIRM
CONFIRM="${CONFIRM:-Y}"
[[ "$CONFIRM" =~ ^[Yy]$ ]] || { warn "Aborted."; exit 0; }

# ── Step 3: check tag exists on GitHub ───────────────────────────────────────
header "Checking GitHub tag ${TAG}..."
TARBALL_URL="https://github.com/${REPO}/archive/refs/tags/${TAG}.tar.gz"

HTTP_STATUS=$(curl -sLo /dev/null -w "%{http_code}" "$TARBALL_URL")
if [[ "$HTTP_STATUS" != "200" ]]; then
  error "Tag ${TAG} not found on GitHub (HTTP ${HTTP_STATUS}). Push the tag first."
fi
success "Tag found."

# ── Step 4: compute SHA256 ────────────────────────────────────────────────────
header "Computing SHA256..."
info "Downloading: ${TARBALL_URL}"
SHA256=$(curl -sL "$TARBALL_URL" | shasum -a 256 | awk '{print $1}')
success "SHA256: ${SHA256}"

# ── Step 5: show planned changes ─────────────────────────────────────────────
header "Planned changes to ${FORMULA}"
OLD_URL=$(grep '  url ' "$FORMULA")
OLD_SHA=$(grep '  sha256 ' "$FORMULA")
NEW_URL="  url \"https://github.com/${REPO}/archive/refs/tags/${TAG}.tar.gz\""
NEW_SHA="  sha256 \"${SHA256}\""

echo -e "  ${RED}- ${OLD_URL}${RESET}"
echo -e "  ${GREEN}+ ${NEW_URL}${RESET}"
echo -e "  ${RED}- ${OLD_SHA}${RESET}"
echo -e "  ${GREEN}+ ${NEW_SHA}${RESET}"
echo
read -rp "  Apply these changes? [Y/n] " CONFIRM2
CONFIRM2="${CONFIRM2:-Y}"
[[ "$CONFIRM2" =~ ^[Yy]$ ]] || { warn "Aborted."; exit 0; }

# ── Step 6: update formula ────────────────────────────────────────────────────
header "Updating formula..."
sed -i '' \
  "s|url \"https://github.com/${REPO}/archive/refs/tags/.*\"|url \"https://github.com/${REPO}/archive/refs/tags/${TAG}.tar.gz\"|" \
  "$FORMULA"
sed -i '' \
  "s|sha256 \".*\"|sha256 \"${SHA256}\"|" \
  "$FORMULA"
success "Formula updated."

# ── Step 7: commit and push ───────────────────────────────────────────────────
header "Git commit and push"
git diff "$FORMULA"
echo
read -rp "  Commit and push? [Y/n] " CONFIRM3
CONFIRM3="${CONFIRM3:-Y}"
if [[ "$CONFIRM3" =~ ^[Yy]$ ]]; then
  git add "$FORMULA"
  git commit -m "Update colonsh to ${TAG}"
  git push
  success "Pushed. Run 'brew update && brew upgrade colonsh' to verify."
else
  warn "Changes saved locally but not pushed."
fi

echo -e "\n${GREEN}${BOLD}Done!${RESET}\n"
