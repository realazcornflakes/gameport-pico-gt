package app.gameport.core.patch

import app.gameport.core.patch.patches.PicoGorillaTagVulkanPatch
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class PicoGorillaTagVulkanPatchTest {
    @Test
    fun changesOnlyEnabledVulkanOptionsAndPreservesLineEndings() {
        val config = "gfx-threading-mode=3\r\nxr-vulkan-extension-fragment-density-map-enabled=1\r\n" +
            "xr-use-vulkan-offscreen-swapchain-no-main-display-buffer=1\r\nxr-request-additional-vulkan-graphics-queue=1"
        val expected = "gfx-threading-mode=3\r\nxr-vulkan-extension-fragment-density-map-enabled=0\r\n" +
            "xr-use-vulkan-offscreen-swapchain-no-main-display-buffer=0\r\nxr-request-additional-vulkan-graphics-queue=0"

        assertEquals(expected, PicoGorillaTagVulkanPatch.rewrite(config))
        assertEquals(expected, PicoGorillaTagVulkanPatch.rewrite(expected))
    }

    @Test
    fun limitsThePatchToGorillaTagOnPico() {
        val context = PatchContext(steamAppId = 1533390, steamId = 0L, personaName = "", deviceFamily = "pico")

        assertTrue(PicoGorillaTagVulkanPatch.appliesTo(context))
        assertFalse(PicoGorillaTagVulkanPatch.appliesTo(context.copy(steamAppId = 1)))
        assertFalse(PicoGorillaTagVulkanPatch.appliesTo(context.copy(deviceFamily = "meta")))
        assertFalse(PicoGorillaTagVulkanPatch.appliesTo(context.copy(isVr = false)))
    }
}
