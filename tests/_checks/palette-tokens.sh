#!/usr/bin/env bash
#
# palette-tokens.sh - Check that every kit colour token reaches each format
#
# Check hook of the `palette/schemes` case. The runner calls this script after
# the render of each format.
#
# - HTML: the light rule and the dark rule of the `kit-tokens` style declare
#   every token with a hex colour.
# - Reveal.js: the deck rule and the dark slide rule declare every token.
# - Typst: the `kit-tokens` dictionary of the kept `.typ` file holds every
#   token.
#
# Prints TAP lines.
#

set -euo pipefail

format="${EXTENSION_TEST_FORMAT:?EXTENSION_TEST_FORMAT is not set: run this script through the extension-test runner}"
output="${EXTENSION_TEST_OUTPUT:?EXTENSION_TEST_OUTPUT is not set: run this script through the extension-test runner}"
input="${EXTENSION_TEST_INPUT:?EXTENSION_TEST_INPUT is not set: run this script through the extension-test runner}"

tokens=(
	paper ink muted tint card line
	accent accent-high accent-low accent-text link on-accent
	ground-1 ground-2 on-ground-accent on-ground-text on-ground-title
	chrome chrome-fg chrome-accent code-bg code-ink
	note tip warning important caution
	note-text tip-text warning-text important-text caution-text
)

failures=0

# check <description> <text>: every token has a hex colour in the text.
check() {
	local token missing=()
	for token in "${tokens[@]}"; do
		grep -qE -- "$3${token}$4" <<<"$2" || missing+=("${token}")
	done
	if ((${#missing[@]} == 0)); then
		printf 'ok - %s\n' "$1"
	else
		printf 'not ok - %s\n' "$1"
		printf '# missing: %s\n' "${missing[@]}"
		failures=$((failures + 1))
	fi
}

# rule <selector>: the one-line rule of the selector in the output.
rule() {
	grep -F -- "$1 { --kit-" "${output}" | head -n 1 || true
}

case "${format}" in
atelier-html)
	check "${format}: light rule has every token" "$(rule ':root')" '--kit-' ': #[0-9a-f]{6};'
	check "${format}: dark rule has every token" "$(rule ':root:has(> body.quarto-dark)')" '--kit-' ': #[0-9a-f]{6};'
	;;
atelier-revealjs)
	check "${format}: deck rule has every token" "$(rule ':root:root')" '--kit-' ': #[0-9a-f]{6};'
	check "${format}: dark slide rule has every token" "$(rule '.reveal .slides section.dark')" '--kit-' ': #[0-9a-f]{6};'
	;;
atelier-typst)
	typ="${input%.qmd}.typ"
	[[ -f "${typ}" ]] || {
		printf 'Bail out! kept Typst file not found: %s\n' "${typ}"
		exit 1
	}
	check "${format}: kit-tokens has every token" "$(cat "${typ}")" '^  ' ': rgb\("#[0-9a-f]{6}"\),$'
	;;
*)
	printf 'Bail out! unexpected format: %s\n' "${format}"
	exit 1
	;;
esac

((failures == 0))
