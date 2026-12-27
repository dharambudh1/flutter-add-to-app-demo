// This package lets the manifest refer to the activity as .FlutterMessageActivity.
package com.example.addtoappdemo.android

// Context gives the builder access to Android app and activity information.
// Intent names the screen to launch and stores the initial message as an extra.
import android.content.Context
import android.content.Intent
// FlutterActivity owns the host window. FlutterEngine runs Dart and connects it to Android.
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
// MethodChannel encodes method calls and replies over the engine's binary messenger.
import io.flutter.plugin.common.MethodChannel

// This FlutterActivity subclass attaches the demo's channel to the engine for one visit.
class FlutterMessageActivity : FlutterActivity() {
    companion object {
        // These Intent keys stay inside Android. The method names match message_channel.dart.
        private const val EXTRA_INITIAL_MESSAGE = "com.example.addtoappdemo.android.INITIAL_MESSAGE"
        private const val EXTRA_EDITED_MESSAGE = "com.example.addtoappdemo.android.EDITED_MESSAGE"
        private const val CHANNEL_NAME = "com.example.addtoappdemo/messages"
        private const val FLUTTER_READY = "flutterReady"
        private const val SET_INITIAL_MESSAGE = "setInitialMessage"
        private const val RETURN_MESSAGE = "returnMessage"
        private const val CANCEL_VISIT = "cancelVisit"

        // Build an explicit Intent for the registered subclass and request a fresh engine.
        // The string extra is kept with the activity if Android recreates it.
        fun createIntent(context: Context, initialMessage: String): Intent =
            FlutterActivity.NewEngineIntentBuilder(FlutterMessageActivity::class.java)
                .build(context)
                .putExtra(EXTRA_INITIAL_MESSAGE, initialMessage)

        // Read the activity result payload. A missing extra is null, and an
        // empty string is a valid answer that clears the native field.
        fun readEditedMessage(data: Intent?): String? =
            data?.getStringExtra(EXTRA_EDITED_MESSAGE)
    }

    // Keep the channel for as long as this activity uses the engine. Null means detached.
    private var messageChannel: MethodChannel? = null

    // Flutter calls this hook during activity setup, before this engine runs its Dart entry point.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        // Keep the embedding's default plugin registration and engine configuration.
        super.configureFlutterEngine(flutterEngine)

        // Read the launch snapshot. A missing extra is treated as empty input.
        val initialMessage = intent.getStringExtra(EXTRA_INITIAL_MESSAGE).orEmpty()

        // The binary messenger carries bytes between Android and the Dart isolate in this engine.
        // Using the engine's messenger keeps different visits from sharing channel callbacks.
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_NAME)
        messageChannel = channel
        channel.setMethodCallHandler { call, result ->
            // Dispatch each supported call and give its reply to the Dart caller.
            when (call.method) {
                FLUTTER_READY -> sendInitialMessage(channel, initialMessage, result)
                RETURN_MESSAGE -> acceptEditedMessage(call.arguments, result)
                CANCEL_VISIT -> {
                    // Acknowledge Back before closing the activity with no result text.
                    setResult(RESULT_CANCELED)
                    result.success(null)
                    finish()
                }
                else -> result.notImplemented()
            }
        }
    }

    // Accept the returned String on the Android main thread before acknowledging it.
    // Any? represents the nullable, dynamically decoded value from the method codec.
    private fun acceptEditedMessage(argument: Any?, result: MethodChannel.Result) {
        if (argument !is String) {
            result.error("invalid_edited_message", "The edited message must be a String.", null)
            return
        }
        if (isFinishing) {
            // A Back action may already be closing the activity. Preserve its cancellation.
            result.error("activity_closing", "The Flutter activity is closing.", null)
            return
        }

        // A result Intent carries the text back to the Compose launcher when this
        // activity finishes. Until a valid submission, Android's default is RESULT_CANCELED.
        setResult(RESULT_OK, Intent().putExtra(EXTRA_EDITED_MESSAGE, argument))

        // Dart waits for this reply before asking Android to close the Flutter screen.
        result.success(null)
    }

    // Invoke Dart asynchronously. readyResult answers the earlier flutterReady call
    // once the separate setInitialMessage call has completed.
    private fun sendInitialMessage(
        channel: MethodChannel,
        initialMessage: String,
        readyResult: MethodChannel.Result,
    ) {
        channel.invokeMethod(SET_INITIAL_MESSAGE, initialMessage, object : MethodChannel.Result {
            // A successful reply must be true. The handshake cannot complete with an invalid result.
            override fun success(result: Any?) {
                if (result == true) {
                    readyResult.success(null)
                } else {
                    readyResult.error(
                        "initial_message_unacknowledged",
                        "Flutter did not acknowledge the initial message.",
                        null,
                    )
                }
            }

            // Forward Dart's structured error to the code waiting for the handshake.
            override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                readyResult.error(errorCode, errorMessage, errorDetails)
            }

            // A missing Dart method is an integration error. Report it on the original call.
            override fun notImplemented() {
                readyResult.error(
                    "initial_message_unavailable",
                    "Flutter did not register setInitialMessage.",
                    null,
                )
            }
        })
    }

    // Flutter calls this when the activity detaches from its engine during teardown.
    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        // Remove the handler so its callback cannot keep the activity alive after teardown.
        messageChannel?.setMethodCallHandler(null)
        messageChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
