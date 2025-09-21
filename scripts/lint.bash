#!/usr/bin/env bash

set -euo pipefail

if [ -z "${*:-}" ]; then
	LINT_SHELL=1
	LINT_WORKFLOW=1
else
	for arg in "${@}"; do
		case "${arg}" in
		*"shell"*) LINT_SHELL=1 ;;
		*"workflow"*) LINT_WORKFLOW=1 ;;
		esac
	done
fi

if [ -n "${LINT_SHELL:-}" ]; then
	set -x

	shellcheck --shell=bash --external-sources \
		bin/* --source-path=template/lib/ \
		lib/* \
		scripts/*

	shfmt --language-dialect bash --diff \
		./**/*

	set +x
fi

if [ -n "${LINT_WORKFLOW:-}" ]; then
	set -x

	actionlint -color

	ghalint run && ghalint act

	zizmor .

	set +x
fi
