package cn.com.omnimind.bot.agent.tool.handlers

import android.content.Context
import cn.com.omnimind.baselib.i18n.AppLocaleManager
import cn.com.omnimind.baselib.util.OmniLog
import cn.com.omnimind.bot.agent.AgentCallback
import cn.com.omnimind.bot.agent.AgentTerminalDistributionText
import cn.com.omnimind.bot.agent.AgentToolExecutionHandle
import cn.com.omnimind.bot.agent.AgentWorkspaceDescriptor
import cn.com.omnimind.bot.agent.ArtifactAction
import cn.com.omnimind.bot.agent.AgentWorkspaceManager
import cn.com.omnimind.bot.agent.ToolExecutionResult
import cn.com.omnimind.bot.workspace.PublicStorageAccess
import cn.com.omnimind.bot.workspace.WorkspaceStorageAccess
import com.rk.terminal.runtime.TerminalDistribution
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.booleanOrNull
import kotlinx.serialization.json.contentOrNull
import kotlinx.serialization.json.doubleOrNull
import kotlinx.serialization.json.intOrNull
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.longOrNull

class SharedHelper(
    val context: Context,
    val json: Json,
    val terminalDistribution: TerminalDistribution.Spec = TerminalDistribution.alpine
) {
    companion object {
        const val DIRECT_TERMINAL_WORKSPACE_ID = "__direct_terminal__"
        const val PRIVILEGED_SESSION_WORKSPACE_PREFIX = "__privileged__:"
        const val PRIVILEGED_SESSION_START_ACTION = "shell.session_start"
        const val PRIVILEGED_SESSION_EXEC_ACTION = "shell.session_exec"
    }

    val isEnglishLocale: Boolean
        get() = AppLocaleManager.isEnglish(context)

    private val englishTextMap: Map<String, String> = mapOf(
        "Installed Apps Access" to "Installed Apps Access",
        "Overlay Permission" to "Overlay",
        "Shizuku Permission" to "Shizuku Permission",
        "Exact alarm permission (SCHEDULE_EXACT_ALARM)" to "Exact alarm permission (SCHEDULE_EXACT_ALARM)",
        "Notification permission (POST_NOTIFICATIONS)" to "Notification permission (POST_NOTIFICATIONS)",
        "Calendar permission (READ/WRITE_CALENDAR)" to "Calendar permission (READ/WRITE_CALENDAR)",
        "Querying installed apps" to "Querying installed apps",
        "No matching installed apps found." to "No matching installed apps found.",
        "Failed to query installed apps" to "Failed to query installed apps",
        "Browser action failed" to "Browser action failed",
        "Please provide the information required to continue." to "Please provide the information required to continue.",
        "Task canceled" to "Task cancelled",
        "Running a command in the embedded terminal environment" to "Running a command in the embedded terminal environment",
        "Running a command in the embedded terminal environment" to "Running a command in the embedded terminal environment",
        "Updating terminal output" to "Terminal output is updating",
        "Terminal command failed" to "Terminal command failed",
        "Starting embedded terminal session" to "Starting embedded terminal session",
        "Open workspace" to "Open Workspace",
        "Failed to start terminal session" to "Failed to start terminal session",
        "Sending command to terminal session" to "Sending command to terminal session",
        "The session command is still running. Read the output first to confirm its state." to
            "The session command is still running. Read the output first to confirm its state.",
        "Session command completed" to "Session command completed",
        "Session command failed" to "Session command failed",
        "Failed to execute terminal session command" to "Failed to execute terminal session command",
        "Terminal session has no output yet" to "Terminal session has no output yet",
        "Read terminal session output" to "Read terminal session output",
        "Failed to read terminal session output" to "Failed to read terminal session output",
        "Stopping terminal session" to "Stopping terminal session",
        "Missing sessionId" to "Missing sessionId",
        "Failed to stop terminal session" to "Failed to stop terminal session",
        "Failed to read file" to "Failed to read file",
        "Writing file" to "Writing file",
        "Missing content" to "Missing content",
        "Failed to write file" to "Failed to write file",
        "Editing file" to "Editing file",
        "Missing oldText" to "Missing oldText",
        "oldText was not found in the file" to "oldText was not found in the file",
        "Failed to edit file" to "Failed to edit file",
        "Open Directory" to "Open Directory",
        "Failed to list directory" to "Failed to list directory",
        "Missing query" to "Missing query",
        "No matching results found" to "No matching results found",
        "Failed to search files" to "Failed to search files",
        "Failed to inspect file info" to "Failed to inspect file info",
        "Moving file" to "Moving file",
        "Failed to move file" to "Failed to move file",
        "No matching skills found" to "No matching skills found",
        "Failed to list skills" to "Failed to list skills",
        "Missing skillId" to "Missing skillId",
        "Current environment unavailable" to "Current environment unavailable",
        "Failed to read skill" to "Failed to read skill",
        "Creating scheduled task" to "Creating scheduled task",
        "`targetKind` only supports `subagent`" to "`targetKind` only supports `subagent`",
        "Missing `subagentPrompt` for the subagent scheduled task" to
            "Missing `subagentPrompt` for the subagent scheduled task",
        "Scheduled task created" to "Scheduled task created",
        "Loading scheduled tasks" to "Loading scheduled tasks",
        "There are no scheduled tasks." to "There are no scheduled tasks.",
        "Updating scheduled task" to "Updating scheduled task",
        "Scheduled task updated" to "Scheduled task updated",
        "Deleting scheduled task" to "Deleting scheduled task",
        "Scheduled task deleted" to "Scheduled task deleted",
        "Creating reminder alarm" to "Creating reminder alarm",
        "`title` cannot be empty" to "`title` cannot be empty",
        "`triggerAt` cannot be empty" to "`triggerAt` cannot be empty",
        "Reminder alarm created" to "Reminder alarm created",
        "Loading reminder alarms" to "Loading reminder alarms",
        "There are no reminder alarms." to "There are no reminder alarms.",
        "Deleting reminder alarm" to "Deleting reminder alarm",
        "`alarmId` cannot be empty" to "`alarmId` cannot be empty",
        "Reminder alarm deleted" to "Reminder alarm deleted",
        "Requesting calendar permission" to "Requesting calendar permission",
        "Loading calendars" to "Loading calendars",
        "No calendars matched the criteria." to "No calendars matched the criteria.",
        "Creating calendar event" to "Creating calendar event",
        "`startAt` cannot be empty" to "`startAt` cannot be empty",
        "`endAt` cannot be empty" to "`endAt` cannot be empty",
        "Calendar event created" to "Calendar event created",
        "Querying calendar events" to "Querying calendar events",
        "Updating calendar event" to "Updating calendar event",
        "`eventId` cannot be empty" to "`eventId` cannot be empty",
        "Calendar event updated" to "Calendar event updated",
        "Deleting calendar event" to "Deleting calendar event",
        "Calendar event deleted" to "Calendar event deleted",
        "`action` cannot be empty" to "`action` cannot be empty",
        "Sending system play command" to "Sending system play command",
        "Preparing audio playback" to "Preparing audio playback",
        "Pausing playback" to "Pausing playback",
        "Resuming playback" to "Resuming playback",
        "Stopping playback" to "Stopping playback",
        "Seeking playback" to "Seeking playback",
        "Reading playback status" to "Reading playback status",
        "Skipping to the next track" to "Skipping to the next track",
        "Going back to the previous track" to "Going back to the previous track",
        "Running music playback control" to "Running music playback control",
        "`seek` requires `positionSeconds`" to "`seek` requires `positionSeconds`",
        "Music playback control executed" to "Music playback control executed",
        "Searching workspace memory" to "Searching workspace memory",
        "`query` cannot be empty" to "`query` cannot be empty",
        "No relevant memory hits found." to "No relevant memory hits found.",
        "Writing daily memory" to "Writing daily memory",
        "`text` cannot be empty" to "`text` cannot be empty",
        "Daily memory written" to "Daily memory written",
        "Short-term memory for today has been written." to "Short-term memory for today has been written.",
        "Writing long-term memory" to "Writing long-term memory",
        "Long-term memory written" to "Long-term memory written",
        "One long-term memory entry has been stored." to "One long-term memory entry has been stored.",
        "Rolling up daily memory" to "Rolling up daily memory",
        "Memory rollup completed" to "Memory rollup completed",
        "`tasks` cannot be empty" to "`tasks` cannot be empty",
        "A command is still running in the current session. Read its output or stop the session first." to
            "A command is still running in the current session. Read its output or stop the session first.",
        "Terminal session initialization timed out and may still be running in the background." to
            "Terminal session initialization timed out and may still be running in the background.",
        "Terminal command timed out and may still be running in the background." to
            "Terminal command timed out and may still be running in the background.",
        "Executing privileged Shizuku action" to "Executing privileged Shizuku action",
        "Starting privileged Shizuku session" to "Starting privileged Shizuku session",
        "Running privileged Shizuku command" to "Running privileged Shizuku command",
        "Privileged session does not exist or does not belong to the current workspace: " to
            "Privileged session does not exist or does not belong to the current workspace: ",
        "Privileged session started: " to "Privileged session started: ",
        "Privileged session stopped: " to "Privileged session stopped: ",
        "Privileged session has no output yet" to "Privileged session has no output yet",
        "Read privileged session output" to "Read privileged session output",
        "Failed to start privileged session" to "Failed to start privileged session",
        "Privileged command completed" to "Privileged command completed",
        "Failed to execute privileged session command" to "Failed to execute privileged session command",
        "Failed to read privileged session output" to "Failed to read privileged session output",
        "Stopping privileged session" to "Stopping privileged session",
        "Failed to stop privileged session" to "Failed to stop privileged session",
        "Shizuku action failed" to "Shizuku action failed",
        "`command` cannot be empty" to "`command` cannot be empty",
        "`terminal_execute` is missing `command`" to "`terminal_execute` is missing `command`",
        "`executionMode` only supports `termux` or `proot`" to
            "`executionMode` only supports `termux` or `proot`",
        "Missing command" to "Missing command"
    )

    suspend fun ensureRunActive() {
        currentCoroutineContext().ensureActive()
    }

    fun localized(text: String?): String {
        if (text == null) {
            return ""
        }
        if (!isEnglishLocale) {
            return AgentTerminalDistributionText.makeDistributionExplicit(
                text,
                terminalDistribution,
                english = false
            )
        }
        englishTextMap[text]?.let {
            return AgentTerminalDistributionText.makeDistributionExplicit(
                it,
                terminalDistribution,
                english = true
            )
        }

        when {
            text.startsWith("终端会话已启动：") ->
                return terminalText(
                    zhCN = "${terminalDistribution.displayName} 会话已启动：${text.removePrefix("终端会话已启动：")}",
                    enUS = "${terminalDistribution.displayName} session started: ${text.removePrefix("终端会话已启动：")}"
                )
            text.startsWith("终端会话不存在或不属于当前 workspace：") ->
                return "${terminalDistribution.displayName} session does not exist or does not belong to the current workspace: ${text.removePrefix("终端会话不存在或不属于当前 workspace：")}"
            text.startsWith("终端会话不存在或已结束：") ->
                return "${terminalDistribution.displayName} session does not exist or has already ended: ${text.removePrefix("终端会话不存在或已结束：")}"
            text.startsWith("文件不存在：") ->
                return "File does not exist: ${text.removePrefix("文件不存在：")}"
            text.startsWith("目标不是文件：") ->
                return "Target is not a file: ${text.removePrefix("目标不是文件：")}"
            text.startsWith("已读取文件：") ->
                return "Read file: ${text.removePrefix("已读取文件：")}"
            text.startsWith("已追加写入文件：") ->
                return "Appended to file: ${text.removePrefix("已追加写入文件：")}"
            text.startsWith("已写入文件：") ->
                return "Wrote file: ${text.removePrefix("已写入文件：")}"
            text.startsWith("目标文件不存在：") ->
                return "Target file does not exist: ${text.removePrefix("目标文件不存在：")}"
            text.startsWith("目录不存在：") ->
                return "Directory does not exist: ${text.removePrefix("目录不存在：")}"
            text.startsWith("路径不存在：") ->
                return "Path does not exist: ${text.removePrefix("路径不存在：")}"
            text.startsWith("已读取路径信息：") ->
                return "Read path info: ${text.removePrefix("已读取路径信息：")}"
            text.startsWith("源文件不存在：") ->
                return "Source file does not exist: ${text.removePrefix("源文件不存在：")}"
            text.startsWith("目标已存在：") ->
                return "Target already exists: ${text.removePrefix("目标已存在：")}"
            text.startsWith("已移动到：") ->
                return "Moved to: ${text.removePrefix("已移动到：")}"
            text.startsWith("未找到 skill：") ->
                return "Skill not found: ${text.removePrefix("未找到 skill：")}"
            text.startsWith("读取 SKILL.md 失败：") ->
                return "Failed to read SKILL.md: ${text.removePrefix("读取 SKILL.md 失败：")}"
            text.startsWith("已读取 skill：") ->
                return "Read skill: ${text.removePrefix("已读取 skill：")}"
            text.startsWith("终端会话不存在或不属于当前 agent：") ->
                return "${terminalDistribution.displayName} session does not exist or does not belong to the current agent: ${text.removePrefix("终端会话不存在或不属于当前 agent：")}"
            text.startsWith("终端会话不存在：") ->
                return "${terminalDistribution.displayName} session does not exist: ${text.removePrefix("终端会话不存在：")}"
            text.startsWith("不支持的 action：") ->
                return "Unsupported action: ${text.removePrefix("不支持的 action：")}"
            text.startsWith("已执行 Shizuku 动作：") ->
                return "Executed Shizuku action: ${text.removePrefix("已执行 Shizuku 动作：")}"
            text.startsWith("Shizuku 动作执行失败：") ->
                return "Shizuku action failed: ${text.removePrefix("Shizuku 动作执行失败：")}"
            text.startsWith("当前 Shizuku 后端不支持该动作：") ->
                return "This Shizuku backend does not support the action: ${text.removePrefix("当前 Shizuku 后端不支持该动作：")}"
            text.startsWith("高权限会话已启动：") ->
                return "Privileged session started: ${text.removePrefix("Privileged session started: ")}"
            text.startsWith("高权限会话不存在或不属于当前 workspace：") ->
                return "Privileged session does not exist or does not belong to the current workspace: ${text.removePrefix("Privileged session does not exist or does not belong to the current workspace: ")}"
            text.startsWith("高权限会话已结束：") ->
                return "Privileged session stopped: ${text.removePrefix("Privileged session stopped: ")}"
            text.startsWith("正在调用 ") && text.contains(" 的 ") -> {
                val remainder = text.removePrefix("正在调用 ")
                val parts = remainder.split(" 的 ", limit = 2)
                if (parts.size == 2) {
                    return "Calling ${parts[0]} / ${parts[1]}"
                }
            }
        }

        Regex("^(\\d+) 个已安装应用。$").matchEntire(text)?.let {
            return "Found ${it.groupValues[1]} installed apps."
        }
        Regex("^共找到 (\\d+) 项$").matchEntire(text)?.let {
            return "Found ${it.groupValues[1]} items."
        }
        Regex("^找到 (\\d+) 个匹配结果$").matchEntire(text)?.let {
            return "Found ${it.groupValues[1]} matching results."
        }
        Regex("^共找到 (\\d+) 个 skill$").matchEntire(text)?.let {
            return "Found ${it.groupValues[1]} skills."
        }
        Regex("^当前共有 (\\d+) 个定时任务。$").matchEntire(text)?.let {
            return "There are currently ${it.groupValues[1]} scheduled tasks."
        }
        Regex("^当前共有 (\\d+) 个提醒闹钟。$").matchEntire(text)?.let {
            return "There are currently ${it.groupValues[1]} reminder alarms."
        }
        Regex("^找到 (\\d+) 个日历。$").matchEntire(text)?.let {
            return "Found ${it.groupValues[1]} calendars."
        }
        Regex("^找到 (\\d+) 条日程。$").matchEntire(text)?.let {
            return "Found ${it.groupValues[1]} calendar events."
        }
        Regex("^命中 (\\d+) 条记忆（词法检索）。$").matchEntire(text)?.let {
            return "Found ${it.groupValues[1]} memory hits (lexical fallback)."
        }
        Regex("^命中 (\\d+) 条记忆。$").matchEntire(text)?.let {
            return "Found ${it.groupValues[1]} memory hits."
        }
        Regex("^正在分派 (\\d+) 个子任务（并发 (\\d+)）$").matchEntire(text)?.let {
            return "Dispatching ${it.groupValues[1]} subtasks (concurrency ${it.groupValues[2]})"
        }
        Regex("^SubAgent #(\\d+) 开始：(.*)$").matchEntire(text)?.let {
            return "SubAgent #${it.groupValues[1]} started: ${it.groupValues[2]}"
        }
        Regex("^SubAgent #(\\d+) 开始思考$").matchEntire(text)?.let {
            return "SubAgent #${it.groupValues[1]} started thinking"
        }
        Regex("^SubAgent #(\\d+) 思考：(.*)$").matchEntire(text)?.let {
            return "SubAgent #${it.groupValues[1]} thinking: ${it.groupValues[2]}"
        }
        Regex("^SubAgent #(\\d+) 调用工具：(.*)$").matchEntire(text)?.let {
            return "SubAgent #${it.groupValues[1]} called tool: ${it.groupValues[2]}"
        }
        Regex("^SubAgent #(\\d+) 工具进度：(.*)$").matchEntire(text)?.let {
            return "SubAgent #${it.groupValues[1]} tool progress: ${it.groupValues[2]}"
        }
        Regex("^SubAgent #(\\d+) 工具完成：(.*)$").matchEntire(text)?.let {
            return "SubAgent #${it.groupValues[1]} completed tool: ${it.groupValues[2]}"
        }
        Regex("^SubAgent #(\\d+) 输出：(.*)$").matchEntire(text)?.let {
            return "SubAgent #${it.groupValues[1]} output: ${it.groupValues[2]}"
        }
        Regex("^SubAgent #(\\d+) 得到结果：(.*)$").matchEntire(text)?.let {
            return "SubAgent #${it.groupValues[1]} result: ${it.groupValues[2]}"
        }
        Regex("^SubAgent #(\\d+) 失败：(.*)$").matchEntire(text)?.let {
            return "SubAgent #${it.groupValues[1]} failed: ${it.groupValues[2]}"
        }
        Regex("^已完成子任务：(.*)$").matchEntire(text)?.let {
            return "Completed subtask: ${it.groupValues[1]}"
        }
        Regex("^已完成 (\\d+) 个 subagent 子任务。$").matchEntire(text)?.let {
            return "Completed ${it.groupValues[1]} subagent subtasks."
        }
        return AgentTerminalDistributionText.makeDistributionExplicit(
            text,
            terminalDistribution,
            english = true
        )
    }

    fun terminalText(zhCN: String, enUS: String): String {
        val text = if (isEnglishLocale) enUS else zhCN
        return AgentTerminalDistributionText.resolve(text, terminalDistribution)
    }

    private fun localizePayloadValue(value: Any?, key: String? = null): Any? {
        return when (value) {
            is String -> if (
                key in setOf(
                    "summary",
                    "message",
                    "error",
                    "errorMessage",
                    "result",
                    "lastProgress",
                    "subagentStatusText"
                )
            ) {
                localized(value)
            } else {
                value
            }
            is Map<*, *> -> value.entries.associate { (entryKey, item) ->
                entryKey.toString() to localizePayloadValue(item, entryKey.toString())
            }
            is Iterable<*> -> value.map { localizePayloadValue(it, key) }
            else -> value
        }
    }

    fun localizeExtras(extras: Map<String, Any?>): Map<String, Any?> {
        return extras.mapValues { (key, value) -> localizePayloadValue(value, key) }
    }

    fun encodeLocalizedPayload(payload: Any?): String {
        return json.encodeToString(mapToJsonElement(localizePayloadValue(payload)))
    }

    private fun localizeMissingPermissions(missing: List<String>): List<String> {
        return if (isEnglishLocale) missing.map(::localized) else missing
    }

    suspend fun permissionRequiredResult(
        callback: AgentCallback,
        missing: List<String>
    ): ToolExecutionResult.PermissionRequired {
        val localizedMissing = localizeMissingPermissions(missing)
        callback.onPermissionRequired(localizedMissing)
        return ToolExecutionResult.PermissionRequired(localizedMissing)
    }

    fun errorResult(
        toolName: String,
        message: String?,
        fallbackMessage: String
    ): ToolExecutionResult.Error {
        return ToolExecutionResult.Error(toolName, localized(message ?: fallbackMessage))
    }

    suspend fun reportToolProgress(
        callback: AgentCallback,
        toolName: String,
        progress: String,
        extras: Map<String, Any?> = emptyMap(),
        toolHandle: AgentToolExecutionHandle? = null
    ) {
        val localizedProgress = localized(progress)
        val localizedExtras = localizeExtras(extras)
        toolHandle?.throwIfStopRequested()
        toolHandle?.recordProgress(localizedProgress, localizedExtras)
        callback.onToolCallProgress(toolName, localizedProgress, localizedExtras)
        toolHandle?.throwIfStopRequested()
        ensureRunActive()
    }

    fun firstUsefulLine(text: String): String? {
        return text.lineSequence()
            .map { it.trim() }
            .firstOrNull { it.isNotEmpty() }
            ?.let { if (it.length <= 120) it else it.take(120) + "..." }
    }

    fun jsonObjectToMap(jsonObject: JsonObject): Map<String, Any?> {
        return jsonObject.entries.associate { (key, value) ->
            key to jsonElementToAny(value)
        }
    }

    fun jsonObjectToStringMap(
        jsonObject: JsonObject,
        excludedKeys: Set<String> = emptySet()
    ): Map<String, String> {
        return jsonObject.entries
            .filterNot { (key, _) -> excludedKeys.contains(key) }
            .associate { (key, value) ->
                key to (jsonElementToAny(value)?.toString() ?: "")
            }
    }

    fun jsonElementToAny(element: JsonElement): Any? {
        return when (element) {
            is JsonNull -> null
            is JsonObject -> jsonObjectToMap(element)
            is JsonArray -> element.map { jsonElementToAny(it) }
            is JsonPrimitive -> when {
                element.isString -> element.content
                element.content == "true" || element.content == "false" -> element.content.toBooleanStrict()
                element.longOrNull != null -> element.longOrNull
                element.doubleOrNull != null -> element.doubleOrNull
                else -> element.content
            }
        }
    }

    fun mapToJsonElement(value: Any?): JsonElement {
        return when (value) {
            null -> JsonNull
            is JsonElement -> value
            is Map<*, *> -> JsonObject(
                value.entries.associate { (key, item) ->
                    key.toString() to mapToJsonElement(item)
                }
            )
            is List<*> -> JsonArray(value.map { mapToJsonElement(it) })
            is Boolean -> JsonPrimitive(value)
            is Number -> JsonPrimitive(value)
            else -> JsonPrimitive(value.toString())
        }
    }

    fun parseIntegerArray(raw: JsonArray?): List<Int> {
        if (raw == null) return emptyList()
        return raw.mapNotNull { item ->
            (item as? JsonPrimitive)?.intOrNull
        }
    }

    fun parseEnvironmentMap(raw: JsonObject?): Map<String, String> {
        return raw?.let { jsonObjectToStringMap(it) } ?: emptyMap()
    }

    fun parseConfirmedFlag(raw: JsonElement?): Boolean {
        val primitive = raw as? JsonPrimitive ?: return false
        return primitive.booleanOrNull == true ||
            primitive.contentOrNull.isTruthyFlag()
    }

    fun String?.isTruthyFlag(): Boolean {
        return this?.trim()?.lowercase() in setOf("1", "true", "yes", "confirm", "confirmed", "on")
    }

    suspend fun requireWorkspaceStorageAccess(
        callback: AgentCallback
    ): ToolExecutionResult.PermissionRequired? {
        if (WorkspaceStorageAccess.isGranted(context)) {
            return null
        }
        val missing = WorkspaceStorageAccess.requiredPermissionNames()
        return permissionRequiredResult(callback, missing)
    }

    suspend fun requirePublicStorageAccessIfNeeded(
        callback: AgentCallback,
        vararg inputPaths: String?
    ): ToolExecutionResult.PermissionRequired? {
        val needsPublicStorage = inputPaths.any { PublicStorageAccess.isPublicStorageInput(it) }
        if (!needsPublicStorage || PublicStorageAccess.isGranted()) {
            return null
        }
        val missing = PublicStorageAccess.requiredPermissionNames()
        return permissionRequiredResult(callback, missing)
    }

    suspend fun workspacePermissionResult(
        error: Exception,
        callback: AgentCallback
    ): ToolExecutionResult.PermissionRequired? {
        if (!WorkspaceStorageAccess.looksLikePermissionError(error)) {
            return null
        }
        val missing = WorkspaceStorageAccess.requiredPermissionNames()
        return permissionRequiredResult(callback, missing)
    }

    fun buildOpenDirectoryAction(
        workspaceManager: AgentWorkspaceManager,
        workspace: AgentWorkspaceDescriptor,
        directory: java.io.File,
        label: String = "Open Directory"
    ): ArtifactAction {
        val target = workspaceManager.uriForFile(directory) ?: directory.absolutePath
        return ArtifactAction(
            type = "workspace",
            label = localized(label),
            target = target,
            payload = mapOf(
                "workspaceId" to workspace.id,
                "workspacePath" to directory.absolutePath,
                "workspaceShellPath" to (workspaceManager.shellPathForAndroid(directory)
                    ?: directory.absolutePath)
            )
        )
    }
}
