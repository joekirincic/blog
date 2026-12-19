#!/usr/bin/env bash
# Netlify build: install a pinned Quarto release and render the site into docs/.
#
# Netlify's build image has no R or Python, so nothing can be executed there.
# Every post with code chunks must have its results committed under _freeze/
# (render or preview it locally first, then commit the _freeze/ changes).
#
# Which posts appear is decided by the Quarto profile. netlify.toml sets
# QUARTO_PROFILE=drafts for every deploy except production, which makes
# `draft: true` posts visible there (see _quarto-drafts.yml).
set -euo pipefail

# Keep this in step with the Quarto version you render with locally.
QUARTO_VERSION="${QUARTO_VERSION:-1.11.9}"

case "$(uname -m)" in
  aarch64 | arm64) arch="arm64" ;;
  *) arch="amd64" ;;
esac

quarto_dir="$(mktemp -d)"
url="https://github.com/quarto-dev/quarto-cli/releases/download/v${QUARTO_VERSION}/quarto-${QUARTO_VERSION}-linux-${arch}.tar.gz"

echo "Installing Quarto ${QUARTO_VERSION} (linux-${arch})"
curl -fsSL "$url" | tar -xz -C "$quarto_dir" --strip-components 1

echo "Rendering with Quarto $("$quarto_dir/bin/quarto" --version), profile: ${QUARTO_PROFILE:-default}"
"$quarto_dir/bin/quarto" render
