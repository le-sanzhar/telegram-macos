# key.sh: the names under which the engine and the window library are kept
. "$(dirname "$0")/lib.sh"; tree "$COMMIT"; cd $T
pin=$(git ls-remote https://github.com/TelegramMessenger/Telegram-iOS.git refs/heads/loom-macos-pin | cut -c1-12); [ -n "$pin" ]
git ls-tree -r HEAD packages | awk '$1=="120000"{print $3}' | while read -r b; do git cat-file blob $b; echo; done | sed -n 's#^\(\.\./\)*submodules/telegram-ios/##p' | sort -u > $CI/links; wc -l < $CI/links
{ echo "engine=engine1-$RUNNER_OS-$pin-$(git rev-parse HEAD:tools/engine | cut -c1-12)-$(git hash-object $CI/links | cut -c1-12)"; echo "window=window1-$RUNNER_OS-$(git rev-parse HEAD:packages/Loom | cut -c1-16)"; } | tee -a "$GITHUB_OUTPUT"
