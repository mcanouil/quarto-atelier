#!/usr/bin/env bash
# shellcheck disable=SC2154 # format and output are set by lib.sh
set -euo pipefail

# Check hook of the `book-chapter-header` case: the title block of each
# chapter and appendix page of an HTML book lists the sections of the page
# under "In this chapter", to `chapter-toc-depth`; a chapter with no section
# and the unnumbered preface list none. The Typst book numbers its appendix
# with a letter, and its figures, tables and equations by chapter.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# shellcheck source=/dev/null # lib.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/../_extensions/mcanouil/extension-test/checks/lib.sh"

if [ "${format}" = typst ]; then
	text="$(mktemp)"
	trap 'rm -f "${text}"' EXIT
	pdf_text "${output}" >"${text}"
	expect "typst-appendix-letter" "the appendix numbered with a letter" \
		grep -qE '(^| )A +Extra material' "${text}"
	expect "typst-appendix-not-chapter" "the appendix not numbered as a chapter" \
		lacks "${text}" '3 Extra material'
	expect "typst-figure-by-chapter" "a figure numbered within its chapter" \
		grep -qE 'Figure 1\.1: A figure' "${text}"
	expect "typst-equation-by-chapter" "an equation numbered within its chapter" \
		grep -qF '(1.1)' "${text}"
	expect "typst-table-by-appendix" "a table of the appendix numbered with its letter" \
		grep -qE 'Table A\.1: A table of the appendix' "${text}"
	expect "typst-custom-by-chapter" "a float of a custom category starts again in each chapter" \
		grep -qE 'Video A\.1: A video of the appendix' "${text}"
	expect "typst-reference-across-chapters" "a reference keeps the number of its target" \
		grep -qE 'See Figure 1\.1, Table A\.1 and Equation 1\.1\.' "${text}"
	tap_done
	exit 0
fi

[ "${format}" = html ] || skip_format "the book chapter header check"

book="$(dirname "${output}")"
chapter="${book}/chapter.html"
empty="${book}/empty.html"
appendix="${book}/appendix.html"
for page in "${chapter}" "${empty}" "${appendix}"; do
	if [ ! -f "${page}" ]; then
		printf 'Bail out! book page not found: %s\n' "${page}"
		exit 1
	fi
done

# Answer the title block of a page, from its opening tag to its end.
# $1 page.
title_block() {
	sed -n '/<header id="title-block-header"/,/<\/header>/p' "$1"
}

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
title_block "${chapter}" >"${work}/chapter.txt"
title_block "${appendix}" >"${work}/appendix.txt"

expect "chapter-list-in-title-block" "the chapter title block holds the list, named by its title" \
	has "${work}/chapter.txt" '<nav class="kit-chapter-contents" aria-labelledby="kit-chapter-contents">'
expect "chapter-list-label" "the list title is \"In this chapter\"" \
	has "${work}/chapter.txt" '<p class="kit-chapter-contents-title" id="kit-chapter-contents">In this chapter</p>'
expect "chapter-list-sections" "both sections listed, with links" \
	grep -qE 'href="#sec-a".*href="#sec-b"' "${work}/chapter.txt"
expect "chapter-list-depth" "no subsection at chapter-toc-depth 1" \
	lacks "${work}/chapter.txt" 'href="#sec-deep"'
expect "appendix-list" "the appendix title block lists its section" \
	has "${work}/appendix.txt" 'href="#sec-extra"'
expect "empty-chapter-no-list" "a chapter with no section has no list" \
	lacks "${empty}" 'class="kit-chapter-contents"'
expect "preface-no-list" "the unnumbered preface has no list" \
	lacks "${output}" 'class="kit-chapter-contents"'

tap_done
