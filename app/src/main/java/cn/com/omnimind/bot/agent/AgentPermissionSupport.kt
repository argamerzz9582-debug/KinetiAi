package cn.com.omnimind.bot.agent

/**
 * Maps human-readable permission names from tool handlers to the stable ids
 * consumed by the chat authorization UI.
 */
internal fun resolveAgentPermissionIds(missing: List<String>): List<String> {
    val aliases = mapOf(
        "Accessibility Permission" to "accessibility",
        "Android GUI Accessibility permission" to "accessibility",
        "Accessibility" to "accessibility",
        "Accessibility Permission" to "accessibility",
        "Overlay Permission" to "overlay",
        "Overlay" to "overlay",
        "Overlay Permission" to "overlay",
        "Installed Apps Access" to "installed_apps",
        "Installed Apps Access" to "installed_apps",
        "Installed Apps Permission" to "installed_apps",
        "Shizuku Permission" to "shizuku",
        "Shizuku Permission" to "shizuku",
        "Built-in workspace" to "workspace_storage",
        "Built-in workspace" to "workspace_storage",
        "Public Storage Access" to "public_storage",
        "Public Storage Access" to "public_storage",
    )
    return missing.mapNotNull { aliases[it.trim()] }.distinct()
}
