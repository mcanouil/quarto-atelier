#!/usr/bin/env bash
# shellcheck disable=SC2154 # format and output are set by lib.sh
set -euo pipefail

# Check hook: the compiled theme of an HTML page paints the code annotation
# markers on the accent with the on-accent text, and the annotation gutter on
# the code surface, Mermaid subgraphs take the page surface, and a dark page
# prints with dark ink on white paper. Long strings and media stay within the
# phone width, display equations scroll sideways only, and title block links are
# underlined.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# shellcheck source=/dev/null # lib.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/../_extensions/mcanouil/extension-test/checks/lib.sh"

[ "${format}" = html ] || skip_format "the theme check"

css="$(find "${output%.html}_files/libs/bootstrap" -name 'bootstrap-*.min.css' ! -name '*dark*' | head -n 1)"
if [ -z "${css}" ]; then
	printf 'Bail out! no compiled Bootstrap theme beside %s\n' "${output}"
	exit 1
fi

expect "annotation-marker-accent" "markers on var(--kit-accent) with var(--kit-on-accent)" \
	has "${css}" 'background-color:var(--kit-accent);color:var(--kit-on-accent)'
expect "annotation-gutter-clear" "the gutter cleared over the code surface" \
	has "${css}" 'html .code-annotation-gutter{background-color:rgba(0,0,0,0)}'
expect "copy-icon-mask" "the copy icon drawn as a mask" \
	grep -qE '\.code-copy-button>\.bi::before\{[^}]*mask:' "${css}"
expect "mermaid-subgraph-paper" "the Mermaid subgraph fill mixed from var(--kit-paper)" \
	has "${css}" '--mermaid-fg-color--lightest: color-mix(in srgb, var(--kit-paper) 92%, var(--kit-ink))'
expect "mermaid-preset-colours" "the Mermaid nodes painted from the preset tokens" \
	has "${css}" '--mermaid-node-bg-color: var(--kit-tint)'
expect "print-dark-page-ink" "dark pages reset to white paper in print" \
	has "${css}" '@media print{html body.quarto-dark{--kit-paper: #fff;'
expect "phone-width-break" "long strings break instead of widening the page" \
	has "${css}" 'body{overflow-wrap:break-word}'
expect "phone-width-media" "media no wider than the main column" \
	has "${css}" 'main :is(img,svg,video,canvas,iframe,embed,object){max-width:100%}'
expect "equation-scroll" "a display equation scrolls sideways only" \
	has "${css}" 'main span.math.display{display:block;max-width:100%;overflow-x:auto;overflow-y:hidden}'
expect "title-block-link-underline" "title block links underlined, the ORCID badge left out" \
	has "${css}" '#title-block-header.kit-title-block a:not(.kit-orcid,[class*=orcid]){text-decoration:underline}'

tap_done
