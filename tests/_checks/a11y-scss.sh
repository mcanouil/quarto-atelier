#!/usr/bin/env bash
# shellcheck disable=SC2154 # format, output and tap_n are set by lib.sh
set -euo pipefail

# Check hook: accessibility rules of the HTML theme.
#
# Usage: a11y-scss.sh
#
# Exits 77 for a format other than HTML.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# shellcheck source=/dev/null # lib.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

[ "${format}" = html ] || skip_format a11y-scss.sh

css=""
for candidate in "${output%.html}_files"/libs/bootstrap/bootstrap-*.min.css; do
	if [ -f "${candidate}" ] && grep -qF 'quarto-skip-link' "${candidate}"; then
		css="${candidate}"
	fi
done
if [ -z "${css}" ]; then
	printf 'Bail out! no Bootstrap stylesheet with the theme rules beside %s\n' "${output}"
	exit 1
fi

# Succeed when the stylesheet matches an extended regular expression.
# $1 pattern.
css_matches() {
	grep -qE -- "$1" "${css}"
}

expect "a11y-focus-ring" "the 2px focus ring of the Atelier setting" \
	css_matches 'outline:2px solid var\(--kit-link\)'
expect "a11y-focus-colour" "the ring in the Atelier focus colour" \
	css_matches '\[tabindex\]:focus-visible\{outline-color:var\(--atelier-focus\)\}'
expect "a11y-focus-forced" "the Highlight focus ring in forced colours" \
	css_matches 'forced-colors: *active\)\{[^}]*focus-visible[^}]*\{outline-color:Highlight'
expect "a11y-reduced-motion" "the global reduced motion guard at 0.01ms" \
	css_matches 'prefers-reduced-motion: *reduce\)\{\*,\*::before,\*::after\{animation-duration:\.01ms'
expect "a11y-footnote-target" "a 24px target for footnote back-links" \
	css_matches '\.footnote-back\{[^}]*min-width:24px'
expect "a11y-sidebar-target" "a 24px target for sidebar toggles" \
	css_matches 'sidebar-item-toggle:not\(\.sidebar-item-text\)\{[^}]*min-width:24px'
expect "a11y-hidden-code" "hidden code blocks stay clipped" \
	css_matches 'pre\.sourceCode\.visually-hidden\{overflow:hidden'
expect "a11y-lightbox" "the lightbox link of the other scheme hidden" \
	css_matches 'body\.quarto-light a\.lightbox:has\(>img\.dark-content\)'

tap_done
