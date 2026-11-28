package cn.com.omnimind.baselib.privacy

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Assert.assertEquals
import org.junit.Assert.fail
import org.junit.Test
import java.io.IOException
import java.net.UnknownHostException

class PersonalAppPolicyTest {
    @Test fun personalIdentityCannotEnableUpstreamServices() {
        assertEquals("ai.kinetix.app", PersonalAppPolicy.APPLICATION_ID)
        assertFalse(PersonalAppPolicy.UPSTREAM_SERVICES_ENABLED)
    }

    @Test fun blocksVendorHostsAndRepositoryPaths() {
        listOf(
            "https://omnibot.omnimind.com.cn/api/feedback",
            "https://OMNIMIND.AI./account",
            "https://a.b.omnimind.ai/model",
            "https://github.com/omnimind-ai/OmniBot/releases",
            "https://github.com./omnimind-ai/OmniBot",
            "https://api.github.com/repos/omnimind-ai/OmniBot/releases",
            "https://raw.githubusercontent.com/omnimind-ai/OmniBot/main/README.md",
            "https://codeload.github.com/omnimind-ai/OmniBot/zip/main",
            "https://cnb.cool/o.a/OmniBotSkills",
            "https://omnimind-ai.github.io/",
            "https://omni.1775885.xyz/"
        ).forEach { url ->
            assertTrue(url, PersonalAppPolicy.isUpstreamUrl(url))
            try {
                PersonalAppPolicy.requireAllowedUrl(url)
                fail("Vendor endpoint was allowed: $url")
            } catch (_: IOException) { /* expected before any request */ }
        }
    }

    @Test fun allowsIndependentProvidersAndPersonalReleases() {
        listOf(
            "https://api.openai.com/v1/chat/completions",
            "https://huggingface.co/user/model/resolve/main/model.gguf",
            "https://github.com/argamerzz9582-debug/KinetiAi/releases",
            "https://api.github.com/repos/argamerzz9582-debug/KinetiAi/releases",
            "https://example.org/omnimind-ai/notes",
            "http://127.0.0.1:8080/v1",
            "https://omnimind.ai.example.org/"
        ).forEach { url ->
            assertFalse(url, PersonalAppPolicy.isUpstreamUrl(url))
            PersonalAppPolicy.requireAllowedUrl(url)
        }
    }

    @Test fun vendorDnsIsRejectedWithoutCallingSystemResolver() {
        try {
            PersonalAppPolicy.dns.lookup("api.omnimind.ai")
            fail("Vendor DNS lookup should fail")
        } catch (_: UnknownHostException) { /* expected */ }
    }
}
