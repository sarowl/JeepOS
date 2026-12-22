package com.example.jeepos

import android.Manifest
import android.annotation.SuppressLint
import android.bluetooth.BluetoothManager
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.UUID

class MainActivity : FlutterActivity() {
    private var pendingPermission: Pair<MethodCall, MethodChannel.Result>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "jeepos/printer")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "listPrinters", "printRaw" -> withBluetoothPermission(call, result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun withBluetoothPermission(call: MethodCall, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) == PackageManager.PERMISSION_GRANTED
        ) {
            handleBluetoothCall(call, result)
        } else if (pendingPermission != null) {
            result.error("permission_pending", "Bluetooth permission is already pending.", null)
        } else {
            pendingPermission = call to result
            requestPermissions(arrayOf(Manifest.permission.BLUETOOTH_CONNECT), BLUETOOTH_REQUEST)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != BLUETOOTH_REQUEST) return
        val (call, result) = pendingPermission ?: return
        pendingPermission = null
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            handleBluetoothCall(call, result)
        } else {
            result.error("permission_denied", "Allow Nearby devices access to use Bluetooth printing.", null)
        }
    }

    @SuppressLint("MissingPermission")
    private fun handleBluetoothCall(call: MethodCall, result: MethodChannel.Result) {
        Thread {
            try {
                val adapter = getSystemService(BluetoothManager::class.java)?.adapter
                if (adapter == null || !adapter.isEnabled) {
                    result.error("bluetooth_unavailable", "Turn on Bluetooth to use a paired printer.", null)
                    return@Thread
                }

                val devices = adapter.bondedDevices
                if (call.method == "listPrinters") {
                    result.success(devices.map { device ->
                        mapOf(
                            "id" to device.address,
                            "name" to "${device.name ?: "Bluetooth device"} (${device.address})",
                        )
                    })
                    return@Thread
                }

                val address = call.argument<String>("printer")
                val bytes = call.argument<ByteArray>("bytes")
                val device = devices.firstOrNull { it.address == address }
                if (device == null || bytes == null || bytes.isEmpty()) {
                    result.error("invalid_printer", "Choose a paired Bluetooth printer and try again.", null)
                    return@Thread
                }

                device.createRfcommSocketToServiceRecord(SERIAL_PORT_PROFILE).use { socket ->
                    socket.connect()
                    socket.outputStream.write(bytes)
                    socket.outputStream.flush()
                }
                result.success(null)
            } catch (error: IOException) {
                result.error(
                    "bluetooth_io",
                    "Could not send the test. Check that the printer is on and supports Bluetooth Classic (SPP).",
                    null,
                )
            } catch (error: SecurityException) {
                result.error("permission_denied", "Allow Nearby devices access to use Bluetooth printing.", null)
            }
        }.start()
    }

    private companion object {
        const val BLUETOOTH_REQUEST = 100
        val SERIAL_PORT_PROFILE: UUID = UUID.fromString("00001101-0000-1000-8000-00805f9b34fb")
    }
}
