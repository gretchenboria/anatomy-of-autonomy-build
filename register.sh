#!/usr/bin/env bash
# GDG Sunnyvale — Anatomy of Autonomy Registry
# Run inside Cloud Shell after redeeming your credit on the active project.

set -euo pipefail

BLUE='\033[0;34m'
CYAN='\033[0;36m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo -e "${RED}missing: $1${NC}" >&2
    exit 1
  }
}

require_cmd gcloud
require_cmd base64

PROJECT="$(gcloud config get-value project 2>/dev/null || true)"
if [[ -z "${PROJECT}" || "${PROJECT}" == "(unset)" ]]; then
  echo -e "${RED}No active gcloud project. Run:${NC} gcloud config set project <id>"
  exit 1
fi

echo -e "${BLUE}>>> ANATOMY OF AUTONOMY — REGISTERING ROBOT TO ${PROJECT}${NC}"

echo -e "\n${CYAN}Enabling APIs (your credit pays)...${NC}"
gcloud services enable \
  aiplatform.googleapis.com \
  translate.googleapis.com \
  --project "${PROJECT}"

echo -e "\n${CYAN}Enter your assembly modules (match what you picked in SunnyBot):${NC}"
read -r -p "1. Chassis  (humanoid|cobot|industrial|av|quadruped): " CHASSIS
read -r -p "2. Material (carbon|alloy|silicone|composite):        " MATERIAL
read -r -p "3. Mind     (vla|vlm|classical):                      " MIND

if [[ -z "${CHASSIS}" || -z "${MATERIAL}" || -z "${MIND}" ]]; then
  echo -e "${RED}all three modules are required${NC}" >&2
  exit 1
fi

ASSEMBLY_ID="$(printf '%s' "${CHASSIS}${MATERIAL}${MIND}-${PROJECT}" \
  | base64 | tr -d '=+/' | head -c 12)-MV-2026"

echo -e "\n${BLUE}--- SYNTHESIS COMPLETE ---${NC}"
echo -e "${GREEN}Assembly ID:${NC}  ${ASSEMBLY_ID}"
echo -e "${GREEN}Project:${NC}      ${PROJECT}"
echo -e "${GREEN}Stack:${NC}        ${CHASSIS} / ${MATERIAL} / ${MIND}"
echo -e "${GREEN}Mission:${NC}      Optimized for Mountain View operations."
echo
echo -e "${CYAN}Show your Assembly ID to a GDG organizer to receive your build sticker.${NC}"
