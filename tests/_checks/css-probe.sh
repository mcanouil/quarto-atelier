#!/usr/bin/env bash
# shellcheck disable=SC2154 # format and output are set by lib.sh
set -euo pipefail

# Check hook: an HTML page or a deck read in a headless browser, under the
# window size and the media of each case. The cases are in _checks/css/.
#
# Usage: css-probe.sh <case> [<case> ...], where each <case> is
# name:format:settings-json, such as print-ink:html:{"media":"print"}.
# In a project, format@page probes another page than the output of the
# document, such as targets:html@about.html:{}.
#
# Exits 77 when no case is for the format of the render.
# Requires: node and a Chromium-based browser, see find_browser in lib.sh.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# shellcheck source=/dev/null # lib.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/../_extensions/mcanouil/extension-test/checks/lib.sh"

checks="$(dirname "${BASH_SOURCE[0]}")"
cases=()
for entry in "$@"; do
	rest="${entry#*:}"
	target="${rest%%:*}"
	[ "${target%%@*}" = "${format}" ] && cases+=("${entry}")
done
[ "${#cases[@]}" -gt 0 ] || skip_format css-probe.sh
need node
find_browser

# Succeed when the probe of a case ran to its end and found no fault.
# $1 case name. $2 settings. $3 page.
probe_passes() {
	local lines
	lines="$(node "${checks}/css-probe.mjs" "${browser_bin}" "$3" "${checks}/css/$1.js" "$2")" || return 1
	if [ "${lines}" != "done" ]; then
		printf '%s\n' "${lines}" | sed -e '/^done$/d' -e 's/^/# /' | head -n 20
		return 1
	fi
}

for entry in "${cases[@]}"; do
	name="${entry%%:*}"
	rest="${entry#*:}"
	target="${rest%%:*}"
	page="${output}"
	[[ "${target}" == *@* ]] && page="$(dirname "${output}")/${target#*@}"
	expect "css-${name}" "${name} of ${page##*/} under ${rest#*:}" probe_passes "${name}" "${rest#*:}" "${page}"
done
tap_done
