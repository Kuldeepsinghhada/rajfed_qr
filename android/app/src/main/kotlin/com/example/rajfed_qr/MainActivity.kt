package com.rajfed.qr

import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterFragmentActivity() {
    private lateinit var aadhaarAuthBridge: AadhaarAuthBridge

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Must register ActivityResultLauncher before the Activity reaches STARTED state.
        aadhaarAuthBridge = AadhaarAuthBridge(this)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        aadhaarAuthBridge.registerChannel(flutterEngine)
    }
}
