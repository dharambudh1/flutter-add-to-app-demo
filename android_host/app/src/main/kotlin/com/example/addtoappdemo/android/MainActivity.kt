// This package matches the manifest namespace used to resolve .MainActivity.
package com.example.addtoappdemo.android

// Bundle carries any saved Android activity state when the system recreates it.
import android.os.Bundle
// ComponentActivity owns the Android window and lifecycle used by Compose.
import androidx.activity.ComponentActivity
// setContent attaches a Compose UI tree to the activity's window.
import androidx.activity.compose.setContent
// Box positions its children, and these modifiers size it and avoid system insets.
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.safeDrawingPadding
// Material supplies the stock theme, background surface, and text renderer.
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
// Alignment defines where to place content. Modifier describes layout adjustments.
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
// stringResource reads localized text from Android's resource system.
import androidx.compose.ui.res.stringResource

// Android constructs this launcher activity when the user opens the app.
class MainActivity : ComponentActivity() {
    // Android calls onCreate at startup and after recreating the activity.
    // The nullable Bundle is empty on a fresh launch and may contain restored state.
    override fun onCreate(savedInstanceState: Bundle?) {
        // Let the parent restore its lifecycle state before attaching the UI.
        super.onCreate(savedInstanceState)

        // Compose runs this content when the activity attaches its view.
        setContent {
            // Use Material's default colors and typography for the smoke-test screen.
            MaterialTheme {
                // Surface fills the window and paints the theme's background color.
                Surface(modifier = Modifier.fillMaxSize()) {
                    // Keep the text centered within the area clear of system bars and cutouts.
                    Box(
                        modifier = Modifier.fillMaxSize().safeDrawingPadding(),
                        contentAlignment = Alignment.Center,
                    ) {
                        // Render the startup text from res/values/strings.xml.
                        Text(text = stringResource(R.string.android_host_ready))
                    }
                }
            }
        }
    }
}
