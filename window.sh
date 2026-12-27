# window.sh: the window library of Loom, only for the packages that link it
. "$(dirname "$0")/lib.sh"; modules packages/Loom; cd $T/packages/Loom/Devkit/gpui; s=$SECONDS; mkdir -p $H; rustup toolchain install > /dev/null
if [ "$RUNNER_OS" = Windows ]; then cargo rustc --release --locked --lib --crate-type cdylib --features capture; cp target/release/loom_gpui.dll $H/; cp target/release/loom_gpui.dll.lib $H/loom_gpui.lib
else cargo rustc --release --locked --lib --features capture --crate-type cdylib -- -C link-arg=-Wl,-soname,libloom_gpui.so; cp target/release/libloom_gpui.so $H/; fi
cd $ROOT; tar -czf h.tgz h; ls -la h.tgz; say "$RUNNER_OS: window library in $((SECONDS - s)) s"
