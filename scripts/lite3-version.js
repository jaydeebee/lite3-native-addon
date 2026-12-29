// Prints the bundled lite3 version for binding.gyp, e.g. "1.1.0-1934c2a".
// The commit is only known in a git checkout. When building from the npm
// package there is no lite3 repository, so this prints just "1.1.0".
const { execFileSync } = require('child_process');
const { readFileSync } = require('fs');
const path = require('path');

const lite3 = path.join(__dirname, '..', 'deps', 'lite3');
const git = (...args) =>
  execFileSync('git', args, { cwd: lite3, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim();

let version = /^Version:\s*(\S+)/m.exec(readFileSync(path.join(lite3, 'lite3.pc'), 'utf8'))[1];
try {
  // A non-empty prefix means git found some enclosing repository, not lite3's.
  if (git('rev-parse', '--show-prefix') === '') {
    version += `-${git('rev-parse', '--short', 'HEAD')}`;
    if (git('status', '--porcelain', '--untracked-files=no') !== '') version += '-dirty';
  }
} catch {
  // No git, or not a repository.
}
console.log(version);
