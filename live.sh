# live.sh: sourced by package.sh for the work film-live. The whole program (the native build system of SwiftPM stops at once with --product, and the build of the tests links the program too), with the helper that reads films when f.tgz brings FFmpeg for it, then live.py with the real mouse of the server.
s=$SECONDS; P=$T/packages/TelegramHost
(cd $P; swift build "${F[@]}" --build-tests) > $L/app-build.log 2>&1 || { say "Telegram: build FAILED"; grep -aE 'error:|undefined|unresolved' $L/app-build.log | sort -u | cut -c1-400 | head -40; tail -40 $L/app-build.log; exit 1; }
O=$(cd $P; swift build "${F[@]}" --show-bin-path); say "Telegram ${COMMIT:0:9}: built in $((SECONDS - s)) s"; (cd $P; $PY -B "$NCI/beside.py" "${NROOT}t" "$O"); s=$SECONDS; export LIVE_FILM=0
# the helper is a program of its own, so it takes the crates of the app from their own library and not from the window
if [ -f $ROOT/f.tgz ]; then LIVE_FILM=1; tar -xzf $ROOT/f.tgz -C $T; for one in MediaDecodeService MediaDecodeStandbyService; do
    G=(--scratch-path 'D:\m' --build-system native --configuration release --manifest-cache none -Xcxx -D_ALLOW_COMPILER_AND_STL_VERSION_MISMATCH -debug-info-format none --no-color-diagnostics)
    (cd $T/packages/MediaDecodeXPC; unset TELEGRAM_ENGINE LOOM_HOST_LIBRARY CLIENT_CALLS_LIBRARY; export TELEGRAM_RUST_STANDALONE=1; swift build "${G[@]}" --product $one && cp "$(cygpath -u "$(swift build "${G[@]}" --show-bin-path)")/$one.exe" "$(cygpath -u "$O")/") > $L/$one.log 2>&1 && say "$one: built" || { LIVE_FILM=0; say "**$one is not built**"; grep -aE 'error:|undefined|unresolved' $L/$one.log | sort -u | cut -c1-400 | head -20; tail -20 $L/$one.log; }; done
  say "the helpers took $((SECONDS - s)) s"; fi
(cd $P; $PY -B -c "import sys; from pathlib import Path; import build; build.copy_swift_runtime(Path(sys.argv[1]))" "$O") || say "the Swift libraries are only on PATH"
ls -la "$(cygpath -u "$O")" | grep -E '\.(exe|dll)$'; code=0; timeout 600 $PY -B "$NCI/live.py" "$O" "$NCI/seed" "${NROOT}logs/live" || code=$?; exit $code
