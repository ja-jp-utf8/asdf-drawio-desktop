#!/usr/bin/env bash

export DEBUG=1
asdf plugin remove asdf-test-drawio-desktop || :
asdf plugin test drawio-desktop https://github.com/ja-jp-utf8/asdf-drawio-desktop \
	--asdf-tool-version latest --asdf-plugin-gitref main drawio --version
asdf plugin remove asdf-test-drawio-desktop || :
