$ErrorActionPreference = "Stop"

$projectRoot = Join-Path (Get-Location) "PingRem"
Write-Host "Membuat proyek Android PingRem di: $projectRoot" -ForegroundColor Cyan

$dirs = @(
    "app\src\main\java\com\pingrem\sim",
    "app\src\main\res\drawable",
    "app\src\main\res\layout",
    "app\src\main\res\values",
    "gradle\wrapper"
)

foreach ($dir in $dirs) {
    New-Item -ItemType Directory -Force -Path (Join-Path $projectRoot $dir) | Out-Null
}

function Write-Utf8File([string]$relPath, [string]$content) {
    $fullPath = Join-Path $projectRoot $relPath
    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($fullPath, $content.TrimStart("`r","`n"), $utf8NoBom)
}

Write-Utf8File "settings.gradle.kts" @'
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "PingRem"
include(":app")
'@

Write-Utf8File "build.gradle.kts" @'
plugins {
    id("com.android.application") version "8.6.0" apply false
    id("org.jetbrains.kotlin.android") version "1.9.24" apply false
}
'@

Write-Utf8File "gradle.properties" @'
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
android.nonTransitiveRClass=true
'@

Write-Utf8File "gradle\wrapper\gradle-wrapper.properties" @'
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.7-bin.zip
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
'@

Write-Utf8File "app\build.gradle.kts" @'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.pingrem.sim"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.pingrem.sim"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        debug {
            isMinifyEnabled = false
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildFeatures {
        viewBinding = true
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("com.google.android.material:material:1.12.0")
    implementation("androidx.constraintlayout:constraintlayout:2.1.4")
}
'@

Write-Utf8File "app\proguard-rules.pro" @'
-keep class com.pingrem.sim.** { *; }
'@

Write-Utf8File "app\src\main\AndroidManifest.xml" @'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:tools="http://schemas.android.com/tools">

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

    <application
        android:allowBackup="true"
        android:icon="@mipmap/ic_launcher"
        android:label="@string/app_name"
        android:roundIcon="@mipmap/ic_launcher_round"
        android:supportsRtl="true"
        android:theme="@style/Theme.PingRem"
        tools:targetApi="35">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:windowSoftInputMode="adjustResize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <service
            android:name=".PingRemVpnService"
            android:exported="false"
            android:foregroundServiceType="specialUse"
            android:permission="android.permission.BIND_VPN_SERVICE">
            <intent-filter>
                <action android:name="android.net.VpnService" />
            </intent-filter>
            <property
                android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE"
                android:value="Network latency and packet hold simulation for testing target apps" />
        </service>

        <service
            android:name=".FloatingOverlayService"
            android:exported="false"
            android:foregroundServiceType="specialUse">
            <property
                android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE"
                android:value="Floating overlay control for toggling packet hold state" />
        </service>

    </application>
</manifest>
'@

Write-Utf8File "app\src\main\res\values\colors.xml" @'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="bg_dark_primary">#0B0E14</color>
    <color name="bg_dark_card">#141923</color>
    <color name="bg_dark_input">#0E121A</color>
    <color name="stroke_subtle">#252E3E</color>
    <color name="text_primary">#F3F6FA</color>
    <color name="text_secondary">#9BA7B8</color>
    <color name="accent_cyan">#00E5FF</color>
    <color name="neon_green">#00E676</color>
    <color name="neon_red">#FF1744</color>
    <color name="overlay_glass_bg">#D9141414</color>
</resources>
'@

Write-Utf8File "app\src\main\res\values\strings.xml" @'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">PingRem</string>
    <string name="app_subtitle">Network Latency &amp; Packet Hold Simulator</string>
    <string name="status_normal">NORMAL</string>
    <string name="status_pause">PAUSE</string>
</resources>
'@

Write-Utf8File "app\src\main\res\values\themes.xml" @'
<?xml version="1.0" encoding="utf-8"?>
<resources xmlns:tools="http://schemas.android.com/tools">
    <style name="Theme.PingRem" parent="Theme.Material3.Dark.NoActionBar">
        <item name="colorPrimary">@color/accent_cyan</item>
        <item name="colorSecondary">@color/neon_green</item>
        <item name="android:windowBackground">@color/bg_dark_primary</item>
        <item name="android:statusBarColor">@color/bg_dark_primary</item>
        <item name="android:navigationBarColor">@color/bg_dark_primary</item>
        <item name="android:windowLightStatusBar" tools:targetApi="23">false</item>
    </style>
</resources>
'@

Write-Utf8File "app\src\main\res\drawable\bg_overlay_normal.xml" @'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="oval">
    <solid android:color="@color/overlay_glass_bg" />
    <stroke
        android:width="3dp"
        android:color="@color/neon_green" />
</shape>
'@

Write-Utf8File "app\src\main\res\drawable\bg_overlay_pause.xml" @'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="oval">
    <solid android:color="@color/overlay_glass_bg" />
    <stroke
        android:width="3dp"
        android:color="@color/neon_red" />
</shape>
'@

Write-Utf8File "app\src\main\res\drawable\ic_play_neon.xml" @'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="32dp"
    android:height="32dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="@color/neon_green"
        android:pathData="M8,5.14v13.72c0,0.8 0.87,1.29 1.55,0.86l10.78,-6.86c0.63,-0.4 0.63,-1.32 0,-1.72L9.55,4.28C8.87,3.85 8,4.34 8,5.14z" />
</vector>
'@

Write-Utf8File "app\src\main\res\drawable\ic_pause_neon.xml" @'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="32dp"
    android:height="32dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="@color/neon_red"
        android:pathData="M6,19h4V5H6v14zm8,-14v14h4V5h-4z" />
</vector>
'@

Write-Utf8File "app\src\main\res\drawable\bg_card_dark.xml" @'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/bg_dark_card" />
    <stroke
        android:width="1dp"
        android:color="@color/stroke_subtle" />
    <corners android:radius="16dp" />
</shape>
'@

Write-Utf8File "app\src\main\res\layout\layout_floating_button.xml" @'
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/floatingRoot"
    android:layout_width="80dp"
    android:layout_height="80dp"
    android:background="@drawable/bg_overlay_normal"
    android:clickable="true"
    android:elevation="12dp"
    android:focusable="true">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:gravity="center"
        android:orientation="vertical"
        android:padding="4dp">

        <ImageView
            android:id="@+id/ivStateIcon"
            android:layout_width="30dp"
            android:layout_height="30dp"
            android:contentDescription="@string/app_name"
            android:src="@drawable/ic_play_neon" />

        <TextView
            android:id="@+id/tvStateLabel"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="2dp"
            android:fontFamily="sans-serif-black"
            android:letterSpacing="0.08"
            android:text="@string/status_normal"
            android:textColor="@color/neon_green"
            android:textSize="10sp" />
    </LinearLayout>
</FrameLayout>
'@

Write-Utf8File "app\src\main\res\layout\activity_main.xml" @'
<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/bg_dark_primary"
    android:fillViewport="true">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:padding="20dp">

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:fontFamily="sans-serif-black"
            android:letterSpacing="0.04"
            android:text="@string/app_name"
            android:textColor="@color/text_primary"
            android:textSize="28sp" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="2dp"
            android:text="@string/app_subtitle"
            android:textColor="@color/text_secondary"
            android:textSize="13sp" />

        <!-- Status Card -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="20dp"
            android:background="@drawable/bg_card_dark"
            android:orientation="vertical"
            android:padding="16dp">

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="STATUS SISTEM"
                android:textColor="@color/text_secondary"
                android:textSize="11sp"
                android:textStyle="bold" />

            <TextView
                android:id="@+id/tvModeStatus"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginTop="6dp"
                android:fontFamily="sans-serif-black"
                android:text="MODE: NORMAL (INTERNET LANCAR)"
                android:textColor="@color/neon_green"
                android:textSize="15sp" />

            <TextView
                android:id="@+id/tvPermissionStatus"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginTop="6dp"
                android:text="Overlay: Memeriksa... | VPN: Memeriksa..."
                android:textColor="@color/text_secondary"
                android:textSize="12sp" />
        </LinearLayout>

        <!-- Permissions Card -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="14dp"
            android:background="@drawable/bg_card_dark"
            android:orientation="vertical"
            android:padding="16dp">

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="1. IZIN SISTEM WAJIB"
                android:textColor="@color/accent_cyan"
                android:textSize="12sp"
                android:textStyle="bold" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/btnGrantOverlay"
                style="@style/Widget.Material3.Button.OutlinedButton"
                android:layout_width="match_parent"
                android:layout_height="48dp"
                android:layout_marginTop="10dp"
                android:text="Minta Izin Tampil di Atas Aplikasi Lain"
                android:textColor="@color/text_primary"
                app:strokeColor="@color/stroke_subtle" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/btnGrantVpn"
                style="@style/Widget.Material3.Button.OutlinedButton"
                android:layout_width="match_parent"
                android:layout_height="48dp"
                android:layout_marginTop="8dp"
                android:text="Minta Izin Koneksi VPN (TUN)"
                android:textColor="@color/text_primary"
                app:strokeColor="@color/stroke_subtle" />
        </LinearLayout>

        <!-- Target & Overlay Config Card -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="14dp"
            android:background="@drawable/bg_card_dark"
            android:orientation="vertical"
            android:padding="16dp">

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="2. TARGET APLIKASI &amp; TAMPILAN TOMBOL"
                android:textColor="@color/accent_cyan"
                android:textSize="12sp"
                android:textStyle="bold" />

            <com.google.android.material.textfield.TextInputLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:hint="Package Name Aplikasi Target"
                android:textColorHint="@color/text_secondary"
                app:boxBackgroundColor="@color/bg_dark_input"
                app:boxBackgroundMode="outline"
                app:boxCornerRadiusBottomEnd="10dp"
                app:boxCornerRadiusBottomStart="10dp"
                app:boxCornerRadiusTopEnd="10dp"
                app:boxCornerRadiusTopStart="10dp"
                app:boxStrokeColor="@color/accent_cyan">

                <com.google.android.material.textfield.TextInputEditText
                    android:id="@+id/etTargetPackage"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:hint="com.contoh.kasseninpro"
                    android:inputType="text"
                    android:singleLine="true"
                    android:textColor="@color/text_primary"
                    android:textColorHint="#667385" />
            </com.google.android.material.textfield.TextInputLayout>

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="16dp"
                android:gravity="space_between"
                android:orientation="horizontal">

                <TextView
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:text="Transparansi Tombol Melayang (Opacity)"
                    android:textColor="@color/text_primary"
                    android:textSize="13sp" />

                <TextView
                    android:id="@+id/tvOpacityValue"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:fontFamily="monospace"
                    android:text="85%"
                    android:textColor="@color/accent_cyan"
                    android:textSize="13sp"
                    android:textStyle="bold" />
            </LinearLayout>

            <com.google.android.material.slider.Slider
                android:id="@+id/sliderOpacity"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="4dp"
                android:value="85"
                android:valueFrom="25"
                android:valueTo="100"
                app:thumbColor="@color/accent_cyan"
                app:trackColorActive="@color/accent_cyan"
                app:trackColorInactive="@color/stroke_subtle" />
        </LinearLayout>

        <!-- Primary Action Button -->
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnToggleOverlay"
            android:layout_width="match_parent"
            android:layout_height="56dp"
            android:layout_marginTop="20dp"
            android:backgroundTint="@color/neon_green"
            android:fontFamily="sans-serif-black"
            android:text="MUNCULKAN TOMBOL PINGREM"
            android:textColor="#07110B"
            android:textSize="14sp"
            app:cornerRadius="14dp" />

    </LinearLayout>
</ScrollView>
'@

Write-Utf8File "app\src\main\java\com\pingrem\sim\PingRemPrefs.kt" @'
package com.pingrem.sim

import android.content.Context
import android.content.Intent

object PingRemPrefs {
    private const val PREFS_NAME = "pingrem_prefs"
    private const val KEY_TARGET_PACKAGE = "target_package"
    private const val KEY_OPACITY_PERCENT = "opacity_percent"
    private const val KEY_REM_ACTIVE = "rem_active"
    private const val KEY_OVERLAY_VISIBLE = "overlay_visible"

    const val ACTION_STATE_CHANGED = "com.pingrem.sim.ACTION_STATE_CHANGED"
    const val ACTION_OPACITY_CHANGED = "com.pingrem.sim.ACTION_OPACITY_CHANGED"
    const val EXTRA_REM_ACTIVE = "extra_rem_active"
    const val EXTRA_OPACITY = "extra_opacity"

    fun getTargetPackage(context: Context): String {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getString(KEY_TARGET_PACKAGE, "com.contoh.kasseninpro")?.trim().orEmpty()
    }

    fun setTargetPackage(context: Context, pkg: String) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_TARGET_PACKAGE, pkg.trim())
            .apply()
    }

    fun getOpacityPercent(context: Context): Int {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getInt(KEY_OPACITY_PERCENT, 85).coerceIn(25, 100)
    }

    fun setOpacityPercent(context: Context, percent: Int) {
        val clamped = percent.coerceIn(25, 100)
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putInt(KEY_OPACITY_PERCENT, clamped)
            .apply()
        context.sendBroadcast(Intent(ACTION_OPACITY_CHANGED).apply {
            setPackage(context.packageName)
            putExtra(EXTRA_OPACITY, clamped)
        })
    }

    fun isRemActive(context: Context): Boolean {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getBoolean(KEY_REM_ACTIVE, false)
    }

    fun setRemActive(context: Context, active: Boolean) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_REM_ACTIVE, active)
            .apply()
        context.sendBroadcast(Intent(ACTION_STATE_CHANGED).apply {
            setPackage(context.packageName)
            putExtra(EXTRA_REM_ACTIVE, active)
        })
    }

    fun isOverlayVisible(context: Context): Boolean {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getBoolean(KEY_OVERLAY_VISIBLE, false)
    }

    fun setOverlayVisible(context: Context, visible: Boolean) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_OVERLAY_VISIBLE, visible)
            .apply()
    }
}
'@

Write-Utf8File "app\src\main\java\com\pingrem\sim\PingRemVpnService.kt" @'
package com.pingrem.sim

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import android.util.Log
import androidx.core.app.NotificationCompat
import java.io.FileInputStream
import java.net.InetSocketAddress
import java.nio.channels.DatagramChannel
import java.util.concurrent.ConcurrentLinkedQueue
import java.util.concurrent.atomic.AtomicBoolean

class PingRemVpnService : VpnService() {

    companion object {
        private const val TAG = "PingRemVpnService"
        private const val CHANNEL_ID = "pingrem_vpn_channel"
        private const val NOTIFICATION_ID = 1001

        const val ACTION_START_HOLD = "com.pingrem.sim.ACTION_START_HOLD"
        const val ACTION_STOP_HOLD = "com.pingrem.sim.ACTION_STOP_HOLD"
        const val EXTRA_TARGET_PACKAGE = "extra_target_package"

        @Volatile
        var isHoldingPackets: Boolean = false
            private set

        fun startPacketHold(context: Context, targetPackage: String) {
            val intent = Intent(context, PingRemVpnService::class.java).apply {
                action = ACTION_START_HOLD
                putExtra(EXTRA_TARGET_PACKAGE, targetPackage.trim())
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stopPacketHold(context: Context) {
            val intent = Intent(context, PingRemVpnService::class.java).apply {
                action = ACTION_STOP_HOLD
            }
            context.startService(intent)
        }
    }

    private var vpnInterface: ParcelFileDescriptor? = null
    private val workerRunning = AtomicBoolean(false)
    private var holdThread: Thread? = null
    private val heldPackets = ConcurrentLinkedQueue<ByteArray>()

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_START_HOLD -> {
                val targetPkg = intent.getStringExtra(EXTRA_TARGET_PACKAGE)
                    ?.trim()
                    .orEmpty()
                    .ifEmpty { PingRemPrefs.getTargetPackage(this) }
                ensureForeground()
                activateTunnelAndHold(targetPkg)
            }
            ACTION_STOP_HOLD -> {
                deactivateTunnelImmediate()
                stopForeground(STOP_FOREGROUND_REMOVE)
                stopSelf()
            }
        }
        return START_NOT_STICKY
    }

    private fun activateTunnelAndHold(targetPackage: String) {
        deactivateTunnelImmediate()

        try {
            val builder = Builder()
                .setSession("PingRem Packet Hold")
                .addAddress("10.215.0.2", 32)
                .addRoute("0.0.0.0", 0)
                .setMtu(1400)

            if (targetPackage.isNotEmpty() && isPackageInstalled(targetPackage)) {
                try {
                    builder.addAllowedApplication(targetPackage)
                    Log.d(TAG, "Menahan trafik khusus aplikasi target: $targetPackage")
                } catch (e: PackageManager.NameNotFoundException) {
                    Log.w(TAG, "Package tidak ditemukan ($targetPackage), fallback ke seluruh trafik", e)
                }
            } else if (targetPackage.isNotEmpty()) {
                Log.w(TAG, "Package $targetPackage belum terpasang di perangkat")
            }

            val pfd = builder.establish()
            if (pfd == null) {
                Log.e(TAG, "Gagal membuka antarmuka TUN (izin VPN belum diberikan)")
                PingRemPrefs.setRemActive(this, false)
                isHoldingPackets = false
                return
            }

            vpnInterface = pfd
            isHoldingPackets = true
            PingRemPrefs.setRemActive(this, true)
            workerRunning.set(true)

            holdThread = Thread({
                runPacketHoldLoop(pfd)
            }, "PingRem-PacketHold-Thread").apply {
                isDaemon = true
                start()
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error saat mengaktifkan TUN VPN", e)
            deactivateTunnelImmediate()
        }
    }

    private fun runPacketHoldLoop(pfd: ParcelFileDescriptor) {
        val inputStream = FileInputStream(pfd.fileDescriptor)
        val buffer = ByteArray(32767)
        var upstreamChannel: DatagramChannel? = null

        try {
            upstreamChannel = DatagramChannel.open()
            protect(upstreamChannel.socket())
            upstreamChannel.configureBlocking(false)

            while (workerRunning.get() && !Thread.currentThread().isInterrupted) {
                val bytesRead = try {
                    inputStream.read(buffer)
                } catch (e: Exception) {
                    break
                }

                if (bytesRead > 0) {
                    // Simpan paket sementara di antrean (packet hold) selama mode Rem Aktif
                    val packetCopy = buffer.copyOf(bytesRead)
                    if (heldPackets.size > 4096) {
                        heldPackets.poll()
                    }
                    heldPackets.offer(packetCopy)
                } else {
                    Thread.sleep(5)
                }
            }
        } catch (_: InterruptedException) {
            // Keluar bersih saat dihentikan
        } catch (e: Exception) {
            Log.d(TAG, "Loop penahan paket berhenti: ${e.message}")
        } finally {
            try {
                upstreamChannel?.close()
            } catch (_: Exception) {
            }
            try {
                inputStream.close()
            } catch (_: Exception) {
            }
        }
    }

    private fun deactivateTunnelImmediate() {
        workerRunning.set(false)
        isHoldingPackets = false
        PingRemPrefs.setRemActive(this, false)

        holdThread?.interrupt()
        holdThread = null

        heldPackets.clear()

        try {
            vpnInterface?.close()
        } catch (_: Exception) {
        } finally {
            vpnInterface = null
        }
    }

    private fun isPackageInstalled(packageName: String): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(packageName, 0)
            }
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun ensureForeground() {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "PingRem VPN Hold Service",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Menahan paket jaringan saat mode PAUSE aktif"
            }
            manager.createNotificationChannel(channel)
        }

        val notification: Notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("PingRem • Mode Rem (PAUSE)")
            .setContentText("Menahan paket jaringan aplikasi target...")
            .setSmallIcon(android.R.drawable.stat_sys_warning)
            .setOngoing(true)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    override fun onRevoke() {
        deactivateTunnelImmediate()
        super.onRevoke()
    }

    override fun onDestroy() {
        deactivateTunnelImmediate()
        super.onDestroy()
    }
}
'@

Write-Utf8File "app\src\main\java\com\pingrem\sim\FloatingOverlayService.kt" @'
package com.pingrem.sim

import android.animation.ValueAnimator
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.provider.Settings
import android.view.Gravity
import android.view.LayoutInflater
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.view.animation.DecelerateInterpolator
import android.widget.ImageView
import android.widget.TextView
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import kotlin.math.abs

class FloatingOverlayService : Service() {

    companion object {
        private const val CHANNEL_ID = "pingrem_overlay_channel"
        private const val NOTIFICATION_ID = 2001

        fun startOverlay(context: Context) {
            val intent = Intent(context, FloatingOverlayService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stopOverlay(context: Context) {
            context.stopService(Intent(context, FloatingOverlayService::class.java))
        }
    }

    private lateinit var windowManager: WindowManager
    private var overlayView: View? = null
    private var params: WindowManager.LayoutParams? = null
    private var isAddedToWindow = false

    private val stateReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.action) {
                PingRemPrefs.ACTION_STATE_CHANGED -> updateVisualState(PingRemPrefs.isRemActive(this@FloatingOverlayService))
                PingRemPrefs.ACTION_OPACITY_CHANGED -> applyOpacity(PingRemPrefs.getOpacityPercent(this@FloatingOverlayService))
            }
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager

        if (!Settings.canDrawOverlays(this)) {
            PingRemPrefs.setOverlayVisible(this, false)
            stopSelf()
            return
        }

        ensureForeground()
        registerReceivers()
        createAndAttachOverlay()
        PingRemPrefs.setOverlayVisible(this, true)
    }

    private fun registerReceivers() {
        val filter = IntentFilter().apply {
            addAction(PingRemPrefs.ACTION_STATE_CHANGED)
            addAction(PingRemPrefs.ACTION_OPACITY_CHANGED)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(stateReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            registerReceiver(stateReceiver, filter)
        }
    }

    private fun createAndAttachOverlay() {
        if (isAddedToWindow) return

        val inflater = LayoutInflater.from(this)
        val view = inflater.inflate(R.layout.layout_floating_button, null)

        val sizePx = dpToPx(80)
        val typeFlag = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val layoutParams = WindowManager.LayoutParams(
            sizePx,
            sizePx,
            typeFlag,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = dpToPx(12)
            y = getScreenHeightPx() / 2 - (sizePx / 2)
        }

        setupTouchBehavior(view, layoutParams)

        windowManager.addView(view, layoutParams)
        overlayView = view
        params = layoutParams
        isAddedToWindow = true

        updateVisualState(PingRemPrefs.isRemActive(this))
        applyOpacity(PingRemPrefs.getOpacityPercent(this))
    }

    private fun setupTouchBehavior(view: View, layoutParams: WindowManager.LayoutParams) {
        var initialX = 0
        var initialY = 0
        var initialTouchX = 0f
        var initialTouchY = 0f
        var isDragging = false
        val touchSlop = dpToPx(8)

        view.setOnTouchListener { v, event ->
            when (event.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    initialX = layoutParams.x
                    initialY = layoutParams.y
                    initialTouchX = event.rawX
                    initialTouchY = event.rawY
                    isDragging = false
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val dx = (event.rawX - initialTouchX).toInt()
                    val dy = (event.rawY - initialTouchY).toInt()
                    if (!isDragging && (abs(dx) > touchSlop || abs(dy) > touchSlop)) {
                        isDragging = true
                    }
                    if (isDragging) {
                        val maxY = (getScreenHeightPx() - v.height - dpToPx(24)).coerceAtLeast(dpToPx(24))
                        layoutParams.x = (initialX + dx).coerceIn(0, getScreenWidthPx() - v.width)
                        layoutParams.y = (initialY + dy).coerceIn(dpToPx(24), maxY)
                        if (isAddedToWindow) {
                            windowManager.updateViewLayout(v, layoutParams)
                        }
                    }
                    true
                }
                MotionEvent.ACTION_UP -> {
                    if (!isDragging) {
                        v.performClick()
                        toggleRemMode()
                    } else {
                        snapToEdge(v, layoutParams)
                    }
                    true
                }
                MotionEvent.ACTION_CANCEL -> {
                    if (isDragging) {
                        snapToEdge(v, layoutParams)
                    }
                    true
                }
                else -> false
            }
        }
    }

    private fun snapToEdge(view: View, layoutParams: WindowManager.LayoutParams) {
        val screenW = getScreenWidthPx()
        val margin = dpToPx(8)
        val centerX = layoutParams.x + (view.width / 2)
        val targetX = if (centerX < screenW / 2) {
            margin
        } else {
            (screenW - view.width - margin).coerceAtLeast(margin)
        }

        val startX = layoutParams.x
        ValueAnimator.ofInt(startX, targetX).apply {
            duration = 180
            interpolator = DecelerateInterpolator()
            addUpdateListener { animator ->
                if (!isAddedToWindow) return@addUpdateListener
                layoutParams.x = animator.animatedValue as Int
                try {
                    windowManager.updateViewLayout(view, layoutParams)
                } catch (_: Exception) {
                }
            }
            start()
        }
    }

    private fun toggleRemMode() {
        val currentlyActive = PingRemPrefs.isRemActive(this)
        if (!currentlyActive) {
            // Cek izin VPN sebelum mengaktifkan mode Rem (PAUSE)
            val prepareIntent = VpnService.prepare(this)
            if (prepareIntent != null) {
                val launchMain = Intent(this, MainActivity::class.java).apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(launchMain)
                return
            }
            val targetPkg = PingRemPrefs.getTargetPackage(this)
            PingRemVpnService.startPacketHold(this, targetPkg)
            updateVisualState(true)
        } else {
            PingRemVpnService.stopPacketHold(this)
            updateVisualState(false)
        }
    }

    private fun updateVisualState(isRemActive: Boolean) {
        val root = overlayView?.findViewById<View>(R.id.floatingRoot) ?: return
        val icon = overlayView?.findViewById<ImageView>(R.id.ivStateIcon) ?: return
        val label = overlayView?.findViewById<TextView>(R.id.tvStateLabel) ?: return

        if (isRemActive) {
            root.setBackgroundResource(R.drawable.bg_overlay_pause)
            icon.setImageResource(R.drawable.ic_pause_neon)
            val red = ContextCompat.getColor(this, R.color.neon_red)
            label.text = getString(R.string.status_pause)
            label.setTextColor(red)
        } else {
            root.setBackgroundResource(R.drawable.bg_overlay_normal)
            icon.setImageResource(R.drawable.ic_play_neon)
            val green = ContextCompat.getColor(this, R.color.neon_green)
            label.text = getString(R.string.status_normal)
            label.setTextColor(green)
        }
    }

    private fun applyOpacity(opacityPercent: Int) {
        overlayView?.alpha = (opacityPercent.coerceIn(25, 100)) / 100f
    }

    private fun ensureForeground() {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "PingRem Floating Button",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Menjaga tombol melayang PingRem tetap aktif"
            }
            manager.createNotificationChannel(channel)
        }

        val openAppIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            openAppIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val notification: Notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("PingRem Overlay Aktif")
            .setContentText("Ketuk tombol melayang untuk toggle NORMAL / PAUSE")
            .setSmallIcon(android.R.drawable.ic_menu_compass)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun dpToPx(dp: Int): Int {
        return (dp * resources.displayMetrics.density).toInt()
    }

    private fun getScreenWidthPx(): Int {
        return resources.displayMetrics.widthPixels
    }

    private fun getScreenHeightPx(): Int {
        return resources.displayMetrics.heightPixels
    }

    override fun onDestroy() {
        PingRemPrefs.setOverlayVisible(this, false)
        try {
            unregisterReceiver(stateReceiver)
        } catch (_: Exception) {
        }
        if (isAddedToWindow && overlayView != null) {
            try {
                windowManager.removeView(overlayView)
            } catch (_: Exception) {
            }
            isAddedToWindow = false
        }
        overlayView = null
        stopForeground(STOP_FOREGROUND_REMOVE)
        super.onDestroy()
    }
}
'@

Write-Utf8File "app\src\main\java\com\pingrem\sim\MainActivity.kt" @'
package com.pingrem.sim

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.net.VpnService
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.text.Editable
import android.text.TextWatcher
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import com.pingrem.sim.databinding.ActivityMainBinding

class MainActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMainBinding

    private val vpnPermissionLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { result ->
        if (result.resultCode == Activity.RESULT_OK) {
            Toast.makeText(this, "Izin VPN diberikan", Toast.LENGTH_SHORT).show()
        } else {
            Toast.makeText(this, "Izin VPN ditolak", Toast.LENGTH_SHORT).show()
        }
        refreshStatusUi()
    }

    private val overlayPermissionLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) {
        refreshStatusUi()
    }

    private val stateReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == PingRemPrefs.ACTION_STATE_CHANGED) {
                refreshStatusUi()
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        setupInputs()
        setupButtons()
        registerStateReceiver()
        refreshStatusUi()
    }

    override fun onResume() {
        super.onResume()
        refreshStatusUi()
    }

    private fun registerStateReceiver() {
        val filter = IntentFilter(PingRemPrefs.ACTION_STATE_CHANGED)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(stateReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            registerReceiver(stateReceiver, filter)
        }
    }

    private fun setupInputs() {
        val savedPkg = PingRemPrefs.getTargetPackage(this)
        binding.etTargetPackage.setText(savedPkg)
        binding.etTargetPackage.addTextChangedListener(object : TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) = Unit
            override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) = Unit
            override fun afterTextChanged(s: Editable?) {
                PingRemPrefs.setTargetPackage(this@MainActivity, s?.toString().orEmpty())
            }
        })

        val savedOpacity = PingRemPrefs.getOpacityPercent(this)
        binding.sliderOpacity.value = savedOpacity.toFloat()
        binding.tvOpacityValue.text = "$savedOpacity%"
        binding.sliderOpacity.addOnChangeListener { _, value, _ ->
            val pct = value.toInt()
            binding.tvOpacityValue.text = "$pct%"
            PingRemPrefs.setOpacityPercent(this, pct)
        }
    }

    private fun setupButtons() {
        binding.btnGrantOverlay.setOnClickListener {
            if (Settings.canDrawOverlays(this)) {
                Toast.makeText(this, "Izin overlay sudah aktif", Toast.LENGTH_SHORT).show()
            } else {
                val intent = Intent(
                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    Uri.parse("package:$packageName")
                )
                overlayPermissionLauncher.launch(intent)
            }
        }

        binding.btnGrantVpn.setOnClickListener {
            val prepareIntent = VpnService.prepare(this)
            if (prepareIntent != null) {
                vpnPermissionLauncher.launch(prepareIntent)
            } else {
                Toast.makeText(this, "Izin VPN sudah disetujui", Toast.LENGTH_SHORT).show()
                refreshStatusUi()
            }
        }

        binding.btnToggleOverlay.setOnClickListener {
            val currentPkg = binding.etTargetPackage.text?.toString()?.trim().orEmpty()
            PingRemPrefs.setTargetPackage(this, currentPkg)

            if (PingRemPrefs.isOverlayVisible(this)) {
                if (PingRemPrefs.isRemActive(this)) {
                    PingRemVpnService.stopPacketHold(this)
                }
                FloatingOverlayService.stopOverlay(this)
                PingRemPrefs.setOverlayVisible(this, false)
            } else {
                if (!Settings.canDrawOverlays(this)) {
                    Toast.makeText(this, "Aktifkan izin Tampil di Atas Aplikasi Lain dulu", Toast.LENGTH_SHORT).show()
                    val intent = Intent(
                        Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                        Uri.parse("package:$packageName")
                    )
                    overlayPermissionLauncher.launch(intent)
                    return@setOnClickListener
                }
                FloatingOverlayService.startOverlay(this)
                PingRemPrefs.setOverlayVisible(this, true)
            }
            refreshStatusUi()
        }
    }

    private fun refreshStatusUi() {
        val hasOverlay = Settings.canDrawOverlays(this)
        val hasVpn = VpnService.prepare(this) == null
        val isRemActive = PingRemPrefs.isRemActive(this)
        val isOverlayVisible = PingRemPrefs.isOverlayVisible(this)

        val overlayText = if (hasOverlay) "Overlay: Aktif" else "Overlay: Belum"
        val vpnText = if (hasVpn) "VPN: Siap" else "VPN: Belum"
        binding.tvPermissionStatus.text = "$overlayText | $vpnText"

        if (isRemActive) {
            binding.tvModeStatus.text = "MODE: PAUSE (PAKET DITAHAN)"
            binding.tvModeStatus.setTextColor(ContextCompat.getColor(this, R.color.neon_red))
        } else {
            binding.tvModeStatus.text = "MODE: NORMAL (INTERNET LANCAR)"
            binding.tvModeStatus.setTextColor(ContextCompat.getColor(this, R.color.neon_green))
        }

        if (isOverlayVisible) {
            binding.btnToggleOverlay.text = "SEMBUNYIKAN TOMBOL PINGREM"
            binding.btnToggleOverlay.backgroundTintList =
                ContextCompat.getColorStateList(this, R.color.neon_red)
            binding.btnToggleOverlay.setTextColor(ContextCompat.getColor(this, R.color.text_primary))
        } else {
            binding.btnToggleOverlay.text = "MUNCULKAN TOMBOL PINGREM"
            binding.btnToggleOverlay.backgroundTintList =
                ContextCompat.getColorStateList(this, R.color.neon_green)
            binding.btnToggleOverlay.setTextColor(ContextCompat.getColor(this, android.R.color.black))
        }
    }

    override fun onDestroy() {
        try {
            unregisterReceiver(stateReceiver)
        } catch (_: Exception) {
        }
        super.onDestroy()
    }
}
'@

Write-Host ""
Write-Host "Selesai! Struktur proyek PingRem berhasil dibuat di: $projectRoot" -ForegroundColor Green
Write-Host "Buka folder '$projectRoot' di Android Studio atau jalankan 'gradle assembleDebug' (jika Gradle sudah terpasang) untuk menghasilkan APK." -ForegroundColor Yellow
