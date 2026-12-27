# pause.py <CrashReportStore.swift>: puts a pause in front of the write of the mark in markHandled
import sys
path = sys.argv[1]; text = open(path, encoding="utf-8").read(); line = "            let handled = self.defaults.double(forKey: self.handledKey)\n            self.defaults.set("
assert text.count(line) == 1
open(path, "w", encoding="utf-8").write(text.replace(line, "            Thread.sleep(forTimeInterval: 0.3)\n" + line))
