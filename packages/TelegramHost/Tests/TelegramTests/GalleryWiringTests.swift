import AppWiring
import ChatHistoryModel
import EncryptionProvider
import Foundation
@testable import GalleryUI
import InAppSettings
import InputDataUI
import IsolatedProcess
import LoomNavigation
import LoomSignalBridge
import LoomUI
import NetworkPrimitives
import PlatformServices
import Postbox
import SwiftSignalKit
import TelegramContext
import TelegramCore
import TelegramHelpers
import TelegramMedia
import TelegramMediaResources
@testable import TelegramStart
import XCTest

extension StartShared: SharedAudioPlayer {
    fileprivate static var player: APController?
    public func getAudioPlayer() -> APController? { Self.player }
    public func show(_ controller: APController, attachVisible: ((APController) -> Void)?) { Self.player = controller }
    public func endInlinePlayer(animated: Bool) { Self.player = nil }
}

final class GalleryWiringTests: XCTestCase {
    private final class NoServer: NetworkEngineFactory, NetworkEngine, NetworkEngineSession, NetworkEngineRequestService {
        let kind: NetworkEngineKind = .rust
        let datacenterId = 2
        var requestService: NetworkEngineRequestService { self }

        func makeEngine(context: MTContext) -> NetworkEngine { self }
        func makeSession(datacenterId: Int, role: NetworkEngineSessionRole, usageCalculationInfo: MTNetworkUsageCalculationInfo?, delegate: NetworkEngineSessionDelegate?) -> NetworkEngineSession { self }
        func setPaused(_ paused: Bool) {}
        func setOnline(_ online: Bool) {}
        func awaitLaunchLead() {}
        func addUpdateSink(_ sink: NetworkEngineUpdateSink) {}
        func stop() {}
        func add(_ request: NetworkEngineRequest) -> Disposable { EmptyDisposable }
    }

    private final class Recorder: LoomWindowSystem {
        var hidden: [CGRect?] = []
        func isOccluded(_: LoomViewWindow) -> Bool? { false }
        func visibleScreenFrame(of _: LoomViewWindow) -> CGRect? { nil }
        func setCaptureExclusion(_ rect: CGRect?, of _: LoomViewWindow) -> Bool { hidden.append(rect); return true }
        func isFullScreen(_: LoomViewWindow) -> Bool? { false }
        func titleChanged(of _: LoomViewWindow) {}
    }

    private static let folder = FileManager.default.temporaryDirectory.appendingPathComponent("gallery-wiring-" + UUID().uuidString)
    private static let programs = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
    private static let film = URL(fileURLWithPath: #filePath).appendingPathComponent("../../../../../tools/tests/video-playback/fixtures/h264.mp4").standardizedFileURL
    private static let video = TelegramMediaFile(fileId: MediaId(namespace: Namespaces.Media.LocalFile, id: 1), partialReference: nil, resource: LocalFileReferenceMediaResource(localFilePath: film.path, randomId: 1), previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "video/mp4", size: nil,
                                                 attributes: [.Video(duration: 1, size: PixelDimensions(width: 96, height: 64), flags: [], preloadSize: nil, coverTime: nil, videoCodec: nil)], alternativeRepresentations: [])
    private static let subscriptions = DisposableSet()
    private static var usual: PlatformServicing!, shared: StartShared!, logger: Logger!, account: Account?, problem = "the account is not open"

    override class func setUp() {
        usual = Platform.current
        Platform.install(Platform.headless(isolatedHelpers: ProcessIsolatedBackend(directory: programs)))
        do {
            shared = try StartAccounts.open(in: folder, usesTestServers: true, links: [], openLinks: { _ in }, warn: { _ in })
        } catch {
            problem = "\(error)"
            return
        }
        logger = .shared
        let manager = shared.accountManager
        shared.openAccounts(with: hostWithoutServer(manager))
        subscriptions.add(shared.openAccounts.signIns.start(next: { request in
            guard let account = request?.account else { return }
            _ = (account.postbox.transaction { transaction in
                transaction.setState(AuthorizedAccountState(isTestingEnvironment: true, masterDatacenterId: 2, peerId: PeerId(namespace: Namespaces.Peer.CloudUser, id: ._internalFromInt64Value(1)), state: nil, invalidatedChannels: []))
            } |> mapToSignal {
                manager.transaction { transaction in
                    transaction.updateRecord(account.id) { _ in AccountRecord(id: account.id, attributes: [.environment(AccountEnvironmentAttribute(environment: .test))], temporarySessionId: nil) }
                    transaction.setCurrentId(account.id)
                    transaction.removeAuth()
                }
            }).start()
        }))
        subscriptions.add((shared.openAccounts.states |> deliverOnMainQueue).start(next: { account = account ?? $0.primary }))
        shared.openAccounts.start()
        shared.beginNewAuth(testingEnvironment: true)
        _ = wait(60) { account != nil }
    }

    override class func tearDown() {
        subscriptions.dispose()
        if let usual { Platform.install(usual) }
        temporaryMediaFolder = NSTemporaryDirectory()
        try? FileManager.default.removeItem(at: folder)
    }

    private static func hostWithoutServer(_ manager: AccountManager<TelegramAccountManagerTypes>) -> OpenAccounts.Host {
        let encryption = ValueBoxEncryptionParameters(forceEncryptionIfNoSet: false, key: .init(data: Data(repeating: 7, count: 32))!, salt: .init(data: Data(repeating: 9, count: 16))!)
        let network = NetworkInitializationArguments(apiId: 1, apiHash: "", languagesCategory: "macos", appVersion: "TelegramTests", voipMaxLayer: 92, voipVersions: [], appData: .single(nil),
                                                     externalRequestVerificationStream: .single([:]), externalRecaptchaRequestVerification: { _, _ in .complete() }, autolockDeadine: .single(nil),
                                                     encryptionProvider: PortableEncryptionProvider(), deviceModelName: nil, useBetaFeatures: false, isICloudEnabled: false, networkEngineFactory: NoServer())
        let open = { (entry: AccountEntry) in
            accountWithId(accountManager: manager, networkArguments: network, id: entry.id, encryptionParameters: encryption, supplementary: true, isSupportUser: false, rootPath: folder.path,
                          beginWithTestingEnvironment: entry.isTesting, backupData: nil, auxiliaryMethods: telegramAccountAuxiliaryMethods)
        }
        return OpenAccounts.Host(open: open, openSignIn: open, setup: { _ in }, cleanup: { .complete() }, signsInToTest: true)
    }

    private static func wait(_ seconds: Double, until isReady: () -> Bool) -> Bool {
        let limit = Date(timeIntervalSinceNow: seconds)
        while !isReady() {
            guard Date() < limit else { return false }
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
        }
        return true
    }

    override func setUp() {
        AppHooks.install()
        ChatHistoryModelHooks.install(.placeholder)
        StartTheme.install { .standart }
    }

    private func openContext(_ window: PortableWindow = PortableWindow(size: CGSize(width: 800, height: 600))) throws -> StartContext {
        let account = try XCTUnwrap(Self.account, Self.problem)
        let context = StartContext(account, shared: Self.shared, window: window, environment: LoomUIEnvironment { LoomUIContext(theme: .light, localize: { $0 }) })
        addTeardownBlock { context.cleanup() }
        return context
    }

    private func webpage(_ picture: TelegramMediaImage, _ article: InstantPage? = nil) -> TelegramMediaWebpage {
        TelegramMediaWebpage(webpageId: MediaId(namespace: Namespaces.Media.CloudWebpage, id: 1), content: .Loaded(TelegramMediaWebpageLoadedContent(
            url: "", displayUrl: "", hash: 0, type: nil, websiteName: nil, title: nil, text: nil, embedUrl: nil, embedType: nil, embedSize: nil, duration: nil, author: nil, isMediaLargeByDefault: nil, imageIsVideoCover: false,
            image: picture, file: nil, story: nil, attributes: [], instantPage: article)))
    }

    private func picture(_ id: Int64) -> TelegramMediaImage {
        TelegramMediaImage(imageId: MediaId(namespace: Namespaces.Media.LocalImage, id: id),
                           representations: [TelegramMediaImageRepresentation(dimensions: PixelDimensions(width: 64, height: 64), resource: LocalFileMediaResource(fileId: id), progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false)],
                           immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
    }

    private func stored(_ media: Media, in context: StartContext) throws -> Message {
        let id = MessageId(peerId: context.peerId, namespace: Namespaces.Message.Cloud, id: 1)
        if let resource = (media as? TelegramMediaFile)?.resource as? LocalFileReferenceMediaResource {
            try context.account.postbox.mediaBox.storeResourceData(resource.id, data: Data(contentsOf: URL(fileURLWithPath: resource.localFilePath)), synchronous: true)
        }
        var message: Message?
        _ = (context.account.postbox.transaction { transaction -> Message? in
            _ = transaction.addMessages([StoreMessage(id: id, customStableId: nil, globallyUniqueId: nil, groupingKey: nil, threadId: nil, timestamp: 1, flags: [], tags: [], globalTags: [], localTags: [], forwardInfo: nil, authorId: nil, text: "", attributes: [], media: [media])], location: .Random)
            return transaction.getMessage(id)
        } |> deliverOnMainQueue).start(next: { message = $0 })
        XCTAssertTrue(Self.wait(10) { message != nil })
        return try XCTUnwrap(message)
    }

    func testTheGalleryShowsThePicturesOfAnArticleInTheirOrder() throws {
        let pictures = (1 ... 3).map(picture), context = try openContext(), empty = InstantPageCaption(text: .empty, credit: .empty)
        let block = { (picture: TelegramMediaImage) in InstantPageBlock.image(id: picture.imageId, caption: empty, url: nil, webpageId: nil, spoiler: false) }
        let article = InstantPage(blocks: [block(pictures[1]), .paragraph(.plain("Text")), .collage(items: [block(pictures[2]), block(pictures[0])], caption: empty)],
                                  media: Dictionary(uniqueKeysWithValues: pictures.map { ($0.imageId, EngineMedia($0)) }), isComplete: true, rtl: false, url: "", views: nil)
        try context.openGallery(.message(stored(webpage(pictures[1], article), in: context)))
        defer { closeGalleryViewer(false) }
        XCTAssertTrue(Self.wait(10) { viewer?.pager.items.count == 3 }, "\(viewer?.pager.items.count ?? 0) pages")
        XCTAssertEqual(viewer?.pager.items.dropFirst().map(\.entry.mediaId), [pictures[2].imageId, pictures[0].imageId])
    }

    func testTheMediaKeysReachTheVideoOfTheGallery() throws {
        let usual = Platform.current, keys = MemoryMediaControls(), context = try openContext()
        Platform.install(Platform.headless(isolatedHelpers: ProcessIsolatedBackend(directory: Self.programs), mediaControls: keys))
        defer { Platform.install(usual) }
        try context.openGallery(.message(stored(Self.video, in: context)))
        XCTAssertTrue(Self.wait(10) { keys.item?.state == .playing })
        XCTAssertEqual(keys.item?.kind, .video)
        XCTAssertTrue(keys.send(.togglePlayPause))
        XCTAssertTrue(Self.wait(5) { keys.item?.state == .paused })
        closeGalleryViewer(false)
        XCTAssertNil(keys.item)
    }

    func testTheGalleryKeepsAProtectedPhotoOutOfScreenRecordings() throws {
        let window = PortableWindow(size: CGSize(width: 800, height: 600)), recorder = Recorder(), page = LoomHostView(frame: window.root.bounds), photo = LoomHostView(frame: CGRect(x: 40, y: 30, width: 320, height: 240)), context = try openContext(window)
        window.system = recorder
        window.root.addSubview(page)
        page.addSubview(photo)

        let show = try XCTUnwrap(GalleryHooks.shared.addCaptureExclusion(context, window, photo))
        XCTAssertTrue(Self.wait(5) { !recorder.hidden.isEmpty })
        XCTAssertEqual(recorder.hidden.last??.size, photo.frame.size)
        page.frame.origin.x = 100
        GalleryHooks.shared.reapplyCaptureExclusion(context, window)
        XCTAssertTrue(Self.wait(5) { recorder.hidden.last??.minX == 140 })
        show()
        XCTAssertTrue(Self.wait(5) { recorder.hidden.last == .some(nil) })
    }

    func testAVideoInTheGalleryPausesTheSoundOfTheAppAndLetsItGoOn() throws {
        let context = try openContext(), player = APSingleResourceController(context: context, wrapper: APSingleWrapper(resource: LocalFileReferenceMediaResource(localFilePath: Self.film.path, randomId: 1), name: nil, performer: nil, duration: 1, id: 0), streamable: false)
        let message = try stored(Self.video, in: context), page = webpage(picture(1)), external = MGalleryExternalVideoItem(context, .instantMedia(.init(index: 0, media: page, webpage: page), nil), CGSize(width: 800, height: 600))
        StartShared.player = player
        defer { StartShared.player = nil }
        player.start()
        for sound in [APPlaybackState.Status.playing, .paused] {
            if sound == .paused { _ = player.pause() }
            XCTAssertEqual(player.state.status, sound)
            context.openGallery(.message(message))
            XCTAssertTrue(Self.wait(10) { (Platform.current.mediaControls as? MemoryMediaControls)?.item?.kind == .video })
            XCTAssertEqual(player.state.status, .paused)
            closeGalleryViewer(true)
            XCTAssertEqual(player.state.status, sound)
            closeGalleryViewer(false)
            external.appear(for: nil)
            XCTAssertEqual(player.state.status, .paused)
            external.disappear(for: nil)
            XCTAssertEqual(player.state.status, sound)
        }
    }

    func testTheGalleryShowsAPictureOfAnSVGFileAndTakesItAwayWhenItIsClosed() throws {
        try XCTSkipUnless(FileManager.default.isExecutableFile(atPath: Self.programs.appendingPathComponent("DocumentFastService").path), "needs DocumentFastService")
        let context = try openContext(), source = Self.folder.appendingPathComponent("plan.svg"), downloads = Self.folder.appendingPathComponent("downloads").path
        try Data(#"<svg xmlns="http://www.w3.org/2000/svg" width="40" height="80"><rect x="5" y="10" width="15" height="20" fill="red"/></svg>"#.utf8).write(to: source)
        try FileManager.default.createDirectory(atPath: downloads, withIntermediateDirectories: true)
        _ = updateMediaDownloadSettingsInteractively(postbox: context.account.postbox) { $0.withUpdatedDownloadFolder(downloads) }.start()
        let file = TelegramMediaFile(fileId: MediaId(namespace: Namespaces.Media.LocalFile, id: 2), partialReference: nil, resource: LocalFileReferenceMediaResource(localFilePath: source.path, randomId: 2), previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "image/svg+xml", size: nil,
                                     attributes: [.FileName(fileName: "plan.svg")], alternativeRepresentations: [])
        let pictures = { Set((try? FileManager.default.contentsOfDirectory(at: FileManager.default.temporaryDirectory, includingPropertiesForKeys: nil))?.filter { $0.pathExtension == "png" } ?? []) }, before = pictures()
        try context.openGallery(.file(file, stored(file, in: context)))
        defer { QuickLookPreview.current.hide() }
        XCTAssertTrue(Self.wait(60) { pictures() != before })
        let shown = try XCTUnwrap(pictures().subtracting(before).first)
        XCTAssertEqual(try Data(contentsOf: shown).prefix(4), Data([0x89, 0x50, 0x4E, 0x47]))
        QuickLookPreview.current.hide()
        XCTAssertTrue(Self.wait(5) { !FileManager.default.fileExists(atPath: shown.path) })
    }
}
