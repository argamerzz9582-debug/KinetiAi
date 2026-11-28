package cn.com.omnimind.baselib.privacy

import okhttp3.Dns
import okhttp3.Interceptor
import java.io.IOException
import java.net.URI
import java.net.UnknownHostException

/** Product policy, not a user-selectable inference mode. Personal builds do not
 * authenticate with, report usage to, or update from the upstream vendor. */
object PersonalAppPolicy {
    const val APPLICATION_ID = "ai.kinetix.app"
    const val UPSTREAM_SERVICES_ENABLED = false

    fun isUpstreamHost(host: String): Boolean {
        val normalized = host.trimEnd('.').lowercase(java.util.Locale.ROOT)
        return normalized == "omnimind.com.cn" || normalized.endsWith(".omnimind.com.cn") ||
            normalized == "omnimind.ai" || normalized.endsWith(".omnimind.ai") ||
            normalized == "omnimind-ai.github.io" || normalized == "omni.1775885.xyz"
    }

    fun isUpstreamUrl(raw: String): Boolean {
        val uri = runCatching { URI(raw) }.getOrNull() ?: return false
        val host = uri.host?.trimEnd('.')?.lowercase(java.util.Locale.ROOT) ?: return false
        if (isUpstreamHost(host)) return true
        val path = uri.path.orEmpty().lowercase(java.util.Locale.ROOT)
        return when (host) {
            "github.com", "raw.githubusercontent.com", "codeload.github.com" ->
                path == "/omnimind-ai" || path.startsWith("/omnimind-ai/")
            "api.github.com" -> path == "/repos/omnimind-ai" || path.startsWith("/repos/omnimind-ai/")
            "cnb.cool" -> path == "/o.a" || path.startsWith("/o.a/")
            else -> false
        }
    }

    @Throws(IOException::class)
    fun requireAllowedUrl(raw: String) {
        if (isUpstreamUrl(raw)) {
            throw IOException("Upstream vendor services are disabled in this personal Kinetix build.")
        }
    }

    /** Application guard checks the initial URL; the same guard is also added
     * as a network interceptor so redirected requests are checked again. */
    val networkGuard = Interceptor { chain ->
        requireAllowedUrl(chain.request().url.toString())
        chain.proceed(chain.request())
    }

    /** Reject vendor hosts before DNS resolution or a TLS connection. */
    val dns = Dns { hostname ->
        if (isUpstreamHost(hostname)) {
            throw UnknownHostException("Upstream vendor hosts are disabled in this personal build.")
        }
        Dns.SYSTEM.lookup(hostname)
    }
}
