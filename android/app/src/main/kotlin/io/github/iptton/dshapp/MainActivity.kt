package io.github.iptton.dshapp

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  private val channelName = "io.github.iptton.dshapp/deep_link"
  private var channel: MethodChannel? = null
  private var initialLink: String? = null

  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    initialLink = extractLink(intent)
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).also { ch ->
      ch.setMethodCallHandler { call, result ->
        if (call.method == "getInitialLink") {
          result.success(initialLink)
          initialLink = null
        } else {
          result.notImplemented()
        }
      }
    }
  }

  override fun onNewIntent(intent: Intent) {
    super.onNewIntent(intent)
    setIntent(intent)
    val link = extractLink(intent) ?: return
    channel?.invokeMethod("onLink", link)
  }

  private fun extractLink(intent: Intent?): String? {
    if (intent?.action != Intent.ACTION_VIEW) return null
    val data = intent.dataString ?: return null
    return if (data.startsWith("dshapp-direct://") || data.startsWith("dshapp://")) {
      data
    } else {
      null
    }
  }
}
