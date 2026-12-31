#!/usr/bin/env bash
# shellcheck disable=SC2154 # output is set by lib.sh
set -euo pipefail

# Check hook: the `og:url` of a page below the root of a website, which the
# assertions of the project case cannot read, because they see the home page only.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# shellcheck source=/dev/null # lib.sh is checked on its own
source "$(dirname "${BASH_SOURCE[0]}")/../_extensions/mcanouil/extension-test/checks/lib.sh"

page="$(dirname "${output}")/sub/renamed.html"

expect website-url-subfolder "the og:url of sub/renamed.html to name the folder and the output-file" \
	grep -qF '<meta property="og:url" content="https://example.org/page-address/sub/renamed.html">' "${page}"

tap_done
