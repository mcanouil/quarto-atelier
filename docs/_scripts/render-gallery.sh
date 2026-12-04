#!/usr/bin/env bash
#
# Gallery Render
# Renders the demo sites and the samples that the gallery screenshots show.
#
# @license MIT License
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil
#
# Usage: render-gallery.sh
#
# Reads the sources in docs/_samples/shashin.yml, writes the rendered files to
# docs/_build/gallery/, and stops when a sample and the manifest disagree.
# capture-gallery.sh runs it, then captures the screenshots with shashin.
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCS_DIR="$(dirname "${SCRIPT_DIR}")"
SAMPLES_DIR="${DOCS_DIR}/_samples"
MANIFEST="${SAMPLES_DIR}/shashin.yml"
BUILD_DIR="${DOCS_DIR}/_build/gallery"

if [[ ! -f "${MANIFEST}" ]]; then
	printf '[gallery] failed: %s does not exist\n' "${MANIFEST}" >&2
	exit 1
fi

# The sources of the shots, in manifest order.
sources=()
while IFS= read -r line; do
	sources+=("${line}")
done < <(sed -n "s/^[[:space:]]*\(-[[:space:]]*\)\{0,1\}source:[[:space:]]*[\"']\{0,1\}\([^\"']*\)[\"']\{0,1\}[[:space:]]*\$/\\2/p" "${MANIFEST}")

contains() {
	local needle="$1" item
	shift
	for item in "$@"; do
		[[ "${item}" == "${needle}" ]] && return 0
	done
	return 1
}

# The demo ids under demos/, and the sample stems under samples/, without repeats.
demo_ids=()
stems=()
for source in "${sources[@]}"; do
	case "${source}" in
	demos/*/*)
		id="${source#demos/}"
		id="${id%%/*}"
		contains "${id}" "${demo_ids[@]+"${demo_ids[@]}"}" || demo_ids+=("${id}")
		;;
	samples/*)
		stem="${source#samples/}"
		stem="${stem%.*}"
		# A deck sample writes `<stem>-slides.html`, unless `<stem>-slides.qmd` exists.
		[[ -f "${SAMPLES_DIR}/${stem}.qmd" ]] || stem="${stem%-slides}"
		contains "${stem}" "${stems[@]+"${stems[@]}"}" || stems+=("${stem}")
		;;
	esac
done

# A shot must name a sample that exists, and a sample must have a shot.
available=()
for qmd in "${SAMPLES_DIR}"/*.qmd; do
	name="$(basename "${qmd}" .qmd)"
	[[ "${name}" == _* ]] || available+=("${name}")
done
for stem in "${stems[@]+"${stems[@]}"}"; do
	if ! contains "${stem}" "${available[@]}"; then
		printf '[gallery] failed: a shot uses samples/%s, but %s/%s.qmd does not exist\n' \
			"${stem}" "${SAMPLES_DIR}" "${stem}" >&2
		exit 1
	fi
done
orphans=()
for name in "${available[@]}"; do
	contains "${name}" "${stems[@]+"${stems[@]}"}" || orphans+=("${name}.qmd")
done
if [[ ${#orphans[@]} -gt 0 ]]; then
	printf '[gallery] failed: no shot uses %s in %s. Add a shot to shashin.yml, or remove the sample.\n' \
		"${orphans[*]}" "${SAMPLES_DIR}" >&2
	exit 1
fi

rm -rf "${BUILD_DIR}"
mkdir -p "${BUILD_DIR}"

if [[ ${#demo_ids[@]} -gt 0 ]]; then
	"${SCRIPT_DIR}/build-demos.sh" "${BUILD_DIR}" "${demo_ids[@]}"
fi

# The samples render in a copy of docs/_samples/, with a copy of the extension
# in _extensions/local/, because Quarto does not follow symlinks to extensions.
# The outputs stay next to the copied sources, so their relative paths hold.
if [[ ${#stems[@]} -gt 0 ]]; then
	work="${BUILD_DIR}/samples"
	cp -R "${SAMPLES_DIR}" "${work}"
	"${SCRIPT_DIR}/sync-extension.sh" "${work}/_extensions/local" >/dev/null || {
		printf '[gallery] failed: sync-extension.sh could not copy the extension\n' >&2
		exit 1
	}
	for stem in "${stems[@]}"; do
		printf '[samples] Rendering %s.qmd\n' "${stem}"
		if ! log="$(cd "${work}" && quarto render "${stem}.qmd" 2>&1)"; then
			printf '%s\n' "${log}" >&2
			printf '[gallery] failed: quarto render %s.qmd in a copy of %s\n' \
				"${stem}" "${SAMPLES_DIR}" >&2
			exit 1
		fi
	done
fi

# Every source of the manifest must exist now.
for source in "${sources[@]}"; do
	if [[ ! -f "${BUILD_DIR}/${source}" ]]; then
		printf '[gallery] failed: the render did not produce %s. Check the source in %s.\n' \
			"${source}" "${MANIFEST}" >&2
		exit 1
	fi
done
printf '[gallery] Rendered %d sources into %s\n' "${#sources[@]}" "${BUILD_DIR}"
