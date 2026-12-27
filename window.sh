# window.sh: the window library of Loom with the Rust of the app inside, made as packages/TelegramHost/build.py makes it; only for the packages that link it
. "$(dirname "$0")/lib.sh"; cd $T; modules packages/Loom; cp packages/Loom/Devkit/gpui/Cargo.lock rust/window/Cargo.lock; W=${NROOT}t/rust/window/Cargo.toml; O=${NROOT}t/packages/Loom/Devkit/gpui/target
cd packages/Loom/Devkit/gpui; s=$SECONDS; mkdir -p $H; again rustc --version; again cargo metadata --format-version 1 --manifest-path $W > /dev/null; R=(cargo rustc --locked --release --lib --manifest-path $W --target-dir $O)
if [ "$RUNNER_OS" = Windows ]; then "${R[@]}"; cp $O/release/loom_gpui.dll $H/; cp $O/release/loom_gpui.dll.lib $H/loom_gpui.lib
else "${R[@]}" -- -C link-arg=-Wl,-soname,libloom_gpui.so; cp $O/release/libloom_gpui.so $H/; fi
cd $ROOT; tar -czf h.tgz h; ls -la h.tgz; say "$RUNNER_OS: window library in $((SECONDS - s)) s"
