// This package matches the manifest namespace used to resolve .MainActivity.
package com.example.addtoappdemo.android

// Activity supplies RESULT_OK, the status used for an accepted edited message.
import android.app.Activity
// Bundle carries any saved Android activity state when the system recreates it.
import android.os.Bundle
// ComponentActivity owns the Android window and lifecycle used by Compose.
import androidx.activity.ComponentActivity
// Activity Compose registers a launcher tied to the activity's result registry.
import androidx.activity.compose.rememberLauncherForActivityResult
// setContent attaches a Compose UI tree to the activity's window.
import androidx.activity.compose.setContent
// StartActivityForResult takes an Intent and returns an activity result code and Intent.
import androidx.activity.result.contract.ActivityResultContracts
// The tap detector respects touches already handled by a child, such as the text field.
import androidx.compose.foundation.gestures.detectTapGestures
// Compose layout APIs arrange and size the form within system and keyboard insets.
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
// Scrolling keeps the action reachable on small windows or with the keyboard open.
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
// Material 3 provides the host's visual controls and default styling.
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
// State changes trigger recomposition. The get/set operators support the by syntax.
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
// Modifier describes layout and accessibility adjustments for a Compose element.
import androidx.compose.ui.Modifier
// Observe background taps and use the current Compose window's focus manager.
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalFocusManager
// stringResource reads visible and accessibility text from Android resources.
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
// dp is a density-independent size so spacing is consistent across devices.
import androidx.compose.ui.unit.dp

// Android constructs this launcher activity when the user opens the app.
class MainActivity : ComponentActivity() {
    // Android calls onCreate at startup and after recreating the activity.
    // The Bundle is null on a fresh launch and may otherwise contain saved state.
    override fun onCreate(savedInstanceState: Bundle?) {
        // Let the parent restore its lifecycle state before attaching the UI.
        super.onCreate(savedInstanceState)

        // Compose runs this content when the activity attaches its view.
        setContent {
            // Saveable state keeps the current text across recomposition and activity
            // recreation. The by keyword reads and writes the underlying state value.
            var message by rememberSaveable { mutableStateOf("") }

            // Register during composition on every activity instance so Android
            // can deliver the result even if the host is recreated before Flutter closes.
            val flutterLauncher = rememberLauncherForActivityResult(
                ActivityResultContracts.StartActivityForResult(),
            ) { result ->
                // System Back returns a canceled result. Only a successful result
                // with a string extra updates the state bound to the existing field.
                if (result.resultCode == Activity.RESULT_OK) {
                    FlutterMessageActivity.readEditedMessage(result.data)?.let { message = it }
                }
            }

            // Resolve the translated accessibility label before building the field's semantics.
            val messageFieldName = stringResource(R.string.native_message_field_name)
            // Use the focus manager for this Compose window to release keyboard focus.
            val focusManager = LocalFocusManager.current

            // The default Material theme and Surface provide the form's background and controls.
            MaterialTheme {
                Surface(modifier = Modifier.fillMaxSize()) {
                    // Stack the three controls with consistent spacing. Insets and scrolling
                    // keep them reachable when system bars or the keyboard reduce the space.
                    Column(
                        modifier = Modifier
                            .fillMaxSize()
                            .safeDrawingPadding()
                            .imePadding()
                            // An unhandled tap on the form clears field focus and dismisses the IME.
                            .pointerInput(focusManager) {
                                detectTapGestures { focusManager.clearFocus() }
                            }
                            .verticalScroll(rememberScrollState())
                            .padding(24.dp),
                        verticalArrangement = Arrangement.spacedBy(16.dp),
                    ) {
                        // Show the instruction above the existing editable field.
                        Text(stringResource(R.string.native_message_instruction))

                        // The field displays message and writes edits back to the same state.
                        // The accessible name identifies the field without adding visible text.
                        OutlinedTextField(
                            value = message,
                            onValueChange = { message = it },
                            singleLine = true,
                            modifier = Modifier
                                .fillMaxWidth()
                                .semantics { contentDescription = messageFieldName },
                        )

                        // Android calls this lambda on a tap. The activity is the Context
                        // the Intent builder uses to target the registered Flutter screen.
                        Button(
                            onClick = {
                                // The button handles its own tap, so dismiss the keyboard here.
                                focusManager.clearFocus()
                                // Snapshot the field at tap time. The activity reads it from
                                // the Intent and sends it to Dart after the channel is ready.
                                val intent = FlutterMessageActivity.createIntent(this@MainActivity, message)
                                flutterLauncher.launch(intent)
                            },
                        ) {
                            Text(stringResource(R.string.send_to_flutter))
                        }
                    }
                }
            }
        }
    }
}
