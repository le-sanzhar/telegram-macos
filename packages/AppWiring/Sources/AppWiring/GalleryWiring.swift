import CaptureExclusion
import GalleryUI

public func galleryHooks(executeLink: @escaping (Any, @escaping (Bool) -> Void) -> Void) -> GalleryHooks {
    var hooks = GalleryHooks(executeLink: executeLink)
    hooks.addCaptureExclusion = { context, window, view in
        guard let manager = accountCaptureExclusionManager(for: context) else { return nil }
        let token = manager.addExclusion(for: window, view: view)
        return { [weak window] in
            if let window { manager.removeExclusion(token, for: window) }
        }
    }
    hooks.reapplyCaptureExclusion = { context, window in accountCaptureExclusionManager(for: context)?.forceReapply(for: window) }
    return hooks
}
