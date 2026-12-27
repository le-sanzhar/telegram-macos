# hostwin.sh: sourced by package.sh for TelegramHost on Windows. The same tests in the same order on both commits, on one machine. The work film-base starts with the commit before, so that the order of the sides can be told from the change.
# One test ends the whole program on both commits, so the set also runs without it: only then the tests behind it start.
STOPS=testAChatOpensInAWindowOfItsOwnWhereTheHostShowsMoreThanOne
ALONE="(testAGIFIsSentAsAFilmWhereTheSystemCanMakeOne|testAPluginSeesNoSecretChatNoHiddenChatAndNothingInTheHiddenSpace|testPluginsOfTheLastAccountEndWithIt|testPluginsPauseBehindAPasscodeInLockdownModeAndInTheHiddenSpace|testTheScreenButtonOfACallOpensOneWindowThatFollowsTheCall|testClosingTheFullScreenWindowOfAVideoGivesTheVideoBackToTheViewer|$STOPS)"
one=after two=before; [ "$WORK" != film-base ] || { one=before; two=after; }
side() { run $1-whole "$FILTER"; run $1-rest1 "$FILTER" $STOPS; run $1-rest2 "$FILTER" $STOPS; run $1-alone "$ALONE"; }
build $one || exit 1; side $one
SECOND=$two; older "the other commit"; side $two
$PY -B "$NCI/hostwin.py" "${NROOT}logs"
