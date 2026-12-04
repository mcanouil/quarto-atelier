#!/usr/bin/env bash
# shellcheck disable=SC2154 # format and output are set by lib.sh
set -euo pipefail

# Check hook: load an HTML page in a headless Chromium browser, so its scripts
# run, and check the DOM that they leave.
# The browser is CHROME_PATH, then QUARTO_CHROMIUM, then google-chrome or
# chromium on the PATH.
#
# Usage: html-parts-dom.sh <case>, where <case> is toc-card or code-window.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# shellcheck source=/dev/null # lib.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

[ "${format}" = html ] || skip_format "the DOM check"

browser="${CHROME_PATH:-${QUARTO_CHROMIUM:-$(command -v google-chrome chromium | head -n 1 || true)}}"
if [ -z "${browser}" ] || [ ! -x "${browser}" ]; then
	printf 'Bail out! no browser; set CHROME_PATH to a Chromium-based browser.\n'
	exit 1
fi

dom="$(mktemp)"
trap 'rm -f "${dom}"' EXIT
"${browser}" --headless=new --disable-gpu --no-first-run --virtual-time-budget=3000 \
	--dump-dom "file://${output}" >"${dom}" 2>/dev/null

case "$1" in
toc-card)
	expect "toc-card-reading-time" "the reading time filled in the card" \
		grep -qE 'class="kit-toc-reading-time">[0-9]+ min read<' "${dom}"
	expect "toc-card-copy-link" "a copy link button with its label" \
		grep -qE 'class="toc-action kit-copy-link"[^>]*>.*Copy link</button>' "${dom}"
	expect "toc-card-live-region" "a polite live region in the card" \
		has "${dom}" 'aria-live="polite"'
	;;
code-window)
	expect "code-window-language" "the language label python once" \
		test "$(grep -oF 'class="kit-code-language">python<' "${dom}" | wc -l | tr -d ' ')" = 1
	expect "code-window-no-default" "no default language label" \
		lacks "${dom}" 'class="kit-code-language">default<'
	expect "code-window-line-highlight" "line 2 marked as highlighted" \
		grep -qE 'id="cb1-2" class="[^"]*kit-line-highlight' "${dom}"
	;;
*)
	printf 'Bail out! unknown case "%s"\n' "$1"
	exit 1
	;;
esac

tap_done
