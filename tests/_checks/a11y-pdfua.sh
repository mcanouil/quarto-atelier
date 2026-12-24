#!/usr/bin/env bash
# shellcheck disable=SC2154 # format, output and tap_n are set by lib.sh
set -euo pipefail

# Check hook: PDF/UA-1 compliance and alternative texts of a Typst PDF.
#
# Usage: a11y-pdfua.sh tasklist-maths
#        a11y-pdfua.sh callouts
#
# Exits 77 for a format other than Typst.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# shellcheck source=/dev/null # lib.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/../_extensions/mcanouil/extension-test/checks/lib.sh"

[ "${format}" = typst ] || skip_format a11y-pdfua.sh

# Succeed when the PDF gives the state of each task and an alternative text to
# each equation.
tasklist_maths_alts() {
	local alts
	alts="$(pdf_alt_texts "${output}")"
	grep -qxF 'Done' <<<"${alts}" &&
		[ "$(grep -cxF 'Not done' <<<"${alts}")" -ge 2 ] &&
		grep -qxF 'E = mc^2' <<<"${alts}" &&
		grep -qxF '\\sum_{n=1}^3 n = 6' <<<"${alts}" &&
		grep -qxF 'area of a circle' <<<"${alts}"
}

case "${1:-}" in
tasklist-maths)
	find_verapdf
	expect "tasklist-maths-alts" "the task states and the equation alternative texts in the PDF" tasklist_maths_alts
	expect "tasklist-maths-ua1" "veraPDF ua1 compliance" verapdf_ua1 "${output}"
	;;
callouts)
	find_verapdf
	expect "callouts-ua1" "veraPDF ua1 compliance" verapdf_ua1 "${output}"
	;;
*)
	printf 'Bail out! unknown check "%s"; use tasklist-maths or callouts\n' "${1:-}"
	exit 1
	;;
esac

tap_done
