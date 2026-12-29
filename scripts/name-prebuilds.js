// Runs before packing. Renames prebuilds to what prebuild-install looks for:
//   prebuilds/<name without scope>-v<package version>-napi-v9-<platform>-<arch>.tar.gz
// prebuild names them before semantic-release sets the version, and puts them
// in a directory named after the scope.
const fs = require('fs');
const path = require('path');
const { name, version } = require('../package.json');

const dir = path.join(__dirname, '..', 'prebuilds');
const files = fs.existsSync(dir) ? fs.readdirSync(dir, { recursive: true }) : [];
for (const file of files) {
  const target = /-(napi-v\d+-[^/\\]+\.tar\.gz)$/.exec(file)?.[1];
  if (target) {
    fs.renameSync(path.join(dir, file), path.join(dir, `${path.basename(name)}-v${version}-${target}`));
  }
}
