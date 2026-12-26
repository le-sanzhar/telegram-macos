@testable import AppWiring
import Foundation
import InputDataUI
import LoomSignalBridge
import LoomUI
import PlatformServices
import Postbox
import SwiftSignalKit
import TelegramContext
@testable import TelegramCore
import XCTest

final class AccountWindowsTests: WiringTestCase {
    private final class Window: PortableWindow {
        var fronts = 0
        override func makeKeyAndOrderFront(_ sender: Any?) {
            fronts += 1
            super.makeKeyAndOrderFront(sender)
        }
    }

    private final class Page: AccountPage {
        let context: WiredAccount, chats = Promise<Bool>()
        var ready: Signal<Bool, NoError> { chats.get() }
        private(set) var isHidden = false, isClosed = false

        init(_ context: WiredAccount) { self.context = context }

        func hide(_ isHidden: Bool) { self.isHidden = isHidden }

        func close() {
            isClosed = true
            context.cleanup()
        }
    }

    private var accounts: [Account] = [], made: [Page] = [], lists: [[AccountRecordId]] = []
    private var shared: WiredShared!
    private var windows: AccountWindows<Page>!

    private func open(accounts count: Int) throws {
        for _ in 0 ..< count {
            let offline = try OfflineAccount.open(at: folder().path, in: self)
            accounts.append(offline.account)
            shared = shared ?? WiredShared(accountManager: offline.manager)
        }
        windows = AccountWindows(shared, make: { [unowned self] account, _, _ in
            let window = Window(size: CGSize(width: 800, height: 650))
            window.orderOut(nil)
            made.append(Page(WiredAccount(account, shared: shared, window: window, environment: environment)))
            return made.last
        }, changed: { [unowned self] in lists.append(windows.pages.map(\.context.account.id)) })
    }

    override func tearDown() {
        accounts.forEach { windows.close($0.id) }
        (windows, shared, made, accounts) = (nil, nil, [], [])
        super.tearDown()
    }

    private func window(_ index: Int) throws -> Window { try XCTUnwrap(made[index].context.hostWindow as? Window) }

    private func show(_ index: Int) {
        windows.open(accounts[index])
        waitUntil("The window is made") { windows.context(for: accounts[index].id) != nil }
        made.last?.chats.set(.single(true))
    }

    func testAnAccountHasOneWindowThatWaitsForItsChatsAndComesToTheFrontAgain() throws {
        try open(accounts: 2)
        windows.open(accounts[0])
        windows.open(accounts[0])
        XCTAssertFalse(windows.show(accounts[0].id))
        waitUntil("The window is made") { !made.isEmpty }
        settle()
        XCTAssertEqual(made.count, 1)
        made[0].chats.set(.single(true))
        let own = try window(0), fronts = own.fronts
        XCTAssertTrue(own.isVisible)
        windows.open(accounts[0])
        waitUntil("The window comes to the front") { own.fronts > fronts }
        XCTAssertFalse(windows.show(accounts[1].id))
        show(1)
        XCTAssertEqual(windows.pages.map(\.context.account.id), accounts.map(\.id))
        XCTAssertEqual(lists, [[accounts[0].id], accounts.map(\.id)])
        XCTAssertEqual(shared.switched, [])
    }

    func testTheWindowIsNotShownBeforeItsChatsAreReady() throws {
        try open(accounts: 1)
        windows.open(accounts[0])
        waitUntil("The window is made") { !made.isEmpty }
        settle()
        XCTAssertFalse(try window(0).isVisible)
    }

    func testAClosedWindowIsForgottenAndCanBeOpenedAgain() throws {
        try open(accounts: 2)
        show(0)
        show(1)
        let own = try window(0)
        XCTAssertTrue(LoomScreens.present(LoomScreenModal(try LoomScreenController(.source("Rect()"), environment: environment)), for: own))
        own.close()
        XCTAssertFalse(own.isVisible)
        waitUntil("The dialog closes with its window") { !LoomModals.has(in: own) }
        XCTAssertEqual(made.map(\.isClosed), [true, false])
        XCTAssertNil(windows.context(for: accounts[0].id))
        XCTAssertFalse(windows.show(accounts[0].id))
        XCTAssertEqual(lists.last, [accounts[1].id])
        show(0)
        XCTAssertEqual(made.count, 3)
        XCTAssertTrue(try window(2).isVisible)
    }

    func testAnAccountOpensInTheMainWindowWhereNoOtherCanBeMade() throws {
        try open(accounts: 1)
        windows = AccountWindows(shared, make: { _, _, _ in nil }, changed: {})
        windows.open(accounts[0])
        waitUntil("The main window takes the account") { shared.switched == [accounts[0].id] }
        XCTAssertTrue(windows.pages.isEmpty)
    }

    func testSigningOutAndAFreezeCloseOnlyTheWindowOfThatAccount() throws {
        try open(accounts: 3)
        for index in accounts.indices { show(index) }
        accounts[0].network.loggedOut?()
        waitUntil("The window of the account that signed out closes") { made[0].isClosed }
        XCTAssertEqual(made.map(\.isClosed), [true, false, false])
        freeze(accounts[1])
        waitUntil("The window of the frozen account closes") { made[1].isClosed }
        XCTAssertEqual(windows.pages.map(\.context.account.id), [accounts[2].id])
        XCTAssertFalse(try window(1).isVisible)
        windows.open(accounts[1])
        waitUntil("A frozen account opens in the main window") { shared.switched == [accounts[1].id] }
        XCTAssertEqual(made.count, 3)
    }

    private func freeze(_ account: Account) {
        _ = saveSimBindState(postbox: account.postbox, state: SimBindState(bound: true, primary: false, weak: false, untilDate: nil, required: true, restricted: true), receivedAt: 0).start()
    }

    func testTheLockHidesEveryWindowAndNoneIsMadeUntilItOpens() throws {
        try open(accounts: 3)
        show(0)
        windows.open(accounts[1])
        waitUntil("The second window is made") { made.count == 2 }
        windows.open(accounts[2])
        shared.lock.update { $0.isPasscodeLocked = true }
        windows.hide(true)
        XCTAssertTrue(made.allSatisfy(\.isHidden))
        settle()
        windows.open(accounts[2])
        settle()
        XCTAssertEqual(made.count, 2)
        shared.lock.update { $0.isPasscodeLocked = false }
        windows.hide(false)
        waitUntil("The window is made when the lock opens") { made.count == 3 }
        XCTAssertFalse(made.contains(where: \.isHidden))
    }
}
