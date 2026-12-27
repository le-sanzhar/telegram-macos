# Shared by all steps, on Linux (as root of the pinned Swift image) and on Windows (Git Bash).
set -eo pipefail; CI=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
if [ "$RUNNER_OS" = Windows ]; then ROOT=/d; NROOT=D:/; PY=python; NCI=$(cygpath -m "$CI"); TC="$(cygpath "$LOCALAPPDATA")/Programs/Swift/Toolchains/6.4.4+NoAsserts/usr/bin"; [ ! -d "$TC" ] || export PATH="$TC:$PATH"
else ROOT=/w; NROOT=/w/; PY=python3; NCI=$CI; mkdir -p $ROOT; fi
T=$ROOT/t E=$ROOT/e H=$ROOT/h; NE=${NROOT}e NH=${NROOT}h
say() { echo "SUM $*"; echo "- $*" >> "$GITHUB_STEP_SUMMARY"; }
again() { local i; for i in 1 2 3 4; do "$@" && return; sleep $((i * 8)); done; return 1; }
get() { git -C $T fetch -q --depth 1 "https://github.com/$GITHUB_REPOSITORY.git" "$1" || git -C $T fetch -q --depth 1 https://github.com/TelegramMessenger/telegram-macos.git "$1"; }
# tree <hash>: the sources of one commit in t; the second call turns the same folder into another commit
tree() { [ -d $T/.git ] || git init -q $T; again get "$1"; git -C $T checkout -q -f FETCH_HEAD; [ "$(git -C $T rev-parse HEAD)" = "$1" ]; }
modules() { local m; for m in "$@"; do again git -C $T submodule update -q --init --depth 1 -- "$m"; done; }
