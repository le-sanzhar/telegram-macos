# route.py <sources> <name>...: switches off single places that start the look at the shown notifications, or prints which of them does ("trace")
import sys
from pathlib import Path
root = Path(sys.argv[1]) / "packages/FeatureScreensUI"
core, server = root / "Sources/NotificationsCore/DeliveredNotifications.swift", root / "Tests/NotificationsCoreTests/UpdatesServer.swift"
look = "clearRead(accountId: id, postbox: postbox)"
edits = {
    "new": [(core, "start(next: { $0.map(\\.message.id).forEach(follow) })", "start(next: { _ in })")],
    "shown": [(core, "$0[\"reaction\"] != nil }\n", "$0[\"reaction\"] != nil && $0[\"accountId\"] == nil }\n")],
    "unread": [(core, ".totalInGroup(Namespaces.PeerGroup.archive)])]).start(next: { _ in " + look + " })", ".totalInGroup(Namespaces.PeerGroup.archive)])]).start(next: { _ in })")],
    "deleted": [(core, "deletedMessages.start(next: { _ in " + look + " })", "deletedMessages.start(next: { _ in })")],
    "read": [(core, "appliedIncomingReadMessages.start(next: { clear($0, accountId: id) })", "appliedIncomingReadMessages.start(next: { _ in })")],
    "trace": [
        (core, ".totalInGroup(Namespaces.PeerGroup.archive)])]).start(next: { _ in ", ".totalInGroup(Namespaces.PeerGroup.archive)])]).start(next: { _ in print(\"TRACE unread\"); "),
        (core, "deletedMessages.start(next: { _ in ", "deletedMessages.start(next: { _ in print(\"TRACE deleted\"); "),
        (core, "appliedIncomingReadMessages.start(next: { clear(", "appliedIncomingReadMessages.start(next: { print(\"TRACE read\"); clear("),
        (core, "reactions.set(seen.start(next: { _ in ", "print(\"TRACE follow\"); reactions.set(seen.start(next: { _ in print(\"TRACE seen\"); "),
        (core, "let read = postbox.transaction {", "print(\"TRACE look at\", notifications.count); let read = postbox.transaction {"),
        (server, "        let one = Wire.vector", "        print(\"TRACE server\", emoji == nil ? \"takes back\" : \"reacts\")\n        let one = Wire.vector"),
    ],
}
for name in sys.argv[2:]:
    for path, old, new in edits[name]:
        text = path.read_text(encoding="utf-8")
        if text.count(old) != 1: raise SystemExit(f"{name}: found {text.count(old)} times in {path.name}")
        path.write_text(text.replace(old, new), encoding="utf-8")
