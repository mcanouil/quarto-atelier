#!/usr/bin/env bash
#
# scaffold-docs.sh - Create a Quarto documentation website under docs/
#
# Copies the atelier-based documentation website into a repository, in a flat
# or a sectioned layout, and fills in the placeholders. Works both on a
# freshly scaffolded repository and on one that already exists.
#
# Usage:
#   ./scaffold-docs.sh [options]
#
# Options:
#   -p, --path         Repository root to scaffold into (default: current directory)
#       --profile      extension or generic (default: detected from _extensions/)
#       --kind         software, teaching or other; picks the atelier preset
#                      (required for generic, ignored for extension)
#       --shape        flat or sectioned; picks the layout
#                      (required for generic, ignored for extension)
#   -r, --repo         Repository as owner/name (default: the origin remote)
#   -t, --title        Site title (default: the repository name, title-cased)
#   -d, --description  One sentence describing the project
#   -a, --author       Author name (default: git config user.name)
#   -u, --site-url     Published URL (default: $QUARTO_DOCS_SITE_URL_BASE, or
#                      https://<owner>.github.io, then /<name>)
#       --author-url   Link on the author's name in the footer (default:
#                      $QUARTO_DOCS_AUTHOR_URL, or https://github.com/<owner>)
#       --license      Licence named in the script headers (default: MIT License)
#       --social-card  PNG to commit as the Open Graph card, instead of GitHub's
#                      (extension default: the file named after the repository
#                      in $QUARTO_DOCS_SOCIAL_CARDS_DIR, when that is set)
#       --preview      Keep preview.qmd, rendered by <name>-<FORMAT>
#   -w, --workflows    Also write the Pages and extension-update workflows
#       --gallery      Also write the shashin manifest, the capture and sample
#                      render scripts, and the samples project
#       --gallery-only Write only the gallery files into an existing docs/;
#                      files that exist are kept
#   -k, --keep-placeholders  Copy only; leave %%…%% for the caller to substitute
#   -f, --force        Overwrite files in an existing docs/
#   -N, --dry-run      Show what would be done without making changes
#   -h, --help         Display this help message
#
# Examples:
#   ./scaffold-docs.sh --repo mcanouil/quarto-badge
#   ./scaffold-docs.sh -p ../my-package --profile generic --kind software --shape sectioned -w
#
# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil
#

set -euo pipefail

# =============================================================================
# Configuration
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
readonly ASSETS_DIR="${SCRIPT_DIR}/../assets"
readonly ATELIER_DIR="${SCRIPT_DIR}/../../../_extensions/atelier"

# shashin_skill_dir: prints the skills/shashin folder of the shashin plugin. It
# comes from SHASHIN_PLUGIN_ROOT, or else from the installed plugin
# shashin@shashin.
shashin_skill_dir() {
  local root="${SHASHIN_PLUGIN_ROOT:-}"
  if [[ -z "${root}" && -f "${HOME}/.claude/plugins/installed_plugins.json" ]]; then
    root="$(jq -r '.plugins["shashin@shashin"][0].installPath // empty' "${HOME}/.claude/plugins/installed_plugins.json")"
  fi
  if [[ -z "${root}" ]]; then
    log_error "The shashin plugin is not installed. Run: claude plugin marketplace add mcanouil/shashin && claude plugin install shashin@shashin (or set SHASHIN_PLUGIN_ROOT)."
    exit 1
  fi
  printf '%s/skills/shashin' "${root}"
}

# Colours for output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m'

readonly VALID_PROFILES=("extension" "generic")
readonly VALID_KINDS=("software" "teaching" "other")
readonly VALID_SHAPES=("flat" "sectioned")

# Default values
TARGET_PATH="."
PROFILE=""
KIND=""
SHAPE=""
LAYOUT=""
PRESET=""
REPO_SLUG=""
SITE_TITLE=""
SITE_DESCRIPTION=""
AUTHOR=""
SITE_URL=""
AUTHOR_URL=""
LICENCE="MIT License"
PREVIEW_FORMAT=""
SOCIAL_CARD=""
# The first eight bytes of every PNG file.
readonly PNG_SIGNATURE="89504e470d0a1a0a"
CARD_COMMITTED=false
INCLUDE_WORKFLOWS=false
INCLUDE_GALLERY=false
GALLERY_ONLY=false
KEEP_PLACEHOLDERS=false
FORCE=false
DRY_RUN=false

# =============================================================================
# Helper Functions
# =============================================================================

log_info() {
  echo -e "${GREEN}[INFO]${NC} $*"
}

log_error() {
  echo -e "${RED}[ERROR]${NC} $*" >&2
}

log_warning() {
  echo -e "${YELLOW}[WARN]${NC} $*"
}

log_dry_run() {
  echo -e "${BLUE}[DRY-RUN]${NC} $*"
}

log_success() {
  echo -e "${GREEN}✓${NC} $*"
}

dry_run_exec() {
  if [[ "${DRY_RUN}" == true ]]; then
    log_dry_run "$*"
  else
    "$@"
  fi
}

# In-place editing differs between GNU sed (`-i`) and BSD sed (`-i ''`).
SED_INPLACE=(-i)
[[ "$(sed --version 2>/dev/null)" == *GNU* ]] || SED_INPLACE=(-i '')

# Make a string safe to use as the replacement half of `s|…|…|`. A bare `|`
# ends the command, which sed rejects, and `&` expands to whatever was matched,
# so a title of "Tools & Tricks" would otherwise write "Tools %%title%% Tricks".
sed_escape() {
  printf '%s' "$1" | sed -e 's/[\\&|]/\\&/g'
}

contains() {
  local needle="$1"
  shift
  local item
  for item in "$@"; do
    [[ "${item}" == "${needle}" ]] && return 0
  done
  return 1
}

# An option that takes a value must be followed by one. Called with the option
# and what follows it, so a missing value stops the script with a message
# rather than as an unbound variable.
needs_value() {
  if [[ $# -lt 2 ]]; then
    log_error "$1 needs a value"
    exit 1
  fi
}

# Hyphenated repository name to a title: quarto-code-window -> Code Window.
# The `quarto-` prefix is dropped because the site is the extension's, not
# Quarto's, and it reads as noise in the navbar and in every social card.
# The published URL when none was given: the base from the environment, or the
# owner's GitHub Pages host, then the repository name. With no repository known
# yet (--keep-placeholders) the names stay placeholders for the caller to fill.
default_site_url() {
  local owner="${1:-%%github_org%%}" name="${2:-%%repo%%}"
  local base="${QUARTO_DOCS_SITE_URL_BASE:-https://${owner}.github.io}"
  printf '%s/%s' "${base%/}" "${name}"
}

to_title() {
  echo "${1#quarto-}" | awk -F'-' '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) substr($i,2)} 1' OFS=' '
}

usage() {
  cat <<EOF
Usage: $0 [options]

Creates the atelier documentation website under <path>/docs.

Options:
  -p, --path         Repository root to scaffold into (default: current directory)
      --profile      extension or generic (default: detected from _extensions/)
      --kind         software, teaching or other; picks the atelier preset
                     (required for generic, ignored for extension)
      --shape        flat or sectioned; picks the layout
                     (required for generic, ignored for extension)
  -r, --repo         Repository as owner/name (default: the origin remote)
  -t, --title        Site title (default: the repository name, title-cased)
  -d, --description  One sentence describing the project
  -a, --author       Author name (default: git config user.name)
  -u, --site-url     Published URL (default: $QUARTO_DOCS_SITE_URL_BASE, or
                     https://<owner>.github.io, then /<name>)
      --author-url   Link on the author's name in the footer (default:
                     $QUARTO_DOCS_AUTHOR_URL, or https://github.com/<owner>)
      --license      Licence named in the script headers (default: MIT License)
      --social-card  PNG to commit as the Open Graph card, instead of GitHub's
                     (extension default: the file named after the repository
                     in $QUARTO_DOCS_SOCIAL_CARDS_DIR, when that is set)
      --preview      Keep preview.qmd, rendered by <name>-<FORMAT>
  -w, --workflows    Also write the Pages and extension-update workflows
      --gallery      Also write the shashin manifest, the capture and sample
                     render scripts, and the samples project, from the shashin
                     skill, for a gallery of output screenshots
      --gallery-only Write only the gallery files into an existing docs/, and
                     keep every file that exists
  -k, --keep-placeholders
                     Copy only; leave %%…%% for the caller to substitute
  -f, --force        Overwrite files in an existing docs/
  -N, --dry-run      Show what would be done without making changes
  -h, --help         Display this help message

Examples:
  $0 --repo mcanouil/quarto-badge
  $0 -p ../my-package --profile generic --kind software --shape sectioned --workflows
EOF
}

# =============================================================================
# Options
# =============================================================================

parse_arguments() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
    -p | --path)
      needs_value "$@"
      TARGET_PATH="$2"
      shift 2
      ;;
    --profile)
      needs_value "$@"
      PROFILE="$2"
      shift 2
      ;;
    --kind)
      needs_value "$@"
      KIND="$2"
      shift 2
      ;;
    --shape)
      needs_value "$@"
      SHAPE="$2"
      shift 2
      ;;
    -r | --repo)
      needs_value "$@"
      REPO_SLUG="$2"
      shift 2
      ;;
    -t | --title)
      needs_value "$@"
      SITE_TITLE="$2"
      shift 2
      ;;
    -d | --description)
      needs_value "$@"
      SITE_DESCRIPTION="$2"
      shift 2
      ;;
    -a | --author)
      needs_value "$@"
      AUTHOR="$2"
      shift 2
      ;;
    -u | --site-url)
      needs_value "$@"
      SITE_URL="$2"
      shift 2
      ;;
    --author-url)
      needs_value "$@"
      AUTHOR_URL="$2"
      shift 2
      ;;
    --license)
      needs_value "$@"
      LICENCE="$2"
      shift 2
      ;;
    --social-card)
      needs_value "$@"
      SOCIAL_CARD="$2"
      shift 2
      ;;
    --preview)
      needs_value "$@"
      PREVIEW_FORMAT="$2"
      shift 2
      ;;
    -w | --workflows)
      INCLUDE_WORKFLOWS=true
      shift
      ;;
    --gallery)
      INCLUDE_GALLERY=true
      shift
      ;;
    --gallery-only)
      INCLUDE_GALLERY=true
      GALLERY_ONLY=true
      shift
      ;;
    -k | --keep-placeholders)
      KEEP_PLACEHOLDERS=true
      shift
      ;;
    -f | --force)
      FORCE=true
      shift
      ;;
    -N | --dry-run)
      DRY_RUN=true
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      log_error "Unknown option: $1"
      usage
      exit 1
      ;;
    esac
  done
}

# =============================================================================
# Validation and detection
# =============================================================================

validate_target() {
  if [[ ! -d "${TARGET_PATH}" ]]; then
    log_error "No such directory: ${TARGET_PATH}"
    exit 1
  fi
  TARGET_PATH="$(cd "${TARGET_PATH}" && pwd)"

  if [[ "${GALLERY_ONLY}" == true ]]; then
    if [[ ! -d "${TARGET_PATH}/docs" ]]; then
      log_error "--gallery-only needs an existing ${TARGET_PATH}/docs; scaffold the site first, with --gallery."
      exit 1
    fi
    return 0
  fi

  if [[ -d "${TARGET_PATH}/docs" && "${FORCE}" == false ]]; then
    log_error "${TARGET_PATH}/docs already exists; pass --force to write into it."
    exit 1
  fi
  if [[ -d "${TARGET_PATH}/docs" ]]; then
    # Files are written over, and nothing is deleted: an existing docs/ holds
    # pages someone wrote, and a scaffold is not entitled to remove them.
    log_warning "Writing into the existing ${TARGET_PATH}/docs; existing files with these names are overwritten."
  fi
}

validate_options() {
  if [[ -n "${PROFILE}" ]] && ! contains "${PROFILE}" "${VALID_PROFILES[@]}"; then
    log_error "Unknown profile: ${PROFILE} (expected: ${VALID_PROFILES[*]})"
    exit 1
  fi
  if [[ -n "${KIND}" ]] && ! contains "${KIND}" "${VALID_KINDS[@]}"; then
    log_error "Unknown kind: ${KIND} (expected: software|teaching|other)"
    exit 1
  fi
  if [[ -n "${SHAPE}" ]] && ! contains "${SHAPE}" "${VALID_SHAPES[@]}"; then
    log_error "Unknown shape: ${SHAPE} (expected: flat|sectioned)"
    exit 1
  fi
}

# The extension this repository publishes, named by the directory that holds it.
# Empty when there is none, which is what selects the generic profile.
detect_extension_name() {
  local extension_dir
  for extension_dir in "${TARGET_PATH}"/_extensions/*/; do
    [[ -f "${extension_dir}_extension.yml" ]] || continue
    basename "${extension_dir}"
    return 0
  done
  echo ""
}

# The atelier preset follows from the kind of site, and the layout from its
# shape: flat pages sit in a docked sidebar, sectioned pages get a navbar over
# one sidebar. An extension is always a flat software site, so it never needs
# either flag. Any other site must name both: the script never prompts, so a
# missing flag stops it with the values.
resolve_site() {
  if [[ "${PROFILE}" == "extension" ]]; then
    if [[ -n "${KIND}" && "${KIND}" != "software" ]]; then
      log_info "Ignoring --kind ${KIND}: an extension always uses the terminal preset."
    fi
    if [[ -n "${SHAPE}" && "${SHAPE}" != "flat" ]]; then
      log_info "Ignoring --shape ${SHAPE}: an extension always uses the flat shape."
    fi
    KIND="software"
    SHAPE="flat"
  else
    if [[ -z "${KIND}" ]]; then
      log_error "The generic profile needs --kind software|teaching|other."
      exit 1
    fi
    if [[ -z "${SHAPE}" ]]; then
      log_error "The generic profile needs --shape flat|sectioned."
      exit 1
    fi
  fi

  case "${KIND}" in
  software) PRESET="terminal" ;;
  teaching) PRESET="quarto" ;;
  other) PRESET="default" ;;
  esac
  case "${SHAPE}" in
  flat) LAYOUT="sidebar" ;;
  sectioned) LAYOUT="navbar" ;;
  esac
  log_info "Kind: ${KIND} (preset: ${PRESET})"
  log_info "Shape: ${SHAPE} (layout: ${LAYOUT})"
}

resolve_settings() {
  EXTENSION_NAME="$(detect_extension_name)"

  if [[ -z "${PROFILE}" ]]; then
    if [[ -n "${EXTENSION_NAME}" ]]; then
      PROFILE="extension"
    else
      PROFILE="generic"
    fi
    log_info "Profile: ${PROFILE} (detected)"
  else
    log_info "Profile: ${PROFILE}"
  fi

  resolve_site

  if [[ "${PROFILE}" == "extension" && -z "${EXTENSION_NAME}" ]]; then
    # The pages name the extension they document, and sync-extension.sh copies
    # it out of _extensions/. With nothing there the repository name stands in,
    # which reads plausibly and is wrong, so say so rather than leaving it to
    # the render.
    log_warning "No extension under ${TARGET_PATH}/_extensions/; the pages fall back to the repository name."
  fi

  if [[ -z "${REPO_SLUG}" ]]; then
    # `|| true` covers the whole pipeline: `git remote get-url` exits 2 when
    # there is no origin, and under `pipefail` that would kill the script here,
    # before the error below could say what to pass instead.
    REPO_SLUG="$(git -C "${TARGET_PATH}" remote get-url origin 2>/dev/null |
      sed -n 's|.*github\.com[:/]\(.*\)|\1|p' | sed 's|\.git$||' || true)"
  fi
  if [[ -z "${REPO_SLUG}" && "${KEEP_PLACEHOLDERS}" == false ]]; then
    log_error "No --repo given and no origin remote; the site needs owner/name for its links and social card."
    exit 1
  fi

  REPO_OWNER="${REPO_SLUG%%/*}"
  REPO_NAME="${REPO_SLUG##*/}"

  [[ -n "${SITE_TITLE}" ]] || SITE_TITLE="$(to_title "${REPO_NAME}")"
  [[ -n "${SITE_URL}" ]] || SITE_URL="$(default_site_url "${REPO_OWNER}" "${REPO_NAME}")"
  [[ -n "${AUTHOR_URL}" ]] || AUTHOR_URL="${QUARTO_DOCS_AUTHOR_URL:-https://github.com/${REPO_OWNER:-%%github_org%%}}"
  [[ -n "${AUTHOR}" ]] || AUTHOR="$(git config user.name 2>/dev/null || echo "Anonymous")"

  if [[ -z "${SITE_DESCRIPTION}" && "${KEEP_PLACEHOLDERS}" == false ]]; then
    # Left visible rather than invented: this string is the site's own
    # description tag and its Open Graph description, and a plausible-sounding
    # placeholder would be published as though it were true.
    SITE_DESCRIPTION="AGENT GUIDELINES: replace this with one sentence describing this project."
    local placeholder_files="_quarto.yml"
    [[ "${PROFILE}" == "extension" ]] && placeholder_files="_quarto.yml and site.webmanifest"
    log_warning "No --description given; replace the placeholder in ${placeholder_files}."
  fi
}

# The same rule as card_is_committed in _scripts/pre-render.sh: a card that Git
# does not ignore is committed.
# A committed card is used from a file: the one passed, or for an extension the
# one named after the repository in the social cards collection. A repository
# whose docs/ already holds a card that Git does not ignore keeps it, so a
# --force re-run does not turn it back into a cache.
resolve_social_card() {
  local card_rel="assets/social/og-image.png"
  local existing="${TARGET_PATH}/docs/${card_rel}"

  if [[ -n "${SOCIAL_CARD}" ]]; then
    if [[ ! -f "${SOCIAL_CARD}" ]]; then
      log_error "No such social card: ${SOCIAL_CARD}"
      exit 1
    fi
    SOCIAL_CARD="$(cd "$(dirname "${SOCIAL_CARD}")" && pwd)/$(basename "${SOCIAL_CARD}")"
    if [[ "$(od -An -tx1 -N8 "${SOCIAL_CARD}" | tr -d ' \n')" != "${PNG_SIGNATURE}" ]]; then
      log_error "The social card is not a PNG file: ${SOCIAL_CARD}"
      exit 1
    fi
  elif [[ "${PROFILE}" == "extension" && -n "${REPO_NAME}" ]]; then
    local default_card="${QUARTO_DOCS_SOCIAL_CARDS_DIR:-}/${REPO_NAME}.png"
    [[ -n "${QUARTO_DOCS_SOCIAL_CARDS_DIR:-}" && -f "${default_card}" ]] && SOCIAL_CARD="${default_card}"
  fi

  if [[ -n "${SOCIAL_CARD}" ]]; then
    CARD_COMMITTED=true
    log_info "Social card: ${SOCIAL_CARD}"
  elif [[ -f "${existing}" ]] &&
    ! git -C "${TARGET_PATH}/docs" check-ignore -q "${card_rel}" 2>/dev/null; then
    CARD_COMMITTED=true
    log_info "Keeping the committed social card in docs/${card_rel}."
  fi
}

# =============================================================================
# Scaffolding
# =============================================================================

copy_tree() {
  local docs_dir="${TARGET_PATH}/docs"

  log_info "Copying the website into ${docs_dir}..."
  if [[ "${DRY_RUN}" == true ]]; then
    log_dry_run "cp -R ${ASSETS_DIR}/common/. ${docs_dir}/"
    log_dry_run "cp -R ${ATELIER_DIR} ${docs_dir}/_extensions/mcanouil/atelier"
    log_dry_run "cp -R ${ASSETS_DIR}/profiles/${PROFILE}/. ${docs_dir}/"
    if [[ "${SHAPE}" == "sectioned" ]]; then
      log_dry_run "cp -R ${ASSETS_DIR}/shapes/sectioned/. ${docs_dir}/"
    fi
    log_dry_run "cat ${ASSETS_DIR}/chrome/${LAYOUT}.yml ${ASSETS_DIR}/brand/${PROFILE}.yml > ${docs_dir}/_quarto.yml"
    return 0
  fi

  mkdir -p "${docs_dir}"
  # Everything shared, then the profile over it: a profile ships its own
  # .gitignore and _extensions/README.md rather than the script editing one.
  cp -R "${ASSETS_DIR}/common/." "${docs_dir}/"
  copy_atelier "${docs_dir}"
  cp -R "${ASSETS_DIR}/profiles/${PROFILE}/." "${docs_dir}/"
  if [[ "${SHAPE}" == "sectioned" ]]; then
    cp -R "${ASSETS_DIR}/shapes/sectioned/." "${docs_dir}/"
  fi

  # _quarto.yml is assembled from the layout and the profile's brand file, which
  # vary independently: two layouts and two profiles would otherwise be four
  # files to keep in step.
  {
    cat "${ASSETS_DIR}/chrome/${LAYOUT}.yml"
    printf '\n'
    cat "${ASSETS_DIR}/brand/${PROFILE}.yml"
  } >"${docs_dir}/_quarto.yml"

  chmod +x "${docs_dir}"/_scripts/*.sh

  log_info "Website dependencies copied from the skill, atelier included."
}

# The atelier extension is the one that ships beside this skill, so a scaffolded
# site starts on the version that the skill was released with. It is copied
# without dot files, which hold a checkout's caches and not the extension, and
# it is stamped with its source so that the extensions updater keeps it current.
copy_atelier() {
  local docs_dir="$1"
  local target="${docs_dir}/_extensions/mcanouil/atelier"
  if [[ ! -f "${ATELIER_DIR}/_extension.yml" ]]; then
    log_error "No atelier extension at ${ATELIER_DIR}; this skill must stay inside the quarto-atelier repository."
    exit 1
  fi
  mkdir -p "${target}"
  cp -R "${ATELIER_DIR}/." "${target}/"
  find "${target}" -name '.*' ! -name . -prune -exec rm -rf {} +

  local version
  version="$(sed -n 's/^version: *//p' "${target}/_extension.yml" | sed -n 1p)"
  if [[ -z "${version}" ]]; then
    log_error "No version in ${ATELIER_DIR}/_extension.yml."
    exit 1
  fi
  {
    printf 'source: mcanouil/quarto-atelier@%s\n' "${version}"
    printf 'source-type: github\n'
  } >>"${target}/_extension.yml"
}

# The card is committed, so the profile's .gitignore must stop ignoring it:
# the comment and the entry that pre-render.sh's cache needs are removed.
install_social_card() {
  [[ "${CARD_COMMITTED}" == true ]] || return 0

  local docs_dir="${TARGET_PATH}/docs"
  log_info "Committing the social card: docs/assets/social/og-image.png is no longer ignored."
  if [[ "${DRY_RUN}" == true ]]; then
    log_dry_run "remove the og-image.png entry from ${docs_dir}/.gitignore"
    [[ -n "${SOCIAL_CARD}" ]] && log_dry_run "cp ${SOCIAL_CARD} ${docs_dir}/assets/social/og-image.png"
    return 0
  fi

  if [[ -n "${SOCIAL_CARD}" ]]; then
    mkdir -p "${docs_dir}/assets/social"
    cp "${SOCIAL_CARD}" "${docs_dir}/assets/social/og-image.png"
  fi
  sed -e '/^# Cached by _scripts\/pre-render.sh/,/^\/assets\/social\/og-image.png$/d' \
    "${docs_dir}/.gitignore" | cat -s >"${docs_dir}/.gitignore.tmp"
  mv "${docs_dir}/.gitignore.tmp" "${docs_dir}/.gitignore"
}

# The preset is a Sass default, which atelier reads from the brand file.
write_brand() {
  local brand_file="${TARGET_PATH}/docs/_brand.yml"

  log_info "Writing _brand.yml (atelier preset: ${PRESET})..."
  if [[ -f "${brand_file}" ]]; then
    log_warning "Overwriting the existing docs/_brand.yml; colours added by hand are lost."
  fi
  if [[ "${DRY_RUN}" == true ]]; then
    log_dry_run "write ${brand_file}"
    return 0
  fi

  cat >"${brand_file}" <<BRAND
defaults:
  bootstrap:
    defaults:
      atelier-preset: ${PRESET}
BRAND
}

handle_preview() {
  local preview="${TARGET_PATH}/docs/preview.qmd"
  [[ -f "${preview}" || "${DRY_RUN}" == true ]] || return 0

  if [[ -z "${PREVIEW_FORMAT}" ]]; then
    # preview.qmd is rendered by the format the repository contributes, so it
    # only belongs to a repository that contributes one.
    dry_run_exec rm -f "${preview}"
    return 0
  fi

  log_info "Keeping preview.qmd, rendered by ${EXTENSION_NAME:-%%name%%}-${PREVIEW_FORMAT}."
}

copy_workflows() {
  [[ "${INCLUDE_WORKFLOWS}" == true ]] || return 0

  local workflows_dir="${TARGET_PATH}/.github/workflows"
  local workflow name
  log_info "Writing the Pages and extension-update workflows..."
  dry_run_exec mkdir -p "${workflows_dir}"
  for workflow in "${ASSETS_DIR}"/workflows/*.yml; do
    name="$(basename "${workflow}")"
    if [[ -f "${workflows_dir}/${name}" && "${FORCE}" == false ]]; then
      log_warning "Keeping the existing .github/workflows/${name}; pass --force to overwrite it."
      continue
    fi
    dry_run_exec cp "${workflow}" "${workflows_dir}/${name}"
  done
}

# The URL path of the site, without a trailing slash: the prefix under which
# shashin finds the site's own links.
site_base_path() {
  local path
  path="$(printf '%s' "${SITE_URL}" | sed -E 's|^[A-Za-z][A-Za-z0-9+.-]*://[^/]*||; s|/+$||')"
  printf '%s' "${path}"
}

# Fill the header placeholders of one gallery file. The full scaffold fills the
# whole of docs/ in replace_placeholders; --gallery-only fills only its own files.
fill_gallery_placeholders() {
  [[ "${KEEP_PLACEHOLDERS}" == true ]] && return 0
  sed "${SED_INPLACE[@]}" \
    -e "s|%%author%%|$(sed_escape "${AUTHOR}")|g" \
    -e "s|%%year%%|$(date +%Y)|g" \
    -e "s|%%license%%|$(sed_escape "${LICENCE}")|g" \
    "$1"
}

# The settings --gallery-only needs: the published URL and the author.
resolve_gallery_settings() {
  if [[ -z "${REPO_SLUG}" ]]; then
    REPO_SLUG="$(git -C "${TARGET_PATH}" remote get-url origin 2>/dev/null |
      sed -n 's|.*github\.com[:/]\(.*\)|\1|p' | sed 's|\.git$||' || true)"
  fi
  if [[ -z "${SITE_URL}" ]]; then
    if [[ -z "${REPO_SLUG}" ]]; then
      log_error "No --site-url or --repo given and no origin remote; the gallery needs the URL path of the site."
      exit 1
    fi
    SITE_URL="$(default_site_url "${REPO_SLUG%%/*}" "${REPO_SLUG##*/}")"
  fi
  [[ -n "${AUTHOR}" ]] || AUTHOR="$(git config user.name 2>/dev/null || echo "Anonymous")"
}

# Write a gallery file from a template, with an optional slot and its value.
# A file that exists is kept when keep_always is true, as for the manifest whose
# shots are written by hand, or with --gallery-only.
write_gallery_file() {
  local template="$1" target="$2" keep_always="$3" slot="${4:-}" value="${5:-}"
  if [[ -e "${target}" && ("${GALLERY_ONLY}" == true || "${keep_always}" == true) ]]; then
    log_warning "Keeping the existing ${target#"${TARGET_PATH}"/}."
    return 0
  fi
  if [[ -n "${slot}" ]]; then
    sed "s|${slot}|$(sed_escape "${value}")|" "${template}" >"${target}"
  else
    cp "${template}" "${target}"
  fi
  [[ "${target}" == *.sh ]] && chmod +x "${target}"
  [[ "${GALLERY_ONLY}" == true ]] && fill_gallery_placeholders "${target}"
  return 0
}

write_gallery() {
  [[ "${INCLUDE_GALLERY}" == true ]] || return 0

  local docs_dir="${TARGET_PATH}/docs"
  local pin base_path file SHASHIN_DIR
  SHASHIN_DIR="$(shashin_skill_dir)"
  for file in scripts/pin scripts/shashin.yml.tmpl scripts/capture.sh.tmpl \
    scripts/render-samples.sh.tmpl scripts/samples-quarto.yml.tmpl \
    scripts/samples-gitignore.tmpl; do
    if [[ ! -f "${SHASHIN_DIR}/${file}" ]]; then
      log_error "Missing ${SHASHIN_DIR}/${file}: the shashin plugin is incomplete or too old."
      exit 1
    fi
  done
  pin="$(tr -d '[:space:]' <"${SHASHIN_DIR}/scripts/pin")"
  if [[ -z "${pin}" ]]; then
    log_error "The shashin pin is empty: ${SHASHIN_DIR}/scripts/pin"
    exit 1
  fi
  base_path="$(site_base_path)"

  log_info "Writing the shashin manifest, the capture and sample render scripts, and the samples project (shashin ${pin})..."
  if [[ "${DRY_RUN}" == true ]]; then
    log_dry_run "write ${docs_dir}/shashin.yml with base-path ${base_path}"
    log_dry_run "write ${docs_dir}/_scripts/capture.sh with pin ${pin}"
    log_dry_run "write ${docs_dir}/_scripts/render-samples.sh"
    log_dry_run "write ${docs_dir}/_samples/_quarto.yml and ${docs_dir}/_samples/.gitignore"
    log_dry_run "mkdir -p ${docs_dir}/assets/gallery"
    return 0
  fi

  mkdir -p "${docs_dir}/_scripts" "${docs_dir}/_samples" "${docs_dir}/assets/gallery"
  write_gallery_file "${SHASHIN_DIR}/scripts/shashin.yml.tmpl" "${docs_dir}/shashin.yml" true '@BASE_PATH@' "${base_path}"
  write_gallery_file "${SHASHIN_DIR}/scripts/capture.sh.tmpl" "${docs_dir}/_scripts/capture.sh" false '@PIN@' "${pin}"
  write_gallery_file "${SHASHIN_DIR}/scripts/render-samples.sh.tmpl" "${docs_dir}/_scripts/render-samples.sh" false
  write_gallery_file "${SHASHIN_DIR}/scripts/samples-quarto.yml.tmpl" "${docs_dir}/_samples/_quarto.yml" true
  write_gallery_file "${SHASHIN_DIR}/scripts/samples-gitignore.tmpl" "${docs_dir}/_samples/.gitignore" false
  touch "${docs_dir}/assets/gallery/.gitkeep"
}

# The alt text of the social card. Only this script knows whether a card was
# committed, so it is resolved in every mode, including --keep-placeholders. In
# that mode the repository is still unknown, so the GitHub text keeps its own
# placeholders for the caller to fill.
card_alt_text() {
  if [[ "${CARD_COMMITTED}" == true ]]; then
    printf 'AGENT GUIDELINES: describe the card in docs/assets/social/og-image.png for a screen reader.'
    return 0
  fi
  local slug="${REPO_SLUG}"
  [[ "${KEEP_PLACEHOLDERS}" == true ]] && slug='%%github_org%%/%%repo%%'
  printf "GitHub's repository card for %s: the repository name and its one-line description beside the owner's avatar, over the contributor, issue, star, and fork counts." "${slug}"
}

# The sentence above the card in _quarto.yml, which says where the file comes
# from. Resolved in every mode for the same reason as the alt text.
card_source_text() {
  if [[ "${CARD_COMMITTED}" == true ]]; then
    printf 'The card is committed; see assets/social/README.md.'
    return 0
  fi
  printf "_scripts/pre-render.sh caches GitHub's card; see assets/social/README.md."
}

# Fills %%card_alt%% and %%card_source%% in _quarto.yml, the only two
# placeholders resolved in every mode.
apply_card_text() {
  local config="${TARGET_PATH}/docs/_quarto.yml"
  if [[ "${DRY_RUN}" == true ]]; then
    log_dry_run "sed: %%card_alt%% and %%card_source%% -> the card wording in ${config}"
    return 0
  fi

  local card_alt card_source
  card_alt="$(sed_escape "$(card_alt_text)")"
  card_source="$(sed_escape "$(card_source_text)")"
  sed "${SED_INPLACE[@]}" -e "s|%%card_alt%%|${card_alt}|g" \
    -e "s|%%card_source%%|${card_source}|g" "${config}"
}

# Fills %%site_url%% and %%author_url%% in _quarto.yml. Like the card text, they
# come from a flag or the environment and not from the repository, so they are
# resolved in every mode. With no repository known yet their defaults keep the
# %%github_org%% and %%repo%% placeholders for the caller to fill.
apply_urls() {
  local config="${TARGET_PATH}/docs/_quarto.yml"
  if [[ "${DRY_RUN}" == true ]]; then
    log_dry_run "sed: %%site_url%% -> ${SITE_URL}, %%author_url%% -> ${AUTHOR_URL} in ${config}"
    return 0
  fi
  sed "${SED_INPLACE[@]}" -e "s|%%site_url%%|$(sed_escape "${SITE_URL}")|g" \
    -e "s|%%author_url%%|$(sed_escape "${AUTHOR_URL}")|g" "${config}"
}

replace_placeholders() {
  apply_card_text
  apply_urls

  if [[ "${KEEP_PLACEHOLDERS}" == true ]]; then
    log_info "Leaving the %%…%% placeholders for the caller to substitute."
    return 0
  fi

  local docs_dir="${TARGET_PATH}/docs"
  log_info "Replacing placeholders (repository: ${REPO_SLUG}, author: ${AUTHOR})..."

  if [[ "${DRY_RUN}" == true ]]; then
    log_dry_run "sed: %%title%% -> ${SITE_TITLE}, %%repo%% -> ${REPO_NAME}, %%github_org%% -> ${REPO_OWNER}"
    log_dry_run "sed: %%name%% -> ${EXTENSION_NAME:-${REPO_NAME}}, %%author%% -> ${AUTHOR}"
    return 0
  fi

  local name title description author owner repo licence preview
  name="$(sed_escape "${EXTENSION_NAME:-${REPO_NAME}}")"
  title="$(sed_escape "${SITE_TITLE}")"
  description="$(sed_escape "${SITE_DESCRIPTION}")"
  author="$(sed_escape "${AUTHOR}")"
  owner="$(sed_escape "${REPO_OWNER}")"
  repo="$(sed_escape "${REPO_NAME}")"
  licence="$(sed_escape "${LICENCE}")"
  preview="$(sed_escape "${PREVIEW_FORMAT}")"

  # The substitution and the check that follows it read one list, because two
  # lists drift: a name in the first and not the second is written and never
  # verified. That is how `%%license%%` reached the shipped
  # `_scripts/sync-extension.sh` of more than thirty repositories.
  local extension find_names=() grep_includes=()
  for extension in yml yaml qmd md scss svg webmanifest sh; do
    find_names+=(-o -name "*.${extension}")
    grep_includes+=(--include="*.${extension}")
  done
  find_names=("${find_names[@]:1}")

  # The vendored extensions are pruned: they carry no placeholders, and
  # rewriting a few hundred files of somebody else's source to prove it is
  # both slow and a good way to corrupt one.
  find "${docs_dir}" -path "${docs_dir}/_extensions/mcanouil" -prune -o -type f \
    \( "${find_names[@]}" \) -exec sed "${SED_INPLACE[@]}" \
    -e "s|\"%%name%%-%%formats%%\"|${name}-${preview}|g" \
    -e "s|%%name%%|${name}|g" \
    -e "s|%%title%%|${title}|g" \
    -e "s|%%description%%|${description}|g" \
    -e "s|%%author%%|${author}|g" \
    -e "s|%%github_org%%|${owner}|g" \
    -e "s|%%repo%%|${repo}|g" \
    -e "s|%%year%%|$(date +%Y)|g" \
    -e "s|%%license%%|${licence}|g" \
    -e "s|%%formats%%|${preview}|g" \
    {} \;

  # `find -exec` reports nothing when sed rejects an expression, and the exit
  # status of the last file is all that survives, so a substitution that never
  # happened would otherwise reach the reader as a page full of %%name%%.
  local unresolved
  unresolved="$(grep -rl '%%[a-z_]*%%' "${docs_dir}" \
    "${grep_includes[@]}" 2>/dev/null |
    grep -v "_extensions/mcanouil" || true)"
  if [[ -n "${unresolved}" ]]; then
    log_error "Placeholders survived substitution in:"
    while IFS= read -r file; do
      printf '  %s\n' "${file}" >&2
    done <<<"${unresolved}"
    exit 1
  fi
}

report() {
  local docs_dir="${TARGET_PATH}/docs"
  log_success "Documentation website scaffolded in ${docs_dir}"
  echo
  echo "Next:"
  echo "  1. Write the pages, following the AGENT GUIDELINES comments in each, then delete them."
  if [[ "${PROFILE}" == "extension" ]]; then
    echo "  2. ./docs/_scripts/sync-extension.sh   # before every local render"
    echo "  3. quarto preview docs"
  else
    echo "  2. quarto preview docs"
  fi
  if [[ "${INCLUDE_GALLERY}" == true ]]; then
    echo "  Gallery: write the samples in docs/_samples, add the shots to docs/shashin.yml, run docs/_scripts/capture.sh, then commit docs/assets/gallery"
  fi
  echo
  echo "  grep -rn 'AGENT GUIDELINES' ${docs_dir}   # nothing should be left when the pages are done"
  echo "  grep -rn '<!--' ${docs_dir} --include='*.qmd' --exclude-dir=_extensions   # remove every HTML comment once its page is done"
}

main() {
  parse_arguments "$@"
  validate_options
  validate_target
  if [[ "${GALLERY_ONLY}" == true ]]; then
    resolve_gallery_settings
    write_gallery
    if [[ "${DRY_RUN}" == true ]]; then
      log_info "Dry run: no gallery file was written."
    else
      log_success "Gallery files written in ${TARGET_PATH}/docs"
    fi
    return 0
  fi
  resolve_settings
  resolve_social_card
  copy_tree
  install_social_card
  write_brand
  handle_preview
  copy_workflows
  write_gallery
  replace_placeholders
  report
}

main "$@"
