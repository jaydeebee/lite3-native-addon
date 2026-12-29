#!/usr/bin/env bash
# Packs this package as a release would, then installs it in empty projects,
# once using the prebuilt binary and once compiling from source.
set -euo pipefail
cd "$(dirname "$0")/.."

name=$(node -p "require('./package.json').name")
version=9.9.9
tmp=$(mktemp -d)
cp package.json "$tmp/package.json.orig"
trap 'cp "$tmp/package.json.orig" package.json; rm -rf "$tmp"' EXIT

# GNU strip (e.g. Homebrew binutils) produces macOS binaries that do not load.
if [ "$(uname)" = Darwin ]; then export STRIP="${STRIP:-/usr/bin/strip}"; fi

# Same order as a release: build the binary first, then set the version.
npm run prebuild
npm version "$version" --no-git-tag-version
npm pack --pack-destination "$tmp"

check() {
  local mode=$1 dir="$tmp/$1"
  mkdir "$dir"
  cd "$dir"
  echo '{"private":true}' > package.json
  npm install "$tmp"/*.tgz --foreground-scripts
  # node-gyp leaves config.gypi behind; an unpacked prebuild does not.
  local built=prebuilt
  if [ -e "node_modules/$name/build/config.gypi" ]; then built=source; fi
  if [ "$built" != "$mode" ]; then
    echo "FAIL: expected a $mode install, got $built" >&2
    return 1
  fi
  cat > check.mjs <<JS
import assert from 'node:assert';
import { createRequire } from 'node:module';
import * as esm from '$name';
const cjs = createRequire(import.meta.url)('$name');
for (const m of [esm, cjs]) {
  assert.equal(m.version(), '$version');
  assert.match(m.lite3Version(), /^\d+\.\d+\.\d+/);
  assert.deepEqual(m.decode(m.encode({ a: [1, null] })), { a: [1, null] });
}
console.log('OK: $mode install, lite3', esm.lite3Version());
JS
  node check.mjs
}

(check prebuilt)
(export npm_config_build_from_source=true; check source)
