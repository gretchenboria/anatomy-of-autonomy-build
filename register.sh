#!/usr/bin/env bash
# GDG Sunnyvale — Anatomy of Autonomy: First Synthesis
#
# Run inside Cloud Shell after redeeming your Google Cloud credit on the
# active project. This script does four things:
#   1. Enables aiplatform.googleapis.com on your project (your credit pays).
#   2. Reads your build manifest interactively.
#   3. Calls Vertex AI Gemini from your project to mint a one-line
#      "First Operations Directive" specific to your stack — the actual
#      "Build with AI" moment.
#   4. POSTs the manifest to SunnyBot, which issues your Certificate of
#      Manufacturing and prints the URL.
#
# Override the API host or model with env vars if you're testing:
#   SUNNYBOT_API=https://staging.example.com REGION=us-central1 bash register.sh

set -euo pipefail

BLUE='\033[0;34m'
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
DIM='\033[2m'
NC='\033[0m'

# Where the SunnyBot app is hosted. Override with SUNNYBOT_API= for staging.
# This must match the deployed Firebase App Hosting URL — update before
# publishing the build-registry repo.
SUNNYBOT_API="${SUNNYBOT_API:-https://sunnybot--gdg-robotexpo-2026.us-central1.hosted.app}"
REGION="${REGION:-us-central1}"
MODEL="${MODEL:-gemini-2.0-flash-001}"

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo -e "${RED}missing: $1${NC}" >&2
    exit 1
  }
}

require_cmd gcloud
require_cmd curl
require_cmd jq
require_cmd base64

PROJECT="$(gcloud config get-value project 2>/dev/null || true)"
if [[ -z "${PROJECT}" || "${PROJECT}" == "(unset)" ]]; then
  echo -e "${RED}No active gcloud project. Run:${NC} gcloud config set project <id>"
  exit 1
fi

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║${NC}  ANATOMY OF AUTONOMY · FIRST SYNTHESIS                       ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}  ${DIM}Project: ${PROJECT}${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"

echo -e "\n${CYAN}[1/4] Enabling Vertex AI on ${PROJECT}...${NC}"
gcloud services enable aiplatform.googleapis.com --project "${PROJECT}"

echo -e "\n${CYAN}[2/4] Reading your build manifest:${NC}"
read -r -p "  Credit code (from your locker):                       " CREDIT_CODE
read -r -p "  Chassis  (humanoid|cobot|industrial|av|quadruped):   " CHASSIS
read -r -p "  Material (carbon|alloy|silicone|composite):          " MATERIAL
read -r -p "  Mind     (vla|vlm|classical):                        " MIND

if [[ -z "${CREDIT_CODE}" || -z "${CHASSIS}" || -z "${MATERIAL}" || -z "${MIND}" ]]; then
  echo -e "${RED}credit code and all three modules are required${NC}" >&2
  exit 1
fi

# Stable-ish per-build assembly id. RANDOM keeps re-runs distinct in case
# someone re-synthesizes after fixing a typo.
ASSEMBLY_ID="$(printf '%s' "${CHASSIS}${MATERIAL}${MIND}-${PROJECT}-${RANDOM}" \
  | base64 | tr -d '=+/' | head -c 12)-MV-2026"

# ── Build with AI ──────────────────────────────────────────────────────
# A real Vertex Gemini call from the user's credit-funded project. The
# response is one line of robot-operations doctrine specific to their
# stack — the certificate prints it back.
echo -e "\n${CYAN}[3/4] Minting First Operations Directive via Vertex Gemini (${MODEL})...${NC}"

ACCESS_TOKEN="$(gcloud auth print-access-token)"
ENDPOINT="https://${REGION}-aiplatform.googleapis.com/v1/projects/${PROJECT}/locations/${REGION}/publishers/google/models/${MODEL}:generateContent"

PROMPT=$(cat <<EOF
You are the synthesis kernel for the GDG Sunnyvale "Anatomy of Autonomy"
build line. A new robot is being commissioned. Stack:
  chassis  = ${CHASSIS}
  material = ${MATERIAL}
  mind     = ${MIND}

Emit ONE line of robot operations doctrine — concrete, trade-off-aware,
specific to this stack. Reference a real control concept (costmaps, MPC,
impedance, force limits, depth fusion, BC, RLHF, etc.) appropriate to the
mind. Format: "<TwoOrThreeWordSlogan>. <SpecificControlMaxim>."
No prose. No quotes. Under 110 characters. Just the line.
EOF
)

REQ_BODY="$(jq -n --arg p "${PROMPT}" '{
  contents: [{ role: "user", parts: [{ text: $p }] }],
  generationConfig: { temperature: 0.6, maxOutputTokens: 80 }
}')"

GEMINI_RAW="$(
  curl -fsS -X POST "${ENDPOINT}" \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    -H "Content-Type: application/json" \
    -d "${REQ_BODY}" 2>/dev/null \
  || echo ''
)"

DIRECTIVE="$(printf '%s' "${GEMINI_RAW}" \
  | jq -r '.candidates[0].content.parts[0].text // empty' 2>/dev/null \
  | tr -d '\n' \
  | sed -E 's/[[:space:]]+/ /g' \
  | sed -E 's/^[[:space:]]+|[[:space:]]+$//g')"

if [[ -z "${DIRECTIVE}" ]]; then
  echo -e "  ${YELLOW}(Vertex didn't respond — using local fallback directive.)${NC}"
  DIRECTIVE="Build with AI. ${CHASSIS}/${MATERIAL}/${MIND} commissioned at MV."
fi

echo -e "  ${GREEN}↳${NC} ${DIRECTIVE}"

# ── Manifest ───────────────────────────────────────────────────────────
# jq builds the JSON so directives with quotes/specials don't break it.
jq -n \
  --arg assembly_id "${ASSEMBLY_ID}" \
  --arg directive "${DIRECTIVE}" \
  --arg chassis "${CHASSIS}" \
  --arg material "${MATERIAL}" \
  --arg mind "${MIND}" \
  --arg project "${PROJECT}" \
  --arg region "${REGION}" \
  --arg model "${MODEL}" \
  --arg credit_code "${CREDIT_CODE}" \
  '{
    assembly_id: $assembly_id,
    directive:   $directive,
    stack:       { chassis: $chassis, material: $material, mind: $mind },
    project:     $project,
    region:      $region,
    model:       $model,
    credit_code: $credit_code
  }' > manifest.json

echo -e "\n${CYAN}[4/4] Filing manifest with SunnyBot at ${SUNNYBOT_API}...${NC}"

RESPONSE="$(
  curl -fsS -X POST "${SUNNYBOT_API}/api/manifest" \
    -H "Content-Type: application/json" \
    --data @manifest.json 2>/dev/null \
  || echo ''
)"

CERT_PATH="$(printf '%s' "${RESPONSE}" | jq -r '.certificateUrl // empty' 2>/dev/null)"

echo
echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║${NC}  ${GREEN}SYNTHESIS COMPLETE${NC}                                          ${BLUE}║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo -e "  ${GREEN}Assembly ID${NC}  ${ASSEMBLY_ID}"
echo -e "  ${GREEN}Directive${NC}    ${DIRECTIVE}"
echo -e "  ${GREEN}Project${NC}      ${PROJECT}"
echo -e "  ${GREEN}Stack${NC}        ${CHASSIS} · ${MATERIAL} · ${MIND}"
if [[ -n "${CERT_PATH}" ]]; then
  echo
  echo -e "  ${CYAN}Open your Certificate of Manufacturing:${NC}"
  echo -e "  ${SUNNYBOT_API}${CERT_PATH}"
else
  echo
  echo -e "  ${YELLOW}Manifest filed locally only (couldn't reach ${SUNNYBOT_API}).${NC}"
  echo -e "  ${DIM}Local copy:${NC} $(pwd)/manifest.json"
fi
echo
echo -e "${CYAN}Show your Assembly ID to a GDG organizer for your build sticker.${NC}"
