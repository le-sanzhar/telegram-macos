# alone.sh: sourced by package.sh for the work secret-chat. Which earlier test makes the test of the hidden and secret chats in AccountMediaTests fail; only the commit of loom, no code of ours. The test also prints how many messages it was given, nothing else is changed.
TEST=testAPluginSeesNoSecretChatNoHiddenChatAndNothingInTheHiddenSpace MODEL=testAModelInAChatShowsItsPictureAndOpens
FIRST='testACallFromAHiddenChatIsBusyAndOpensNothing testAClickOpensTheBotAndRequestsTheSendWindow testAClickSaysThatTheBotIsNotThere testADownloadStoppedElsewhereEndsTheWaitForAPhotoOfAChatAndForAnAvatar testAFileThatWaitsToBeSentIsNotFiledUnderItsChat testAFilmIsReadAgainAfterItsCopyWasRemoved testAFolderIsSentAsAZipOfItsFiles testAFolderThatIsBeingPackedIsNotStartedAgainByTheNextRead testAGIFIsSentAsAFilmWhereTheSystemCanMakeOne testAModelStaysAFileWithoutTheHelperThatReadsIt testAPageFindsThePictureOfAPersonItOnlyNames testAPluginHearsNothingOfProtectedMessages'
$PY -B "$NCI/alone.py" print $T/packages/TelegramHost/Tests/TelegramTests/AccountMediaTests.swift
build after || exit 1
for i in 1 2 3; do run alone-$i "$TEST"; run model-$i "($MODEL|$TEST)"; done
run class AccountMediaTests; run without AccountMediaTests $MODEL
for one in $FIRST; do run pair-$one "($one|$TEST)"; done
$PY -B "$NCI/alone.py" count "${NROOT}logs"
