#!/usr/bin/env bash
# shellcheck disable=SC2154 # format and output are set by lib.sh
set -euo pipefail

# Check hook: load an HTML page in a headless Chromium browser, so its scripts
# run, and check the DOM that they leave.
# The browser comes from find_browser in lib.sh.
#
# Usage: html-parts-dom.sh <case>, where <case> is toc-card, code-window or
# a11y-document.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# shellcheck source=/dev/null # lib.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/../_extensions/mcanouil/extension-test/checks/lib.sh"

[ "${format}" = html ] || skip_format "the DOM check"

find_browser

dom="$(mktemp)"
trap 'rm -f "${dom}"' EXIT
"${browser_bin}" --headless=new --disable-gpu --no-first-run --use-mock-keychain --virtual-time-budget=3000 \
	--dump-dom "file://${output}" >"${dom}" 2>/dev/null

case "$1" in
toc-card)
	expect "toc-card-reading-time" "the reading time filled in the card" \
		grep -qE 'class="kit-toc-reading-time">[0-9]+ min read<' "${dom}"
	expect "toc-card-copy-link" "a copy link button with its label" \
		grep -qE 'class="toc-action kit-copy-link"[^>]*>.*Copy link</button>' "${dom}"
	expect "toc-card-live-region" "one polite live region, inside the contents" \
		test "$(sed -n '/<nav id="TOC"/,/<\/nav>/p' "${dom}" | grep -o 'aria-live="polite"' | wc -l | tr -d ' ')" = 1
	;;
code-window)
	expect "code-window-language" "the language label python once" \
		test "$(grep -oF 'class="kit-code-language">python<' "${dom}" | wc -l | tr -d ' ')" = 1
	expect "code-window-no-default" "no default language label" \
		lacks "${dom}" 'class="kit-code-language">default<'
	expect "code-window-line-highlight" "line 2 marked as highlighted" \
		grep -qE 'id="cb1-2" class="[^"]*kit-line-highlight' "${dom}"
	;;
a11y-document)
	expect "table-scroll-wide" "the wide table in a scroll box in the Tab order, a group with a name that has no number" \
		has "${dom}" '<div class="kit-table-scroll" data-kit-table-index="1" tabindex="0" role="group" aria-label="Scrollable table">'
	expect "table-scroll-narrow" "the narrow table in a plain box, out of the Tab order" \
		has "${dom}" '<div class="kit-table-scroll" data-kit-table-index="2">'
	expect "table-scroll-links" "the wide table with links in a box out of the Tab order, as its links scroll it" \
		has "${dom}" '<div class="kit-table-scroll" data-kit-table-index="3">'
	# Quarto 1.12 writes back-to-top as a link, which the script patches;
	# Quarto 1.13 writes a button, which it leaves alone.
	if grep -qE '<a [^>]*id="quarto-back-to-top"' "${dom}"; then
		expect "back-to-top-patched" "the back-to-top link in the Tab order" \
			grep -qE '<a [^>]*id="quarto-back-to-top"[^>]*tabindex="0"[^>]*data-kit-focusable=""' "${dom}"
	else
		expect "back-to-top-button-alone" "the back-to-top button left alone" \
			grep -qE '<button type="button" id="quarto-back-to-top"( style="[^"]*")?>' "${dom}"
	fi
	;;
*)
	printf 'Bail out! unknown case "%s"\n' "$1"
	exit 1
	;;
esac

tap_done
