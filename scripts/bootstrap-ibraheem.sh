#!/usr/bin/env bash
# Copy Ibraheem's ApplyPilot config from the repo into ~/.applypilot
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SETUP_DIR="${REPO_ROOT}/ibraheem-setup"
APPLYPILOT_DIR="${APPLYPILOT_DIR:-${HOME}/.applypilot}"

if [[ ! -d "${SETUP_DIR}" ]]; then
  echo "Missing ${SETUP_DIR}"
  exit 1
fi

mkdir -p "${APPLYPILOT_DIR}"

for file in profile.json searches.yaml resume.txt resume.pdf applypilot.db; do
  if [[ -f "${SETUP_DIR}/${file}" ]]; then
    cp "${SETUP_DIR}/${file}" "${APPLYPILOT_DIR}/${file}"
    echo "    Installed ${APPLYPILOT_DIR}/${file}"
  fi
done

if [[ ! -f "${APPLYPILOT_DIR}/.env" && -f "${SETUP_DIR}/.env.example" ]]; then
  cp "${SETUP_DIR}/.env.example" "${APPLYPILOT_DIR}/.env"
  echo "    Created ${APPLYPILOT_DIR}/.env from example (add your API key)"
fi

echo ""
echo "Bootstrap complete. Add your OpenAI key to ~/.applypilot/.env, then run: applypilot doctor"
