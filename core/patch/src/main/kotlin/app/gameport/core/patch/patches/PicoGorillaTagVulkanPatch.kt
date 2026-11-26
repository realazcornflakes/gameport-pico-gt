package app.gameport.core.patch.patches

import app.gameport.core.patch.ApkPatch
import app.gameport.core.patch.PatchAssets
import app.gameport.core.patch.PatchContext
import app.gameport.core.patch.PatchSession

/** Tests a simpler Vulkan configuration for the Steam Frame build on Pico. */
object PicoGorillaTagVulkanPatch : ApkPatch {
    override val id = "pico_gorilla_tag_vulkan"
    override val recommended = true
    override val locked = false

    private const val GORILLA_TAG_APP_ID = 1533390
    private val enabledOptions = Regex(
        "(?m)^(xr-vulkan-extension-fragment-density-map-enabled|xr-request-additional-vulkan-graphics-queue|" +
            "xr-use-vulkan-offscreen-swapchain-no-main-display-buffer)=1(?=\\r?$)",
    )

    internal fun appliesTo(context: PatchContext): Boolean =
        context.steamAppId == GORILLA_TAG_APP_ID && context.deviceFamily == PicoMetadataPatch.FAMILY && context.isVr != false

    internal fun rewrite(config: String): String = enabledOptions.replace(config) { "${it.groupValues[1]}=0" }

    override fun apply(session: PatchSession, context: PatchContext, assets: PatchAssets) {
        if (!appliesTo(context)) return
        val path = UnityMultiviewViewportsPatch.BOOT_CONFIG
        val original = session.readFile(path)?.toString(Charsets.UTF_8) ?: return
        val rewritten = rewrite(original)
        if (rewritten != original) session.addFile(path, rewritten.toByteArray(Charsets.UTF_8))
    }
}
