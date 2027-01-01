#!/usr/bin/env bash
#
# once-per-format.sh - Check that a format loads each extension file once
#
# Check hook of the `website-three-formats` case. The runner renders the
# website once for each format and calls this script after each render.
#
# - HTML formats: no `<link>`, `<script src>` or `<meta>` tag appears twice,
#   and no inline `<script>` or `<style>` block appears twice. The
#   `kit-tokens` style appears once, and each of its rules declares each
#   `--kit-*` token once. A page and a deck have the `kit-labels` element. An HTML page has the
#   scripts of `_vendor/quarto-kit/a11y-document.html`, `code-blocks.html` and
#   `toc-card.html` once each, and one title block from
#   `_vendor/quarto-kit/title-block.html`; a deck has none of them. A deck links
#   `_vendor/quarto-kit/deck.js` once, its compiled theme holds the rules of
#   `_vendor/quarto-kit/deck.scss` once, and it has one title slide from
#   `_vendor/quarto-kit/title-slide.html`; an HTML page has none of them. Each
#   compiled theme holds the rules of `_vendor/quarto-kit/workshop.scss` once.
# - Typst: no top-level `atelier-*`, `kit-*` or `typst-extras-*` definition
#   appears twice in the kept `.typ` file, and each `_vendor/quarto-kit/*.typ`
#   partial is there once, through its first top-level `kit-*` definition.
#
# Prints TAP lines.
#

set -euo pipefail

format="${EXTENSION_TEST_FORMAT:?EXTENSION_TEST_FORMAT is not set: run this script through the extension-test runner}"
output="${EXTENSION_TEST_OUTPUT:?EXTENSION_TEST_OUTPUT is not set: run this script through the extension-test runner}"
input="${EXTENSION_TEST_INPUT:?EXTENSION_TEST_INPUT is not set: run this script through the extension-test runner}"

# shellcheck source=/dev/null # linked-css.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/linked-css.sh"

failures=0

# report <description> <duplicates>
report() {
	if [[ -z "$2" ]]; then
		printf 'ok - %s\n' "$1"
	else
		printf 'not ok - %s\n' "$1"
		printf '%s\n' "$2" | sed 's/^/# duplicate: /'
		failures=$((failures + 1))
	fi
}

# occurrences <file> <string>: how many times the file holds the string.
occurrences() {
	{ grep -oF -- "$2" "$1" || true; } | wc -l | tr -d ' '
}

# require <description> <count>
require() {
	if (($2 > 0)); then
		printf 'ok - %s (%d found)\n' "$1" "$2"
	else
		printf 'not ok - %s (none found)\n' "$1"
		failures=$((failures + 1))
	fi
}

case "${format}" in
atelier-html | atelier-revealjs)
	[[ -f "${output}" ]] || {
		printf 'Bail out! %s output not found: %s\n' "${format}" "${output}"
		exit 1
	}
	tags="$(grep -oE '<(link|script|meta)[^>]*>' "${output}" | awk '!/^<script/ || /[[:space:]]src=/' || true)"
	require "${format}: stylesheets linked" "$(grep -c 'rel="stylesheet"' <<<"${tags}" || true)"
	report "${format}: each link, script and meta tag once" "$(sort <<<"${tags}" | uniq -d)"
	blocks="$(perl -0777 -ne '
		while (/<(script|style)\b([^>]*)>(.*?)<\/\1>/gs) {
			my ($tag, $attributes, $body) = ($1, $2, $3);
			next if $attributes =~ /\bsrc=/ or $body =~ /^\s*$/;
			$body =~ s/\s+/ /g;
			print "$tag: $body\n";
		}
	' "${output}")"
	require "${format}: inline blocks" "$(grep -c . <<<"${blocks}" || true)"
	report "${format}: each inline script and style block once" "$(sort <<<"${blocks}" | uniq -d | cut -c1-120)"
	require "${format}: kit-tokens style" "$(grep -c '<style id="kit-tokens">' "${output}" || true)"
	report "${format}: kit-tokens style once" "$(grep -c '<style id="kit-tokens">' "${output}" | awk '$1 > 1')"
	rules="$(sed -n '/<style id="kit-tokens">/,/<\/style>/p' "${output}" | grep -F -- '--kit-' || true)"
	require "${format}: kit-tokens rules" "$(grep -c . <<<"${rules}" || true)"
	report "${format}: each kit token once per rule" "$(awk '{
		selector = $0; sub(/ \{.*/, "", selector)
		delete seen
		for (i = 1; i <= NF; i++) if ($i ~ /^--kit-.*:$/) { if (seen[$i]++) print selector ": " $i }
	}' <<<"${rules}")"
	# A deck reads the labels too, for the names of its controls.
	found="$(occurrences "${output}" '<script id="kit-labels"')"
	require "${format}: kit-labels script" "${found}"
	report "${format}: kit-labels script once" "$(awk '$1 > 1' <<<"${found}")"
	for id in kit-a11y-document kit-code-blocks kit-toc-card; do
		found="$(occurrences "${output}" "<script id=\"${id}\"")"
		if [[ "${format}" == atelier-html ]]; then
			require "${format}: ${id} script" "${found}"
			report "${format}: ${id} script once" "$(awk '$1 > 1' <<<"${found}")"
		else
			report "${format}: no ${id} script" "$(awk '$1 > 0' <<<"${found}")"
		fi
	done
	found="$(occurrences "${output}" 'class="quarto-title-block kit-title-block')"
	if [[ "${format}" == atelier-html ]]; then
		require "${format}: kit title block" "${found}"
		report "${format}: kit title block once" "$(awk '$1 > 1' <<<"${found}")"
	else
		report "${format}: no kit title block" "$(awk '$1 > 0' <<<"${found}")"
	fi
	script="$(occurrences "${output}" 'kit-deck-1.0.0/deck.js')"
	slide="$(occurrences "${output}" 'class="quarto-title-block kit-title-slide')"
	if [[ "${format}" == atelier-revealjs ]]; then
		require "${format}: kit-deck script" "${script}"
		report "${format}: kit-deck script once" "$(awk '$1 > 1' <<<"${script}")"
		require "${format}: kit title slide" "${slide}"
		report "${format}: kit title slide once" "$(awk '$1 > 1' <<<"${slide}")"
		href="$(linked_css "${output}" | { grep -F 'revealjs/dist/theme/quarto-' || true; } | head -n 1)"
		theme="$(dirname "${output}")/${href}"
		[[ -n "${href}" && -f "${theme}" ]] || {
			printf 'Bail out! compiled deck theme not found from %s\n' "${output}"
			exit 1
		}
		rules="$(occurrences "${theme}" '.reveal .slide-background.kit-ground{')"
		require "${format}: common deck rules" "${rules}"
		report "${format}: common deck rules once" "$(awk '$1 > 1' <<<"${rules}")"
		rules="$(occurrences "${theme}" '@keyframes kit-ws-reveal')"
		require "${format}: common workshop rules" "${rules}"
		report "${format}: common workshop rules once" "$(awk '$1 > 1' <<<"${rules}")"
	else
		report "${format}: no kit-deck script" "$(awk '$1 > 0' <<<"${script}")"
		report "${format}: no kit title slide" "$(awk '$1 > 0' <<<"${slide}")"
		sheets="$(linked_css "${output}" | grep -F 'bootstrap/bootstrap' | grep -vF 'bootstrap-icons' || true)"
		require "${format}: compiled themes" "$(grep -c . <<<"${sheets}" || true)"
		while IFS= read -r sheet; do
			[[ -n "${sheet}" ]] || continue
			found="$(occurrences "$(dirname "${output}")/${sheet}" '@keyframes kit-ws-reveal')"
			require "${format}: common workshop rules in $(basename "${sheet}")" "${found}"
			report "${format}: common workshop rules once in $(basename "${sheet}")" "$(awk '$1 > 1' <<<"${found}")"
		done <<<"${sheets}"
	fi
	;;
atelier-typst)
	typ="${input}/index.typ"
	[[ -f "${typ}" ]] || {
		printf 'Bail out! kept Typst file not found: %s\n' "${typ}"
		exit 1
	}
	names="$(grep -oE '^#let (atelier|kit|typst-extras)-[A-Za-z0-9_-]+' "${typ}" || true)"
	require "${format}: extension definitions" "$(grep -c . <<<"${names}" || true)"
	report "${format}: each extension definition once" "$(sort <<<"${names}" | uniq -d)"
	common_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)/_extensions/atelier/_vendor/quarto-kit"
	for partial in "${common_dir}"/*.typ; do
		first="$(grep -m 1 -oE '^#let kit-[A-Za-z0-9_-]+' "${partial}" || true)"
		seen=0
		if [[ -n "${first}" ]]; then
			seen="$(grep -cE "^${first}( |\()" "${typ}" || true)"
		fi
		missing=""
		[[ "${seen}" == 1 ]] || missing="${first:-no kit definition} found ${seen} times"
		report "${format}: $(basename "${partial}") once" "${missing}"
	done
	;;
*)
	printf 'Bail out! unexpected format: %s\n' "${format}"
	exit 1
	;;
esac

((failures == 0))
