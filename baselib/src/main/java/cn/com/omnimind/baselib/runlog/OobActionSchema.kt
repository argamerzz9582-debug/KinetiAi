package cn.com.omnimind.baselib.runlog

/**
 * Generated from schemas/oob/oob_canonical_actions.v1.json.
 *
 * Do not edit action/tool names or argument fields here. Update the schema and
 * run `python3 scripts/generate-oob-action-schema.py`.
 */
object OobActionSchema {
    const val SCHEMA_VERSION = "oob.canonical_actions.v1"
    const val ROOT_TOOL = "tool"
    const val ROOT_ARGS = "args"

    const val TOOL_CLICK = "click"
    const val TOOL_LONG_PRESS = "long_press"
    const val TOOL_INPUT_TEXT = "input_text"
    const val TOOL_SWIPE = "swipe"
    const val TOOL_OPEN_APP = "open_app"
    const val TOOL_PRESS_KEY = "press_key"
    const val TOOL_WAIT = "wait"
    const val TOOL_GET_STATE = "get_state"
    const val TOOL_FINISHED = "finished"
    const val TOOL_INFO = "info"
    const val TOOL_FEEDBACK = "feedback"
    const val TOOL_ABORT = "abort"
    const val TOOL_REQUIRE_USER_CHOICE = "require_user_choice"
    const val TOOL_REQUIRE_USER_CONFIRMATION = "require_user_confirmation"

    const val ARG_TARGET_DESCRIPTION = "target_description"
    const val ARG_NODE_ID = "node_id"
    const val ARG_NODE_RESOURCE_ID = "node_resource_id"
    const val ARG_X = "x"
    const val ARG_Y = "y"
    const val ARG_DURATION_MS = "duration_ms"
    const val ARG_TEXT = "text"
    const val ARG_DIRECTION = "direction"
    const val ARG_DISTANCE = "distance"
    const val ARG_X1 = "x1"
    const val ARG_Y1 = "y1"
    const val ARG_X2 = "x2"
    const val ARG_Y2 = "y2"
    const val ARG_PACKAGE_NAME = "package_name"
    const val ARG_KEY = "key"
    const val ARG_REASON = "reason"
    const val ARG_CONTENT = "content"
    const val ARG_VALUE = "value"
    const val ARG_OPTIONS = "options"
    const val ARG_PROMPT = "prompt"

    enum class Type {
        STRING,
        NUMBER,
        INTEGER,
        BOOLEAN,
        OBJECT,
        STRING_ARRAY,
    }

    enum class Kind {
        ACTION,
        OBSERVE,
        DECISION,
    }

    data class LocalizedText(
        val zhCn: String,
        val enUs: String,
    )

    data class ArgSpec(
        val name: String,
        val type: Type,
        val required: Boolean = false,
        val persisted: Boolean = true,
        val description: LocalizedText = LocalizedText("", ""),
        val enumValues: List<String> = emptyList(),
        val minimum: Number? = null,
        val maximum: Number? = null,
        val additionalProperties: Boolean = false,
    )

    data class ToolSpec(
        val name: String,
        val kind: Kind,
        val uiLabel: LocalizedText,
        val description: LocalizedText,
        val promptGuide: LocalizedText,
        val argsTemplate: Map<String, Any?> = emptyMap(),
        val args: List<ArgSpec> = emptyList(),
        val modelVisible: Boolean = true,
        val replayable: Boolean = true,
        val editorVisible: Boolean = true,
        val recordable: Boolean = false,
        val coordinateAction: Boolean = false,
        val pointTargetAction: Boolean = false,
        val routeAction: Boolean = false,
    )

    val tools: List<ToolSpec> = listOf(
        ToolSpec(
            name = "click",
            kind = Kind.ACTION,
            uiLabel = LocalizedText(zhCn = "Click", enUs = "Click"),
            description = LocalizedText(zhCn = "Tap a visible target; x and y are required, while target_description is optional.", enUs = "Tap a visible target; x and y are required, while target_description is optional."),
            promptGuide = LocalizedText(zhCn = "- click(target_description?, x, y): Tap a visible target; x/y are required 0..1000 relative coordinates, and target_description is an optional grounding hint.", enUs = "- click(target_description?, x, y): Tap a visible target; x/y are required 0..1000 relative coordinates, and target_description is an optional grounding hint."),
            argsTemplate = emptyMap(),
            args = listOf(
ArgSpec(
                    name = "target_description",
                    type = Type.STRING,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional. Description of the target to tap, used as a grounding hint.", enUs = "Optional. Description of the target to tap, used as a grounding hint."),
                ),
ArgSpec(
                    name = "node_id",
                    type = Type.STRING,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional. Confirmed accessibility node id from live XML.", enUs = "Optional. Confirmed accessibility node id from live XML."),
                ),
ArgSpec(
                    name = "node_resource_id",
                    type = Type.STRING,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional. Android resource-id captured from recording or XML grounding, used for replay targeting diagnostics and transfer.", enUs = "Optional. Android resource-id captured from recording or XML grounding, used for replay targeting diagnostics and transfer."),
                ),
ArgSpec(
                    name = "x",
                    type = Type.NUMBER,
                    required = true,
                    description = LocalizedText(zhCn = "Required 0..1000 relative X coordinate of the tap target; decoded to absolute screen pixels before execution.", enUs = "Required 0..1000 relative X coordinate of the tap target; decoded to absolute screen pixels before execution."),
                    minimum = 0,
                    maximum = 1000,
                ),
ArgSpec(
                    name = "y",
                    type = Type.NUMBER,
                    required = true,
                    description = LocalizedText(zhCn = "Required 0..1000 relative Y coordinate of the tap target; decoded to absolute screen pixels before execution.", enUs = "Required 0..1000 relative Y coordinate of the tap target; decoded to absolute screen pixels before execution."),
                    minimum = 0,
                    maximum = 1000,
                ),
            ),
            modelVisible = true,
            replayable = true,
            editorVisible = true,
            recordable = true,
            coordinateAction = true,
            pointTargetAction = true,
            routeAction = false,
        ),
        ToolSpec(
            name = "long_press",
            kind = Kind.ACTION,
            uiLabel = LocalizedText(zhCn = "Long press", enUs = "Long press"),
            description = LocalizedText(zhCn = "Long-press a target.", enUs = "Long-press a target."),
            promptGuide = LocalizedText(zhCn = "- long_press(target_description?, x, y): Long-press a target; x/y are required 0..1000 relative coordinates, and target_description is an optional grounding hint.", enUs = "- long_press(target_description?, x, y): Long-press a target; x/y are required 0..1000 relative coordinates, and target_description is an optional grounding hint."),
            argsTemplate = emptyMap(),
            args = listOf(
ArgSpec(
                    name = "target_description",
                    type = Type.STRING,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional. Description of the target to long-press, used as a grounding hint.", enUs = "Optional. Description of the target to long-press, used as a grounding hint."),
                ),
ArgSpec(
                    name = "node_id",
                    type = Type.STRING,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional. Confirmed accessibility node id from live XML.", enUs = "Optional. Confirmed accessibility node id from live XML."),
                ),
ArgSpec(
                    name = "node_resource_id",
                    type = Type.STRING,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional. Android resource-id captured from recording or XML grounding, used for replay targeting diagnostics and transfer.", enUs = "Optional. Android resource-id captured from recording or XML grounding, used for replay targeting diagnostics and transfer."),
                ),
ArgSpec(
                    name = "x",
                    type = Type.NUMBER,
                    required = true,
                    description = LocalizedText(zhCn = "0..1000 relative X coordinate of the long press; decoded to absolute screen pixels before execution.", enUs = "0..1000 relative X coordinate of the long press; decoded to absolute screen pixels before execution."),
                    minimum = 0,
                    maximum = 1000,
                ),
ArgSpec(
                    name = "y",
                    type = Type.NUMBER,
                    required = true,
                    description = LocalizedText(zhCn = "0..1000 relative Y coordinate of the long press; decoded to absolute screen pixels before execution.", enUs = "0..1000 relative Y coordinate of the long press; decoded to absolute screen pixels before execution."),
                    minimum = 0,
                    maximum = 1000,
                ),
ArgSpec(
                    name = "duration_ms",
                    type = Type.INTEGER,
                    description = LocalizedText(zhCn = "Long-press duration in milliseconds.", enUs = "Long-press duration in milliseconds."),
                    minimum = 0,
                ),
            ),
            modelVisible = true,
            replayable = true,
            editorVisible = true,
            recordable = true,
            coordinateAction = true,
            pointTargetAction = true,
            routeAction = false,
        ),
        ToolSpec(
            name = "input_text",
            kind = Kind.ACTION,
            uiLabel = LocalizedText(zhCn = "Input text", enUs = "Input text"),
            description = LocalizedText(zhCn = "Type text into a visible input target; text, x, and y are required, while target_description is optional.", enUs = "Type text into a visible input target; text, x, and y are required, while target_description is optional."),
            promptGuide = LocalizedText(zhCn = "- input_text(target_description?, text, x, y): Type into an input field; text and x/y are required, and target_description is an optional grounding hint.", enUs = "- input_text(target_description?, text, x, y): Type into an input field; text and x/y are required, and target_description is an optional grounding hint."),
            argsTemplate = emptyMap(),
            args = listOf(
ArgSpec(
                    name = "target_description",
                    type = Type.STRING,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional. Description of the input target, used as a grounding hint.", enUs = "Optional. Description of the input target, used as a grounding hint."),
                ),
ArgSpec(
                    name = "text",
                    type = Type.STRING,
                    required = true,
                    description = LocalizedText(zhCn = "Text content to type.", enUs = "Text content to type."),
                ),
ArgSpec(
                    name = "node_id",
                    type = Type.STRING,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional. Confirmed accessibility node id from live XML.", enUs = "Optional. Confirmed accessibility node id from live XML."),
                ),
ArgSpec(
                    name = "node_resource_id",
                    type = Type.STRING,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional. Android resource-id captured from recording or XML grounding, used for replay targeting diagnostics and transfer.", enUs = "Optional. Android resource-id captured from recording or XML grounding, used for replay targeting diagnostics and transfer."),
                ),
ArgSpec(
                    name = "x",
                    type = Type.NUMBER,
                    required = true,
                    persisted = false,
                    description = LocalizedText(zhCn = "Required 0..1000 relative X coordinate of the input target center; decoded to absolute screen pixels before execution.", enUs = "Required 0..1000 relative X coordinate of the input target center; decoded to absolute screen pixels before execution."),
                    minimum = 0,
                    maximum = 1000,
                ),
ArgSpec(
                    name = "y",
                    type = Type.NUMBER,
                    required = true,
                    persisted = false,
                    description = LocalizedText(zhCn = "Required 0..1000 relative Y coordinate of the input target center; decoded to absolute screen pixels before execution.", enUs = "Required 0..1000 relative Y coordinate of the input target center; decoded to absolute screen pixels before execution."),
                    minimum = 0,
                    maximum = 1000,
                ),
            ),
            modelVisible = true,
            replayable = true,
            editorVisible = true,
            recordable = true,
            coordinateAction = true,
            pointTargetAction = false,
            routeAction = false,
        ),
        ToolSpec(
            name = "swipe",
            kind = Kind.ACTION,
            uiLabel = LocalizedText(zhCn = "Swipe", enUs = "Swipe"),
            description = LocalizedText(zhCn = "Swipe in a direction on the screen or inside a scrollable region.", enUs = "Swipe in a direction on the screen or inside a scrollable region."),
            promptGuide = LocalizedText(zhCn = "- swipe(target_description?, direction, x1, y1, x2, y2, duration_ms?): Swipe on the screen or a target scrollable region; direction and x1/y1/x2/y2 are required, and target_description is an optional grounding hint.", enUs = "- swipe(target_description?, direction, x1, y1, x2, y2, duration_ms?): Swipe on the screen or a target scrollable region; direction and x1/y1/x2/y2 are required, and target_description is an optional grounding hint."),
            argsTemplate = emptyMap(),
            args = listOf(
ArgSpec(
                    name = "target_description",
                    type = Type.STRING,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional. Description of what this swipe action is trying to browse or locate, used as a grounding hint.", enUs = "Optional. Description of what this swipe action is trying to browse or locate, used as a grounding hint."),
                ),
ArgSpec(
                    name = "direction",
                    type = Type.STRING,
                    required = true,
                    description = LocalizedText(zhCn = "Swipe direction.", enUs = "Swipe direction."),
                    enumValues = listOf("up", "down", "left", "right"),
                ),
ArgSpec(
                    name = "x",
                    type = Type.NUMBER,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional 0..1000 relative swipe anchor X coordinate; when omitted, the runtime uses a safe fallback region.", enUs = "Optional 0..1000 relative swipe anchor X coordinate; when omitted, the runtime uses a safe fallback region."),
                    minimum = 0,
                    maximum = 1000,
                ),
ArgSpec(
                    name = "y",
                    type = Type.NUMBER,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional 0..1000 relative swipe anchor Y coordinate; when omitted, the runtime uses a safe fallback region.", enUs = "Optional 0..1000 relative swipe anchor Y coordinate; when omitted, the runtime uses a safe fallback region."),
                    minimum = 0,
                    maximum = 1000,
                ),
ArgSpec(
                    name = "distance",
                    type = Type.NUMBER,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional swipe distance using the 0..1000 relative coordinate scale.", enUs = "Optional swipe distance using the 0..1000 relative coordinate scale."),
                    minimum = 0,
                    maximum = 1000,
                ),
ArgSpec(
                    name = "x1",
                    type = Type.NUMBER,
                    required = true,
                    description = LocalizedText(zhCn = "Start 0..1000 relative X coordinate; decoded to absolute screen pixels before execution.", enUs = "Start 0..1000 relative X coordinate; decoded to absolute screen pixels before execution."),
                    minimum = 0,
                    maximum = 1000,
                ),
ArgSpec(
                    name = "y1",
                    type = Type.NUMBER,
                    required = true,
                    description = LocalizedText(zhCn = "Start 0..1000 relative Y coordinate; decoded to absolute screen pixels before execution.", enUs = "Start 0..1000 relative Y coordinate; decoded to absolute screen pixels before execution."),
                    minimum = 0,
                    maximum = 1000,
                ),
ArgSpec(
                    name = "x2",
                    type = Type.NUMBER,
                    required = true,
                    description = LocalizedText(zhCn = "End 0..1000 relative X coordinate; decoded to absolute screen pixels before execution.", enUs = "End 0..1000 relative X coordinate; decoded to absolute screen pixels before execution."),
                    minimum = 0,
                    maximum = 1000,
                ),
ArgSpec(
                    name = "y2",
                    type = Type.NUMBER,
                    required = true,
                    description = LocalizedText(zhCn = "End 0..1000 relative Y coordinate; decoded to absolute screen pixels before execution.", enUs = "End 0..1000 relative Y coordinate; decoded to absolute screen pixels before execution."),
                    minimum = 0,
                    maximum = 1000,
                ),
ArgSpec(
                    name = "duration_ms",
                    type = Type.INTEGER,
                    description = LocalizedText(zhCn = "Swipe duration in milliseconds.", enUs = "Swipe duration in milliseconds."),
                    minimum = 0,
                ),
            ),
            modelVisible = true,
            replayable = true,
            editorVisible = true,
            recordable = true,
            coordinateAction = true,
            pointTargetAction = false,
            routeAction = false,
        ),
        ToolSpec(
            name = "open_app",
            kind = Kind.ACTION,
            uiLabel = LocalizedText(zhCn = "Open app", enUs = "Open app"),
            description = LocalizedText(zhCn = "Open a specific app.", enUs = "Open a specific app."),
            promptGuide = LocalizedText(zhCn = "- open_app(package_name): Open a specific app.", enUs = "- open_app(package_name): Open a specific app."),
            argsTemplate = emptyMap(),
            args = listOf(
ArgSpec(
                    name = "package_name",
                    type = Type.STRING,
                    required = true,
                    description = LocalizedText(zhCn = "Android package name of the target app.", enUs = "Android package name of the target app."),
                ),
            ),
            modelVisible = true,
            replayable = true,
            editorVisible = true,
            recordable = false,
            coordinateAction = false,
            pointTargetAction = false,
            routeAction = true,
        ),
        ToolSpec(
            name = "press_key",
            kind = Kind.ACTION,
            uiLabel = LocalizedText(zhCn = "Press key", enUs = "Press key"),
            description = LocalizedText(zhCn = "Press one system navigation key; Enter may target a specific input field.", enUs = "Press one system navigation key; Enter may target a specific input field."),
            promptGuide = LocalizedText(zhCn = "- press_key(key, target_description?, x?, y?): Press a system or text-editing key; key may be back, home, enter, select_all, or copy.", enUs = "- press_key(key, target_description?, x?, y?): Press a system or text-editing key; key may be back, home, enter, select_all, or copy."),
            argsTemplate = emptyMap(),
            args = listOf(
ArgSpec(
                    name = "key",
                    type = Type.STRING,
                    required = true,
                    description = LocalizedText(zhCn = "System key name.", enUs = "System key name."),
                    enumValues = listOf("back", "home", "enter", "select_all", "copy"),
                ),
ArgSpec(
                    name = "target_description",
                    type = Type.STRING,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional description of the input field targeted by Enter.", enUs = "Optional description of the input field targeted by Enter."),
                ),
ArgSpec(
                    name = "node_resource_id",
                    type = Type.STRING,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional Android resource-id of the input field targeted by Enter.", enUs = "Optional Android resource-id of the input field targeted by Enter."),
                ),
ArgSpec(
                    name = "x",
                    type = Type.NUMBER,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional 0..1000 relative X coordinate of the input field targeted by Enter.", enUs = "Optional 0..1000 relative X coordinate of the input field targeted by Enter."),
                    minimum = 0,
                    maximum = 1000,
                ),
ArgSpec(
                    name = "y",
                    type = Type.NUMBER,
                    persisted = false,
                    description = LocalizedText(zhCn = "Optional 0..1000 relative Y coordinate of the input field targeted by Enter.", enUs = "Optional 0..1000 relative Y coordinate of the input field targeted by Enter."),
                    minimum = 0,
                    maximum = 1000,
                ),
            ),
            modelVisible = true,
            replayable = true,
            editorVisible = true,
            recordable = false,
            coordinateAction = true,
            pointTargetAction = false,
            routeAction = true,
        ),
        ToolSpec(
            name = "wait",
            kind = Kind.ACTION,
            uiLabel = LocalizedText(zhCn = "Wait", enUs = "Wait"),
            description = LocalizedText(zhCn = "Wait for page loading, animation, or external state changes.", enUs = "Wait for page loading, animation, or external state changes."),
            promptGuide = LocalizedText(zhCn = "- wait(duration_ms): Use only when the page is clearly loading, animating, or waiting for an external state change.", enUs = "- wait(duration_ms): Use only when the page is clearly loading, animating, or waiting for an external state change."),
            argsTemplate = emptyMap(),
            args = listOf(
ArgSpec(
                    name = "duration_ms",
                    type = Type.INTEGER,
                    required = true,
                    description = LocalizedText(zhCn = "Wait duration in milliseconds.", enUs = "Wait duration in milliseconds."),
                    minimum = 0,
                ),
            ),
            modelVisible = false,
            replayable = true,
            editorVisible = true,
            recordable = false,
            coordinateAction = false,
            pointTargetAction = false,
            routeAction = false,
        ),
        ToolSpec(
            name = "get_state",
            kind = Kind.OBSERVE,
            uiLabel = LocalizedText(zhCn = "Get state", enUs = "Get state"),
            description = LocalizedText(zhCn = "Do not perform a UI action; refresh the current page state, package name, and Accessibility tree.", enUs = "Do not perform a UI action; refresh the current page state, package name, and Accessibility tree."),
            promptGuide = LocalizedText(zhCn = "- Internal state refresh: the runtime reads the current page state automatically each turn; this action is not exposed to the model or frontend and does not tap, swipe, or type.", enUs = "- Internal state refresh: the runtime reads the current page state automatically each turn; this action is not exposed to the model or frontend and does not tap, swipe, or type."),
            argsTemplate = emptyMap(),
            args = listOf(
ArgSpec(
                    name = "reason",
                    type = Type.STRING,
                    description = LocalizedText(zhCn = "Why state refresh is needed, such as previous action failed, page did not change, or current page is uncertain.", enUs = "Why state refresh is needed, such as previous action failed, page did not change, or current page is uncertain."),
                ),
            ),
            modelVisible = false,
            replayable = false,
            editorVisible = false,
            recordable = false,
            coordinateAction = false,
            pointTargetAction = false,
            routeAction = false,
        ),
        ToolSpec(
            name = "finished",
            kind = Kind.DECISION,
            uiLabel = LocalizedText(zhCn = "Done", enUs = "Finished"),
            description = LocalizedText(zhCn = "End only when the current page or previous tool result directly proves the user's goal is complete.", enUs = "End only when the current page or previous tool result directly proves the user's goal is complete."),
            promptGuide = LocalizedText(zhCn = "- finished(content?): Call only when the current page or previous tool result directly proves completion; if uncertain, continue with the next action.", enUs = "- finished(content?): Call only when the current page or previous tool result directly proves completion; if uncertain, continue with the next action."),
            argsTemplate = mapOf("content" to "Done"),
            args = listOf(
ArgSpec(
                    name = "content",
                    type = Type.STRING,
                    description = LocalizedText(zhCn = "Final completion note for the user. May be empty.", enUs = "Final completion note for the user. May be empty."),
                ),
            ),
            modelVisible = true,
            replayable = false,
            editorVisible = false,
            recordable = false,
            coordinateAction = false,
            pointTargetAction = false,
            routeAction = false,
        ),
        ToolSpec(
            name = "info",
            kind = Kind.DECISION,
            uiLabel = LocalizedText(zhCn = "Info", enUs = "Info"),
            description = LocalizedText(zhCn = "Ask the user a question or request manual help.", enUs = "Ask the user a question or request manual help."),
            promptGuide = LocalizedText(zhCn = "- info(value): Ask the user for information or manual assistance.", enUs = "- info(value): Ask the user for information or manual assistance."),
            argsTemplate = emptyMap(),
            args = listOf(
ArgSpec(
                    name = "value",
                    type = Type.STRING,
                    required = true,
                    description = LocalizedText(zhCn = "Question to ask the user or instructions for the user to perform.", enUs = "Question to ask the user or instructions for the user to perform."),
                ),
            ),
            modelVisible = true,
            replayable = false,
            editorVisible = false,
            recordable = false,
            coordinateAction = false,
            pointTargetAction = false,
            routeAction = false,
        ),
        ToolSpec(
            name = "feedback",
            kind = Kind.DECISION,
            uiLabel = LocalizedText(zhCn = "Feedback", enUs = "Feedback"),
            description = LocalizedText(zhCn = "Report that the current context does not match the goal.", enUs = "Report that the current context does not match the goal."),
            promptGuide = LocalizedText(zhCn = "- feedback(value): Ask the upper layer to re-plan.", enUs = "- feedback(value): Ask the upper layer to re-plan."),
            argsTemplate = emptyMap(),
            args = listOf(
ArgSpec(
                    name = "value",
                    type = Type.STRING,
                    required = true,
                    description = LocalizedText(zhCn = "Reason for the feedback.", enUs = "Reason for the feedback."),
                ),
            ),
            modelVisible = true,
            replayable = false,
            editorVisible = false,
            recordable = false,
            coordinateAction = false,
            pointTargetAction = false,
            routeAction = false,
        ),
        ToolSpec(
            name = "abort",
            kind = Kind.DECISION,
            uiLabel = LocalizedText(zhCn = "Abort", enUs = "Abort"),
            description = LocalizedText(zhCn = "Abort when the task cannot continue.", enUs = "Abort when the task cannot continue."),
            promptGuide = LocalizedText(zhCn = "- abort(value?): Abort when the task cannot continue.", enUs = "- abort(value?): Abort when the task cannot continue."),
            argsTemplate = emptyMap(),
            args = listOf(
ArgSpec(
                    name = "value",
                    type = Type.STRING,
                    description = LocalizedText(zhCn = "Reason for aborting the task.", enUs = "Reason for aborting the task."),
                ),
            ),
            modelVisible = true,
            replayable = false,
            editorVisible = false,
            recordable = false,
            coordinateAction = false,
            pointTargetAction = false,
            routeAction = false,
        ),
        ToolSpec(
            name = "require_user_choice",
            kind = Kind.DECISION,
            uiLabel = LocalizedText(zhCn = "User choice", enUs = "User choice"),
            description = LocalizedText(zhCn = "Ask the user to choose one option from a list.", enUs = "Ask the user to choose one option from a list."),
            promptGuide = LocalizedText(zhCn = "- require_user_choice(options, prompt): Ask the user to make a mutually exclusive choice.", enUs = "- require_user_choice(options, prompt): Ask the user to make a mutually exclusive choice."),
            argsTemplate = emptyMap(),
            args = listOf(
ArgSpec(
                    name = "options",
                    type = Type.STRING_ARRAY,
                    required = true,
                    description = LocalizedText(zhCn = "List of options the user can choose from.", enUs = "List of options the user can choose from."),
                ),
ArgSpec(
                    name = "prompt",
                    type = Type.STRING,
                    required = true,
                    description = LocalizedText(zhCn = "Prompt shown to the user when asking for a choice.", enUs = "Prompt shown to the user when asking for a choice."),
                ),
            ),
            modelVisible = true,
            replayable = false,
            editorVisible = false,
            recordable = false,
            coordinateAction = false,
            pointTargetAction = false,
            routeAction = false,
        ),
        ToolSpec(
            name = "require_user_confirmation",
            kind = Kind.DECISION,
            uiLabel = LocalizedText(zhCn = "User confirmation", enUs = "User confirmation"),
            description = LocalizedText(zhCn = "Ask the user to confirm the current state before continuing.", enUs = "Ask the user to confirm the current state before continuing."),
            promptGuide = LocalizedText(zhCn = "- require_user_confirmation(prompt): Ask the user to confirm before continuing.", enUs = "- require_user_confirmation(prompt): Ask the user to confirm before continuing."),
            argsTemplate = emptyMap(),
            args = listOf(
ArgSpec(
                    name = "prompt",
                    type = Type.STRING,
                    required = true,
                    description = LocalizedText(zhCn = "Prompt asking the user for confirmation.", enUs = "Prompt asking the user for confirmation."),
                ),
            ),
            modelVisible = true,
            replayable = false,
            editorVisible = false,
            recordable = false,
            coordinateAction = false,
            pointTargetAction = false,
            routeAction = false,
        ),
    )

    val modelVisibleTools: List<ToolSpec> = tools.filter { it.modelVisible }
    val actionToolNames: Set<String> = tools.filter { it.kind == Kind.ACTION }.mapTo(linkedSetOf()) { it.name }
    val decisionToolNames: Set<String> = tools.filter { it.kind == Kind.DECISION }.mapTo(linkedSetOf()) { it.name }
    val replayableToolNames: Set<String> = tools.filter { it.replayable }.mapTo(linkedSetOf()) { it.name }
    val editorVisibleTools: List<ToolSpec> = tools.filter { it.editorVisible }
    val recordableToolNames: Set<String> = tools.filter { it.recordable }.mapTo(linkedSetOf()) { it.name }
    val coordinateToolNames: Set<String> = tools.filter { it.coordinateAction }.mapTo(linkedSetOf()) { it.name }
    val pointTargetToolNames: Set<String> = tools.filter { it.pointTargetAction }.mapTo(linkedSetOf()) { it.name }
    val routeToolNames: Set<String> = tools.filter { it.routeAction }.mapTo(linkedSetOf()) { it.name }
    private val toolsByName: Map<String, ToolSpec> = tools.associateBy { it.name }

    fun tool(name: String): ToolSpec? = toolsByName[normalizeToolName(name)]

    fun normalizeToolName(raw: String): String =
        raw.trim().lowercase()

    fun canonicalToolName(raw: String): String? {
        val normalized = normalizeToolName(raw)
        return normalized.takeIf { toolsByName.containsKey(it) }
    }

    fun argNames(toolName: String): Set<String> =
        tool(toolName)?.args?.mapTo(linkedSetOf()) { it.name } ?: emptySet()

    fun requiredArgNames(toolName: String): List<String> =
        tool(toolName)?.args?.filter { it.required }?.map { it.name } ?: emptyList()

    fun persistedArgs(toolName: String): List<ArgSpec> =
        tool(toolName)?.args?.filter { it.persisted } ?: emptyList()

    fun argsTemplate(toolName: String): Map<String, Any?> =
        tool(toolName)?.argsTemplate ?: emptyMap()

    fun supportsAdditionalProperties(toolName: String): Boolean =
        tool(toolName)?.args?.any { it.additionalProperties } == true
}
