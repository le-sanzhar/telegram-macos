# package.sh: builds and tests one package; if a test fails, the same names run on the commit before
. "$(dirname "$0")/lib.sh"; ulimit -c 0 || true
# loom 83dd0ecd6 compares two classes in a way that only the Mac accepts, so WebAppUI and what needs it don't build on Linux; both commits get the same repair, only here
# Before 9a244bffa the tests of TelegramHost used three functions of Unix, so they didn't build on Windows on any commit. Both commits get the same three functions, only here
shims() { [ "$RUNNER_OS$PACKAGE" = WindowsTelegramHost ] || return 0; grep -rqs _putenv_s $T/packages/TelegramHost/Tests && { say "$PACKAGE: its tests build on Windows by themselves"; return 0; }; cp "$CI/windows-shims.swift" $T/packages/TelegramHost/Tests/TelegramTests/WindowsShims.swift; say "$PACKAGE: setenv, unsetenv and sleep added for Windows"; }
repair() { shims; local f=$T/packages/WebAppUI/Sources/MiniAppSecurity/MiniAppBridgeRules.swift; [ "$RUNNER_OS" = Linux ] && grep -qs 'miniAppBoolClass !== miniAppNumClass' $f || return 0
  sed -i 's/miniAppBoolClass !== miniAppNumClass/ObjectIdentifier(miniAppBoolClass) != ObjectIdentifier(miniAppNumClass)/; s/type(of: n) === miniAppBoolClass/ObjectIdentifier(type(of: n)) == ObjectIdentifier(miniAppBoolClass)/' $f; say "$PACKAGE: MiniAppBridgeRules.swift of loom repaired for Linux"; }
tree "$COMMIT"; repair; modules packages/Loom third-party/widget-sandbox submodules/tlottie submodules/libprisma
cd $ROOT; tar -xzf e.tgz; rm e.tgz; rm -rf $T/submodules/telegram-ios; mv ios $T/submodules/telegram-ios; mkdir -p h logs; [ ! -f h.tgz ] || { tar -xzf h.tgz; rm h.tgz; }
if [ "$RUNNER_OS" = Windows ]; then
  { echo EXPORTS; sed -nE 's/^(Nothing|size_t|const char) \*?(call_engine_[a-z_]+)\(.*/\2/p' $CI/calls.c; } > h/calls.def; (cd h; clang -shared "$NCI/calls.c" -o call_engine.dll -Wl,-def:calls.def -Wl,-implib:call_engine.lib)
  export PATH="$H:$PATH" CLIENT_NATIVE_LIBRARY=$NE/native/target/release; F=(--scratch-path 'D:\b' --build-system native -Xcxx -D_ALLOW_COMPILER_AND_STL_VERSION_MISMATCH -debug-info-format none --no-color-diagnostics)
else clang -shared -fPIC $CI/calls.c -o h/libcall_engine.so -Wl,-soname,libcall_engine.so; export LIBRARY_PATH=$H LD_LIBRARY_PATH=$H; F=(--scratch-path $ROOT/b -debug-info-format none -Xswiftc -gnone -Xlinker -L$H -Xlinker -lfreetype -Xlinker -lfontconfig --no-color-diagnostics); fi
export TELEGRAM_ENGINE=$NE LOOM_HOST_LIBRARY=$NH CLIENT_CALLS_LIBRARY=$NH; L=$ROOT/logs
# The build tools of Loom name loom_bridge themselves, so the crates of the app are there for every package, on Windows in the folder where Loom looks for them. The folder is also named: the check of that library in Loom doesn't find rust/app on Windows and stops the build.
# A program has only one library in Rust: the tests take the window library where the package has it, else the crates of the app.
cp $ROOT/r/* $H/; [ "$RUNNER_OS" = Linux ] || { mkdir -p $T/rust/app/build; cp $ROOT/r/telegram_rust.dll.lib $T/rust/app/build/loom_bridge.lib; export LOOM_RUST_LIBRARY=${NROOT}t/rust/app/build; }
# loom_gpui.dll takes TaskDialogIndirect from comctl32 version 6, so on Windows every program with it, the build tools too, needs the manifest and the stack that Devkit/desktop/windows/test.sh of Loom gives them
ends() { $PY -B "$NCI/ends.py" "$(cygpath -m "$1")" "${@:2}"; }
M=$NROOT't/packages/Loom/Devkit/desktop/windows/Tests.manifest'; export MSYS2_ARG_CONV_EXCL='/STACK:;/MANIFEST:;/MANIFESTINPUT:'
if [ -f $H/loom_gpui.lib ]; then F+=(-Xlinker $NH/loom_gpui.lib -Xlinker /STACK:8388608 -Xlinker /MANIFEST:EMBED -Xlinker /MANIFESTINPUT:$M); . "$CI/manifest.sh"; elif [ -f $H/libloom_gpui.so ]; then F+=(-Xlinker -lloom_gpui)
elif [ "$RUNNER_OS" = Windows ]; then F+=(-Xlinker $NH/telegram_rust.dll.lib); else F+=(-Xlinker -lloom_bridge); fi
if [ "$RUNNER_OS" = Linux ]; then echo $H > /etc/ld.so.conf.d/checks.conf; ldconfig; ldconfig -p | grep -E 'libloom_(bridge|gpui).so'; [ -n "$(ldconfig -p | grep libloom_bridge.so)" ] || { say "$PACKAGE: the loader doesn't see the Rust of the app"; exit 1; }; fi
# the build tools run during the build, so on Windows the libraries also stand beside them
beside() { [ "$RUNNER_OS" = Windows ] || return 0; { O=$(cygpath -u "$(cd $T/packages/$PACKAGE; swift build "${F[@]}" --show-bin-path)") && mkdir -p "$O" && cp $H/*.dll "$O"/; } || say "$PACKAGE: the libraries are only on PATH"; }; beside
# a build tool that Windows stops leaves no words in the log: the whole log, then every tool by hand with its exit code
tools() { echo "::group::the whole build log, $1"; cut -c1-2000 $L/$1-build.log; echo '::endgroup::'; echo "::group::the same build, verbose"; (cd $T/packages/$PACKAGE; swift build "${F[@]}" --build-tests -v) 2>&1 | cut -c1-3000 | tail -400; echo '::endgroup::'
  find /d/b -name '*-tool.exe' | while read -r one; do say "$PACKAGE $1: $(basename "$one") by hand ends with $(ends "$one" 'D:/tool-out')"; done; }
rust() { git -C $T rev-parse HEAD:rust HEAD:packages/Loom; }; RUST=$(rust)
# the commit before, with the same repair; its Rust has to be the same, because the library is built once
# On Windows it is built in an empty folder: a file of the change that is gone now would stop it
older() { [ "$COMMIT" != "$BEFORE" ] || { say "$PACKAGE: this is the commit before itself"; exit 1; }; say "$1, ${BEFORE:0:9}"; [ "$RUNNER_OS" != Windows ] || rm -rf /d/b; tree "$BEFORE"; repair; modules packages/Loom; [ "$(rust)" = "$RUST" ] || { say "$PACKAGE: the Rust of the two commits differs, the commit before is not checked"; exit 1; }; beside; build ${SECOND:-before}; }
build() { local s=$SECONDS c=0; (cd $T/packages/$PACKAGE; swift build "${F[@]}" --build-tests) > $L/$1-build.log 2>&1 || c=$?; say "$WORK $PACKAGE $RUNNER_OS $1: build $([ $c = 0 ] && echo passed || echo "FAILED ($c)") in $((SECONDS - s)) s"
  [ $c = 0 ] || { grep -aE 'error:|undefined|unresolved' $L/$1-build.log | sort -u | cut -c1-400 | head -40; tail -30 $L/$1-build.log; [ "$RUNNER_OS" != Windows ] || tools $1; return 1; }
  [ "$RUNNER_OS" = Windows ] || find $ROOT/b/ -type f \( -name '*.xctest' -o -name '*-test-runner' \) -perm -u+x | while read -r one; do echo "$(basename "$one"): $(readelf -d "$one" 2> /dev/null | grep -oE 'libloom_(bridge|gpui)[.]so' | sort -u | tr '\n' ' ')"; done
  [ $PACKAGE != TelegramHost ] || (cd $T/packages/$PACKAGE; $PY -B "$NCI/beside.py" "${NROOT}t" "$(swift build "${F[@]}" --show-bin-path)") || say "$PACKAGE $1: the resources are not beside the program"; }
run() { local s=$SECONDS c=0 h=$ROOT/home-$1 go=(swift test "${F[@]}" --skip-build); [ -z "$2" ] || go+=(--filter "$2"); [ -z "$3" ] || go+=(--skip "$3")
  if [ "$RUNNER_OS" = Linux ]; then mkdir -p $h; go=(env HOME=$h XDG_CONFIG_HOME=$h XDG_DATA_HOME=$h unshare -n sh -c 'ip link set lo up; exec "$@"' x "${go[@]}"); fi
  (cd $T/packages/$PACKAGE; timeout 2700 "${go[@]}") > $L/$1-test.log 2>&1 || c=$?; $PY -B "$NCI/names.py" "$1" $c $((SECONDS - s)) "${NROOT}logs"; }
if [ "$PACKAGE" = InputTextView ] && [ "$RUNNER_OS" = Windows ]; then . "$CI/field.sh"; exit; fi
if [ "$WORK" = secret-chat ]; then . "$CI/alone.sh"; exit; fi
if [ "$WORK" = film-live ]; then . "$CI/live.sh"; exit; fi
if [ "$PACKAGE" = TelegramHost ] && [ "$RUNNER_OS" = Windows ]; then . "$CI/hostwin.sh"; exit; fi
if [ "${WORK%-*}" = gallery ]; then . "$CI/whole.sh"; exit; fi
# PART: one part of the long series in series.sh, with its own job
if [ -n "$PART" ]; then . "$CI/series.sh"; exit; fi
build after || { older "the build of the commit before" || true; exit 1; }; run after "$FILTER"
# a test without an end may be a log torn by another output: the same name three times by itself, after the change
[ ! -s $L/after.stopped ] || for i in 1 2 3; do run after-by-itself-$i "$(cat $L/after.stopped)"; done
if [ -s $L/after.again ]; then older "the same names on the commit before"; run before "$(cat $L/after.again)"; $PY -B "$NCI/names.py" compare 0 0 "${NROOT}logs"
else [ -e $L/after.good ]; fi
