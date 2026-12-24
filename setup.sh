#!/usr/bin/env bash
set -euo pipefail
here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [[ "$(uname -m)" != x86_64 ]]; then
  echo 'This setup needs x86-64 Linux for the AtCoder target.' >&2
  exit 1
fi
if ! command -v apt-get >/dev/null || ! command -v sudo >/dev/null; then
  echo 'This setup supports Ubuntu/Debian under WSL. Use an apt-based distribution.' >&2
  exit 1
fi
if [[ "$(id -u)" == 0 ]]; then
  echo 'Run setup with your normal WSL user, not root.' >&2
  exit 1
fi
printf 'Building Spinel inside WSL as %s\n' "$(id -un)"
cat /etc/os-release | grep -E '^(NAME|VERSION_ID)=' || true
getconf GNU_LIBC_VERSION || true
sudo -v
sudo apt-get update
sudo apt-get install -y build-essential binutils git curl ca-certificates ruby ruby-dev pkg-config zlib1g-dev libffi-dev libssl-dev libsqlite3-dev
home="$HOME/.local/share/spinel-submit"
repo="$home/spinel"
mkdir -p -- "$home"
if [[ ! -e "$repo" ]]; then
  # The revision used when testing this version of the packaging tool.
  git init "$repo"
  git -C "$repo" remote add origin https://github.com/matz/spinel.git
  git -C "$repo" fetch --depth 1 origin 98d39ab55875251a7104eefb69f51c7a2c468a5c
  git -C "$repo" checkout --detach FETCH_HEAD
elif [[ ! -d "$repo/.git" ]]; then
  echo "Cannot use an existing non-repository path: $repo" >&2
  exit 1
else
  origin="$(git -C "$repo" remote get-url origin)"
  if [[ "$origin" != https://github.com/matz/spinel.git ]]; then
    echo "Unexpected existing repository origin: $origin" >&2
    exit 1
  fi
  echo 'Reusing existing Spinel checkout (not automatically updating it).'
fi
cd "$repo"
git rev-parse HEAD
make deps
# make deps downloads C sources, but the build also needs the Ruby Prism gem.
prism_version="$(awk '$1 == "PRISM_VERSION" && $2 == "?=" {print $3; exit}' Makefile)"
if [[ -z "$prism_version" ]]; then
  echo 'Cannot determine the required Prism version from the Makefile.' >&2
  exit 1
fi
if ! ruby -e 'gem "prism", ARGV.fetch(0); require "prism"' "$prism_version"; then
  gem install prism -v "$prism_version" --user-install --no-document
fi
ruby -rprism -e 'puts "Prism gem #{Prism::VERSION}"'
jobs="$(nproc)"
if (( jobs > 4 )); then jobs=4; fi
make -j"$jobs"
spinel="$repo/bin/spinel"
if [[ ! -x "$spinel" && -x "$repo/spinel" ]]; then spinel="$repo/spinel"; fi
"$spinel" --version

# Verify compile -> pack -> run using a small Ruby program before installation.
tmp="$(mktemp -d -t spinel-submit-test-XXXXXXXX)"
trap 'rm -rf -- "$tmp"' EXIT
printf 'n = gets.to_i\nputs n * n\n' > "$tmp/smoke.rb"
SPINEL_BIN="$spinel" ruby "$here/spinel_submit_ver2.rb" "$tmp/smoke.rb"
actual="$(printf '7\n' | ruby "$tmp/smoke_sub.rb")"
if [[ "$actual" != 49 ]]; then
  echo "Smoke test failed: expected 49, got $actual" >&2
  exit 1
fi
echo 'Local Spinel smoke test passed.'
target=/usr/local/bin/spinel-submit
if [[ -e "$target" ]] && ! grep -Eq '^# spinel-submit generator ver[12]$' "$target"; then
  echo "Refusing to replace an unrelated existing executable: $target" >&2
  exit 1
fi
sudo install -m 0755 "$here/spinel_submit_ver2.rb" "$target"
"$target" --doctor
echo 'Setup complete. Return to CMD and use sp.cmd SOURCE.rb.'
