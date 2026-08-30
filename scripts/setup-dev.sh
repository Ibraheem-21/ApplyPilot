#!/usr/bin/env bash
# ApplyPilot development environment setup (idempotent).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="${HOME}/.local/bin:${PATH}"

echo "==> Installing ApplyPilot (editable) and dev dependencies"
pip install -e "${REPO_ROOT}/.[dev]"

echo "==> Installing Playwright Chromium"
playwright install chromium

echo "==> Installing python-jobspy (no-deps) and runtime dependencies"
pip install --no-deps python-jobspy
pip install 'pydantic' 'tls-client' 'requests' 'markdownify<0.14.0,>=0.13.1' 'regex<2025.0.0,>=2024.4.28'

echo "==> Installing system tools (poppler-utils for pdftotext)"
if command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update -qq
  sudo apt-get install -y -qq poppler-utils
fi

echo "==> Installing Tectonic (LaTeX compiler) if missing"
if ! command -v tectonic >/dev/null 2>&1; then
  TECTONIC_VERSION="0.15.0"
  curl -fsSL \
    "https://github.com/tectonic-typesetting/tectonic/releases/download/tectonic%40${TECTONIC_VERSION}/tectonic-${TECTONIC_VERSION}-x86_64-unknown-linux-gnu.tar.gz" \
    -o /tmp/tectonic.tar.gz
  tar -xzf /tmp/tectonic.tar.gz -C /tmp
  sudo mv /tmp/tectonic /usr/local/bin/tectonic
fi

echo "==> Bootstrapping ~/.applypilot"
if [[ -f "${REPO_ROOT}/ibraheem-setup/profile.json" ]]; then
  bash "${REPO_ROOT}/scripts/bootstrap-ibraheem.sh"
else
  APPLYPILOT_DIR="${APPLYPILOT_DIR:-${HOME}/.applypilot}"
  mkdir -p "${APPLYPILOT_DIR}"

  if [[ ! -f "${APPLYPILOT_DIR}/profile.json" ]]; then
    cp "${REPO_ROOT}/profile.example.json" "${APPLYPILOT_DIR}/profile.json"
    echo "    Created ${APPLYPILOT_DIR}/profile.json (edit with your details)"
  fi

  if [[ ! -f "${APPLYPILOT_DIR}/searches.yaml" ]]; then
    cp "${REPO_ROOT}/src/applypilot/config/searches.example.yaml" "${APPLYPILOT_DIR}/searches.yaml"
    echo "    Created ${APPLYPILOT_DIR}/searches.yaml"
  fi

  if [[ ! -f "${APPLYPILOT_DIR}/.env" ]]; then
    cp "${REPO_ROOT}/.env.example" "${APPLYPILOT_DIR}/.env"
    echo "    Created ${APPLYPILOT_DIR}/.env (add your API key)"
  fi

  if [[ ! -f "${APPLYPILOT_DIR}/resume.txt" && ! -f "${APPLYPILOT_DIR}/resume.tex" ]]; then
    cat > "${APPLYPILOT_DIR}/resume.txt" <<'EOF'
# Replace this placeholder with your real resume text.
# Run: applypilot init
# Or copy your resume: cp /path/to/resume.txt ~/.applypilot/resume.txt

Software Engineer with experience building backend services, APIs, and data pipelines.
Skills: Python, SQL, JavaScript, Docker, AWS.
EOF
    echo "    Created placeholder ${APPLYPILOT_DIR}/resume.txt"
  fi
fi

echo ""
echo "==> Setup complete. Next steps:"
echo "    1. Edit ~/.applypilot/.env and set your API key"
echo "    2. Verify: applypilot doctor"
echo "    3. Browse results: applypilot dashboard"
echo "    4. Run pipeline: applypilot run discover"
