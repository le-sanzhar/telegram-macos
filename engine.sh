# engine.sh: the staged engine, its library and the files of telegram-ios that the packages link to
. "$(dirname "$0")/lib.sh"; cd $T; s=$SECONDS; rm -rf submodules/telegram-ios
again git clone -q --filter=blob:none --single-branch --branch loom-macos-pin https://github.com/TelegramMessenger/Telegram-iOS.git submodules/telegram-ios
again git -C submodules/telegram-ios submodule update -q --init -- third-party/mtproto-engine
$PY -B tools/engine/stage.py $NE; say "$RUNNER_OS: engine staged in $((SECONDS - s)) s"; rm -rf $E/cache; s=$SECONDS
cd $E; cargo build -q --release --locked --manifest-path native/Cargo.toml; ls -la native/target/release | grep -E '\.(a|so|lib|dll)$'; rm -rf native/target/release/{deps,build,incremental,.fingerprint}; say "$RUNNER_OS: engine library in $((SECONDS - s)) s"
mkdir -p $ROOT/ios; cd $T/submodules/telegram-ios; [ ! -s $CI/links ] || tar -c -T $CI/links | tar -x -C $ROOT/ios
cd $ROOT; tar -czf e.tgz e ios; ls -la e.tgz
