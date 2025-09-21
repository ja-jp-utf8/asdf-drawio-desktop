#!/usr/bin/env bash

set -euo pipefail

if [ -n "${DEBUG:-}" ]; then
	set -x
	env | grep -E '^(MISE|ASDF)' || :
fi

GH_REPO="https://github.com/jgraph/drawio-desktop"
TOOL_NAME="drawio-desktop"
TOOL_TEST="drawio --version 2>/dev/null"

declare -a GITHUB_CURL_OPTS=()
if [ -n "${GITHUB_API_TOKEN:-}" ]; then
	GITHUB_CURL_OPTS=("${GITHUB_CURL_OPTS[@]:-}" -H "Authorization: token ${GITHUB_API_TOKEN}")
fi

CURRENT_SCRIPT_PATH="${BASH_SOURCE[0]}"
PLUGIN_DIR="${PLUGIN_DIR:-$(dirname "$(dirname "${CURRENT_SCRIPT_PATH}")")}"

fail() {
	echo -e "asdf-${TOOL_NAME}: $*"
	exit 1
}

sort_versions() {
	sed 'h; s/[+-]/./g; s/.p\([[:digit:]]\)/.z\1/; s/$/.z/; G; s/\n/ /' |
		LC_ALL=C sort -t. -k 1,1n -k 2,2n -k 3,3n -k 4,4n -k 5,5n | awk '{print $2}'
}

list_github_tags() {
	git ls-remote --tags --refs "${GH_REPO}" |
		grep -o 'refs/tags/.*' | cut -d/ -f3- |
		sed 's/^v//' # NOTE: You might want to adapt this sed to remove non-version strings from tags
}

list_all_versions() {
	# Change this function if drawio-desktop has other means of determining installable versions.
	list_github_tags
}

latest_stable() {
	# shellcheck disable=SC2206 # for mac
	declare -a curl_opts=(-sI ${GITHUB_CURL_OPTS[@]:-})
	declare -r original_url="${GH_REPO}/releases/latest"
	printf "original url: %s\n" "${original_url}" >&2
	declare -r redirect_url=$(curl "${curl_opts[@]}" "${original_url}" | sed -n -e "s|^location: *||p" | sed -n -e "s|\r||p")
	printf "redirect url: %s\n" "${redirect_url}" >&2
	declare version=
	if [[ "${redirect_url}" == "${GH_REPO}/releases" ]]; then
		version="$(list_all_versions | sort_versions | tail -n1)"
	else
		version="$(printf "%s\n" "${redirect_url}" | sed 's|.*/tag/v\{0,1\}||')"
	fi
	printf "%s\n" "${version}"
}

download_release() {
	declare download_version="v${1}"
	declare -r download_path="${2}"

	if [[ "${download_version}" == "vlatest" ]]; then
		download_version="v$(latest_stable)"
	fi

	echo "* Downloading ${TOOL_NAME} release ${download_version}..."
	git -c advice.detachedHead=false clone -q --recursive https://github.com/jgraph/drawio-desktop.git -b "${download_version}" "${download_path}"
}

install_version() {
	declare -r install_type="${1}"
	declare -r version="${2}"
	declare -r install_path="${3%/bin}"
	declare -r download_path="${4}"

	if [ "${install_type}" != "version" ]; then
		fail "asdf-${TOOL_NAME} supports release installs only"
	fi

	(
		rm -rf "${install_path}"
		cp -pr "${download_path}" "${install_path}"
		mkdir -p "${install_path}/bin"
		cp -p "${PLUGIN_DIR}/lib/wrapper.bash" "${install_path}/bin/drawio"

		(cd "${install_path}" && npx npm install)

		declare -r tool_cmd="$(echo "${TOOL_TEST}" | cut -d' ' -f1)"
		test -x "${install_path}/bin/${tool_cmd}" || fail "Expected $install_path/bin/$tool_cmd to be executable."

		echo "${TOOL_NAME} ${version} installation was successful!"
	) || (
		rm -rf "${install_path}"
		fail "An error occurred while installing ${TOOL_NAME} ${version}."
	)
}
