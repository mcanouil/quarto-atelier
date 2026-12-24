#!/usr/bin/env bash
# shellcheck disable=SC2154 # format and output are set by lib.sh
set -euo pipefail

# Check hook: the PDF text of the typst-parts cases.
#
# Usage: typst-parts-pdf.sh <case>
#   <case> nested-heading, running-header, running-header-marks,
#          appendix-letters, title-block,
#          cover, cover-terminal, dividers, chapter-contents, slots,
#          slots-default, slots-no-rights, slots-empty-centre, table-header,
#          heading-numbers, callout-title or inline-code-brand.
#
# Exits 77 for a format other than Typst.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# shellcheck source=/dev/null # lib.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/../_extensions/mcanouil/extension-test/checks/lib.sh"

[ "${format}" = typst ] || skip_format typst-parts-pdf.sh
need pdftotext

# The text of the PDF, read once. pdftotext ends each page with a form feed.
text="$(pdf_text "${output}")"
pages="$(printf '%s' "${text}" | awk -v RS='\f' 'END { print NR }')"

# Answer the lines of a page that hold text.
# $1 page number.
page_lines() {
	printf '%s' "${text}" | awk -v RS='\f' -v page="$1" 'NR == page' | grep -v '^[[:space:]]*$' || true
}

# Answer the first page whose text has a line that matches a pattern, or
# nothing.
# $1 extended regular expression.
first_page_with() {
	printf '%s' "${text}" | awk -v RS='\f' -v pattern="$1" '{
		n = split($0, lines, "\n")
		for (i = 1; i <= n; i++) if (lines[i] ~ pattern) { print NR; exit }
	}'
}

# Answer the first page with a line that holds a text and nothing else.
# $1 text.
first_page_with_line() {
	first_page_with "^[[:space:]]*$1[[:space:]]*\$"
}

# Succeed when a line of a page that holds text matches a pattern. A
# negative line number counts from the end of the page.
# $1 page number. $2 line number. $3 extended regular expression.
page_line_matches() {
	local line
	if [ "$2" -lt 0 ]; then
		line="$(page_lines "$1" | tail -n "$((-$2))" | head -n 1)"
	else
		line="$(page_lines "$1" | sed -n "$2p")"
	fi
	grep -qE -- "$3" <<<"${line}" || {
		printf '# page %s, line %s: %s\n' "$1" "$2" "${line}"
		return 1
	}
}

# Succeed when the header of a page ends with a text.
# $1 page number. $2 text.
header_ends_with() {
	grep -qE -- "[[:space:]]$2[[:space:]]*\$" <<<"$(page_lines "$1" | head -n 1)"
}

# Succeed when no page header names a text.
# $1 text.
no_header_names() {
	local page
	for ((page = 2; page <= pages; page++)); do
		if grep -qF -- "$1" <<<"$(page_lines "${page}" | head -n 1)"; then
			return 1
		fi
	done
}

# Succeed when the text of the whole PDF has a line that matches a pattern.
# $1 extended regular expression.
pdf_has() {
	grep -qE -- "$1" <<<"${text}"
}

# Succeed when the PDF text has no line that matches a pattern.
# $1 extended regular expression.
pdf_lacks() {
	! pdf_has "$1"
}

# Succeed when the contents page of the first chapter lists the section after
# the nested heading.
nested_contents_span() {
	local page
	page="$(first_page_with_line 'In this chapter')"
	[ -n "${page}" ] && grep -qF 'Second section' <<<"$(page_lines "${page}")"
}

# Succeed when the page where Beta starts below the top shows Alpha, and the
# next page shows Beta.
running_beta() {
	local page
	page="$(first_page_with_line 'Beta')"
	[ -n "${page}" ] &&
		[ "$(page_lines "${page}" | grep -nE '^[[:space:]]*Beta[[:space:]]*$' | head -n 1 | cut -d: -f1)" -gt 3 ] &&
		header_ends_with "${page}" Alpha &&
		header_ends_with $((page + 1)) Beta
}

# Succeed when the page after the closing heading still shows Beta.
running_closing() {
	local page
	page="$(first_page_with_line 'Closing')"
	[ -n "${page}" ] && header_ends_with $((page + 1)) Beta
}

# Succeed when the page where Gamma starts at the top shows Gamma.
running_gamma() {
	local page
	page="$(first_page_with_line 'Gamma')"
	[ -n "${page}" ] && header_ends_with "${page}" Gamma
}

# Succeed when the page after a chapter heading ends its header with a text.
# $1 extended regular expression of the heading line in the body.
# $2 text that ends the header.
running_mark() {
	local page
	page="$(first_page_with "$1")"
	[ -n "${page}" ] && header_ends_with $((page + 1)) "$2"
}

# Succeed when the affiliation shows its name only.
affiliation_name() {
	pdf_has '^[[:space:]]*Riverlab, Genomics, Lyon, France[[:space:]]*$'
}

# Succeed when the keywords show as chips, with no keyword line.
keyword_chips() {
	pdf_has 'alpha[[:space:]]+beta' && pdf_lacks 'Keywords:'
}

# Succeed when the headed table sets its first row in another face than the
# rows below, and the other table does not.
table_header() {
	pdftohtml -i -xml -stdout "${output}" | awk -F'"' '
		/<text / { face = $(NF - 1); word = $0; sub(/<\/text>.*/, "", word); sub(/.*">/, "", word); gsub(/<[^>]*>/, "", word); faces[word] = face }
		END { exit !(faces["Headed"] != faces["a"] && faces["Plain"] == faces["b"]) }'
}

# Succeed when the last word of the callout title ends above the body text.
callout_title() {
	pdftotext -bbox "${output}" - | awk -F'"' '
		/>LASTWORD</ { title = $8 }
		/>Bodytext</ { body = $4 }
		END { exit !(title != "" && body != "" && title + 0 <= body + 0) }'
}

# Succeed when page 1 of the PDF holds no fill of the brand colour #ffdd00.
inline_code_unboxed() {
	local svg
	svg="$(pdftocairo -svg -f 1 -l 1 "${output}" -)" &&
		grep -q '<svg' <<<"${svg}" &&
		! grep -qE 'rgb\(100%, *86\.[0-9]+%, *0%\)' <<<"${svg}"
}

# Succeed when page 1 holds the title and the rights, and no page number.
cover_page() {
	grep -qF 'Cover page' <<<"$(page_lines 1)" &&
		grep -qF 'Copyright 2026 Atelier' <<<"$(page_lines 1)" &&
		! grep -qE '[0-9]+ ?/ ?[0-9]+' <<<"$(page_lines 1)"
}

# Succeed when the cover title has the terminal prompt and cursor.
cover_terminal() {
	grep -qE '\$ +Terminal cover *█' <<<"$(page_lines 1)"
}

# Succeed when page 2 holds the abstract.
cover_abstract() {
	grep -qF 'The abstract after the cover.' <<<"$(page_lines 2)"
}

# Succeed when the part title is on a page of its own, with its kicker and the
# rights line only.
part_page() {
	local page
	page="$(first_page_with_line 'Part one')"
	[ -n "${page}" ] && [ "$(page_lines "${page}" | wc -l)" -le 3 ] &&
		! grep -qE '[0-9]+ ?/ ?[0-9]+' <<<"$(page_lines "${page}")"
}

# Succeed when the divider of Methods shows the chapter label and the rights.
divider_label() {
	local page
	page="$(first_page_with_line 'Methods')"
	[ -n "${page}" ] &&
		grep -qE '^[[:space:]]*CHAPTER 1[[:space:]]*$' <<<"$(page_lines "${page}")" &&
		grep -qF 'Copyright 2026 Atelier' <<<"$(page_lines "${page}")"
}

# Succeed when the chapter contents list one level under the chapter.
contents_depth() {
	local page
	page="$(first_page_with 'In this chapter')"
	[ -n "${page}" ] && grep -qF '1.1 Design' <<<"$(page_lines "${page}")" && ! grep -qF 'Detail' <<<"$(page_lines "${page}")"
}

# Succeed when one chapter only has a contents page.
one_contents_page() {
	[ "$(printf '%s' "${text}" | grep -c 'In this chapter')" -eq 1 ]
}

# Succeed when the last page is the closing page: no header and no page
# number.
closing_page() {
	grep -qF 'COLOPHON' <<<"$(page_lines "${pages}")" &&
		! grep -qE '^[[:space:]]*Dividers|[0-9]+ ?/ ?[0-9]+' <<<"$(page_lines "${pages}")"
}

# Succeed when a chapter heading is the first line of the body of its page.
# $1 heading text.
chapter_starts_page() {
	local page
	page="$(first_page_with_line "$1")"
	[ -n "${page}" ] && [ "${page}" -gt 1 ] &&
		[ "$(page_lines "${page}" | sed -n 2p | sed -E 's/^[[:space:]]+|[[:space:]]+$//g')" = "$1" ]
}

# Succeed when the author and date labels on page 1 are as far from their
# values. The value of a label is the nearest word below it that starts at the
# same place on the line.
label_gaps_equal() {
	pdftotext -bbox -f 1 -l 1 "${output}" - | awk -F '["<>]' '
		function gap_below(label,    i, gap, best) {
			best = 1000
			for (i = 1; i <= n; i++) {
				gap = top[i] - bottom[label]
				if (i != label && gap > -2 && gap < best && x[i] - x[label] < 1 && x[label] - x[i] < 1) best = gap
			}
			return best
		}
		/<word / { n++; x[n] = $3; top[n] = $5; bottom[n] = $9; at[$11] = n }
		END {
			if (!at["AUTHOR"] || !at["PUBLISHED"]) exit 1
			difference = gap_below(at["AUTHOR"]) - gap_below(at["PUBLISHED"])
			exit !(difference < 0.5 && difference > -0.5)
		}'
}

case "${1:-}" in
nested-heading)
	expect "nested-callout-kept" "the level-1 heading of the callout in the body" \
		pdf_has 'A level-1 heading in a callout\.'
	expect "nested-contents-span" "the chapter contents to list the section after the nested heading" \
		nested_contents_span
	expect "nested-not-running" "no running header that names a nested heading" \
		no_header_names 'Inside a'
	;;
running-header)
	expect "running-lower-start" "Alpha on the page where Beta starts below the top, Beta on the next page" \
		running_beta
	expect "running-skips-nested-and-unlisted" "Beta after the nested and the unlisted headings" \
		running_closing
	expect "running-top-margin" "Gamma on its own page, under a 40 mm top margin" \
		running_gamma
	;;
running-header-marks)
	expect "running-cite" "Alpha with no citation in the header after the Alpha heading" \
		running_mark '^[[:space:]]*1[[:space:]]+Alpha' Alpha
	expect "running-footnote" "Beta with no footnote mark in the header after the Beta heading" \
		running_mark '^[[:space:]]*2[[:space:]]+Beta' Beta
	expect "running-footnote-number" "the footnote of the Beta heading numbered 1, not counted again in the header" \
		pdf_has '^[[:space:]]*2[[:space:]]+Beta1[[:space:]]*$'
	expect "running-ref" "Gamma after, with no cross-reference, in the header after the Gamma heading" \
		running_mark '^[[:space:]]*3[[:space:]]+Gamma' 'Gamma after'
	;;
appendix-letters)
	expect "appendix-letter-in-contents" "the letter A in the number column of the appendix entry" \
		pdf_has '^[[:space:]]*A[[:space:]]+Extra tables[[:space:].]+'
	expect "appendix-heading-keeps-label" "the label in the appendix heading of the body" \
		pdf_has '^[[:space:]]*Appendix A Extra tables[[:space:]]*$'
	;;
title-block)
	expect "title-date-text" "the date as text, not a list item" pdf_has '^[[:space:]]*24\. November 2026[[:space:]]+10\.5281/zenodo\.1'
	expect "title-groups" "the date and DOI labels as kickers" pdf_has '^[[:space:]]*PUBLISHED[[:space:]]+DOI[[:space:]]*$'
	expect "title-mark-text" "the corresponding mark as text" pdf_has '^[[:space:]]*Corresponding author[[:space:]]*$'
	expect "title-affiliation-name" "the affiliation with its department, city and country" affiliation_name
	expect "title-keyword-chips" "the keywords as chips, with no keyword line" keyword_chips
	expect "title-label-gaps" "the same space under the author label as under the date label" label_gaps_equal
	;;
cover)
	expect "cover-own-page" "the title and the rights on page 1, and no page number" cover_page
	expect "cover-abstract-next" "the abstract on page 2" cover_abstract
	;;
cover-terminal)
	expect "cover-terminal-prompt" "the prompt and the cursor around the cover title" cover_terminal
	;;
dividers)
	expect "dividers-part-page" "the part title on a page of its own, with no page number" part_page
	expect "dividers-label-rights" "the chapter label and the rights on the divider of Methods" divider_label
	expect "dividers-contents-depth" "one level in the chapter contents" contents_depth
	expect "dividers-no-empty-contents" "no contents page for a chapter with no section" one_contents_page
	expect "dividers-closing-page" "a closing page with the colophon, no header and no page number" closing_page
	;;
chapter-contents)
	expect "chapter-contents-one-page" "the first chapter on a new page" chapter_starts_page One
	expect "chapter-contents-two-page" "a chapter with no section on a new page" chapter_starts_page Two
	;;
table-header)
	need pdftohtml
	expect "table-header-bold" "a bold first row in the table with a header only" table_header
	;;
heading-numbers)
	expect "heading-numbers-figures" "figures at the third level" pdf_has '1\.1\.1[[:space:]]+Three'
	;;
callout-title)
	expect "callout-title-above-body" "a title on two lines above the body" callout_title
	;;
inline-code-brand)
	need pdftocairo
	expect "inline-code-one-box" "no brand box around inline code" inline_code_unboxed
	;;
slots)
	expect "slots-header" "Confidential on the left of the header, the title and the page number on the right" \
		page_line_matches 2 1 '^[[:space:]]*Confidential[[:space:]]+Slot report 2 ?/ ?2[[:space:]]*$'
	expect "slots-footer" "the speaker and the event on the left of the footer, the event in the centre" \
		page_line_matches 2 -1 '^[[:space:]]*Ana Diaz · useR! 2026[[:space:]]+useR! 2026[[:space:]]*$'
	;;
slots-default)
	expect "slots-default-header" "the title on the left of the header, the chapter on the right" \
		page_line_matches 2 1 '^[[:space:]]*Default slots[[:space:]]+Second[[:space:]]*$'
	expect "slots-default-footer" "the organisation and the rights in the footer" \
		page_line_matches 2 -2 '^[[:space:]]*Lab of Things[[:space:]]+© 2026 Ana Diaz · CC BY 4\.0[[:space:]]*$'
	expect "slots-default-page-line" "the page number on its own line below the footer" \
		page_line_matches 2 -1 '^[[:space:]]*2 ?/ ?2[[:space:]]*$'
	;;
slots-no-rights | slots-empty-centre)
	expect "$1-footer" "the organisation and the page number on the last line" \
		page_line_matches 2 -1 '^[[:space:]]*Lab of Things[[:space:]]+2 ?/ ?2[[:space:]]*$'
	;;
*)
	printf 'Bail out! unknown case %s\n' "${1:-}"
	exit 1
	;;
esac
tap_done
