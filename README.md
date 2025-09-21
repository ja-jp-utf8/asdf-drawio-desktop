<div align="center">

# asdf-drawio-desktop [![Build](https://github.com/ja-jp-utf8/asdf-drawio-desktop/actions/workflows/build.yml/badge.svg)](https://github.com/ja-jp-utf8/asdf-drawio-desktop/actions/workflows/build.yml) [![Lint](https://github.com/ja-jp-utf8/asdf-drawio-desktop/actions/workflows/lint.yml/badge.svg)](https://github.com/ja-jp-utf8/asdf-drawio-desktop/actions/workflows/lint.yml)

[drawio-desktop](https://github.com/jgraph/drawio-desktop/releases) plugin for the [asdf version manager](https://asdf-vm.com).

</div>

# Contents

- [Dependencies](#dependencies)
- [Install](#install)
- [License](#license)
- [Contributing](#contributing)

# Dependencies

- Commands
  - `bash`
  - `git`
  - [POSIX utilities](https://pubs.opengroup.org/onlinepubs/9699919799/idx/utilities.html).
- Libraries for debian and any downstream distros
  - libglib2.0-0
  - libnspr4
  - libnss3
  - libdbus-1-3
  - libatk1.0-0
  - libatk-bridge2.0-0
  - libcups2
  - libcairo2
  - libgtk-3-0
  - libgbm1
  - liboss4-salsa-asound2
- Environment Variables
  - `PATH` : set this environment variable in your shell config to load mise or asdf and these shims path

# Install

```shell
# Install
MANAGER="$(command -v mise asdf | awk -F/ 'NR==1{print $NF}')"
TOOL_VERSIONS="$(test -f ./.tool-versions && echo $_ || echo ~/.tool-versions)"

tee -a "${TOOL_VERSIONS}" << EOF
nodejs lts
drawio-desktop $("${MANAGER}" latest drawio-desktop)
EOF

"${MANAGER}" plugin add nodejs
"${MANAGER}" plugin add drawio-desktop # https://github.com/ja-jp-utf8/asdf-drawio-desktop.git

"${MANAGER}" install nodejs
"${MANAGER}" install drawio-desktop

# Now drawio-desktop commands are available
drawio --version 2>/dev/null
```

Check [mise](https://github.com/jdx/mise) readme for more instructions on how to
install & manage versions.

Check [asdf](https://github.com/asdf-vm/asdf) readme for more instructions on how to
install & manage versions.

# License

See [LICENSE](https://github.com/ja-jp-utf8/asdf-drawio-desktop/LICENSE) © [ja-jp-utf8](https://github.com/ja-jp-utf8/)

# Contributing

Contributions of any kind welcome! See the [contributing guide](contributing.md).

[Thanks goes to these contributors](https://github.com/ja-jp-utf8/asdf-drawio-desktop/graphs/contributors)!
