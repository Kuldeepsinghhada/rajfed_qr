package com.rajfed.qr

import androidx.activity.ComponentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// Uncomment the imports below once aadhaarauthsdk.aar is placed in android/app/libs/:
// import androidx.activity.result.ActivityResultLauncher
// import com.doitc.aadhaarauthsdk.AddhaarAuthServices
// import com.doitc.aadhaarauthsdk.AuthFinalResult
// import com.doitc.aadhaarauthsdk.StartAuthContract

/**
 * MethodChannel bridge for DoIT&C Rajasthan Aadhaar Authentication Android Mobile SDK v1.0.
 */
class AadhaarAuthBridge(private val activity: ComponentActivity) :
    MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME = "com.rajfed.qr/aadhaar_auth"
        private const val SDK_CLASS_NAME = "com.doitc.aadhaarauthsdk.StartAuthContract"
    }

    private var pendingResult: MethodChannel.Result? = null

    // Uncomment once aadhaarauthsdk.aar is placed in android/app/libs/:
    // private val authLauncher: ActivityResultLauncher<AddhaarAuthServices> =
    //     activity.registerForActivityResult(StartAuthContract()) { result: AuthFinalResult ->
    //         onSdkResult(result)
    //     }

    fun registerChannel(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME
        ).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isSdkAvailable" -> {
                result.success(isSdkInstalled())
            }
            "startAuthentication" -> {
                handleStartAuthentication(call, result)
            }
            else -> result.notImplemented()
        }
    }

    private fun isSdkInstalled(): Boolean {
        return try {
            Class.forName(SDK_CLASS_NAME)
            true
        } catch (_: ClassNotFoundException) {
            false
        }
    }

    private fun handleStartAuthentication(call: MethodCall, result: MethodChannel.Result) {
        if (pendingResult != null) {
            result.error(
                "ALREADY_RUNNING",
                "An Aadhaar authentication flow is already in progress.",
                null
            )
            return
        }

        val appCode = call.argument<String>("appCode")?.trim().orEmpty()
        val data = call.argument<String>("data")?.trim().orEmpty()
        val dataSignature = call.argument<String>("dataSignature")?.trim().orEmpty()

        if (appCode.isEmpty() || data.isEmpty() || dataSignature.isEmpty()) {
            result.success(
                mapOf(
                    "status" to false,
                    "data" to "",
                    "errorMessage" to "appCode, data, and dataSignature are required."
                )
            )
            return
        }

        // Replace this guard with the commented authLauncher block below once aadhaarauthsdk.aar is added.
        if (!isSdkInstalled()) {
            result.success(
                mapOf(
                    "status" to false,
                    "data" to "",
                    "errorMessage" to "Aadhaar Android SDK (aadhaarauthsdk.aar) is not installed yet. " +
                        "Copy aadhaarauthsdk.aar to android/app/libs/ and uncomment the SDK launcher in AadhaarAuthBridge.kt."
                )
            )
            return
        }

        pendingResult = result

        // Uncomment once aadhaarauthsdk.aar is added (adjust package name if DoIT&C uses a different package):
        // try {
        //     authLauncher.launch(
        //         AddhaarAuthServices(
        //             appCode = appCode,
        //             data = data,
        //             dataSignature = dataSignature
        //         )
        //     )
        // } catch (e: Exception) {
        //     val res = pendingResult
        //     pendingResult = null
        //     res?.success(
        //         mapOf(
        //             "status" to false,
        //             "data" to "",
        //             "errorMessage" to (e.message ?: "Failed to launch Aadhaar SDK.")
        //         )
        //     )
        // }

        // Fallback if the .aar is present on classpath but the launcher lines above are still commented:
        val res = pendingResult
        pendingResult = null
        res?.success(
            mapOf(
                "status" to false,
                "data" to "",
                "errorMessage" to "aadhaarauthsdk.aar detected, please uncomment authLauncher in AadhaarAuthBridge.kt."
            )
        )
    }

    // Uncomment once aadhaarauthsdk.aar is added:
    // private fun onSdkResult(result: AuthFinalResult) {
    //     val res = pendingResult
    //     pendingResult = null
    //     res?.success(
    //         mapOf(
    //             "status" to result.status,
    //             "data" to result.data,
    //             "errorMessage" to result.errorMessage
    //         )
    //     )
    // }
}
