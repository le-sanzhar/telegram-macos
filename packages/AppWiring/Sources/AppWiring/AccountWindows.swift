import FeatureScreensUI
import InAppSettings
import InputDataUI
import LoomSignalBridge
import Postbox
import SwiftSignalKit
import TelegramContext
import TelegramCore

public protocol AccountPage: AnyObject {
    associatedtype Context: AppAccountContext
    var context: Context { get }
    var ready: Signal<Bool, NoError> { get }
    func hide(_ isHidden: Bool)
    func close()
}

public final class AccountWindows<Page: AccountPage> {
    private final class Entry {
        let page: Page, subscriptions = DisposableSet()
        init(_ page: Page) { self.page = page }
        deinit { subscriptions.dispose() }
    }

    private unowned let shared: AppShared
    private let make: (Account, AccountContextInitialData, ChatListFolders) -> Page?, changed: () -> Void
    private var windows: [Entry] = [] { didSet { changed() } }

    public init(_ shared: AppShared, make: @escaping (Account, AccountContextInitialData, ChatListFolders) -> Page?, changed: @escaping () -> Void) {
        (self.shared, self.make, self.changed) = (shared, make, changed)
    }

    public var pages: [Page] { windows.map(\.page) }
    public func context(for id: AccountRecordId) -> Page.Context? { pages.first { $0.context.account.id == id }?.context }
    public func hide(_ isHidden: Bool) { pages.forEach { $0.hide(isHidden) } }

    public func show(_ id: AccountRecordId) -> Bool {
        guard let window = context(for: id)?.window else { return false }
        window.makeKeyAndOrderFront(nil)
        window.deminiaturize(nil)
        return true
    }

    public func open(_ account: Account) {
        let engine = TelegramEngine(account: account), initialData = account.postbox.transaction { AccountContextInitialData.read($0, peerId: account.peerId) }
        let data = combineLatest(queue: .mainQueue(), initialData, chatListFilterPreferences(engine: engine), engine.accountData.simBindState()) |> take(1)
        _ = data.start(next: { [weak self] initialData, folders, state in
            guard let self, !shared.lock.deferUntilUnlock({ [weak self] in self?.open(account) }), !show(account.id) else { return }
            guard state?.restricted != true, let page = make(account, initialData, folders) else { return shared.switchToAccount(id: account.id, action: nil) }
            add(page, account.id)
        })
    }

    private func add(_ page: Page, _ id: AccountRecordId) {
        let entry = Entry(page)
        windows.append(entry)
        page.context.window.closeInterceptor = { [weak self] in
            self?.close(id)
            return true
        }
        entry.subscriptions.add((page.ready |> deliverOnMainQueue).start(next: { [weak self] _ in _ = self?.show(id) }))
        entry.subscriptions.add((page.context.isUnavailable |> deliverOnMainQueue).start(next: { [weak self] _ in self?.close(id) }))
    }

    public func close(_ id: AccountRecordId) {
        guard let index = windows.firstIndex(where: { $0.page.context.account.id == id }) else { return }
        let entry = windows.remove(at: index), window = entry.page.context.window
        entry.subscriptions.dispose()
        window.closeInterceptor = nil
        LoomPopovers.closeAll(in: window)
        LoomModals.closeAll(in: window)
        window.orderOut(nil)
        entry.page.close()
    }
}
