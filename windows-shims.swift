import WinSDK

@discardableResult func setenv(_ name: String, _ value: String, _ overwrite: Int32) -> Int32 { _putenv_s(name, value) }
@discardableResult func unsetenv(_ name: String) -> Int32 { _putenv_s(name, "") }
@discardableResult func sleep(_ seconds: UInt32) -> UInt32 { Sleep(seconds * 1000); return 0 }
