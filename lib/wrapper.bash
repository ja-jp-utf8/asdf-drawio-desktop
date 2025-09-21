#!/usr/bin/env bash

set -euo pipefail

CURRENT_SCRIPT_PATH=${BASH_SOURCE[0]}
TOOL_DIR=$(dirname "$(dirname "${CURRENT_SCRIPT_PATH}")")

if [ -n "${DEBUG:-}" ]; then
	set -x
	(cd "${TOOL_DIR}" && exec npx npm start "${@:-}")
else
	(cd "${TOOL_DIR}" && exec npx electron . "${@:-}" 2>/dev/null)
fi
