package cn.com.omnimind.bot.agent.tool.handlers

import cn.com.omnimind.bot.agent.*
import cn.com.omnimind.bot.agent.AgentCallback
import cn.com.omnimind.bot.agent.AgentExecutionEnvironment
import cn.com.omnimind.bot.agent.AgentToolExecutionHandle
import cn.com.omnimind.bot.agent.AgentToolRegistry
import cn.com.omnimind.bot.agent.ToolExecutionResult
import kotlinx.coroutines.CancellationException
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.contentOrNull
import kotlinx.serialization.json.intOrNull
import kotlinx.serialization.json.jsonPrimitive
import java.time.LocalDate

class MemoryToolHandler(
    private val helper: SharedHelper
) : ToolHandler {
    override val toolNames: Set<String> = setOf(
        "memory_search", "memory_write_daily", "memory_upsert_longterm", "memory_rollup_day"
    )

    override suspend fun execute(
        toolCall: cn.com.omnimind.baselib.llm.AssistantToolCall,
        args: JsonObject,
        runtimeDescriptor: AgentToolRegistry.RuntimeToolDescriptor,
        env: AgentExecutionEnvironment,
        callback: AgentCallback,
        toolHandle: AgentToolExecutionHandle
    ): ToolExecutionResult {
        return executeMemoryTool(toolCall.function.name, args, env, callback)
    }

    private suspend fun executeMemoryTool(
        toolName: String,
        args: JsonObject,
        env: AgentExecutionEnvironment,
        callback: AgentCallback
    ): ToolExecutionResult {
        return try {
            when (toolName) {
                "memory_search" -> {
                    helper.reportToolProgress(callback, toolName, "Searching workspace memory")
                    val query = args["query"]?.jsonPrimitive?.contentOrNull?.trim().orEmpty()
                    require(query.isNotEmpty()) { "`query` cannot be empty" }
                    val requestedLimit = args["limit"]?.jsonPrimitive?.intOrNull
                    require(requestedLimit == null || requestedLimit > 0) {
                        "limit 必须大于 0"
                    }
                    // The local runtime never imposes its own search-result
                    // ceiling. An explicit request is honored as written.
                    val limit = requestedLimit ?: Int.MAX_VALUE
                    val result = env.workspaceMemoryService.searchMemory(query, limit)
                    val payload = linkedMapOf<String, Any?>(
                        "query" to result.query,
                        "usedEmbedding" to result.usedEmbedding,
                        "fallbackLexical" to result.fallbackLexical,
                        "count" to result.hits.size,
                        "hits" to result.hits.map { hit ->
                            mapOf(
                                "id" to hit.id,
                                "slug" to hit.slug,
                                "text" to hit.text,
                                "source" to hit.source,
                                "date" to hit.date,
                                "score" to hit.score
                            )
                        }
                    )
                    val payloadJson = helper.encodeLocalizedPayload(payload)
                    ToolExecutionResult.ContextResult(
                        toolName = toolName,
                        summaryText = helper.localized(when {
                            result.hits.isEmpty() -> "No relevant memory hits found."
                            result.fallbackLexical -> "命中 ${result.hits.size} 条记忆（词法检索）。"
                            else -> "命中 ${result.hits.size} 条记忆。"
                        }),
                        previewJson = payloadJson, rawResultJson = payloadJson, success = true
                    )
                }
                "memory_write_daily" -> {
                    helper.reportToolProgress(callback, toolName, "Writing daily memory")
                    val text = args["text"]?.jsonPrimitive?.contentOrNull?.trim().orEmpty()
                    require(text.isNotEmpty()) { "`text` cannot be empty" }
                    env.workspaceMemoryService.appendDailyMemory(text)
                    val payload = mapOf(
                        "inserted" to true,
                        "summary" to "Daily memory written"
                    )
                    val payloadJson = helper.encodeLocalizedPayload(payload)
                    ToolExecutionResult.ContextResult(
                        toolName = toolName,
                        summaryText = helper.localized("Short-term memory for today has been written."),
                        previewJson = payloadJson, rawResultJson = payloadJson, success = true
                    )
                }
                "memory_upsert_longterm" -> {
                    helper.reportToolProgress(callback, toolName, "Writing long-term memory")
                    val text = args["text"]?.jsonPrimitive?.contentOrNull?.trim().orEmpty()
                    require(text.isNotEmpty()) { "`text` cannot be empty" }
                    env.workspaceMemoryService.appendLongTermMemory(text)
                    val payload = mapOf("inserted" to true, "summary" to "Long-term memory written")
                    val payloadJson = helper.encodeLocalizedPayload(payload)
                    ToolExecutionResult.ContextResult(
                        toolName = toolName,
                        summaryText = helper.localized("One long-term memory entry has been stored."),
                        previewJson = payloadJson, rawResultJson = payloadJson, success = true
                    )
                }
                "memory_rollup_day" -> {
                    helper.reportToolProgress(callback, toolName, "Rolling up daily memory")
                    val dateRaw = args["date"]?.jsonPrimitive?.contentOrNull?.trim()
                    val date = dateRaw?.takeIf { it.isNotEmpty() }?.let { LocalDate.parse(it) } ?: LocalDate.now()
                    val payload = env.workspaceMemoryService.rollupDay(date)
                    val payloadJson = helper.encodeLocalizedPayload(payload)
                    ToolExecutionResult.ContextResult(
                        toolName = toolName,
                        summaryText = helper.localized(payload["summary"]?.toString().orEmpty().ifBlank { "Memory rollup completed" }),
                        previewJson = payloadJson, rawResultJson = payloadJson, success = payload["success"] != false
                    )
                }
                else -> ToolExecutionResult.Error(toolName, "Unknown memory tool")
            }
        } catch (e: CancellationException) { throw e }
        catch (e: Exception) { ToolExecutionResult.Error(toolName, helper.localized(e.message ?: "memory tool failed")) }
    }
}
