#!/usr/bin/env bash
#
# Gallery Capture
# Renders the gallery sources, then captures the screenshots with shashin.
#
# @license MIT License
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil
#
# Usage: CHROME_PATH=<browser> capture-gallery.sh [<shashin-capture-option>...]
#
# The shashin revision below is the one that made the committed images, so a
# change to it changes the digest in docs/assets/gallery/inputs.sha256.
#

set -euo pipefail

SHASHIN_REVISION="d7f0bfe814c18b58f9b22c18cd3c1ee4d0b87c31"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v uvx >/dev/null; then
	printf '[gallery] failed: uvx is missing. Install uv from https://docs.astral.sh/uv/ and run again.\n' >&2
	exit 1
fi
SHASHIN="git+https://github.com/mcanouil/shashin@${SHASHIN_REVISION}"
uvx --from "${SHASHIN}" shashin --help >/dev/null

"${SCRIPT_DIR}/render-gallery.sh"
uvx --from "${SHASHIN}" shashin capture "${SCRIPT_DIR}/../_samples/shashin.yml" "$@"
