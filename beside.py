# beside.py <sources> <folder of the programs>: puts the resources of the app where its own build script puts them, for the tests that open an account.
import plistlib, sys
from pathlib import Path
root, output = Path(sys.argv[1]).resolve(), Path(sys.argv[2])
sys.path.insert(0, str(root / "packages/TelegramHost"))
import build
build.copy_data(root, "Telegram-Mac/en.lproj/*", output)
found = build.resources()
for file in found: build.place(file, output)
build.copy_plane(output)
(output / "Info.plist").write_bytes(plistlib.dumps(build.app_information(build.PACKAGE, "Debug")))
print(len(found), "resources beside the programs")
