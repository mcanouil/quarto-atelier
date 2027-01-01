# shellcheck shell=bash
# Shared by the check hooks that read the stylesheets of a page.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# Answer the stylesheets that a page links, one address per line.
# $1 HTML file.
linked_css() {
	{ grep -oE 'href="[^"]*\.css"' "$1" || true; } | sed -E 's/^href="//; s/"$//'
}
