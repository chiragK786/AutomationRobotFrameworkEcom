#!/usr/bin/env bash
# Local runner — mirrors what Jenkins executes, minus the plugin publish step.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

SUITE="${1:-all}"          # smoke | regression | e2e | negative | all
BROWSER="${BROWSER:-chrome}"
HEADLESS="${HEADLESS:-true}"

if [[ ! -d .venv ]]; then
  python3 -m venv .venv
  # shellcheck disable=SC1091
  source .venv/bin/activate
  pip install --upgrade pip
  pip install -r requirements.txt
else
  # shellcheck disable=SC1091
  source .venv/bin/activate
fi

mkdir -p reports/screenshots

TAG_ARGS=()
case "$SUITE" in
  smoke)      TAG_ARGS=(--include smoke) ;;
  regression) TAG_ARGS=(--include regression) ;;
  e2e)        TAG_ARGS=(--include e2e) ;;
  negative)   TAG_ARGS=(--include negative) ;;
  all)        TAG_ARGS=() ;;
  *)
    echo "Unknown suite '$SUITE'. Use: smoke | regression | e2e | negative | all"
    exit 1
    ;;
esac

echo "==> Running suite=$SUITE browser=$BROWSER headless=$HEADLESS"

ROBOT_CMD=(
  robot
  --outputdir reports
  --variable "BROWSER:${BROWSER}"
  --variable "HEADLESS:${HEADLESS}"
  --loglevel INFO
  --xunit xunit.xml
  --reporttitle "SauceDemo Ecom Automation Report"
  --logtitle "SauceDemo Execution Log"
)

if ((${#TAG_ARGS[@]})); then
  ROBOT_CMD+=("${TAG_ARGS[@]}")
fi

ROBOT_CMD+=(tests/)
"${ROBOT_CMD[@]}"

echo "==> HTML report: $ROOT/reports/report.html"
echo "==> Detailed log: $ROOT/reports/log.html"
