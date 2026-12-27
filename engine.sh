# engine.sh: the staged engine, its library, the Rust of the app and the files of telegram-ios that the packages link to
. "$(dirname "$0")/lib.sh"; cd $T; s=$SECONDS; rm -rf submodules/telegram-ios
again git clone -q --filter=blob:none --single-branch --branch loom-macos-pin https://github.com/TelegramMessenger/Telegram-iOS.git submodules/telegram-ios
again git -C submodules/telegram-ios submodule update -q --init -- third-party/mtproto-engine
$PY -B tools/engine/stage.py $NE; say "$RUNNER_OS: engine staged in $((SECONDS - s)) s"; rm -rf $E/cache; s=$SECONDS
cd $E; cargo build -q --release --locked --manifest-path native/Cargo.toml; ls -la native/target/release | grep -E '\.(a|so|lib|dll)$'; rm -rf native/target/release/{deps,build,incremental,.fingerprint}; say "$RUNNER_OS: engine library in $((SECONDS - s)) s"
mkdir -p $ROOT/ios; cd $T/submodules/telegram-ios; [ ! -s $CI/links ] || tar -c -T $CI/links | tar -x -C $ROOT/ios
# since 83dd0ecd6 the packages call the Rust of the app and leave it to the window library; one shared library of the same crates stands in for it, as on the Mac
s=$SECONDS; mkdir -p $ROOT/r; cd $T; modules packages/Loom; cd rust; again rustc --version; O=$T/rust/target/release; R=(cargo rustc -q --manifest-path app/Cargo.toml --package telegram-rust --lib --crate-type cdylib --release --locked --offline)
if [ "$RUNNER_OS" = Windows ]; then "${R[@]}"; cp $O/telegram_rust.dll $O/telegram_rust.dll.lib $ROOT/r/
else "${R[@]}" -- -C link-arg=-Wl,-soname,libloom_bridge.so; cp $O/libtelegram_rust.so $ROOT/r/libloom_bridge.so; nm -D --defined-only $ROOT/r/libloom_bridge.so | grep -cE ' T (telegram|loom)_'; fi
say "$RUNNER_OS: Rust of the app in $((SECONDS - s)) s"
cd $ROOT; tar -czf e.tgz e ios r; ls -la e.tgz
