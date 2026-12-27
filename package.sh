# package.sh: builds and tests one package; if a test fails, the same names run on the commit before
. "$(dirname "$0")/lib.sh"; ulimit -c 0 || true; tree "$COMMIT"; modules packages/Loom third-party/widget-sandbox submodules/tlottie submodules/libprisma
cd $ROOT; tar -xzf e.tgz; rm e.tgz; rm -rf $T/submodules/telegram-ios; mv ios $T/submodules/telegram-ios; mkdir -p h logs; [ ! -f h.tgz ] || { tar -xzf h.tgz; rm h.tgz; }
if [ "$RUNNER_OS" = Windows ]; then
  { echo EXPORTS; sed -nE 's/^(Nothing|size_t|const char) \*?(call_engine_[a-z_]+)\(.*/\2/p' $CI/calls.c; } > h/calls.def; (cd h; clang -shared "$NCI/calls.c" -o call_engine.dll -Wl,-def:calls.def -Wl,-implib:call_engine.lib)
  export PATH="$H:$PATH" CLIENT_NATIVE_LIBRARY=$NE/native/target/release; F=(--scratch-path 'D:\b' --build-system native -Xcxx -D_ALLOW_COMPILER_AND_STL_VERSION_MISMATCH -debug-info-format none --no-color-diagnostics)
else clang -shared -fPIC $CI/calls.c -o h/libcall_engine.so -Wl,-soname,libcall_engine.so; export LIBRARY_PATH=$H LD_LIBRARY_PATH=$H; F=(--scratch-path $ROOT/b -debug-info-format none -Xswiftc -gnone -Xlinker -L$H -Xlinker -lfreetype -Xlinker -lfontconfig --no-color-diagnostics); fi
export TELEGRAM_ENGINE=$NE LOOM_HOST_LIBRARY=$NH CLIENT_CALLS_LIBRARY=$NH; L=$ROOT/logs
build() { local s=$SECONDS c=0; (cd $T/packages/$PACKAGE; swift build "${F[@]}" --build-tests) > $L/$1-build.log 2>&1 || c=$?; say "$WORK $PACKAGE $RUNNER_OS $1: build $([ $c = 0 ] && echo passed || echo "FAILED ($c)") in $((SECONDS - s)) s"
  [ $c = 0 ] || { grep -aE 'error:|undefined|unresolved' $L/$1-build.log | sort -u | cut -c1-400 | head -40; tail -30 $L/$1-build.log; return 1; }; }
run() { local s=$SECONDS c=0 h=$ROOT/home-$1 go=(swift test "${F[@]}" --skip-build); [ -z "$2" ] || go+=(--filter "$2")
  if [ "$RUNNER_OS" = Linux ]; then mkdir -p $h; go=(env HOME=$h XDG_CONFIG_HOME=$h XDG_DATA_HOME=$h unshare -n sh -c 'ip link set lo up; exec "$@"' x "${go[@]}"); fi
  (cd $T/packages/$PACKAGE; timeout 2700 "${go[@]}") > $L/$1-test.log 2>&1 || c=$?; $PY -B "$NCI/names.py" "$1" $c $((SECONDS - s)) "${NROOT}logs"; }
build after; run after "$FILTER"
if [ -s $L/after.again ]; then say "the same names on the commit before, ${BEFORE:0:9}"; tree "$BEFORE"; modules packages/Loom; build before; run before "$(cat $L/after.again)"; $PY -B "$NCI/names.py" compare 0 0 "${NROOT}logs"
else [ -e $L/after.good ]; fi
