# told.py <LoomPluginsWiring.swift>: three printed lines in the loading of the plugins of an account; what it does stays the same
import sys
text = open(sys.argv[1], encoding="utf-8").read()
for old, new in (("        metadataQueue.async { [weak context] in\n            let prepared = Result {\n", "        print(\"CHECK plugins asked\", Date())\n        metadataQueue.async { [weak context] in\n            print(\"CHECK plugins read\", Date())\n            let prepared = Result {\n"),
                 ("                } catch {\n                    Logger.shared.log(\"LoomPlugins\", \"Loom plugins could not be loaded", "                } catch {\n                    print(\"CHECK plugins failed\", error)\n                    Logger.shared.log(\"LoomPlugins\", \"Loom plugins could not be loaded")):
    if text.count(old) != 1: raise SystemExit("LoomPluginsWiring.swift is not as expected")
    text = text.replace(old, new)
open(sys.argv[1], "w", encoding="utf-8").write(text)
