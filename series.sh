# series.sh: sourced by package.sh when PART is given; the same tests, order and surroundings on both commits, always from an empty home and an empty /tmp. The two helpers of the plugins are built first: without them the tests of an installed plugin are skipped or fail on every commit
one() { find /tmp -mindepth 1 -delete 2> /dev/null || true; run "$1" "$2"; echo "::group::the whole log of $1"; cut -c1-1500 $L/$1-test.log; echo '::endgroup::'; }
helpers() { local h o; for h in LoomCompileService LoomAssetService; do (cd $T/packages/LoomCompilerXPC; swift build "${F[@]}" --product $h) > $L/$1-$h.log 2>&1 || { tail -30 $L/$1-$h.log; say "$1: $h did not build"; exit 1; }; done; o=$(cd $T/packages/TelegramHost; swift build "${F[@]}" --show-bin-path); say "$1: helpers $(cd $o; ls -la LoomCompileService LoomAssetService | awk '{print $NF, $5}' | tr '\n' ' ')"; }
ready() { helpers $1; build $1 || exit 1; }
first() { tree "$BEFORE"; repair; modules packages/Loom; [ "$(rust)" = "$RUST" ] || { say "$PACKAGE: the Rust of the two commits differs"; exit 1; }; }
many() { local i; for i in $(seq 1 $2); do one $1$i "$3"; done; }
told() { $PY -B "$NCI/told.py" "$T/packages/AppWiring/Sources/AppWiring/LoomPluginsWiring.swift"; }
CALL=testTheCallButtonOfAChatStartsACallAndASecondCallIsMissed HEADER=testTheHeaderOfAPluginPanelCarriesItsWindow PAGE=testThePageShowsAnInstalledPluginAndAClickRemovesIt
if [ $PART = whole ]; then
  told; ready after; one after1 "$FILTER"; one after2 "$FILTER"; one after-alone "$ALONE"
  first; told; ready before; one before1 "$FILTER"; one before2 "$FILTER"; one before-alone "$ALONE"
elif [ $PART = plugins ]; then
  ready after; many after-header 3 $HEADER; many after-pair 5 "($HEADER|$PAGE)"
  # half: the same commit with the plugin panels of the commit before; the test of their header has to fail
  P=packages/LoomPlugins/Sources/LoomPlugins/PluginPanels.swift; again get "$BEFORE"; git -C $T show FETCH_HEAD:$P > $L/panels.swift; if cmp -s $L/panels.swift $T/$P; then say "the panels of the two commits are the same"; exit 1; fi
  cp $L/panels.swift $T/$P; build half || exit 1; many half-header 3 $HEADER
elif [ $PART = calls ]; then
  ready after; many after-call 10 $CALL; first; ready before; many before-call 10 $CALL
else say "no such part: $PART"; exit 1; fi
$PY -B "$NCI/series.py" "$PART" "${NROOT}logs"
