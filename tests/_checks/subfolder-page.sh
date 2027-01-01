#!/usr/bin/env bash
# shellcheck disable=SC2154 # format and output are set by lib.sh
set -euo pipefail

# Check hook of the `website-three-formats` case: the page in a folder,
# `sub/page.html`, loads the contents card script, the labels and the core
# table style. The assertions of a project case see the home page only.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# shellcheck source=/dev/null # lib.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/../_extensions/mcanouil/extension-test/checks/lib.sh"
# shellcheck source=/dev/null # linked-css.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/linked-css.sh"

# Only the HTML format has the page.
[[ "${format}" == html ]] || exit 0

page="$(dirname "${output}")/sub/page.html"

# Succeed when a stylesheet that the page links holds a fixed string.
# $1 string.
linked_css_has() {
	local sheet
	while IFS= read -r sheet; do
		if has "$(dirname "${page}")/${sheet}" "$1"; then
			return 0
		fi
	done < <(linked_css "${page}")
	return 1
}

expect subfolder-toc-card "sub/page.html to have the contents card script" \
	has "${page}" '<script id="kit-toc-card"'
expect subfolder-labels "sub/page.html to have the labels" \
	has "${page}" '<script id="kit-labels"'
expect subfolder-table-style "a stylesheet of sub/page.html to have the core table style" \
	linked_css_has '.kit-table-scroll'

tap_done
