import AppWiring
import GalleryUI

func installGalleryUIHooks() {
    var hooks = galleryHooks { link, afterComplete in
        if let link = link as? inAppLink {
            execute(inapp: link, afterComplete: afterComplete)
        }
    }
    #if DEBUG
    hooks.previewLoomFile = LoomDebugPreview.open
    #endif
    GalleryHooks.install(hooks)
}
