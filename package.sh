# package.sh: builds and tests one package; if a test fails, the same names run on the commit before
. "$(dirname "$0")/lib.sh"; ulimit -c 0 || true
tree "$COMMIT"; modules packages/Loom third-party/widget-sandbox submodules/tlottie submodules/libprisma
cd $ROOT; tar -xzf e.tgz; rm e.tgz; rm -rf $T/submodules/telegram-ios; mv ios $T/submodules/telegram-ios; mkdir -p h logs; [ ! -f h.tgz ] || { tar -xzf h.tgz; rm h.tgz; }
if [ "$RUNNER_OS" = Windows ]; then
  { echo EXPORTS; sed -nE 's/^(Nothing|size_t|const char) \*?(call_engine_[a-z_]+)\(.*/\2/p' $CI/calls.c; } > h/calls.def; (cd h; clang -shared "$NCI/calls.c" -o call_engine.dll -Wl,-def:calls.def -Wl,-implib:call_engine.lib)
  export PATH="$H:$PATH" CLIENT_NATIVE_LIBRARY=$NE/native/target/release; F=(--scratch-path 'D:\b' --build-system native -Xcxx -D_ALLOW_COMPILER_AND_STL_VERSION_MISMATCH -debug-info-format none --no-color-diagnostics)
else clang -shared -fPIC $CI/calls.c -o h/libcall_engine.so -Wl,-soname,libcall_engine.so; export LIBRARY_PATH=$H LD_LIBRARY_PATH=$H; F=(--scratch-path $ROOT/b -debug-info-format none -Xswiftc -gnone -Xlinker -L$H -Xlinker -lfreetype -Xlinker -lfontconfig --no-color-diagnostics); fi
export TELEGRAM_ENGINE=$NE LOOM_HOST_LIBRARY=$NH CLIENT_CALLS_LIBRARY=$NH; L=$ROOT/logs
# The build tools of Loom name loom_bridge themselves, so the crates of the app are there for every package, on Windows in the folder where Loom looks for them. The folder is also named: the check of that library in Loom doesn't find rust/app on Windows and stops the build.
# A program has only one library in Rust: the tests take the window library where the package has it, else the crates of the app.
cp $ROOT/r/* $H/; [ "$RUNNER_OS" = Linux ] || { mkdir -p $T/rust/app/build; cp $ROOT/r/telegram_rust.dll.lib $T/rust/app/build/loom_bridge.lib; export LOOM_RUST_LIBRARY=${NROOT}t/rust/app/build; }
if [ -f $H/loom_gpui.lib ]; then F+=(-Xlinker $NH/loom_gpui.lib); elif [ -f $H/libloom_gpui.so ]; then F+=(-Xlinker -lloom_gpui)
elif [ "$RUNNER_OS" = Windows ]; then F+=(-Xlinker $NH/telegram_rust.dll.lib); else F+=(-Xlinker -lloom_bridge); fi
if [ "$RUNNER_OS" = Linux ]; then echo $H > /etc/ld.so.conf.d/checks.conf; ldconfig; ldconfig -p | grep -E 'libloom_(bridge|gpui).so'; [ -n "$(ldconfig -p | grep libloom_bridge.so)" ] || { say "$PACKAGE: the loader doesn't see the Rust of the app"; exit 1; }; fi
# the build tools run during the build, so on Windows the libraries also stand beside them
if [ "$RUNNER_OS" = Windows ]; then { O=$(cygpath -u "$(cd $T/packages/$PACKAGE; swift build "${F[@]}" --show-bin-path)") && mkdir -p "$O" && cp $H/*.dll "$O"/; } || say "$PACKAGE: the libraries are only on PATH"; fi
rust() { git -C $T rev-parse HEAD:rust HEAD:packages/Loom; }; RUST=$(rust)
# the commit before, its Rust has to be the same, because the library is built once
older() { say "$1, ${BEFORE:0:9}"; tree "$BEFORE"; modules packages/Loom; [ "$(rust)" = "$RUST" ] || { say "$PACKAGE: the Rust of the two commits differs, the commit before is not checked"; exit 1; }; build before; }
build() { local s=$SECONDS c=0; (cd $T/packages/$PACKAGE; swift build "${F[@]}" --build-tests) > $L/$1-build.log 2>&1 || c=$?; say "$WORK $PACKAGE $RUNNER_OS $1: build $([ $c = 0 ] && echo passed || echo "FAILED ($c)") in $((SECONDS - s)) s"
  [ $c = 0 ] || { grep -aE 'error:|undefined|unresolved' $L/$1-build.log | sort -u | cut -c1-400 | head -40; tail -30 $L/$1-build.log; return 1; }
  [ "$RUNNER_OS" = Windows ] || find $ROOT/b/ -type f \( -name '*.xctest' -o -name '*-test-runner' \) -perm -u+x | while read -r one; do echo "$(basename "$one"): $(readelf -d "$one" 2> /dev/null | grep -oE 'libloom_(bridge|gpui)[.]so' | sort -u | tr '\n' ' ')"; done
  [ $PACKAGE != TelegramHost ] || (cd $T/packages/$PACKAGE; $PY -B "$NCI/beside.py" "${NROOT}t" "$(swift build "${F[@]}" --show-bin-path)") || say "$PACKAGE $1: the resources are not beside the program"; }
run() { local s=$SECONDS c=0 h=$ROOT/home-$1 go=(swift test "${F[@]}" --skip-build); [ -z "$2" ] || go+=(--filter "$2")
  if [ "$RUNNER_OS" = Linux ]; then mkdir -p $h; go=(env HOME=$h XDG_CONFIG_HOME=$h XDG_DATA_HOME=$h unshare -n sh -c 'ip link set lo up; exec "$@"' x "${go[@]}"); fi
  # a run of the whole package also says which tests never started, for example after a crash
  [ -n "$2" ] || (cd $T/packages/$PACKAGE; timeout 600 swift test list "${F[@]}" --skip-build) > $L/$1-list.log 2>&1 || true
  (cd $T/packages/$PACKAGE; timeout 2700 "${go[@]}") > $L/$1-test.log 2>&1 || c=$?; $PY -B "$NCI/names.py" "$1" $c $((SECONDS - s)) "${NROOT}logs"; }
# work "broken": every patch of the folder on its own; each has to make a test fail
if [ "$WORK" = broken ]; then
  kept=0; for one in "$CI"/broken/*.patch; do n=$(basename "$one" .patch); git -C $T apply "$one"
    if build $n; then run $n "$FILTER"; [ -s $L/$n.again ] || { say "$n: NO TEST FAILED"; kept=1; }; else say "$n: DID NOT BUILD"; kept=1; fi
    git -C $T apply -R "$one"; done; [ -z "$(git -C $T status --porcelain -- packages/$PACKAGE)" ]; exit $kept
fi
# works "pair" and "crash": the same few tests 3 or 10 times on each of the two commits
if [ "$WORK" = pair ] || [ "$WORK" = crash ]; then
  n=3; [ "$WORK" = pair ] || n=10
  build after; for i in $(seq $n); do run after-$i "$FILTER"; done; older "the same names $n times on the commit before"; for i in $(seq $n); do run before-$i "$FILTER"; done
  [ "$WORK" = crash ] || exit 0
  # the commit before with a pause of 0.3 s in front of the write that the test has to wait for
  f=$T/packages/$PACKAGE/Sources/AppRecovery/CrashReportStore.swift; $PY -B "$NCI/pause.py" "$f"; git -C $T diff --stat; build before-with-pause; run before-with-pause "$FILTER"; exit 0
fi
build after || { older "the build of the commit before" || true; exit 1; }; run after "$FILTER"
if [ -s $L/after.again ]; then older "the same names on the commit before"; run before "$(cat $L/after.again)"; $PY -B "$NCI/names.py" compare 0 0 "${NROOT}logs"
else [ -e $L/after.good ]; fi
