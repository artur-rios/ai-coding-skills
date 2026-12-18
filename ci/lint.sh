#!/usr/bin/env bash
# The `lint` check: markdownlint-cli2 over every Markdown file (its rules and globs are in .markdownlint-cli2.jsonc),
# codespell over the repository (.codespellrc), then each skill's front matter (ci/skill-front-matter.py: `name` is
# the skill's folder, `description` is set). yggdrasil.yml runs it from the repository's root in the pinned Node image
# (Debian: it also has the Python 3 codespell and the front matter check run on), so it runs the same on your own
# machine:
#   docker run --rm -v "$PWD:/src" -w /src <yggdrasil.yml's lint image> ci/lint.sh
#
# Every tool is pinned. markdownlint-cli2 is run with npx at its exact npm version. codespell's and PyYAML's source
# archives are fetched from PyPI, checked against their pinned sha256, and their pure-Python packages put on
# PYTHONPATH (the image has Python but no pip; PyYAML's pure-Python parser needs no compiling). Renovate follows the
# versions (the comments above them), not the checksums: when it moves one, copy that sdist's sha256 from its PyPI
# page (https://pypi.org/project/codespell/#files, https://pypi.org/project/PyYAML/#files) into this file by hand.
set -euo pipefail

# The repository's root, wherever this is run from.
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# renovate: datasource=npm depName=markdownlint-cli2
MARKDOWNLINT_CLI2_VERSION=0.24.2
# renovate: datasource=pypi depName=codespell
CODESPELL_VERSION=2.4.3
CODESPELL_SHA256=cbe085e331227b37bb86ef8bddd08dc768c704ee9a07ca869852c093fa2793e2
# renovate: datasource=pypi depName=PyYAML
PYYAML_VERSION=6.0.3
PYYAML_SHA256=d76623373421df22fb4cf8817020cbb7ef15c725b9d5e45f17e189bfc384190f

tools=$(mktemp -d)
trap 'rm -rf "$tools"' EXIT

# Fetches a source archive into $tools and checks it against its pinned sha256: fetch <name> <url> <sha256>.
fetch() {
  curl --fail --silent --show-error --location --retry 3 -o "$tools/$1" "$2"
  if ! echo "$3  $tools/$1" | sha256sum --check --strict --status; then
    echo "ci/lint.sh: $1 does not match its pinned checksum" >&2
    exit 1
  fi
  tar -xzf "$tools/$1" -C "$tools" --no-same-owner
}

echo "== markdownlint-cli2 $MARKDOWNLINT_CLI2_VERSION"
export npm_config_update_notifier=false
npx --yes "markdownlint-cli2@$MARKDOWNLINT_CLI2_VERSION"

echo "== codespell $CODESPELL_VERSION"
fetch codespell.tar.gz \
  "https://files.pythonhosted.org/packages/source/c/codespell/codespell-$CODESPELL_VERSION.tar.gz" "$CODESPELL_SHA256"
PYTHONPATH="$tools/codespell-$CODESPELL_VERSION" PYTHONDONTWRITEBYTECODE=1 python3 -m codespell_lib

echo "== skills' front matter (PyYAML $PYYAML_VERSION)"
fetch pyyaml.tar.gz \
  "https://files.pythonhosted.org/packages/source/p/pyyaml/pyyaml-$PYYAML_VERSION.tar.gz" "$PYYAML_SHA256"
PYTHONPATH="$tools/pyyaml-$PYYAML_VERSION/lib" PYTHONDONTWRITEBYTECODE=1 python3 ci/skill-front-matter.py
