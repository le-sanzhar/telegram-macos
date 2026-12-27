# key.sh: the names under which the engine with the Rust of the app and the window library are kept
. "$(dirname "$0")/lib.sh"; tree "$COMMIT"; cd $T
pin=$(git ls-remote https://github.com/TelegramMessenger/Telegram-iOS.git refs/heads/loom-macos-pin | cut -c1-12); [ -n "$pin" ]
git ls-tree -r HEAD packages | awk '$1=="120000"{print $3}' | while read -r b; do git cat-file blob $b; echo; done | sed -n 's#^\(\.\./\)*submodules/telegram-ios/##p' | sort -u > $CI/links; wc -l < $CI/links
rust=$(git rev-parse HEAD:rust | cut -c1-12)-$(git rev-parse HEAD:packages/Loom | cut -c1-12)
{ echo "engine=engine2-$RUNNER_OS-$rust-$pin-$(git rev-parse HEAD:tools/engine | cut -c1-12)-$(git hash-object $CI/links | cut -c1-12)"; echo "window=window2-$RUNNER_OS-$rust"; } | tee -a "$GITHUB_OUTPUT"
