#!/usr/bin/env bash
# shellcheck disable=SC2154 # format and output are set by lib.sh
set -euo pipefail

# Check hook: a deck read in a headless browser. The slide number, the menu
# button and each link of a probed slide show a focus ring of 3:1 or more, no
# text or image passes the edge of a probed slide, a slide that holds the
# focus shows no ring, and axe-core finds no
# violation in the deck, other than the findings that
# tests/_axe-baseline.json accepts.
#
# Usage: deck-probe.sh [slide id ...]   (default: title-slide part content code)
#
# Exits 77 for a format other than Reveal.js.
# Requires: node and a Chromium-based browser, see find_browser in lib.sh.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# shellcheck source=/dev/null # lib.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

[ "${format}" = revealjs ] || skip_format deck-probe.sh
need node
find_browser

slides=("$@")
[ "${#slides[@]}" -gt 0 ] || slides=(title-slide part content code)

# Answer the lines of deck-probe.js, run on the slides of the deck in a
# headless browser. The probe is injected into a copy of the deck.
probe_slides() {
	local probe="${output%.html}-probe.html"
	python3 -I - "${output}" "${probe}" "$(dirname "${BASH_SOURCE[0]}")/deck-probe.js" "${slides[@]}" <<'PY'
import json
import sys

source, probe, script = sys.argv[1:4]
with open(script, encoding="utf-8") as handle:
    code = handle.read()
inject = "<script>window.ATELIER_PROBE_SLIDES = %s;</script><script>%s</script>" % (json.dumps(sys.argv[4:]), code)
with open(source, encoding="utf-8") as handle:
    html = handle.read()
with open(probe, "w", encoding="utf-8") as handle:
    handle.write(html.replace("</body>", inject + "</body>", 1))
PY
	node "$(dirname "${BASH_SOURCE[0]}")/deck-probe-run.mjs" "${browser_bin}" "${probe}" || true
	rm -f "${probe}"
}

probe_lines="$(probe_slides)"
[ -n "${probe_lines}" ] || printf '# probe: no output (budget expired?)\n'

# Succeed when the probe read text on every probed slide and met no error.
probe_complete() {
	local slide
	for slide in "${slides[@]}"; do
		awk -v id="${slide}" '$1 == id && $2 == "boxes" && $3 > 0 { found = 1 } END { exit !found }' <<<"${probe_lines}" || {
			printf '# no text read on %s\n' "${slide}"
			return 1
		}
	done
	lacks_probe_line error
}

# Succeed when no line box of text or image passes the edge of a slide.
inside_slides() {
	lacks_probe_line outside
}

# Succeed when no probe line has the kind $1; print the lines that have it.
# $1 kind, the second word of a probe line.
lacks_probe_line() {
	awk -v kind="$1" '$2 == kind { print "# " $0; found = 1 } END { exit found }' <<<"${probe_lines}"
}

# Succeed when the probe read a focus ring named $1 and every reading of it
# meets its threshold.
# $1 ring name.
ring_readable() {
	awk -v name="$1" '$2 == "colour" && $3 == name {
		found = 1
		if ($4 + 0 < $5 + 0) { print "# low contrast: " $0; bad = 1 }
	} END { exit (bad || !found) }' <<<"${probe_lines}"
}

# Succeed when the probe read the focus style of a slide and no slide draws a
# ring around itself.
slide_without_ring() {
	awk '$2 == "slidefocus" {
		found = 1
		if ($3 != "none") { print "# " $0; bad = 1 }
	} END { exit (bad || !found) }' <<<"${probe_lines}"
}

expect "deck-probe-complete" "text read on every probed slide, with no probe error" probe_complete
expect "deck-overflow" "no text or image past the edge of a slide" inside_slides
expect "deck-focus-slide-number" "a focus ring of 3:1 or more on the slide number" ring_readable slide-number-ring
expect "deck-focus-menu-button" "a focus ring of 3:1 or more on the menu button" ring_readable menu-button-ring
expect "deck-focus-link" "a focus ring of 3:1 or more on a link of a slide" ring_readable link-ring
expect "deck-focus-slide" "no focus ring around a slide that holds the keyboard focus" slide_without_ring
expect "deck-axe" "no axe-core finding at 1440 and 320 pixels" axe_clean
tap_done
