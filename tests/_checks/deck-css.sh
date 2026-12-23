#!/usr/bin/env bash
# shellcheck disable=SC2154 # format, output and tap_n are set by lib.sh
set -euo pipefail

# Check hook: the compiled theme of a deck holds the rules of
# _vendor/quarto-kit/deck.scss that a PDF export, a reduced motion request and the
# title slide state depend on.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# shellcheck source=/dev/null # lib.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/../_extensions/mcanouil/extension-test/checks/lib.sh"

if [ "${format}" != "revealjs" ]; then
	skip_format "deck-css"
fi

theme="$(find "${output%.html}_files/libs/revealjs/dist/theme" -name 'quarto-*.css' 2>/dev/null | head -n 1 || true)"
if [ -z "${theme}" ]; then
	printf 'Bail out! no compiled theme next to %s\n' "${output}"
	exit 1
fi

expect "deck-mermaid-preset-colours" "the Mermaid nodes painted from the preset tokens" \
	has "${theme}" '--mermaid-node-bg-color: var(--kit-tint)'
expect "deck-print-padding" "the print rule that keeps the slide padding" \
	has "${theme}" 'html.reveal-print .reveal .slides section:not(.stack){padding:var(--kit-slide-padding) !important}'
expect "deck-print-motif-image" "the print motif drawn as an image, not a mask" \
	has "${theme}" 'html.print-pdf .reveal .slide-background.kit-motif::after{mask-image:none;'
expect "deck-motif-mask" "the screen motif drawn as a mask" \
	has "${theme}" 'mask-image:var(--kit-motif, none)'
expect "deck-ground-gradient" "the ground gradient on the slide background" \
	has "${theme}" '.reveal .slide-background.kit-ground{background:linear-gradient(135deg, var(--kit-ground-1), var(--kit-ground-2))}'
expect "deck-bare-state-print" "the bare state keyed on the page of each slide in print" \
	has "${theme}" 'html.print-pdf .reveal .pdf-page:has(>section[data-state~=kit-bare]) .slide-number'
expect "deck-reduced-motion" "the reduced motion rule of the deck" \
	has "${theme}" '@media(prefers-reduced-motion: reduce){.reveal .slides section,'
expect "deck-footer-print" "the fixed footer hidden in print" \
	has "${theme}" 'html.print-pdf .reveal>.footer{display:none}'
expect "deck-menu-mask" "the menu icon drawn as a mask" \
	grep -qE '\.reveal \.slide-menu-button \.fas\.fa-bars::before\{[^}]*mask:' "${theme}"
expect "deck-no-measuring" "the old slide number width measure gone" \
	lacks "${output}" '--atelier-number-width'
expect "deck-logo-slide-number" "the slide number kept at the bottom of a deck with a logo" \
	has "${theme}" '.reveal.has-logo .slide-number.slide-number{top:auto;'
tap_done
