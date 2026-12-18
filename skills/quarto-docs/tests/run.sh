#!/usr/bin/env bash
#
# scaffold-docs.sh tests: the placeholders, the defaults, the shapes and the
# --gallery option.
#
# Run from the repository root:
#
#     skills/quarto-docs/tests/run.sh
#
# Every test runs offline. The suite copies the quarto-docs and shashin skills
# into a temporary plugin folder, so a test can change the pin without touching
# the repository, and scaffolds into a new git repository. The variables that
# set a person's defaults are unset, so a run does not depend on the host.
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SKILLS_DIR="${SCRIPT_DIR}/../.."
readonly PLUGIN_SRC="${SCRIPT_DIR}/../../.."
unset QUARTO_DOCS_SITE_URL_BASE QUARTO_DOCS_AUTHOR_URL QUARTO_DOCS_SOCIAL_CARDS_DIR

passed=0
failed=0

check() {
	local ok="$1" description="$2" detail="${3:-}"
	if [[ "${ok}" == "yes" ]]; then
		passed=$((passed + 1))
		printf 'ok   %s\n' "${description}"
	else
		failed=$((failed + 1))
		printf 'FAIL %s\n' "${description}"
		if [[ -n "${detail}" ]]; then
			printf '     %s\n' "${detail}"
		fi
	fi
}

WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT
readonly WORK
readonly COPY="${WORK}/plugin/skills"
mkdir -p "${COPY}"
SHASHIN_ROOT="${SHASHIN_PLUGIN_ROOT:-$(jq -r '.plugins["shashin@shashin"][0].installPath // empty' "${HOME}/.claude/plugins/installed_plugins.json" 2>/dev/null || true)}"
if [[ ! -f "${SHASHIN_ROOT}/skills/shashin/scripts/pin" ]]; then
	printf 'The shashin plugin is not installed. Install it, or set SHASHIN_PLUGIN_ROOT to a checkout of mcanouil/shashin.\n' >&2
	exit 1
fi
# The scaffold reads the plugin from SHASHIN_PLUGIN_ROOT, so a test can change
# the pin of this copy without touching the installed plugin.
mkdir -p "${WORK}/shashin-plugin/skills"
cp -R "${SHASHIN_ROOT}/skills/shashin" "${WORK}/shashin-plugin/skills/"
export SHASHIN_PLUGIN_ROOT="${WORK}/shashin-plugin"
mkdir -p "${COPY}/quarto-docs"
cp -R "${SKILLS_DIR}/quarto-docs/scripts" "${COPY}/quarto-docs/"
ln -s "${SKILLS_DIR}/quarto-docs/assets" "${COPY}/quarto-docs/assets"
ln -s "${PLUGIN_SRC}/_extensions" "${WORK}/plugin/_extensions"
readonly SCAFFOLD="${COPY}/quarto-docs/scripts/scaffold-docs.sh"
PIN="$(tr -d '[:space:]' <"${SHASHIN_PLUGIN_ROOT}/skills/shashin/scripts/pin")"
readonly PIN

# A new repository that the scaffold writes into. Prints its path.
new_repo() {
	local repo="${WORK}/repo-$1"
	mkdir -p "${repo}"
	git -C "${repo}" init -q
	printf '%s\n' "${repo}"
}

# Scaffold with the generic profile, which needs no extension in the repository.
# The exit status lands in SCAFFOLD_STATUS, so a test can expect a failure.
SCAFFOLD_STATUS=0
scaffold() {
	local repo="$1"
	shift
	SCAFFOLD_STATUS=0
	"${SCAFFOLD}" --path "${repo}" --repo mcanouil/demo --profile generic --kind software \
		--shape flat --description "A demo." "$@" >"${WORK}/out.log" 2>&1 || SCAFFOLD_STATUS=$?
}

# Scaffold and check that it succeeded; a failed run shows the end of its log.
scaffold_ok() {
	scaffold "$@"
	check "$([[ "${SCAFFOLD_STATUS}" -eq 0 ]] && echo yes || echo no)" "scaffold of $(basename "$1") succeeds" "$(tail -n 5 "${WORK}/out.log")"
}

# yes when the file contains the fixed string.
has() {
	grep -qF -- "$2" "$1" 2>/dev/null && echo yes || echo no
}

test_gallery_writes_the_starter_files() {
	local repo
	repo="$(new_repo writes)"
	scaffold_ok "${repo}" --gallery
	check "$([[ -f "${repo}/docs/shashin.yml" ]] && echo yes || echo no)" "--gallery writes docs/shashin.yml"
	check "$([[ -x "${repo}/docs/_scripts/capture.sh" ]] && echo yes || echo no)" "--gallery writes an executable docs/_scripts/capture.sh"
	check "$([[ -f "${repo}/docs/assets/gallery/.gitkeep" ]] && echo yes || echo no)" "--gallery writes docs/assets/gallery/.gitkeep"
	check "$(has "${repo}/docs/shashin.yml" 'base-path: "/demo"')" "base-path follows the path of the default site URL"
	check "$([[ -x "${repo}/docs/_scripts/render-samples.sh" ]] && echo yes || echo no)" "--gallery writes an executable docs/_scripts/render-samples.sh"
	check "$([[ -f "${repo}/docs/_samples/_quarto.yml" ]] && echo yes || echo no)" "--gallery writes docs/_samples/_quarto.yml"
	check "$(has "${repo}/docs/_samples/_quarto.yml" 'type: default')" "the samples project has its own default type"
	check "$(has "${repo}/docs/_samples/.gitignore" '/_output/')" "--gallery ignores the sample output"
	check "$(has "${repo}/docs/_scripts/capture.sh" "SHASHIN_REVISION=\"${PIN}\"")" "capture.sh carries the pin"
	check "$([[ -f "${repo}/docs/shashin.yml" ]] && ! grep -qE '@PIN@|@BASE_PATH@' "${repo}/docs/shashin.yml" "${repo}/docs/_scripts/capture.sh" && echo yes || echo no)" "no slot is left unfilled"
}

test_without_gallery_writes_nothing_extra() {
	local repo
	repo="$(new_repo plain)"
	scaffold_ok "${repo}"
	check "$([[ -e "${repo}/docs/shashin.yml" ]] && echo no || echo yes)" "without --gallery there is no shashin.yml"
}

# Scaffold with a pin file that holds $2, then check that capture.sh names $3.
pin_case() {
	local repo
	repo="$(new_repo "$1")"
	printf '%b' "$2" >"${SHASHIN_PLUGIN_ROOT}/skills/shashin/scripts/pin"
	scaffold_ok "${repo}" --gallery
	check "$(has "${repo}/docs/_scripts/capture.sh" "SHASHIN_REVISION=\"$3\"")" "$4"
	printf '%s\n' "${PIN}" >"${SHASHIN_PLUGIN_ROOT}/skills/shashin/scripts/pin"
}

test_pin_follows_the_pin_file() {
	pin_case pin '9.9.9\n' 9.9.9 "capture.sh follows a changed pin file"
}

test_pin_with_spaces_is_written_clean() {
	pin_case spaces '  1.2.3  \n\n' 1.2.3 "a pin with spaces is written without them"
}

test_site_url_without_a_path() {
	local repo
	repo="$(new_repo root)"
	scaffold_ok "${repo}" --gallery --site-url https://example.org
	check "$(has "${repo}/docs/shashin.yml" 'base-path: ""')" "a site URL with no path gives an empty base-path"
}

test_site_url_with_a_trailing_slash() {
	local repo
	repo="$(new_repo slash)"
	scaffold_ok "${repo}" --gallery --site-url https://example.org/demo/
	check "$(has "${repo}/docs/shashin.yml" 'base-path: "/demo"')" "a trailing slash is dropped from base-path"
}

test_force_keeps_the_manifest() {
	local repo
	repo="$(new_repo force)"
	scaffold_ok "${repo}" --gallery
	printf '# edited\n' >>"${repo}/docs/shashin.yml"
	check "$(has "${repo}/docs/shashin.yml" '# edited')" "the test edit reached shashin.yml"
	scaffold_ok "${repo}" --gallery --force
	check "$(has "${repo}/docs/shashin.yml" '# edited')" "--force keeps a hand-edited shashin.yml"
}

test_existing_docs_is_refused_without_force() {
	local repo
	repo="$(new_repo refuse)"
	mkdir -p "${repo}/docs"
	scaffold "${repo}" --gallery
	check "$([[ "${SCAFFOLD_STATUS}" -ne 0 ]] && echo yes || echo no)" "an existing docs/ stops the run without --force"
	check "$([[ -e "${repo}/docs/shashin.yml" ]] && echo no || echo yes)" "a refused run writes no shashin.yml"
}

test_header_follows_author_and_licence() {
	local repo
	repo="$(new_repo header)"
	scaffold_ok "${repo}" --gallery --author "Jane Doe" --license "Apache-2.0"
	check "$(has "${repo}/docs/_scripts/capture.sh" '# @author Jane Doe')" "capture.sh header names the author"
	check "$(has "${repo}/docs/_scripts/capture.sh" '# @license Apache-2.0')" "capture.sh header names the licence"
	check "$(grep -q '%%' "${repo}/docs/_scripts/capture.sh" && echo no || echo yes)" "no %% placeholder is left in capture.sh"
}

test_dry_run_writes_nothing() {
	local repo
	repo="$(new_repo dry)"
	scaffold_ok "${repo}" --gallery --dry-run
	check "$([[ -e "${repo}/docs/shashin.yml" ]] && echo no || echo yes)" "--dry-run writes no shashin.yml"
}

# A docs/ that a site already has, with a page and a project file to keep.
existing_docs() {
	local repo
	repo="$(new_repo "$1")"
	mkdir -p "${repo}/docs"
	printf 'my page\n' >"${repo}/docs/index.qmd"
	printf 'project: mine\n' >"${repo}/docs/_quarto.yml"
	printf '%s\n' "${repo}"
}

test_gallery_only_writes_the_missing_files() {
	local repo
	repo="$(existing_docs only)"
	scaffold_ok "${repo}" --gallery-only --author "Jane Doe"
	check "$([[ -x "${repo}/docs/_scripts/capture.sh" && -x "${repo}/docs/_scripts/render-samples.sh" ]] && echo yes || echo no)" "--gallery-only writes both scripts"
	check "$([[ -f "${repo}/docs/shashin.yml" && -f "${repo}/docs/_samples/_quarto.yml" ]] && echo yes || echo no)" "--gallery-only writes the manifest and the samples project"
	check "$(has "${repo}/docs/index.qmd" 'my page')" "--gallery-only leaves index.qmd as it was"
	check "$(has "${repo}/docs/_quarto.yml" 'project: mine')" "--gallery-only leaves _quarto.yml as it was"
	check "$(has "${repo}/docs/_scripts/capture.sh" '# @author Jane Doe')" "--gallery-only fills the header of capture.sh"
	check "$(has "${repo}/docs/_samples/_quarto.yml" 'author: "Jane Doe"')" "--gallery-only fills the author of the samples project"
	check "$(grep -rqE '%%|@PIN@|@BASE_PATH@' "${repo}/docs" && echo no || echo yes)" "--gallery-only leaves no slot unfilled"
	check "$([[ -e "${repo}/docs/preview.qmd" || -e "${repo}/docs/_extensions" ]] && echo no || echo yes)" "--gallery-only writes no page and no extension"
}

test_gallery_only_keeps_existing_files() {
	local repo
	repo="$(existing_docs keep)"
	mkdir -p "${repo}/docs/_scripts"
	printf '# mine\n' >"${repo}/docs/_scripts/capture.sh"
	scaffold_ok "${repo}" --gallery-only
	check "$(has "${repo}/docs/_scripts/capture.sh" '# mine')" "--gallery-only keeps an existing capture.sh"
	check "$([[ -f "${repo}/docs/_scripts/render-samples.sh" ]] && echo yes || echo no)" "--gallery-only still writes the missing render-samples.sh"
}

test_sync_mirrors_into_the_samples_project() {
	local repo="${WORK}/repo-sync"
	mkdir -p "${repo}/_extensions/demo" "${repo}/docs/_scripts" "${repo}/docs/_samples"
	printf 'title: demo\n' >"${repo}/_extensions/demo/_extension.yml"
	cp "${SKILLS_DIR}/quarto-docs/assets/profiles/extension/_scripts/sync-extension.sh" "${repo}/docs/_scripts/"
	"${repo}/docs/_scripts/sync-extension.sh" >/dev/null
	check "$([[ -f "${repo}/docs/_extensions/local/demo/_extension.yml" ]] && echo yes || echo no)" "sync copies the extension into docs/_extensions/local"
	check "$([[ -f "${repo}/docs/_samples/_extensions/local/demo/_extension.yml" ]] && echo yes || echo no)" "sync copies the extension into the samples project"
}

test_force_keeps_the_samples_project() {
	local repo
	repo="$(new_repo samples)"
	scaffold_ok "${repo}" --gallery
	printf 'theme: cosmo\n' >>"${repo}/docs/_samples/_quarto.yml"
	scaffold_ok "${repo}" --gallery --force
	check "$(has "${repo}/docs/_samples/_quarto.yml" 'theme: cosmo')" "--force keeps a hand-edited samples project"
}

test_gallery_only_runs_twice() {
	local repo
	repo="$(existing_docs twice)"
	scaffold_ok "${repo}" --gallery-only
	scaffold_ok "${repo}" --gallery-only
	check "$([[ -x "${repo}/docs/_scripts/capture.sh" ]] && echo yes || echo no)" "a second --gallery-only run, with every file present, succeeds"
}

test_gallery_only_needs_a_docs_folder() {
	local repo
	repo="$(new_repo nodocs)"
	scaffold "${repo}" --gallery-only
	check "$([[ "${SCAFFOLD_STATUS}" -ne 0 ]] && echo yes || echo no)" "--gallery-only stops when there is no docs/"
}

test_atelier_is_copied_and_stamped() {
	local repo version dir
	repo="$(new_repo atelier)"
	scaffold_ok "${repo}"
	dir="${repo}/docs/_extensions/mcanouil/atelier"
	version="$(sed -n 's/^version: *//p' "${PLUGIN_SRC}/_extensions/atelier/_extension.yml" | sed -n 1p)"
	check "$([[ -f "${dir}/_extension.yml" ]] && echo yes || echo no)" "the atelier extension is copied into docs/_extensions/mcanouil"
	check "$(has "${dir}/_extension.yml" "source: mcanouil/quarto-atelier@${version}")" "the copy is stamped with its source and version"
	check "$(has "${dir}/_extension.yml" 'source-type: github')" "the copy is stamped with its source type"
	check "$([[ -z "$(find "${dir}" -name '.*' ! -name . | head -1)" ]] && echo yes || echo no)" "the copy holds no dot file"
}

test_missing_atelier_stops() {
	local repo saved="${WORK}/plugin/_extensions"
	repo="$(new_repo noatelier)"
	rm "${saved}"
	scaffold "${repo}"
	ln -s "${PLUGIN_SRC}/_extensions" "${saved}"
	check "$([[ "${SCAFFOLD_STATUS}" -ne 0 ]] && echo yes || echo no)" "a missing atelier extension stops the scaffold"
}

test_defaults_follow_the_owner() {
	local repo
	repo="$(new_repo owner)"
	scaffold_ok "${repo}"
	check "$(has "${repo}/docs/_quarto.yml" 'site-url: &site-url https://mcanouil.github.io/demo')" "the site URL defaults to the owner's GitHub Pages host"
	check "$(has "${repo}/docs/_quarto.yml" '(https://github.com/mcanouil)')" "the author link defaults to the owner's GitHub profile"
	check "$(grep -rqE 'canouil\.(dev|fr)' "${repo}/docs/_quarto.yml" && echo no || echo yes)" "no personal host is written without a variable"
}

test_variables_set_the_defaults() {
	local repo cards
	repo="$(new_repo vars)"
	cards="${WORK}/cards"
	mkdir -p "${cards}"
	printf '\211PNG\r\n\032\n' >"${cards}/demo.png"
	QUARTO_DOCS_SITE_URL_BASE="https://example.test/" QUARTO_DOCS_AUTHOR_URL="https://author.test" \
		QUARTO_DOCS_SOCIAL_CARDS_DIR="${cards}" scaffold_ok "${repo}" --profile extension
	check "$(has "${repo}/docs/_quarto.yml" 'site-url: &site-url https://example.test/demo')" "QUARTO_DOCS_SITE_URL_BASE sets the site URL, without a double slash"
	check "$(has "${repo}/docs/_quarto.yml" '(https://author.test)')" "QUARTO_DOCS_AUTHOR_URL sets the author link"
	check "$([[ -f "${repo}/docs/assets/social/og-image.png" ]] && echo yes || echo no)" "QUARTO_DOCS_SOCIAL_CARDS_DIR supplies the committed card"
}

test_flags_win_over_variables() {
	local repo
	repo="$(new_repo flags)"
	QUARTO_DOCS_SITE_URL_BASE="https://example.test" QUARTO_DOCS_AUTHOR_URL="https://author.test" \
		scaffold_ok "${repo}" --site-url https://flag.test/demo --author-url https://flag.test/me
	check "$(has "${repo}/docs/_quarto.yml" 'site-url: &site-url https://flag.test/demo')" "--site-url wins over the variable"
	check "$(has "${repo}/docs/_quarto.yml" '(https://flag.test/me)')" "--author-url wins over the variable"
}

test_keep_placeholders_leaves_the_owner_open() {
	local repo
	repo="${WORK}/repo-no-owner"
	mkdir -p "${repo}"
	git -C "${repo}" init -q
	"${SCAFFOLD}" --path "${repo}" --profile generic --kind software --shape flat -k >"${WORK}/out.log" 2>&1 || true
	check "$(has "${repo}/docs/_quarto.yml" 'site-url: &site-url https://%%github_org%%.github.io/%%repo%%')" "with no repository, the site URL keeps the owner and repository placeholders"
	check "$(has "${repo}/docs/_quarto.yml" '(https://github.com/%%github_org%%)')" "with no repository, the author link keeps the owner placeholder"
	check "$(grep -qE '%%(site|author)_url%%' "${repo}/docs/_quarto.yml" && echo no || echo yes)" "the two URL placeholders are resolved in every mode"
}

# The wording above the social card follows from whether a card was committed,
# in both placeholder modes, and the chrome files leave `auto-filename` to atelier.
test_card_wording_and_chrome() {
	local card_file="${WORK}/card.png" repo_root="${WORK}/card-wording" card_case
	printf '\211PNG\r\n\032\n' >"${card_file}"
	printf 'not an image\n' >"${WORK}/not-a-card.txt"
	mkdir -p "${repo_root}/committed" "${repo_root}/fetched" "${repo_root}/committed-kept" "${repo_root}/fetched-kept"
	local args=(--profile generic --kind software --shape flat --repo owner/name -d Test)
	"${SCAFFOLD}" -p "${repo_root}/committed" "${args[@]}" --social-card "${card_file}" >/dev/null 2>&1 || true
	"${SCAFFOLD}" -p "${repo_root}/fetched" "${args[@]}" >/dev/null 2>&1 || true
	"${SCAFFOLD}" -p "${repo_root}/committed-kept" "${args[@]}" -k --social-card "${card_file}" >/dev/null 2>&1 || true
	"${SCAFFOLD}" -p "${repo_root}/fetched-kept" "${args[@]}" -k >/dev/null 2>&1 || true
	for card_case in committed committed-kept; do
		check "$(has "${repo_root}/${card_case}/docs/_quarto.yml" 'The card is committed; see assets/social/README.md.')" "the ${card_case} card gets the committed wording"
	done
	for card_case in fetched fetched-kept; do
		check "$(has "${repo_root}/${card_case}/docs/_quarto.yml" "caches GitHub's card; see assets/social/README.md.")" "the ${card_case} card gets the GitHub wording"
	done
	check "$(grep -q '^ *auto-filename:' "${SKILLS_DIR}/quarto-docs/assets/chrome/sidebar.yml" "${SKILLS_DIR}/quarto-docs/assets/chrome/navbar.yml" && echo no || echo yes)" "neither chrome file sets auto-filename, so every code block gets a window"
	local config="${repo_root}/fetched/docs/_quarto.yml"
	check "$([[ -f "${config}" ]] && ! grep -q '_icons.yml' "${config}" && grep -q '^  - _atelier-version.yml$' "${config}" && [[ "$(grep -c '^metadata-files:' "${config}")" -eq 1 ]] && echo yes || echo no)" "a generic site lists only the version file, under one metadata-files key"
	check "$(grep -q 'image-alt: "GitHub' "${config}" && ! grep -q '%%[a-z_]*%%' "${config}" && echo yes || echo no)" "a fetched card keeps no placeholder, alt text included"
	if "${SCAFFOLD}" -p "${repo_root}/fetched" "${args[@]}" --force --social-card "${WORK}/not-a-card.txt" >/dev/null 2>&1; then
		check no "a social card that is not a PNG file is refused"
	else
		check yes "a social card that is not a PNG file is refused"
	fi
	if "${SCAFFOLD}" -p "${repo_root}/fetched" --kind >/dev/null 2>&1; then
		check no "an option without a value is refused"
	else
		check yes "an option without a value is refused"
	fi
}

test_extension_site_lists_the_icons() {
	local repo="${WORK}/extension-metadata" config
	mkdir -p "${repo}/_extensions/demo"
	printf 'title: Demo\nversion: 1.0.0\n' >"${repo}/_extensions/demo/_extension.yml"
	"${SCAFFOLD}" -p "${repo}" --repo owner/quarto-demo -d Test >/dev/null 2>&1 || true
	config="${repo}/docs/_quarto.yml"
	check "$([[ -f "${config}" ]] && grep -q '^  - _atelier-version.yml$' "${config}" && grep -q '^  - _icons.yml$' "${config}" && [[ "$(grep -c '^metadata-files:' "${config}")" -eq 1 ]] && echo yes || echo no)" "an extension site lists the version and icons files, under one metadata-files key"
}

test_sectioned_site() {
	local repo="${WORK}/sectioned"
	mkdir -p "${repo}"
	"${SCAFFOLD}" -p "${repo}" --profile generic --kind teaching --shape sectioned --repo owner/name -d Test >/dev/null 2>&1 || true
	check "$([[ -f "${repo}/docs/get-started.qmd" && -f "${repo}/docs/guides/index.qmd" ]] && grep -q 'href: get-started.qmd' "${repo}/docs/_quarto.yml" && grep -q 'href: guides/index.qmd' "${repo}/docs/_quarto.yml" && grep -q 'atelier-preset: quarto' "${repo}/docs/_brand.yml" && ! grep -rq '%%[a-z_]*%%' "${repo}/docs" --include='*.qmd' --include='*.yml' && echo yes || echo no)" "a sectioned site gets its pages, its navbar entries and no placeholder"
}

test_sidebar_starts_collapsed() {
	local repo shape
	for shape in flat sectioned; do
		repo="${WORK}/collapsed-${shape}"
		mkdir -p "${repo}"
		"${SCAFFOLD}" -p "${repo}" --profile generic --kind software --shape "${shape}" --repo owner/name -d Test >/dev/null 2>&1 || true
		check "$(grep -q '^    collapse-level: 1$' "${repo}/docs/_quarto.yml" && ! grep -q 'collapse-level: [^1]' "${repo}/docs/_quarto.yml" && echo yes || echo no)" "a ${shape} site collapses the sidebar sections at the top level"
	done
}

test_missing_description_warning() {
	local repo="${WORK}/no-description" output
	mkdir -p "${repo}"
	output="$("${SCAFFOLD}" -p "${repo}" --profile generic --kind other --shape flat --repo owner/name 2>&1 || true)"
	check "$(grep -q 'No --description given' <<<"${output}" && ! grep -q 'site.webmanifest' <<<"${output}" && echo yes || echo no)" "the missing-description warning names only files a generic site has"
}

test_gallery_writes_the_starter_files
test_gallery_only_writes_the_missing_files
test_gallery_only_keeps_existing_files
test_gallery_only_runs_twice
test_force_keeps_the_samples_project
test_sync_mirrors_into_the_samples_project
test_gallery_only_needs_a_docs_folder
test_without_gallery_writes_nothing_extra
test_pin_follows_the_pin_file
test_pin_with_spaces_is_written_clean
test_site_url_without_a_path
test_site_url_with_a_trailing_slash
test_force_keeps_the_manifest
test_existing_docs_is_refused_without_force
test_header_follows_author_and_licence
test_dry_run_writes_nothing
test_atelier_is_copied_and_stamped
test_missing_atelier_stops
test_defaults_follow_the_owner
test_variables_set_the_defaults
test_flags_win_over_variables
test_keep_placeholders_leaves_the_owner_open
test_card_wording_and_chrome
test_extension_site_lists_the_icons
test_sectioned_site
test_sidebar_starts_collapsed
test_missing_description_warning

printf '\n%d passed, %d failed\n' "${passed}" "${failed}"
[[ "${failed}" -eq 0 ]]
