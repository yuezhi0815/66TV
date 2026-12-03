/*
 * FLauncher
 * Copyright (C) 2021  Oscar Rojas
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

package com.leanbitlab.ltvL;

import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.ComponentName;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.pm.*;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.net.ConnectivityManager;
import android.net.NetworkCapabilities;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import android.util.Log;
import android.util.Pair;
import android.media.tv.TvInputManager;
import android.media.tv.TvInputInfo;
import android.media.tv.TvContract;
import android.database.ContentObserver;
import android.os.Bundle;
import android.os.Environment;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.view.Window;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.view.WindowManager;

import androidx.annotation.NonNull;
import androidx.annotation.RequiresApi;
import androidx.core.content.FileProvider;
import android.Manifest;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.Response;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.io.ByteArrayOutputStream;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.FileReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.LinkedHashMap;
import android.app.usage.NetworkStats;
import android.app.usage.NetworkStatsManager;
import android.app.AppOpsManager;
import android.os.RemoteException;
import android.util.Base64;
import org.json.JSONArray;
import org.json.JSONObject;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.embedding.engine.FlutterEngineCache;
import io.flutter.embedding.engine.dart.DartExecutor;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodChannel;

import java.io.ByteArrayOutputStream;
import java.io.Serializable;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletionService;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorCompletionService;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

import android.service.notification.StatusBarNotification;
import android.content.ComponentName;

public class MainActivity extends FlutterActivity {
    private static final String CACHED_ENGINE_ID = "ltv_main_engine";
    private static final int REQUEST_LEGACY_INSTALL = 7421;
    private String legacyInstallPackage;
    private int legacyInstallVersionCode;
    private long legacyInstallStartedAt;

    /**
     * 进程级缓存引擎：activity 被 OEM ROM 重建（如 HOME 键重启动）时复用同一引擎，
     * 避免泄漏出第二个 Flutter isolate（会出现双份壁纸轮换定时器并发写盘）。
     */
    @Override
    public FlutterEngine provideFlutterEngine(@NonNull Context context) {
        FlutterEngineCache cache = FlutterEngineCache.getInstance();
        FlutterEngine engine = cache.get(CACHED_ENGINE_ID);
        if (engine == null) {
            engine = new FlutterEngine(context.getApplicationContext());
            engine.getDartExecutor().executeDartEntrypoint(
                    DartExecutor.DartEntrypoint.createDefault());
            cache.put(CACHED_ENGINE_ID, engine);
        }
        return engine;
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        // 强制隐藏系统状态栏：部分盒子 ROM 会无视 Flutter 的 immersive 请求，
        // 在顶部画一条纯黑状态栏压住壁纸，这里在原生层再隐藏一次。
        Window window = getWindow();
        if (Build.VERSION.SDK_INT >= 30) {
            window.setDecorFitsSystemWindows(false);
            WindowInsetsController controller = window.getInsetsController();
            if (controller != null) {
                controller.hide(WindowInsets.Type.statusBars());
                controller.setSystemBarsBehavior(
                        WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
            }
        } else {
            window.getDecorView().setSystemUiVisibility(
                    View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                            | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
                            | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                            | View.SYSTEM_UI_FLAG_FULLSCREEN
                            | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                            | View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY);
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN
                | WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS
                | WindowManager.LayoutParams.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS);
        if (Build.VERSION.SDK_INT >= 21) {
            window.setStatusBarColor(Color.TRANSPARENT);
        }
    }

    private final String METHOD_CHANNEL = "me.efesser.flauncher/method";
    private final String APPS_EVENT_CHANNEL = "me.efesser.flauncher/event_apps";
    private final String NETWORK_EVENT_CHANNEL = "me.efesser.flauncher/event_network";
    private final String NOTIFICATIONS_EVENT_CHANNEL = "me.efesser.flauncher/event_notifications";
    private final String NOTIF_PERM_EVENT_CHANNEL = "me.efesser.flauncher/event_notif_perm";
    private final String WEATHER_EVENT_CHANNEL = "me.efesser.flauncher/event_weather";
    private final String WATCH_NEXT_EVENT_CHANNEL = "me.efesser.flauncher/event_watch_next";
    private MethodChannel.Result pendingPermissionResult;
    private static final ExecutorService sIoExecutor = Executors.newFixedThreadPool(4);
    private final List<EventChannel.StreamHandler> streamHandlers = new ArrayList<>();

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        BinaryMessenger messenger = flutterEngine.getDartExecutor().getBinaryMessenger();

        new MethodChannel(messenger, METHOD_CHANNEL).setMethodCallHandler((call, result) -> {
            switch (call.method) {
                case "getDeviceId" -> result.success(DeviceUtils.getDeviceId(this));
                case "getApplications" -> result.success(getApplications());
                case "getApplicationBanner" -> result.success(getApplicationBanner(call.arguments()));
                case "getApplicationIcon" -> result.success(getApplicationIcon(call.arguments()));
                case "launchActivityFromAction" -> result.success(launchActivityFromAction(call.arguments()));
                case "launchApp" -> result.success(launchApp(call.arguments()));
                case "openUrl" -> result.success(openUrl(call.arguments()));
                case "launchTvBoxSearch" -> result.success(launchTvBoxSearch(call.arguments()));
                // 2026-11-23 当贝 ROM 已装隐身对策：先同步直拉快搜探活。
                case "tryLaunchShelltvSearch" -> result.success(tryLaunchShelltvSearch(call.arguments()));
                // 2026-11-23 用户要求:海报点击时若未装 shelltv 提示下载安装。
                case "isShelltvInstalled" -> result.success(isShelltvInstalled());
                case "getShelltvVersionCode" -> result.success(getShelltvVersionCode());
                case "fetchShelltvDownloadUrl" -> fetchShelltvDownloadUrl(result);
                // 2026-12-03 用户要求：启动后自检 66TV 升级（gitee releases
                // shelltv/66TV，取最新发行版版本号/概要与 APK 下载地址）。
                case "fetchOwnLatestRelease" -> fetchOwnLatestRelease(result);
                case "launchTvBoxHistory" -> result.success(launchTvBoxHistory());
                // 2026-11-24 用户要求：状态栏【直播】入口，与点播同款冷/热路径。
                case "launchTvBoxLive" -> result.success(launchTvBoxLive());
                // 2026-11-24 当贝 ROM 隐身对策：先同步直拉直播探活。
                case "tryLaunchShelltvLive" -> result.success(tryLaunchShelltvLive());
                case "openSettings" -> result.success(openSettings());
                case "openDevelopmentSettings" -> result.success(openDevelopmentSettings());
                case "getApkInfo" -> result.success(getApkInfo((String) call.arguments()));
                case "listFiles" -> result.success(listFiles((String) call.arguments()));
                case "installApk" -> result.success(installApk((String) call.arguments()));
                case "pollInstallResult" -> result.success(pollInstallResult());
                // 2026-11-24 系统安装入口：ApkInstallActivity 复制到缓存的待装 apk。
                case "consumePendingApkInstall" -> result.success(ApkInstallActivity.drainPending());
                // 2026-11-24 兜底：原生 PackageInstaller 不可用（session 创建失败 /
                // 被系统策略 block）时调起系统缺省安装界面；FileProvider 发
                // content:// 授权（file_paths.xml root-path 覆盖缓存与存储）。
                case "fallbackSystemInstall" -> result.success(fallbackSystemInstall((String) call.argument("path")));
                case "canInstallPackages" -> result.success(canInstallPackages());
                case "canReadExternalStorage" -> result.success(canReadExternalStorage());
                case "grantStorageAccess" -> grantStorageAccess(result);
                case "openAppSettings" -> result.success(openAppSettings());                case "openInstallUnknownAppsSettings" -> result.success(openInstallUnknownAppsSettings());
                case "openScreensaverSettings" -> result.success(openScreensaverSettings());
                case "openAppInfo" -> result.success(openAppInfo(call.arguments()));
                case "uninstallApp" -> result.success(uninstallApp(call.arguments()));
                case "isDefaultLauncher" -> result.success(isDefaultLauncher());
                case "checkForGetContentAvailability" -> result.success(checkForGetContentAvailability());
                case "startAmbientMode" -> result.success(startAmbientMode());
                case "getActiveNetworkInformation" -> result.success(getActiveNetworkInformation());
                case "getDailyDataUsage" -> {
                    long usage = getDailyDataUsage();
                    if (usage == -1) {
                        result.error("PERMISSION_DENIED", "Usage stats permission not granted", null);
                    } else {
                        result.success(usage);
                    }
                }
                case "getWeeklyDataUsage" -> {
                    long usage = getWeeklyDataUsage();
                    if (usage == -1) {
                        result.error("PERMISSION_DENIED", "Usage stats permission not granted", null);
                    } else {
                        result.success(usage);
                    }
                }
                case "getMonthlyDataUsage" -> {
                    long usage = getMonthlyDataUsage();
                    if (usage == -1) {
                        result.error("PERMISSION_DENIED", "Usage stats permission not granted", null);
                    } else {
                        result.success(usage);
                    }
                }
                case "checkUsageStatsPermission" -> result.success(checkUsageStatsPermission());
                case "requestUsageStatsPermission" -> {
                    requestUsageStatsPermission();
                    result.success(null);
                }
                case "checkWriteSettingsPermission" -> result.success(checkWriteSettingsPermission());
                case "requestWriteSettingsPermission" -> result.success(requestWriteSettingsPermission());
                case "setSystemBrightness" -> {
                    Integer brightness = call.argument("brightness");
                    if (brightness != null) {
                        result.success(setSystemBrightness(brightness));
                    } else {
                        result.error("INVALID_ARGUMENT", "Missing brightness", null);
                    }
                }
                case "openDefaultLauncherSettings" -> result.success(openDefaultLauncherSettings());
                case "openWifiSettings" -> result.success(openWifiSettings());
                case "openVpnSettings" -> result.success(openVpnSettings());
                case "getTvInputs" -> result.success(getTvInputs());
                case "launchTvInput" -> result.success(launchTvInput(call.arguments()));
                case "checkNotificationListenerPermission" -> result.success(checkNotificationListenerPermission());
                case "requestNotificationListenerPermission" -> result.success(requestNotificationListenerPermission());
                case "openAppNotificationSettings" -> result.success(openAppNotificationSettings());
                case "getActiveNotifications" -> result.success(getActiveNotifications());
                case "dismissNotification" -> {
                    String key = call.argument("key");
                    result.success(dismissNotification(key));
                }
                case "dismissAllNotifications" -> result.success(dismissAllNotifications());
                case "checkOverlayPermission" -> result.success(checkOverlayPermission());
                case "requestOverlayPermission" -> result.success(requestOverlayPermission());
                case "checkAccessibilityPermission" -> result.success(isAccessibilityServiceEnabled());
                case "requestAccessibilityPermission" -> result.success(openAccessibilitySettings());
                case "checkWatchNextPermission" -> result.success(checkWatchNextPermission());
                // 存储权限（本地文件夹壁纸图源，2026-11-14 补）：此前 manifest 声明但
                // 从未运行时申请，读取 /storage/emulated/0 下文件夹恒失败。
                case "checkStoragePermission" -> result.success(checkStoragePermission());
                case "requestStoragePermission" -> {
                    if (checkStoragePermission()) {
                        result.success(true);
                    } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        if (pendingPermissionResult != null) {
                            result.error("ALREADY_REQUESTING", "A permission request is already in progress", null);
                        } else {
                            pendingPermissionResult = result;
                            String perm = Build.VERSION.SDK_INT >= 33
                                ? "android.permission.READ_MEDIA_IMAGES"
                                : "android.permission.READ_EXTERNAL_STORAGE";
                            requestPermissions(new String[]{perm}, 1003);
                        }
                    } else {
                        result.success(true);
                    }
                }
                case "requestWatchNextPermission" -> {
                    if (checkWatchNextPermission()) {
                        result.success(true);
                    } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        if (pendingPermissionResult != null) {
                            result.error("ALREADY_REQUESTING", "A permission request is already in progress", null);
                        } else {
                            pendingPermissionResult = result;
                            requestPermissions(new String[]{"android.permission.READ_TV_LISTINGS"}, 1002);
                        }
                    } else {
                        result.success(true);
                    }
                }
                case "getWatchNextPrograms" -> result.success(getWatchNextPrograms());
                case "deleteWatchNextProgram" -> {
                    Number id = call.argument("id");
                    if (id != null) {
                        result.success(deleteWatchNextProgram(id.longValue()));
                    } else {
                        result.error("INVALID_ARGUMENT", "Missing id", null);
                    }
                }
                case "launchWatchNextProgram" -> {
                    String intentUri = call.argument("intentUri");
                    result.success(launchWatchNextProgram(intentUri));
                }
                case "getLatestWeatherData" -> result.success(getLatestWeatherData());
                case "isBreezyWeatherInstalled" -> result.success(isBreezyWeatherInstalled());
                case "openBreezyWeather" -> result.success(openBreezyWeather());
                case "getPackageName" -> result.success(getPackageName());
                case "playClickSound" -> {
                    getWindow().getDecorView().playSoundEffect(android.view.SoundEffectConstants.CLICK);
                    result.success(null);
                }
                default -> result.notImplemented();
            }
        });

        LauncherAppsEventStreamHandler launcherAppsEventStreamHandler = new LauncherAppsEventStreamHandler(this);
        new EventChannel(messenger, APPS_EVENT_CHANNEL).setStreamHandler(launcherAppsEventStreamHandler);
        streamHandlers.add(launcherAppsEventStreamHandler);

        NetworkEventStreamHandler networkEventStreamHandler = new NetworkEventStreamHandler(this);
        new EventChannel(messenger, NETWORK_EVENT_CHANNEL).setStreamHandler(networkEventStreamHandler);
        streamHandlers.add(networkEventStreamHandler);

        EventChannel.StreamHandler notificationsEventStreamHandler = new EventChannel.StreamHandler() {
                    private LauncherNotificationListenerService.NotificationListener listener;

                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        listener = () -> {
                            runOnUiThread(() -> {
                                try {
                                    events.success(getActiveNotifications());
                                } catch (Exception e) {
                                    // 2026-11-19 撤销通知权限后 getActiveNotifications 抛
                                    // SecurityException;仍需推事件(空列表)给 Dart——这是
                                    // Dart 侧感知「服务被解绑→权限没了」的唯一通道,不推则
                                    // 通知页状态停在「已授权」不刷新(用户实测反馈)。
                                    events.success(new java.util.ArrayList<>());
                                }
                            });
                        };
                        LauncherNotificationListenerService.registerListener(listener);
                        // Send current state immediately
                        listener.onNotificationChanged();
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        if (listener != null) {
                            LauncherNotificationListenerService.unregisterListener(listener);
                            listener = null;
                        }
                    }
        };
        new EventChannel(messenger, NOTIFICATIONS_EVENT_CHANNEL).setStreamHandler(notificationsEventStreamHandler);
        streamHandlers.add(notificationsEventStreamHandler);

        EventChannel.StreamHandler weatherEventStreamHandler = new EventChannel.StreamHandler() {
                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        WeatherReceiver.setListener(weatherJson -> {
                            runOnUiThread(() -> {
                                try {
                                    events.success(weatherJson);
                                } catch (Exception e) {
                                    e.printStackTrace();
                                }
                            });
                        });
                        String latest = getLatestWeatherData();
                        if (latest != null) {
                            events.success(latest);
                        }
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        WeatherReceiver.setListener(null);
                    }
        };
        new EventChannel(messenger, WEATHER_EVENT_CHANNEL).setStreamHandler(weatherEventStreamHandler);
        streamHandlers.add(weatherEventStreamHandler);

        EventChannel.StreamHandler watchNextEventStreamHandler = new EventChannel.StreamHandler() {
                    private ContentObserver watchNextObserver;
                    private boolean isObserverRegistered = false;
                    private Runnable debounceRunnable;
                    private final Handler mainHandler = new Handler(Looper.getMainLooper());

                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
                            return; // Watch Next is unsupported on Android < 8.0 (API < 26)
                        }

                        watchNextObserver = new ContentObserver(mainHandler) {
                            @Override
                            public void onChange(boolean selfChange, Uri uri) {
                                super.onChange(selfChange, uri);
                                if (debounceRunnable != null) {
                                    mainHandler.removeCallbacks(debounceRunnable);
                                }
                                debounceRunnable = () -> {
                                    try {
                                        events.success(true);
                                    } catch (Exception e) {
                                        e.printStackTrace();
                                    }
                                };
                                mainHandler.postDelayed(debounceRunnable, 500);
                            }
                        };

                        registerWatchNextObserverApi26();
                    }

                    @RequiresApi(Build.VERSION_CODES.O)
                    private void registerWatchNextObserverApi26() {
                        try {
                            getContentResolver().registerContentObserver(
                                    TvContract.WatchNextPrograms.CONTENT_URI,
                                    true,
                                    watchNextObserver
                            );
                            isObserverRegistered = true;
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        if (debounceRunnable != null) {
                            mainHandler.removeCallbacks(debounceRunnable);
                            debounceRunnable = null;
                        }
                        if (isObserverRegistered && watchNextObserver != null) {
                            try {
                                getContentResolver().unregisterContentObserver(watchNextObserver);
                            } catch (Exception e) {
                                e.printStackTrace();
                            }
                            isObserverRegistered = false;
                        }
                        watchNextObserver = null;
                    }
        };
        new EventChannel(messenger, WATCH_NEXT_EVENT_CHANNEL).setStreamHandler(watchNextEventStreamHandler);
        streamHandlers.add(watchNextEventStreamHandler);

        // 2026-11-20 通知使用权设置项观察者：原生监听 Settings.Secure
        // enabled_notification_listeners 变化，300ms 防抖后推事件给 Dart。
        // 这是 ROM 无关的刷新源——不依赖系统 bind/unbind 监听服务（部分 ROM 撤权后
        // 不立即 unbind），也不依赖 NotificationManager 的缓存视图。Dart 侧收到即重查。
        EventChannel.StreamHandler notifPermEventStreamHandler = new EventChannel.StreamHandler() {
                    private ContentObserver observer;
                    private Runnable debounce;
                    private final Handler mainHandler = new Handler(Looper.getMainLooper());

                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        try {
                            observer = new ContentObserver(mainHandler) {
                                @Override
                                public void onChange(boolean selfChange) {
                                    super.onChange(selfChange);
                                    if (debounce != null) {
                                        mainHandler.removeCallbacks(debounce);
                                    }
                                    debounce = () -> {
                                        try {
                                            events.success(true);
                                        } catch (Exception ignored) {
                                        }
                                    };
                                    mainHandler.postDelayed(debounce, 300);
                                }
                            };
                            getContentResolver().registerContentObserver(
                                    Settings.Secure.getUriFor("enabled_notification_listeners"),
                                    false,
                                    observer);
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        if (debounce != null) {
                            mainHandler.removeCallbacks(debounce);
                            debounce = null;
                        }
                        if (observer != null) {
                            try {
                                getContentResolver().unregisterContentObserver(observer);
                            } catch (Exception ignored) {
                            }
                            observer = null;
                        }
                    }
        };
        new EventChannel(messenger, NOTIF_PERM_EVENT_CHANNEL).setStreamHandler(notifPermEventStreamHandler);
        streamHandlers.add(notifPermEventStreamHandler);
    }

    @Override
    protected void onDestroy() {
        // Stop all event stream callbacks before the engine detaches, so no
        // native event tries to reach a detached FlutterJNI.
        for (EventChannel.StreamHandler handler : streamHandlers) {
            try {
                handler.onCancel(null);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        streamHandlers.clear();
        pendingPermissionResult = null;
        super.onDestroy();
    }

    private List<Map<String, Serializable>> getApplications() {
        ExecutorService executor = Executors.newFixedThreadPool(4);
        CompletionService<Pair<Boolean, List<ResolveInfo>>> queryIntentActivitiesCompletionService = new ExecutorCompletionService<>(
                executor);
        queryIntentActivitiesCompletionService.submit(() -> Pair.create(false, queryIntentActivities(false)));
        queryIntentActivitiesCompletionService.submit(() -> Pair.create(true, queryIntentActivities(true)));
        List<ResolveInfo> tvActivitiesInfo = null;
        List<ResolveInfo> nonTvActivitiesInfo = null;

        int completed = 0;
        while (completed < 2) {
            try {
                var activitiesInfo = queryIntentActivitiesCompletionService.take().get();

                if (!activitiesInfo.first) {
                    tvActivitiesInfo = activitiesInfo.second;
                } else {
                    nonTvActivitiesInfo = activitiesInfo.second;
                }
            } catch (InterruptedException | ExecutionException ignored) {
            } finally {
                completed += 1;
            }
        }

        if (tvActivitiesInfo == null) tvActivitiesInfo = Collections.emptyList();
        if (nonTvActivitiesInfo == null) nonTvActivitiesInfo = Collections.emptyList();

        CompletionService<Map<String, Serializable>> completionService = new ExecutorCompletionService<>(executor);

        List<Map<String, Serializable>> applications = new ArrayList<>(
                tvActivitiesInfo.size() + nonTvActivitiesInfo.size());

        boolean settingsPresent = false;
        int appCount = 0;
        for (ResolveInfo tvActivityInfo : tvActivitiesInfo) {
            if (!settingsPresent) {
                settingsPresent = tvActivityInfo.activityInfo.packageName.equals("com.android.tv.settings");
            }

            completionService.submit(() -> buildAppMap(tvActivityInfo.activityInfo, false, null));
            appCount += 1;
        }

        for (ResolveInfo nonTvActivityInfo : nonTvActivitiesInfo) {
            boolean nonDuplicate = true;

            if (!settingsPresent) {
                settingsPresent = nonTvActivityInfo.activityInfo.packageName.equals("com.android.settings");
            }

            for (ResolveInfo tvActivityInfo : tvActivitiesInfo) {
                if (tvActivityInfo.activityInfo.packageName.equals(nonTvActivityInfo.activityInfo.packageName)) {
                    nonDuplicate = false;
                    break;
                }
            }

            if (nonDuplicate) {
                appCount += 1;
                completionService.submit(() -> buildAppMap(nonTvActivityInfo.activityInfo, true, null));
            }
        }

        while (appCount > 0) {
            try {
                Future<Map<String, Serializable>> appMap = completionService.take();
                applications.add(appMap.get());
            } catch (InterruptedException | ExecutionException ignored) {
            } finally {
                appCount -= 1;
            }
        }

        executor.shutdown();

        if (!settingsPresent) {
            PackageManager packageManager = getPackageManager();
            Intent settingsIntent = new Intent(Settings.ACTION_SETTINGS);
            ActivityInfo activityInfo = settingsIntent.resolveActivityInfo(packageManager, 0);

            if (activityInfo != null) {
                applications.add(buildAppMap(activityInfo, false, Settings.ACTION_SETTINGS));
            }
        }

        return applications;
    }

    public Map<String, Serializable> getApplication(String packageName) {
        Map<String, Serializable> map = new java.util.HashMap<>();
        PackageManager packageManager = getPackageManager();
        Intent intent = packageManager.getLeanbackLaunchIntentForPackage(packageName);
        // sideloaded = 非 TV(leanback) 应用；null 回退到 LAUNCHER intent 时必须置 true，
        // 否则 PACKAGE_ADDED 路径会把手机应用标成 TV 应用并错归「电视应用」分类。
        boolean sideloaded = false;

        if (intent == null) {
            intent = packageManager.getLaunchIntentForPackage(packageName);
            sideloaded = true;
        }

        if (intent != null) {
            ActivityInfo activityInfo = intent.resolveActivityInfo(getPackageManager(), 0);

            if (activityInfo != null) {
                map = buildAppMap(activityInfo, sideloaded, null);
            }
        }

        return map;
    }

    private byte[] getApplicationBanner(String packageName) {
        byte[] imageBytes = new byte[0];

        PackageManager packageManager = getPackageManager();
        try {
            ApplicationInfo info = packageManager.getApplicationInfo(packageName, 0);
            Drawable drawable = info.loadBanner(packageManager);

            if (drawable != null) {
                imageBytes = drawableToByteArray(drawable, 320, 180);
            }
        } catch (PackageManager.NameNotFoundException ignored) {
        }

        return imageBytes;
    }

    private byte[] getApplicationIcon(String packageName) {
        byte[] imageBytes = new byte[0];

        PackageManager packageManager = getPackageManager();
        try {
            ApplicationInfo info = packageManager.getApplicationInfo(packageName, 0);
            Drawable drawable = info.loadIcon(packageManager);

            if (drawable != null) {
                imageBytes = drawableToByteArray(drawable, 192, 192);
            }
        } catch (PackageManager.NameNotFoundException ignored) {
        }

        return imageBytes;
    }

    private List<ResolveInfo> queryIntentActivities(boolean sideloaded) {
        String category;
        if (sideloaded) {
            category = Intent.CATEGORY_LAUNCHER;
        } else {
            category = Intent.CATEGORY_LEANBACK_LAUNCHER;
        }

        // NOTE: Would be nice to query the applications that match *either* of the
        // above categories
        // but from the addCategory function documentation, it says that it will "use
        // activities
        // that provide *all* the requested categories"
        Intent intent = new Intent(Intent.ACTION_MAIN)
                .addCategory(category);

        return getPackageManager()
                .queryIntentActivities(intent, 0);
    }

    private Map<String, Serializable> buildAppMap(ActivityInfo activityInfo, boolean sideloaded, String action) {
        PackageManager packageManager = getPackageManager();

        String applicationName = activityInfo.loadLabel(packageManager).toString(),
                applicationVersionName = "";
        try {
            applicationVersionName = packageManager.getPackageInfo(activityInfo.packageName, 0).versionName;
        } catch (PackageManager.NameNotFoundException ignored) {
        }

        Map<String, Serializable> appMap = new HashMap<>();
        appMap.put("name", applicationName);
        appMap.put("packageName", activityInfo.packageName);
        appMap.put("version", applicationVersionName);
        appMap.put("sideloaded", sideloaded);

        if (action != null) {
            appMap.put("action", action);
        }
        return appMap;
    }

    private boolean launchActivityFromAction(String action) {
        // Prevent Intent Action Injection by only allowing known actions
        if (Settings.ACTION_SETTINGS.equals(action)) {
            return tryStartActivity(new Intent(action));
        }
        return false;
    }

    private boolean launchApp(String packageName) {
        PackageManager packageManager = getPackageManager();
        Intent intent = packageManager.getLeanbackLaunchIntentForPackage(packageName);

        if (intent == null) {
            intent = packageManager.getLaunchIntentForPackage(packageName);
        }

        return tryStartActivity(intent);
    }

    // 2026-11-23：改为拉起 shelltv 首页（HomeActivity）并透传片名+元数据。
    // shelltv 的数据源初始化在首页完成，直接拉 FastSearchActivity 会因
    // ApiConfig 未初始化导致搜索无结果；HomeActivity 在源加载完成后
    // 自行跳到快搜页。year/actors/directors/regions/genres 作为匹配标签
    // 提高多候选时选中正确影片的概率。
    private boolean launchTvBoxSearch(Object argument) {
        String title = null;
        String year = null, actors = null, directors = null, regions = null, genres = null;
        if (argument instanceof String) {
            title = (String) argument;
        } else if (argument instanceof java.util.Map) {
            java.util.Map<?, ?> map = (java.util.Map<?, ?>) argument;
            Object t = map.get("title");
            title = t instanceof String ? (String) t : null;
            Object y = map.get("year");
            year = y instanceof String ? (String) y : null;
            Object a = map.get("actors");
            actors = a instanceof String ? (String) a : null;
            Object d = map.get("directors");
            directors = d instanceof String ? (String) d : null;
            Object r = map.get("regions");
            regions = r instanceof String ? (String) r : null;
            Object g = map.get("genres");
            genres = g instanceof String ? (String) g : null;
        }
        if (title == null || title.trim().isEmpty()) return false;
        try {
            // 2026-11-23 用户要求：分"冷/热"两条路，热路径必须带新 extra 重新加载。
            // 探测全程在后台线程：ordered broadcast 的 resultReceiver 投递回指定
            // Handler，若像旧版那样在主线程用 CountDownLatch 阻塞等待会死锁
            // （receiver 排进被阻塞的主线程队列，实测永远超时）。改为后台发广播
            // + 900ms 延时兜底，冷/热先到先决，主线程零阻塞。
            pingShelltvAndLaunch(title, year, actors, directors, regions, genres);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    private android.os.HandlerThread pingThread;
    private android.os.Handler pingHandler;

    private synchronized android.os.Handler getPingHandler() {
        if (pingThread == null) {
            pingThread = new android.os.HandlerThread("shelltv-ping");
            pingThread.start();
            pingHandler = new android.os.Handler(pingThread.getLooper());
        }
        return pingHandler;
    }

    private void launchShelltvWarm(String title, String year, String actors,
            String directors, String regions, String genres) {
        Intent direct = new Intent();
        direct.setComponent(new ComponentName(
                "cn.hellovpn.tvbox.shell",
                "com.github.tvbox.osc.ui.activity.FastSearchActivity"));
        direct.putExtra("title", title);
        java.util.ArrayList<String> tags = buildSearchTags(
                year, actors, directors, regions, genres);
        if (!tags.isEmpty()) direct.putStringArrayListExtra("tags", tags);
        // FastSearchActivity 是 standard 启动模式，只加 NEW_TASK 会把后台旧实例
        // 直接拉回前台、新 intent 被丢弃；CLEAR_TOP 保证旧搜索出栈、按新
        // extra 重新加载。shelltv 侧 onNewIntent 也已处理实例复用投递。
        direct.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK
                | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        tryStartActivity(direct);
    }

    private void launchShelltvCold(String title, String year, String actors,
            String directors, String regions, String genres) {
        Intent intent = new Intent();
        intent.setComponent(new ComponentName(
                "cn.hellovpn.tvbox.shell",
                "com.github.tvbox.osc.ui.activity.HomeActivity"));
        intent.putExtra("title", title);
        if (year != null) intent.putExtra("year", year);
        if (actors != null) intent.putExtra("actors", actors);
        if (directors != null) intent.putExtra("directors", directors);
        if (regions != null) intent.putExtra("regions", regions);
        if (genres != null) intent.putExtra("genres", genres);
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        tryStartActivity(intent);
    }

    // 2026-11-24 安装兜底：走系统缺省安装界面（ACTION_INSTALL_PACKAGE）。
    // 自家 PackageInstaller session 不可用（ROM 阉割 / 策略 block）时使用；
    // FileProvider 发 content://（7.0+ 禁止 file://，发出方 FileUriExposed）。
    // file_paths.xml 是 root-path "."，缓存与外部存储都覆盖。返回 0=已调起。
    private int fallbackSystemInstall(String path) {
        try {
            File f = new File(path);
            if (!f.exists()) return -1;
            Uri uri = Build.VERSION.SDK_INT >= Build.VERSION_CODES.N
                    ? androidx.core.content.FileProvider.getUriForFile(
                            this, getPackageName() + ".fileprovider", f)
                    : Uri.fromFile(f);
            Intent i = new Intent(Intent.ACTION_INSTALL_PACKAGE);
            i.setDataAndType(uri, "application/vnd.android.package-archive");
            i.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            i.putExtra(Intent.EXTRA_NOT_UNKNOWN_SOURCE, true);
            startActivity(i);
            return 0;
        } catch (Exception e) {
            return -1;
        }
    }

    private void pingShelltvAndLaunch(final String title, final String year,
            final String actors, final String directors,
            final String regions, final String genres) {
        final android.os.Handler handler = getPingHandler();
        final java.util.concurrent.atomic.AtomicBoolean decided =
                new java.util.concurrent.atomic.AtomicBoolean(false);
        final Runnable fallback = () -> {
            if (decided.compareAndSet(false, true)) {
                launchShelltvCold(title, year, actors, directors, regions, genres);
            }
        };
        handler.postDelayed(fallback, 900);
        Intent probe = new Intent("cn.hellovpn.tvbox.action.SEARCH_READY");
        probe.setPackage("cn.hellovpn.tvbox.shell");
        BroadcastReceiver rcv = new BroadcastReceiver() {
            @Override
            public void onReceive(Context context, Intent intent) {
                handler.removeCallbacks(fallback);
                if (!decided.compareAndSet(false, true)) return;
                if (getResultCode() == 1) {
                    launchShelltvWarm(title, year, actors, directors, regions, genres);
                } else {
                    launchShelltvCold(title, year, actors, directors, regions, genres);
                }
            }
        };
        sendOrderedBroadcast(probe, null, rcv, handler, 0, null, null);
    }

    // 逗号/斜杠/顿号/分号分隔列表拆成标签（与 shelltv HomeActivity.addTag
    // 同款逻辑），快搜直达路径直接带 tags，不再依赖 HomeActivity 代拆。
    private java.util.ArrayList<String> buildSearchTags(String... values) {
        java.util.ArrayList<String> tags = new java.util.ArrayList<>();
        if (values == null) return tags;
        for (String value : values) {
            if (value == null) continue;
            for (String part : value.split("[,，/、;；]")) {
                String tag = part.trim();
                if (!tag.isEmpty()) tags.add(tag);
            }
        }
        return tags;
    }

    // 2026-11-23 用户要求:检测 shelltv（cn.hellovpn.tvbox.shell）是否已安装。
    private boolean isShelltvInstalled() {
        try {
            getPackageManager().getPackageInfo("cn.hellovpn.tvbox.shell", 0);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    // 2026-11-23 用户要求:检测 shelltv 时连版本号一起判断，低于 21（对应
    // 2.1）的旧版播放功能不可用，Flutter 侧走下载升级流程。未安装返回 -1。
    private long getShelltvVersionCode() {
        // 2026-11-23 返回值约定：-1 未安装 / -2 已停用 / 其它=versionCode。
        // 当贝 ROM 会把已装应用对 PM 常规查询隐身（pm path / pm list 均查
        // 不到、getPackageInfo 抛 NameNotFound，21:48 实证安装流误判），
        // 故多组 flag 重试 + 全量列表兜底。
        PackageInfo pi = shelltvPackageInfo();
        if (pi == null || pi.applicationInfo == null) return -1;
        if (!pi.applicationInfo.enabled) return -2;
        return pi.getLongVersionCode();
    }

    private PackageInfo shelltvPackageInfo() {
        PackageManager pm = getPackageManager();
        String name = "cn.hellovpn.tvbox.shell";
        try {
            return pm.getPackageInfo(name, 0);
        } catch (Exception ignored) {}
        try {
            return pm.getPackageInfo(name, PackageManager.GET_ACTIVITIES
                    | PackageManager.GET_SERVICES
                    | PackageManager.GET_UNINSTALLED_PACKAGES
                    | PackageManager.MATCH_DISABLED_COMPONENTS);
        } catch (Exception ignored) {}
        try {
            for (PackageInfo p : pm.getInstalledPackages(
                    PackageManager.GET_UNINSTALLED_PACKAGES
                            | PackageManager.MATCH_DISABLED_COMPONENTS)) {
                if (name.equals(p.packageName)) return p;
            }
        } catch (Exception ignored) {}
        return null;
    }

    // 2026-11-23 当贝 ROM 对策：版本检测报未安装时同步直拉快搜。
    // 只挡查询不挡启动的 ROM 能直接拉起（返回 true 不再弹安装）；
    // 真未安装 startActivity 抛异常返回 false，走安装弹窗。
    private boolean tryLaunchShelltvSearch(Object argument) {
        String title = null, year = null, actors = null, directors = null,
                regions = null, genres = null;
        if (argument instanceof String) {
            title = (String) argument;
        } else if (argument instanceof java.util.Map) {
            java.util.Map<?, ?> map = (java.util.Map<?, ?>) argument;
            Object t = map.get("title");
            title = t instanceof String ? (String) t : null;
            Object y = map.get("year");
            year = y instanceof String ? (String) y : null;
            Object a = map.get("actors");
            actors = a instanceof String ? (String) a : null;
            Object d = map.get("directors");
            directors = d instanceof String ? (String) d : null;
            Object r = map.get("regions");
            regions = r instanceof String ? (String) r : null;
            Object g = map.get("genres");
            genres = g instanceof String ? (String) g : null;
        }
        if (title == null || title.trim().isEmpty()) return false;
        Intent direct = new Intent();
        direct.setComponent(new ComponentName(
                "cn.hellovpn.tvbox.shell",
                "com.github.tvbox.osc.ui.activity.FastSearchActivity"));
        direct.putExtra("title", title);
        java.util.ArrayList<String> tags = buildSearchTags(
                year, actors, directors, regions, genres);
        if (!tags.isEmpty()) direct.putStringArrayListExtra("tags", tags);
        direct.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK
                | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        return tryStartActivity(direct);
    }

    // 从 gitee releases 取 shelltv 最新版本与 APK 下载地址：
    // GET https://gitee.com/api/v5/repos/shelltv/ShellTV/releases/latest
    // （公开仓 API 无需认证；盒外实测返回 tag_name=21 / name=shelltv_v2.1 /
    // assets[].browser_download_url）。versionCode 取 tag_name 的数字段，
    // versionName 取 name；下载地址优先选名字以 "_shell.apk" 结尾且不含
    // "prompt" 的 asset（shell flavor 正式包，历史命名
    // ShellTV_release_X.Y_shell.apk），兜底任一 _shell.apk。
    // 返回 {versionCode, versionName, url} 给 Flutter；失败/缺字段返回 null，
    // 由弹窗走失败重试 UI。网络操作放子线程，结果经 MethodChannel.Result 异步回 Flutter。
    private void fetchShelltvDownloadUrl(MethodChannel.Result result) {
        new Thread(() -> {
            try {
                OkHttpClient client = new OkHttpClient.Builder()
                        .connectTimeout(10, java.util.concurrent.TimeUnit.SECONDS)
                        .readTimeout(10, java.util.concurrent.TimeUnit.SECONDS)
                        .build();
                Request request = new Request.Builder()
                        .url("https://gitee.com/api/v5/repos/shelltv/ShellTV/releases/latest")
                        .build();
                Log.i("LTvLauncher", "shelltv gitee release req url=" + request.url());
                Response response = client.newCall(request).execute();
                String body = response.body() != null ? response.body().string() : "";
                if (!response.isSuccessful()) {
                    Log.e("LTvLauncher", "shelltv gitee release HTTP " + response.code()
                            + " body=" + body.substring(0, Math.min(body.length(), 300)));
                    result.success(null);
                    return;
                }
                JSONObject jo = new JSONObject(body);
                String url = null;
                JSONArray assets = jo.optJSONArray("assets");
                if (assets != null) {
                    // 第一轮：shell 正式包（排除 prompt）；第二轮兜底：任一 _shell.apk。
                    for (int pass = 0; pass < 2 && (url == null || url.isEmpty()); pass++) {
                        for (int i = 0; i < assets.length(); i++) {
                            JSONObject a = assets.getJSONObject(i);
                            String name = a.optString("name", "");
                            if (!name.endsWith("_shell.apk")) continue;
                            if (pass == 0 && name.contains("prompt")) continue;
                            String u = a.optString("browser_download_url", "");
                            if (!u.isEmpty()) { url = u; break; }
                        }
                    }
                }
                if (url == null || url.isEmpty()) {
                    Log.e("LTvLauncher", "shelltv gitee release ok but no shell apk, body="
                            + body.substring(0, Math.min(body.length(), 300)));
                    result.success(null);
                    return;
                }
                int latestCode = 0;
                String tag = jo.optString("tag_name", "");
                java.util.regex.Matcher m = java.util.regex.Pattern
                        .compile("\\d+").matcher(tag);
                if (m.find()) {
                    try { latestCode = Integer.parseInt(m.group()); }
                    catch (NumberFormatException ignored) { }
                }
                Map<String, Object> out = new HashMap<>();
                out.put("versionCode", latestCode);
                out.put("versionName", jo.optString("name", ""));
                out.put("url", url);
                Log.i("LTvLauncher", "shelltv gitee release latest=" + latestCode
                        + " url=" + url);
                result.success(out);
            } catch (Exception e) {
                Log.e("LTvLauncher", "shelltv gitee release fail", e);
                result.success(null);
            }
        }).start();
    }

    // 2026-12-03 用户要求：66TV 启动后自检升级——从 gitee releases（shelltv/66TV）
    // 取最新发行版的版本/概要与 APK 下载地址：
    // GET https://gitee.com/api/v5/repos/shelltv/66TV/releases/latest
    // （公开仓 API 无需认证；盒外实测返回 tag_name=9 / name=66tv_09.apk /
    // body=发行概要 / assets[].browser_download_url）。versionCode 取 tag_name
    // 数字段；tag 原样带回给 Flutter 做版本比对与展示；versionName 取发行
    // name（空则回退 tag）；notes 取 body（弹窗要展示版本概要）；下载地址
    // 优先名字含 "release" 的 .apk（排除源码 zip/tar.gz），兜底任一 .apk。
    // 返回 {versionCode, versionName, tag, notes, url}；失败/缺字段返回 null。
    private void fetchOwnLatestRelease(MethodChannel.Result result) {
        new Thread(() -> {
            try {
                OkHttpClient client = new OkHttpClient.Builder()
                        .connectTimeout(10, java.util.concurrent.TimeUnit.SECONDS)
                        .readTimeout(10, java.util.concurrent.TimeUnit.SECONDS)
                        .build();
                // 2026-12-03 gitee 匿名 API 限流 60次/小时/IP，盒子 NAT 出口
                // 易触顶 → 带 access_token（git-credentials 里的 shelltv token）
                // 提升到 5000次/小时。token 仅 public repo 读权限，泄露风险可控。
                Request request = new Request.Builder()
                        .url("https://gitee.com/api/v5/repos/shelltv/66TV/releases/latest?access_token=87e963287d496ce56761b69000e57beb")
                        .build();
                Log.i("LTvLauncher", "own gitee release req url=" + request.url());
                Response response = client.newCall(request).execute();
                String body = response.body() != null ? response.body().string() : "";
                if (!response.isSuccessful()) {
                    Log.e("LTvLauncher", "own gitee release HTTP " + response.code()
                            + " body=" + body.substring(0, Math.min(body.length(), 300)));
                    result.success(null);
                    return;
                }
                JSONObject jo = new JSONObject(body);
                String url = null;
                JSONArray assets = jo.optJSONArray("assets");
                if (assets != null) {
                    // 第一轮：名字含 "release" 的 .apk；第二轮兜底：任一 .apk。
                    for (int pass = 0; pass < 2 && (url == null || url.isEmpty()); pass++) {
                        for (int i = 0; i < assets.length(); i++) {
                            JSONObject a = assets.getJSONObject(i);
                            String name = a.optString("name", "");
                            if (!name.toLowerCase().endsWith(".apk")) continue;
                            if (pass == 0 && !name.toLowerCase().contains("release")) continue;
                            String u = a.optString("browser_download_url", "");
                            if (!u.isEmpty()) { url = u; break; }
                        }
                    }
                }
                if (url == null || url.isEmpty()) {
                    Log.e("LTvLauncher", "own gitee release ok but no apk, body="
                            + body.substring(0, Math.min(body.length(), 300)));
                    result.success(null);
                    return;
                }
                int latestCode = 0;
                String tag = jo.optString("tag_name", "");
                java.util.regex.Matcher m = java.util.regex.Pattern
                        .compile("\\d+").matcher(tag);
                if (m.find()) {
                    try { latestCode = Integer.parseInt(m.group()); }
                    catch (NumberFormatException ignored) { }
                }
                String name = jo.optString("name", "");
                if (name.isEmpty()) name = tag;
                Map<String, Object> out = new HashMap<>();
                out.put("versionCode", latestCode);
                out.put("versionName", name);
                out.put("tag", tag);
                out.put("notes", jo.optString("body", ""));
                out.put("url", url);
                Log.i("LTvLauncher", "own gitee release latest=" + latestCode
                        + " name=" + name + " url=" + url);
                result.success(out);
            } catch (Exception e) {
                Log.e("LTvLauncher", "own gitee release fail", e);
                result.success(null);
            }
        }).start();
    }

    private boolean launchTvBoxHistory() {
        try {
            Intent intent = new Intent();
            intent.setComponent(new ComponentName(
                    "cn.hellovpn.tvbox.shell",
                    "com.github.tvbox.osc.ui.activity.HistoryActivity"));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            return tryStartActivity(intent);
        } catch (Exception e) {
            return false;
        }
    }

    // 2026-11-24 用户要求：状态栏【直播】入口。与点播同款冷/热路径：
    // 冷启动先走 HomeActivity 初始化数据再跳 LivePlayActivity；
    // 热启动直接拉 LivePlayActivity。
    private boolean launchTvBoxLive() {
        try {
            pingShelltvAndLaunchLive();
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    // 2026-11-24 当贝 ROM 隐身对策：版本检测报未安装时同步直拉直播。
    // 只挡查询不挡启动的 ROM 能直接拉起（返回 true 不再弹安装）；
    // 真未安装 startActivity 抛异常返回 false，走安装弹窗。
    private boolean tryLaunchShelltvLive() {
        try {
            Intent direct = new Intent();
            direct.setComponent(new ComponentName(
                    "cn.hellovpn.tvbox.shell",
                    "com.github.tvbox.osc.ui.activity.LivePlayActivity"));
            direct.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK
                    | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            return tryStartActivity(direct);
        } catch (Exception e) {
            return false;
        }
    }

    private void pingShelltvAndLaunchLive() {
        final android.os.Handler handler = getPingHandler();
        final java.util.concurrent.atomic.AtomicBoolean decided =
                new java.util.concurrent.atomic.AtomicBoolean(false);
        final Runnable fallback = () -> {
            if (decided.compareAndSet(false, true)) {
                launchShelltvColdLive();
            }
        };
        handler.postDelayed(fallback, 900);
        Intent probe = new Intent("cn.hellovpn.tvbox.action.SEARCH_READY");
        probe.setPackage("cn.hellovpn.tvbox.shell");
        BroadcastReceiver rcv = new BroadcastReceiver() {
            @Override
            public void onReceive(Context context, Intent intent) {
                handler.removeCallbacks(fallback);
                if (!decided.compareAndSet(false, true)) return;
                if (getResultCode() == 1) {
                    launchShelltvWarmLive();
                } else {
                    launchShelltvColdLive();
                }
            }
        };
        sendOrderedBroadcast(probe, null, rcv, handler, 0, null, null);
    }

    private void launchShelltvWarmLive() {
        Intent direct = new Intent();
        direct.setComponent(new ComponentName(
                "cn.hellovpn.tvbox.shell",
                "com.github.tvbox.osc.ui.activity.LivePlayActivity"));
        direct.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK
                | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        tryStartActivity(direct);
    }

    private void launchShelltvColdLive() {
        Intent intent = new Intent();
        intent.setComponent(new ComponentName(
                "cn.hellovpn.tvbox.shell",
                "com.github.tvbox.osc.ui.activity.HomeActivity"));
        intent.putExtra("live", true);
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        tryStartActivity(intent);
    }

    private boolean openUrl(String url) {
        try {
            Uri uri = Uri.parse(url);
            String scheme = uri.getScheme();
            if (scheme != null && (scheme.equalsIgnoreCase("http") || scheme.equalsIgnoreCase("https"))) {
                Intent intent = new Intent(Intent.ACTION_VIEW, uri);
                return tryStartActivity(intent);
            }
            return false;
        } catch (Exception e) {
            return false;
        }
    }

    private boolean openSettings() {
        // 2026-11-14 当贝盒子等 TV 设备上，隐式 SETTINGS intent 被路由到厂商简化设置。
        // 复刻当贝桌面同款回退链：显式 ComponentName 直达完整 TvSettings。
        // 1. com.android.settings/.Settings
        try {
            Intent intent = new Intent();
            intent.setComponent(new ComponentName("com.android.settings", "com.android.settings.Settings"));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) {
                return true;
            }
        } catch (Exception ignored) {}
        // 2. com.android.tv.settings 包 + com.android.settings.Settings 类
        try {
            Intent intent = new Intent();
            intent.setComponent(new ComponentName("com.android.tv.settings", "com.android.settings.Settings"));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) {
                return true;
            }
        } catch (Exception ignored) {}
        // 3. AOSP TvSettings MainSettings（当贝盒子上实际生效的完整原生设置）
        try {
            Intent intent = new Intent(Settings.ACTION_SETTINGS);
            intent.setComponent(new ComponentName("com.android.tv.settings", "com.android.tv.settings.MainSettings"));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) {
                return true;
            }
        } catch (Exception ignored) {}
        // 4. 兜底：隐式
        return launchActivityFromAction(Settings.ACTION_SETTINGS);
    }

    private boolean openDevelopmentSettings() {
        // 2026-11-15 当贝盒子隐藏开发者选项入口，但页面通常仍存在于系统中。
        // 显式 ComponentName 优先，隐式 ACTION_APPLICATION_DEVELOPMENT_SETTINGS 兜底。
        // 1. com.android.settings/.Settings$DevelopmentSettingsDashboardActivity (Android 8+)
        try {
            Intent intent = new Intent();
            intent.setComponent(new ComponentName("com.android.settings",
                    "com.android.settings.Settings$DevelopmentSettingsDashboardActivity"));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) {
                return true;
            }
        } catch (Exception ignored) {}
        // 2. 旧版类名 com.android.settings/.DevelopmentSettings
        try {
            Intent intent = new Intent();
            intent.setComponent(new ComponentName("com.android.settings", "com.android.settings.DevelopmentSettings"));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) {
                return true;
            }
        } catch (Exception ignored) {}
        // 3. AOSP TV 开发设置页（Mbox/当贝类 TvSettings ROM，直接是开发者选项页）
        try {
            Intent intent = new Intent();
            intent.setComponent(new ComponentName("com.android.tv.settings",
                    "com.android.tv.settings.system.development.DevelopmentActivity"));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) {
                return true;
            }
        } catch (Exception ignored) {}
        // 4. TV 设置包主页（部分 TV ROM 的开发者选项挂在完整设置内）
        try {
            Intent intent = new Intent(Settings.ACTION_SETTINGS);
            intent.setComponent(new ComponentName("com.android.tv.settings", "com.android.tv.settings.MainSettings"));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) {
                return true;
            }
        } catch (Exception ignored) {}
        // 5. 兜底：隐式
        try {
            Intent intent = new Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            return tryStartActivity(intent);
        } catch (Exception e) {
            return false;
        }
    }

    // ============ APK 安装器（2026-11-15） ============

    private Map<String, Object> getApkInfo(String path) {
        try {
            PackageManager pm = getPackageManager();
            PackageInfo pi = pm.getPackageArchiveInfo(path, PackageManager.GET_PERMISSIONS);
            if (pi == null) return null;
            ApplicationInfo ai = pi.applicationInfo;
            if (ai != null) {
                ai.sourceDir = path;
                ai.publicSourceDir = path;
            }
            Map<String, Object> map = new HashMap<>();
            map.put("packageName", pi.packageName);
            map.put("versionName", pi.versionName == null ? "" : pi.versionName);
            map.put("versionCode", Build.VERSION.SDK_INT >= 28 ? pi.getLongVersionCode() : (long) pi.versionCode);
            map.put("label", ai != null ? String.valueOf(ai.loadLabel(pm)) : pi.packageName);
            // 2026-11-15 图标落地为 PNG 文件返回绝对路径（原来返回资源 ID 字符串，
            // Flutter NetworkImage 加载不了，确认页只剩黄圈）
            map.put("icon", extractIconToFile(pm, ai, path));
            map.put("targetSdk", ai != null ? ai.targetSdkVersion : 0);
            map.put("minSdk", Build.VERSION.SDK_INT >= 24 && ai != null ? ai.minSdkVersion : 0);
            String[] perms = pi.requestedPermissions;
            List<String> permList = new ArrayList<>();
            if (perms != null) for (String p : perms) permList.add(p);
            map.put("permissions", permList);
            return map;
        } catch (Exception e) {
            return null;
        }
    }

    /** 2026-11-15 把 APK 图标 drawable 画进 Bitmap 存成 PNG，返回绝对路径（失败返回 null） */
    private String extractIconToFile(PackageManager pm, ApplicationInfo ai, String apkPath) {
        if (ai == null) return null;
        try {
            Drawable d = ai.loadIcon(pm);
            Bitmap bmp;
            if (d instanceof BitmapDrawable) {
                bmp = ((BitmapDrawable) d).getBitmap();
            } else {
                int w = d.getIntrinsicWidth() > 0 ? d.getIntrinsicWidth() : 192;
                int h = d.getIntrinsicHeight() > 0 ? d.getIntrinsicHeight() : 192;
                bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888);
                Canvas cv = new Canvas(bmp);
                d.setBounds(0, 0, w, h);
                d.draw(cv);
            }
            if (bmp == null) return null;
            File f = new File(getCacheDir(), "apk_icon_" + Math.abs(apkPath.hashCode()) + ".png");
            try (FileOutputStream fos = new FileOutputStream(f)) {
                bmp.compress(Bitmap.CompressFormat.PNG, 100, fos);
            }
            return f.getAbsolutePath();
        } catch (Exception e) {
            return null;
        }
    }

    private List<Map<String, Object>> listFiles(String path) {
        List<Map<String, Object>> out = new ArrayList<>();
        // 只允许浏览 /storage 与 /sdcard，防止越界到系统分区
        if (path == null || !(path.equals("/storage") || path.equals("/sdcard")
                || path.startsWith("/storage/") || path.startsWith("/sdcard/"))) {
            return out;
        }
        // 2026-11-15 Mbox 实测：应用进程直接 listFiles("/storage") 返回空（SELinux/挂载点
        // 权限问题），但 /sdcard 可读。根视图改为合成条目：内部存储 + /proc/mounts 解析到的 U 盘卷。
        if (path.equals("/storage")) {
            LinkedHashMap<String, String> vols = new LinkedHashMap<>();
            vols.put("/sdcard", "内部存储");
            try (BufferedReader br = new BufferedReader(new FileReader("/proc/mounts"))) {
                String line;
                while ((line = br.readLine()) != null) {
                    String[] parts = line.split(" ");
                    if (parts.length < 3) continue;
                    String mp = parts[1];
                    String fs = parts[2];
                    if (!(mp.startsWith("/storage/") || mp.startsWith("/mnt/"))) continue;
                    if (mp.contains("emulated") || mp.endsWith("/self") || mp.contains("/ace")) continue;
                    if (!(fs.equals("vfat") || fs.equals("exfat") || fs.equals("ntfs")
                            || fs.equals("fuse") || fs.equals("sdcardfs") || fs.startsWith("ext"))) continue;
                    File f = new File(mp);
                    if (!f.isDirectory()) continue;
                    try {
                        if (f.list() == null) continue;
                    } catch (Exception e) {
                        continue;
                    }
                    String name = mp.substring(mp.lastIndexOf('/') + 1);
                    if (!vols.containsKey(mp)) vols.put(mp, "U盘 " + name);
                }
            } catch (Exception ignored) {}
            for (Map.Entry<String, String> v : vols.entrySet()) {
                Map<String, Object> m = new HashMap<>();
                m.put("name", v.getValue());
                m.put("path", v.getKey());
                m.put("isDir", true);
                m.put("size", 0L);
                out.add(m);
            }
            return out;
        }
        File dir = new File(path);
        if (!dir.isDirectory()) return out;
        File[] files = dir.listFiles();
        if (files == null) return out;
        List<File> dirs = new ArrayList<>(), apks = new ArrayList<>();
        for (File f : files) {
            String name = f.getName();
            if (name.startsWith(".")) continue;
            if (f.isDirectory()) dirs.add(f);
            else if (name.toLowerCase().endsWith(".apk")) apks.add(f);
        }
        Collections.sort(dirs, (a, b) -> a.getName().compareToIgnoreCase(b.getName()));
        Collections.sort(apks, (a, b) -> Long.compare(b.lastModified(), a.lastModified()));
        for (File f : dirs) {
            Map<String, Object> m = new HashMap<>();
            m.put("name", f.getName());
            m.put("path", f.getAbsolutePath());
            m.put("isDir", true);
            m.put("size", 0L);
            out.add(m);
        }
        for (File f : apks) {
            Map<String, Object> m = new HashMap<>();
            m.put("name", f.getName());
            m.put("path", f.getAbsolutePath());
            m.put("isDir", false);
            m.put("size", f.length());
            out.add(m);
        }
        return out;
    }

    private boolean canInstallPackages() {
        if (Build.VERSION.SDK_INT < 26) return true;
        return getPackageManager().canRequestPackageInstalls();
    }

    private boolean canReadExternalStorage() {
        // 2026-11-15 Mbox 双路径实测结论：
        // - API 30+ 厂商 FUSE 只认 MANAGE_EXTERNAL_STORAGE appop——运行时
        //   READ_EXTERNAL_STORAGE 即使 granted=true 也只见目录不见文件；
        // - API 23-29 旧存储模型，运行时 READ_EXTERNAL_STORAGE 即可。
        if (Build.VERSION.SDK_INT >= 30) {
            return Environment.isExternalStorageManager();
        }
        if (Build.VERSION.SDK_INT >= 23) {
            return checkSelfPermission(Manifest.permission.READ_EXTERNAL_STORAGE)
                    == PackageManager.PERMISSION_GRANTED;
        }
        return true;
    }

    private static final int REQ_READ_STORAGE = 6101;

    /** 2026-11-15 存储访问门按钮。API 23-29 走运行时权限弹窗（返回 true=已授权
     *  可立即刷新）；API 30+ 跳设置页（返回 false，授权完成靠 lifecycle resume
     *  重验）。
     *  2026-11-18 修复（DBB3 Pro API28 实证）：旧逻辑只查/只请 READ——READ 已授、
     *  WRITE 未授时「去授权」直接跳设置页且永远无法补齐 WRITE，导出写探针
     *  必然失败、权限门死循环。改为 READ+WRITE 一并检查/请求。 */
    private void grantStorageAccess(MethodChannel.Result result) {
        if (Build.VERSION.SDK_INT >= 23 && Build.VERSION.SDK_INT <= 29) {
            java.util.List<String> need = new java.util.ArrayList<>();
            if (checkSelfPermission(Manifest.permission.READ_EXTERNAL_STORAGE)
                    != PackageManager.PERMISSION_GRANTED) {
                need.add(Manifest.permission.READ_EXTERNAL_STORAGE);
            }
            if (checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE)
                    != PackageManager.PERMISSION_GRANTED) {
                need.add(Manifest.permission.WRITE_EXTERNAL_STORAGE);
            }
            if (!need.isEmpty()) {
                pendingPermissionResult = result;
                requestPermissions(need.toArray(new String[0]), REQ_READ_STORAGE);
                return;
            }
        }
        // 设置页只是打开、未授权，返回 false；授权完成靠 lifecycle resume 重验
        result.success(false);
        openAppSettings();
    }

    private boolean openAppSettings() {
        // 优先直达「所有文件访问权限」开关页（API33+ 场景）；厂商设置未实现该
        // action 时（2026-11-15 Mbox 实测 resolve 失败）回退应用信息页。
        if (Build.VERSION.SDK_INT >= 30
                && openAppSettingsIntent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION)) {
            return true;
        }
        return openAppSettingsIntent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS);
    }

    private boolean openAppSettingsIntent(String action) {
        try {
            Intent intent = new Intent(action, Uri.parse("package:" + getPackageName()));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            return tryStartActivity(intent);
        } catch (Exception ignored) {}
        return false;
    }

    private boolean openInstallUnknownAppsSettings() {
        // 2026-11-15 修复：旧兜底 launchActivityFromAction 只放行 ACTION_SETTINGS，
        // 该 action 在这里永远返回 false → 按键无反应。改为三级递进：
        // 1) API26+ 带 package data 直达本应用「安装未知应用」开关页；
        // 2) 同款 action 不带 data（部分 TV ROM 不认 package data）；
        // 3) 兜底到安全设置页。
        try {
            Intent intent = new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:" + getPackageName()));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) return true;
        } catch (Exception ignored) {}
        try {
            Intent intent = new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) return true;
        } catch (Exception ignored) {}
        try {
            Intent intent = new Intent(Settings.ACTION_SECURITY_SETTINGS);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) return true;
        } catch (Exception ignored) {}
        return false;
    }

    private int installApk(String path) {
        try {
            File apk = new File(path);
            if (!apk.isFile()) return -1;
            // 2026-11-15 预校验：解析不了的包不再 commit（系统确认框会自己弹
            // 解析错误且无广播回来，轮询要挂到 5 分钟超时）。直接写回
            // status=4(STATUS_FAILURE_INVALID)，Dart 轮询秒收 → 自家失败页。
            PackageInfo archiveInfo = getPackageManager().getPackageArchiveInfo(path, 0);
            if (archiveInfo == null) {
                JSONObject json = new JSONObject();
                json.put("status", PackageInstaller.STATUS_FAILURE_INVALID);
                json.put("statusMessage", "Failed to parse package");
                json.put("legacyStatus", Integer.MIN_VALUE);
                json.put("packageName", "");
                File out = new File(getFilesDir(), InstallResultReceiver.RESULT_FILE);
                try (FileOutputStream fos = new FileOutputStream(out)) {
                    fos.write(json.toString().getBytes("UTF-8"));
                }
                return 0; // 非负即可：Dart 端据此开始轮询
            }
            // 2026-11-16 db（当贝 B3 Pro，Android 9）实测：legacy intent（ACTION_INSTALL_PACKAGE）
            // 会被 ROM 改装的安装器（NewPackageInstallerActivity）拦截，该页请求厂商接口
            // tyapi.qun7.com 且 NPE 崩溃（详见 22:18 根因）。session 提交则走系统原生
            // 确认链（CONFIRM_PERMISSIONS → PackageInstallerActivity → InstallInstalling），
            // 反编译确认该链不碰 tyapi。故 API 28 也走 session，仅 API 27 及以下保留 legacy。
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P
                    && installApkLegacy(apk, archiveInfo)) {
                return 0;
            }
            PackageInstaller installer = getPackageManager().getPackageInstaller();
            PackageInstaller.SessionParams params = new PackageInstaller.SessionParams(
                    PackageInstaller.SessionParams.MODE_FULL_INSTALL);
            params.setSize(apk.length());
            int sessionId = installer.createSession(params);
            PackageInstaller.Session session = installer.openSession(sessionId);
            try (OutputStream out = session.openWrite("base.apk", 0, apk.length());
                 FileInputStream in = new FileInputStream(apk)) {
                byte[] buf = new byte[256 * 1024];
                int n;
                while ((n = in.read(buf)) > 0) out.write(buf, 0, n);
                session.fsync(out);
            }
            // 2026-11-16 回调改走 Activity 跳板：db 当贝 ROM 的定制广播门会掐掉
            // 发给 InstallResultReceiver 的广播（renbo.gu skip broadcast 实证），
            // Activity 形式的 PendingIntent 不受影响（见 InstallTrampolineActivity）。
            Intent callback = new Intent(this, InstallTrampolineActivity.class);
            PendingIntent pending = PendingIntent.getActivity(this, sessionId, callback,
                    PendingIntent.FLAG_UPDATE_CURRENT);
            // 2026-11-16 常驻日志：现场定位安装链问题（session 提交即打印）
            Log.i("LTV-INSTALL", "session commit id=" + sessionId + " sdk=" + Build.VERSION.SDK_INT);
            session.commit(pending.getIntentSender());
            session.close();
            // db 当贝 ROM 实测（23:44）：用户确认后系统不回发最终结果给我们的
            // PendingIntent（其确认页走自管 session）。故另起后台轮询：以包版本+
            // 本次更新时间判定成功，与 legacy 路径同一判定标准。
            watchInstallResult(archiveInfo.packageName,
                    Build.VERSION.SDK_INT >= 28 ? (int) archiveInfo.getLongVersionCode()
                            : archiveInfo.versionCode);
            return sessionId;
        } catch (Exception e) {
            Log.e("LTV-INSTALL", "installApk failed: " + e, e);
            return -1;
        }
    }

    private boolean installApkLegacy(File apk, PackageInfo archiveInfo) {
        try {
            Uri uri = FileProvider.getUriForFile(
                    this, getPackageName() + ".fileprovider", apk);
            legacyInstallPackage = archiveInfo.packageName;
            legacyInstallVersionCode = archiveInfo.versionCode;
            legacyInstallStartedAt = System.currentTimeMillis();
            Intent intent = new Intent(Intent.ACTION_INSTALL_PACKAGE);
            intent.setDataAndType(uri, "application/vnd.android.package-archive");
            intent.putExtra(Intent.EXTRA_RETURN_RESULT, true);
            intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            try {
                startActivityForResult(intent, REQUEST_LEGACY_INSTALL);
                return true;
            } catch (Exception first) {
                Intent view = new Intent(Intent.ACTION_VIEW);
                view.setDataAndType(uri, "application/vnd.android.package-archive");
                view.putExtra(Intent.EXTRA_RETURN_RESULT, true);
                view.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
                startActivityForResult(view, REQUEST_LEGACY_INSTALL);
                return true;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false; // 继续走 session，避免把设备安装路径彻底断掉
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode != REQUEST_LEGACY_INSTALL) return;
        int status = PackageInstaller.STATUS_FAILURE_ABORTED;
        String message = "System installer closed without completing installation";
        String pkg = legacyInstallPackage == null ? "" : legacyInstallPackage;
        try {
            PackageInfo installed = getPackageManager().getPackageInfo(pkg, 0);
            // 不以 resultCode 判断：各 ROM 的安装器返回值不统一。以包管理器中的
            // 版本及本次更新时间为准，取消升级也不会被误判为成功。
            if (installed.versionCode >= legacyInstallVersionCode
                    && installed.lastUpdateTime >= legacyInstallStartedAt - 2000) {
                status = PackageInstaller.STATUS_SUCCESS;
                message = "Install succeeded";
            }
        } catch (Exception ignored) {
        }
        writeInstallResult(status, message, pkg);
        legacyInstallPackage = null;
    }

    // 2026-11-16 db 当贝 ROM：系统确认页走自管 session，最终结果不回传我们的
    // PendingIntent（23:44 实证）。后台轮询补写成功结果；判定标准与 legacy
    // 路径一致（versionCode 达标 且 lastUpdateTime 不早于发起时间-2s 容差）。
    private void watchInstallResult(String packageName, int expectedVersion) {
        final long since = System.currentTimeMillis();
        new Thread(() -> {
            for (int i = 0; i < 60; i++) { // 最长约 120s，覆盖大 APK 拷贝耗时
                try {
                    Thread.sleep(2000);
                    PackageInfo pi = getPackageManager().getPackageInfo(packageName, 0);
                    if (pi.versionCode >= expectedVersion
                            && pi.lastUpdateTime >= since - 2000) {
                        writeInstallResult(PackageInstaller.STATUS_SUCCESS,
                                "Install succeeded", packageName);
                        Log.i("LTV-INSTALL", "watch: install success detected " + packageName);
                        return;
                    }
                } catch (PackageManager.NameNotFoundException notFound) {
                    // 包尚不存在（全新安装场景），继续等
                } catch (Exception ignored) {
                }
            }
            Log.i("LTV-INSTALL", "watch: timeout " + packageName);
        }, "install-watch").start();
    }

    private void writeInstallResult(int status, String message, String packageName) {
        try {
            JSONObject json = new JSONObject();
            json.put("status", status);
            json.put("statusMessage", message);
            json.put("legacyStatus", Integer.MIN_VALUE);
            json.put("packageName", packageName);
            File out = new File(getFilesDir(), InstallResultReceiver.RESULT_FILE);
            try (FileOutputStream fos = new FileOutputStream(out)) {
                fos.write(json.toString().getBytes("UTF-8"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private Map<String, Object> pollInstallResult() {
        File file = new File(getFilesDir(), InstallResultReceiver.RESULT_FILE);
        if (!file.isFile()) return null;
        try (FileInputStream in = new FileInputStream(file)) {
            byte[] buf = new byte[(int) file.length()];
            int off = 0;
            int n;
            while (off < buf.length && (n = in.read(buf, off, buf.length - off)) > 0) off += n;
            JSONObject json = new JSONObject(new String(buf, 0, off, "UTF-8"));
            //noinspection ResultOfMethodCallIgnored
            file.delete();
            Map<String, Object> map = new HashMap<>();
            map.put("status", json.getInt("status"));
            map.put("statusMessage", json.optString("statusMessage", ""));
            map.put("packageName", json.optString("packageName", ""));
            return map;
        } catch (Exception e) {
            //noinspection ResultOfMethodCallIgnored
            file.delete();
            return null;
        }
    }

    private boolean openAppInfo(String packageName) {
        Intent intent = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.fromParts("package", packageName, null));

        return tryStartActivity(intent);
    }

    private boolean uninstallApp(String packageName) {
        Intent intent = new Intent(Intent.ACTION_DELETE)
                .setData(Uri.fromParts("package", packageName, null));

        return tryStartActivity(intent);
    }

    private boolean checkForGetContentAvailability() {
        List<ResolveInfo> intentActivities = getPackageManager().queryIntentActivities(
                new Intent(Intent.ACTION_GET_CONTENT, null).setTypeAndNormalize("image/*"),
                0);

        return !intentActivities.isEmpty();
    }

    private boolean isDefaultLauncher() {
        Intent intent = new Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME);
        ResolveInfo defaultLauncher = getPackageManager().resolveActivity(intent, 0);

        if (defaultLauncher != null && defaultLauncher.activityInfo != null) {
            return defaultLauncher.activityInfo.packageName.equals(getPackageName());
        }

        return false;
    }

    private boolean startAmbientMode() {
        // 1. Explicitly target Google TV Settings and AOSP TV Settings Daydream action (Android 14+)
        String[] tvSettingsPackages = {
            "com.google.android.tv.settings",
            "com.android.tv.settings"
        };

        for (String pkg : tvSettingsPackages) {
            Intent sleepIntent = new Intent("com.google.android.pano.action.SLEEP")
                    .setPackage(pkg)
                    .addCategory(Intent.CATEGORY_DEFAULT);
            if (getPackageManager().resolveActivity(sleepIntent, 0) != null) {
                if (tryStartActivity(sleepIntent)) {
                    return true;
                }
            }
        }

        // 2. Generic fallback if a platform daydream handler resolves it without disambiguation
        Intent genericSleepIntent = new Intent("com.google.android.pano.action.SLEEP")
                .addCategory(Intent.CATEGORY_DEFAULT);
        if (getPackageManager().resolveActivity(genericSleepIntent, 0) != null) {
            if (tryStartActivity(genericSleepIntent)) {
                return true;
            }
        }

        // 3. Fallback to SystemUI Somnambulator for Android 13 and earlier
        Intent intent = new Intent(Intent.ACTION_MAIN)
                .setClassName("com.android.systemui", "com.android.systemui.Somnambulator");

        return tryStartActivity(intent);
    }

    private Map<String, Object> getActiveNetworkInformation() {
        try {
            ConnectivityManager connectivityManager = (ConnectivityManager) getSystemService(Context.CONNECTIVITY_SERVICE);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                return NetworkUtils.getNetworkInformation(this, connectivityManager.getActiveNetwork());
            } else {
                // noinspection deprecation
                return NetworkUtils.getNetworkInformation(this, connectivityManager.getActiveNetworkInfo());
            }
        } catch (Exception e) {
            e.printStackTrace();
            Map<String, Object> map = new java.util.HashMap<>();
            map.put(NetworkUtils.KEY_NETWORK_TYPE, NetworkUtils.NETWORK_TYPE_UNKNOWN);
            map.put(NetworkUtils.KEY_NETWORK_ACCESS, false);
            map.put(NetworkUtils.KEY_INTERNET_ACCESS, false);
            map.put(NetworkUtils.KEY_WIRELESS_SIGNAL_LEVEL, 0);
            return map;
        }
    }

    private boolean tryStartActivity(Intent intent) {
        boolean success = true;

        try {
            startActivity(intent);
        } catch (Exception ignored) {
            success = false;
        }

        return success;
    }

    private byte[] drawableToByteArray(Drawable drawable) {
        return drawableToByteArray(drawable, 512, 512);
    }

    private byte[] drawableToByteArray(Drawable drawable, int maxWidth, int maxHeight) {
        try {
            int intrinsicWidth = drawable.getIntrinsicWidth();
            int intrinsicHeight = drawable.getIntrinsicHeight();
            if (intrinsicWidth <= 0 || intrinsicHeight <= 0) {
                return new byte[0];
            }

            // Calculate scaled dimensions maintaining aspect ratio
            float widthRatio = (float) maxWidth / intrinsicWidth;
            float heightRatio = (float) maxHeight / intrinsicHeight;
            float scale = Math.min(1.0f, Math.min(widthRatio, heightRatio));

            int targetWidth = Math.max(1, Math.round(intrinsicWidth * scale));
            int targetHeight = Math.max(1, Math.round(intrinsicHeight * scale));

            Bitmap bitmap = null;
            boolean shouldRecycle = false;

            if (drawable instanceof BitmapDrawable bitmapDrawable && bitmapDrawable.getBitmap() != null) {
                Bitmap originalBitmap = bitmapDrawable.getBitmap();
                if (originalBitmap.getWidth() > targetWidth || originalBitmap.getHeight() > targetHeight) {
                    bitmap = Bitmap.createScaledBitmap(originalBitmap, targetWidth, targetHeight, true);
                    shouldRecycle = true;
                } else {
                    bitmap = originalBitmap;
                    shouldRecycle = false;
                }
            }

            if (bitmap == null) {
                bitmap = drawableToBitmap(drawable, targetWidth, targetHeight);
                shouldRecycle = true;
            }

            if (bitmap == null) {
                return new byte[0];
            }

            try {
                ByteArrayOutputStream stream = new ByteArrayOutputStream();
                bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream);
                return stream.toByteArray();
            } finally {
                if (shouldRecycle && !bitmap.isRecycled()) {
                    bitmap.recycle();
                }
            }
        } catch (Throwable t) {
            t.printStackTrace();
            return new byte[0];
        }
    }

    Bitmap drawableToBitmap(Drawable drawable) {
        int width = Math.min(Math.max(drawable.getIntrinsicWidth(), 1), 512);
        int height = Math.min(Math.max(drawable.getIntrinsicHeight(), 1), 512);
        return drawableToBitmap(drawable, width, height);
    }

    Bitmap drawableToBitmap(Drawable drawable, int width, int height) {
        try {
            Bitmap bitmap = Bitmap.createBitmap(
                    width,
                    height,
                    Bitmap.Config.ARGB_8888);

            Canvas canvas = new Canvas(bitmap);
            drawable.setBounds(0, 0, canvas.getWidth(), canvas.getHeight());
            drawable.draw(canvas);
            return bitmap;
        } catch (Throwable t) {
            t.printStackTrace();
            return null;
        }
    }

    private int getActiveNetworkTransportType() {
        try {
            ConnectivityManager connectivityManager = (ConnectivityManager) getSystemService(Context.CONNECTIVITY_SERVICE);
            if (connectivityManager == null) return -1;
            
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                android.net.Network activeNetwork = connectivityManager.getActiveNetwork();
                if (activeNetwork != null) {
                    NetworkCapabilities capabilities = connectivityManager.getNetworkCapabilities(activeNetwork);
                    if (capabilities != null) {
                        if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)) {
                            return ConnectivityManager.TYPE_WIFI;
                        } else if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR)) {
                            return ConnectivityManager.TYPE_MOBILE;
                        } else if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET)) {
                            return ConnectivityManager.TYPE_ETHERNET;
                        } else if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_VPN)) {
                            return ConnectivityManager.TYPE_VPN;
                        }
                    }
                }
            } else {
                // noinspection deprecation
                android.net.NetworkInfo activeNetworkInfo = connectivityManager.getActiveNetworkInfo();
                if (activeNetworkInfo != null) {
                    return activeNetworkInfo.getType();
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return -1;
    }

    private long getDailyDataUsage() {
        if (!checkUsageStatsPermission()) {
            return -1;
        }

        NetworkStatsManager networkStatsManager = (NetworkStatsManager) getSystemService(Context.NETWORK_STATS_SERVICE);
        if (networkStatsManager == null)
            return 0;



        java.util.Calendar calendar = java.util.Calendar.getInstance();
        calendar.set(java.util.Calendar.HOUR_OF_DAY, 0);
        calendar.set(java.util.Calendar.MINUTE, 0);
        calendar.set(java.util.Calendar.SECOND, 0);
        calendar.set(java.util.Calendar.MILLISECOND, 0);
        long startTime = calendar.getTimeInMillis();
        long endTime = System.currentTimeMillis();

        long totalBytes = 0;
        try {
            NetworkStats.Bucket wifiBucket = networkStatsManager.querySummaryForDevice(
                    ConnectivityManager.TYPE_WIFI,
                    null,
                    startTime,
                    endTime);
            if (wifiBucket != null) {
                totalBytes += wifiBucket.getRxBytes() + wifiBucket.getTxBytes();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        try {
            NetworkStats.Bucket mobileBucket = networkStatsManager.querySummaryForDevice(
                    ConnectivityManager.TYPE_MOBILE,
                    null,
                    startTime,
                    endTime);
            if (mobileBucket != null) {
                totalBytes += mobileBucket.getRxBytes() + mobileBucket.getTxBytes();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        try {
            NetworkStats.Bucket ethernetBucket = networkStatsManager.querySummaryForDevice(
                    ConnectivityManager.TYPE_ETHERNET,
                    null,
                    startTime,
                    endTime);
            if (ethernetBucket != null) {
                totalBytes += ethernetBucket.getRxBytes() + ethernetBucket.getTxBytes();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return totalBytes;
    }

    private long getWeeklyDataUsage() {
        if (!checkUsageStatsPermission()) {
            return -1;
        }

        NetworkStatsManager networkStatsManager = (NetworkStatsManager) getSystemService(Context.NETWORK_STATS_SERVICE);
        if (networkStatsManager == null)
            return 0;



        java.util.Calendar calendar = java.util.Calendar.getInstance();
        calendar.set(java.util.Calendar.DAY_OF_WEEK, calendar.getFirstDayOfWeek());
        calendar.set(java.util.Calendar.HOUR_OF_DAY, 0);
        calendar.set(java.util.Calendar.MINUTE, 0);
        calendar.set(java.util.Calendar.SECOND, 0);
        calendar.set(java.util.Calendar.MILLISECOND, 0);
        long startTime = calendar.getTimeInMillis();
        long endTime = System.currentTimeMillis();

        long totalBytes = 0;
        try {
            NetworkStats.Bucket wifiBucket = networkStatsManager.querySummaryForDevice(
                    ConnectivityManager.TYPE_WIFI,
                    null,
                    startTime,
                    endTime);
            if (wifiBucket != null) {
                totalBytes += wifiBucket.getRxBytes() + wifiBucket.getTxBytes();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        try {
            NetworkStats.Bucket mobileBucket = networkStatsManager.querySummaryForDevice(
                    ConnectivityManager.TYPE_MOBILE,
                    null,
                    startTime,
                    endTime);
            if (mobileBucket != null) {
                totalBytes += mobileBucket.getRxBytes() + mobileBucket.getTxBytes();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        try {
            NetworkStats.Bucket ethernetBucket = networkStatsManager.querySummaryForDevice(
                    ConnectivityManager.TYPE_ETHERNET,
                    null,
                    startTime,
                    endTime);
            if (ethernetBucket != null) {
                totalBytes += ethernetBucket.getRxBytes() + ethernetBucket.getTxBytes();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return totalBytes;
    }

    private long getMonthlyDataUsage() {
        if (!checkUsageStatsPermission()) {
            return -1;
        }

        NetworkStatsManager networkStatsManager = (NetworkStatsManager) getSystemService(Context.NETWORK_STATS_SERVICE);
        if (networkStatsManager == null)
            return 0;



        java.util.Calendar calendar = java.util.Calendar.getInstance();
        calendar.set(java.util.Calendar.DAY_OF_MONTH, 1);
        calendar.set(java.util.Calendar.HOUR_OF_DAY, 0);
        calendar.set(java.util.Calendar.MINUTE, 0);
        calendar.set(java.util.Calendar.SECOND, 0);
        calendar.set(java.util.Calendar.MILLISECOND, 0);
        long startTime = calendar.getTimeInMillis();
        long endTime = System.currentTimeMillis();

        long totalBytes = 0;
        try {
            NetworkStats.Bucket wifiBucket = networkStatsManager.querySummaryForDevice(
                    ConnectivityManager.TYPE_WIFI,
                    null,
                    startTime,
                    endTime);
            if (wifiBucket != null) {
                totalBytes += wifiBucket.getRxBytes() + wifiBucket.getTxBytes();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        try {
            NetworkStats.Bucket mobileBucket = networkStatsManager.querySummaryForDevice(
                    ConnectivityManager.TYPE_MOBILE,
                    null,
                    startTime,
                    endTime);
            if (mobileBucket != null) {
                totalBytes += mobileBucket.getRxBytes() + mobileBucket.getTxBytes();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        try {
            NetworkStats.Bucket ethernetBucket = networkStatsManager.querySummaryForDevice(
                    ConnectivityManager.TYPE_ETHERNET,
                    null,
                    startTime,
                    endTime);
            if (ethernetBucket != null) {
                totalBytes += ethernetBucket.getRxBytes() + ethernetBucket.getTxBytes();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return totalBytes;
    }

    private boolean checkUsageStatsPermission() {
        AppOpsManager appOps = (AppOpsManager) getSystemService(Context.APP_OPS_SERVICE);
        int mode;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            mode = appOps.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS,
                    android.os.Process.myUid(), getPackageName());
        } else {
            mode = appOps.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS,
                    android.os.Process.myUid(), getPackageName());
        }

        if (mode == AppOpsManager.MODE_ALLOWED) {
            return true;
        }

        if (mode == AppOpsManager.MODE_DEFAULT) {
            try {
                NetworkStatsManager networkStatsManager = (NetworkStatsManager) getSystemService(Context.NETWORK_STATS_SERVICE);
                if (networkStatsManager != null) {
                    long now = System.currentTimeMillis();
                    networkStatsManager.querySummaryForDevice(ConnectivityManager.TYPE_WIFI, null, now - 1, now);
                    return true;
                }
            } catch (SecurityException e) {
                return false;
            } catch (Exception e) {
                return true;
            }
        }

        return false;
    }

    private void requestUsageStatsPermission() {
        Intent intent = new Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS);
        tryStartActivity(intent);
    }

    private boolean checkWriteSettingsPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            return Settings.System.canWrite(this);
        }
        return true;
    }

    private boolean requestWriteSettingsPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                Intent intent = new Intent(Settings.ACTION_MANAGE_WRITE_SETTINGS,
                        Uri.parse("package:" + getPackageName()));
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                if (tryStartActivity(intent)) {
                    return true;
                }
            } catch (Exception ignored) {}
            try {
                Intent intent = new Intent(Settings.ACTION_MANAGE_WRITE_SETTINGS);
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                if (tryStartActivity(intent)) {
                    return true;
                }
            } catch (Exception ignored) {}
            try {
                Intent intent = new Intent(Settings.ACTION_SETTINGS);
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                return tryStartActivity(intent);
            } catch (Exception ignored) {}
            return false;
        }
        return true;
    }

    private boolean setSystemBrightness(int brightness) {
        if (checkWriteSettingsPermission()) {
            try {
                android.content.ContentResolver resolver = getContentResolver();
                // 1. Standard Android brightness
                Settings.System.putInt(resolver, Settings.System.SCREEN_BRIGHTNESS_MODE, Settings.System.SCREEN_BRIGHTNESS_MODE_MANUAL);
                Settings.System.putInt(resolver, Settings.System.SCREEN_BRIGHTNESS, brightness);
                
                // 2. Try common TV "Backlight" keys (Vendor specific)
                Settings.System.putInt(resolver, "backlight", brightness);
                Settings.System.putInt(resolver, "backlight_level", brightness);
                
                return true;
            } catch (Exception e) {
                // Ignore errors on specific keys as they may not exist
                return true; 
            }
        }
        return false;
    }

    private boolean openDefaultLauncherSettings() {
        // 2026-11-19 修复「没有反应」+ 用户要求优先原生设置页面：db 盒上隐式
        // HOME_SETTINGS 被解析到 com.android.tv.settings.EmptyStubActivity（空壳
        // activity，start 成功但无任何界面，旧链误判成功直接返回）。改为显式
        // 原生组件优先，裁剪的「系统设置」只作兜底。
        // 1. mbox 原生「高级设置」页（2026-11-19 用户指定优先项）：Android 11 上
        // TvSettings 设备偏好设置 → 高级设置里有「默认启动器」入口，直达组件
        // com.android.tv.settings/.advance_settings.AdvanceSettingsActivity
        //（db 盒 ROM 无此组件，实测 start 失败自动走链式兜底）
        try {
            Intent intent = new Intent();
            intent.setComponent(new ComponentName("com.android.tv.settings",
                    "com.android.tv.settings.advance_settings.AdvanceSettingsActivity"));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) return true;
        } catch (Exception ignored) {}
        // 2. 原生 TV 应用管理页（AOSP slice ROM 两盒均有；默认应用在应用区内）
        try {
            Intent intent = new Intent();
            intent.setComponent(new ComponentName("com.android.tv.settings",
                    "com.android.tv.settings.device.apps.AppsActivity"));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) return true;
        } catch (Exception ignored) {}
        // 3. 原生 TV 设置主页（mbox 完整 ROM 实测存在）
        try {
            Intent intent = new Intent();
            intent.setComponent(new ComponentName("com.android.tv.settings",
                    "com.android.tv.settings.MainSettings"));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) return true;
        } catch (Exception ignored) {}
        // 4. Google TV 原生主屏幕选择页（个别 Google TV ROM）
        try {
            Intent intent = new Intent();
            intent.setComponent(new ComponentName("com.google.android.tv.settings.partnercustomizer",
                    "com.google.android.tv.settings.partnercustomizer.HomeAppSelectionActivity"));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) return true;
        } catch (Exception ignored) {}
        // 5. 隐式默认应用设置（手机/平板 ROM 场景）
        try {
            Intent intent = new Intent(Settings.ACTION_MANAGE_DEFAULT_APPS_SETTINGS);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) return true;
        } catch (Exception ignored) {}
        // 6. 兜底：隐式 SETTINGS（db 盒=当贝裁剪设置；mbox=原生 MainSettings）
        try {
            Intent intent = new Intent(Settings.ACTION_SETTINGS);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (tryStartActivity(intent)) return true;
        } catch (Exception ignored) {}
        return false;
    }

    private boolean openWifiSettings() {
        // 1. Try Android Q+ WiFi panel
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            Intent panelIntent = new Intent(Settings.Panel.ACTION_WIFI);
            if (tryStartActivity(panelIntent)) {
                return true;
            }
        }

        // 2. Try standard WiFi settings
        Intent wifiIntent = new Intent(Settings.ACTION_WIFI_SETTINGS);
        if (tryStartActivity(wifiIntent)) {
            return true;
        }

        // 3. Fallback to general wireless settings
        Intent wirelessIntent = new Intent(Settings.ACTION_WIRELESS_SETTINGS);
        if (tryStartActivity(wirelessIntent)) {
            return true;
        }

        // 4. Final fallback - open main settings
        return launchActivityFromAction(Settings.ACTION_SETTINGS);
    }

    private boolean openVpnSettings() {
        // 1. Try standard VPN settings
        Intent vpnIntent = new Intent(Settings.ACTION_VPN_SETTINGS);
        if (tryStartActivity(vpnIntent)) {
            return true;
        }

        // 2. Fallback to general wireless settings
        Intent wirelessIntent = new Intent(Settings.ACTION_WIRELESS_SETTINGS);
        if (tryStartActivity(wirelessIntent)) {
            return true;
        }

        // 3. Final fallback - open main settings
        return launchActivityFromAction(Settings.ACTION_SETTINGS);
    }

    private boolean openScreensaverSettings() {
        // 1. Try Android TV specific screensaver settings (DaydreamActivity - from
        // Aerial Views)
        Intent tvIntent = new Intent(Intent.ACTION_MAIN);
        tvIntent.setClassName("com.android.tv.settings",
                "com.android.tv.settings.device.display.daydream.DaydreamActivity");
        if (tryStartActivity(tvIntent)) {
            return true;
        }

        // Sony's TV Settings keeps the package but renames the activity.
        tvIntent.setClassName("com.android.tv.settings",
                "com.sony.dtv.settings.device.display.daydream.DaydreamActivity");
        if (tryStartActivity(tvIntent)) {
            return true;
        }

        // 2. Try standard Android screensaver/dream settings
        Intent dreamIntent = new Intent(Settings.ACTION_DREAM_SETTINGS);
        if (tryStartActivity(dreamIntent)) {
            return true;
        }

        // 3. FALLBACK: Try Display Settings (often contains screensaver on newer
        // Android TV/Google TV)
        Intent displayIntent = new Intent(Settings.ACTION_DISPLAY_SETTINGS);
        if (tryStartActivity(displayIntent)) {
            return true;
        }

        // 4. Final fallback - open main settings
        return launchActivityFromAction(Settings.ACTION_SETTINGS);
    }

    private List<Map<String, Object>> getTvInputs() {
        List<Map<String, Object>> result = new ArrayList<>();
        try {
            TvInputManager manager = (TvInputManager) getSystemService(Context.TV_INPUT_SERVICE);
            if (manager != null) {
                List<TvInputInfo> inputs = manager.getTvInputList();
                for (TvInputInfo input : inputs) {
                    if (input.isPassthroughInput()) {
                        Map<String, Object> map = new HashMap<>();
                        map.put("id", input.getId());
                        CharSequence label = input.loadLabel(this);
                        map.put("label", label != null ? label.toString() : input.getId());
                        map.put("type", input.getType());
                        result.add(map);
                    }
                }
            }
        } catch (Exception e) {
            // TIF might not be supported or initialized on emulator
        }
        return result;
    }

    private boolean launchTvInput(String inputId) {
        try {
            Uri uri = TvContract.buildChannelUriForPassthroughInput(inputId);
            Intent intent = new Intent(Intent.ACTION_VIEW);
            intent.setData(uri);
            intent.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            return tryStartActivity(intent);
        } catch (Exception e) {
            return false;
        }
    }

    private boolean checkNotificationListenerPermission() {
        if (LauncherNotificationListenerService.getInstance() != null) {
            return true;
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm != null) {
                ComponentName cn = new ComponentName(this, LauncherNotificationListenerService.class);
                if (nm.isNotificationListenerAccessGranted(cn)) {
                    return true;
                }
            }
        }

        // 2026-11-20 修复 mbox「撤权限后界面不刷新」：旧兜底的 contains("leanbitlab")
        // 会命中设置里残留的旧包 com.leanbitlab.ltvL（无 .v66）监听者条目，新包权限
        // 已撤仍返回 true。改为只认 本包名+本服务类 的精确组件匹配（flat/short 两种
        // 展平形式都收，类名按后缀匹配兼容包内/包外全名）。
        String packageName = getPackageName();
        String myClassSuffix = "." + LauncherNotificationListenerService.class.getSimpleName();
        String flat = Settings.Secure.getString(getContentResolver(),
                "enabled_notification_listeners");
        if (flat != null && !flat.isEmpty()) {
            for (String name : flat.split(":")) {
                String entry = name.trim();
                if (entry.isEmpty()) continue;
                ComponentName cn = ComponentName.unflattenFromString(entry);
                if (cn == null) continue;
                if (cn.getPackageName().equals(packageName)
                        && cn.getClassName().endsWith(myClassSuffix)) {
                    return true;
                }
            }
        }
        return false;
    }

    private boolean requestNotificationListenerPermission() {
        // 2026-11-16 用户要求：无权限时点击跳转系统通知访问设置页。
        // Android 11+ 包可见性限制下 resolveActivity 可能返回 null 而 startActivity
        // 实际可用，故不再预检，直接尝试启动并捕获异常。
        // 2026-11-19 用户要求：只直达、不做层层试探。以下全部为直达 intent，逐级
        // try/catch，最后一级落到系统设置主页兜底。
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                Intent detailIntent = new Intent(Settings.ACTION_NOTIFICATION_LISTENER_DETAIL_SETTINGS);
                detailIntent.putExtra(Settings.EXTRA_NOTIFICATION_LISTENER_COMPONENT_NAME,
                        new ComponentName(this, LauncherNotificationListenerService.class).flattenToString());
                detailIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                startActivity(detailIntent);
                return true;
            } catch (Exception ignored) {
            }
        }
        try {
            // 部分 ROM 支持按包直达应用通知设置页
            Intent intent = new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS);
            intent.putExtra(Settings.EXTRA_APP_PACKAGE, getPackageName());
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(intent);
            return true;
        } catch (Exception ignored) {
        }
        try {
            Intent intent = new Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(intent);
            return true;
        } catch (Exception ignored) {
        }
        // 特殊应用权限页。原生 Android 11 由 permissioncontroller 的
        // SpecialAppAccessListActivity 承接；注意 action 命名空间是 android.intent.action.*。
        // mbox/db 上该组件被厂商列入 disabledComponents，解析失败自动落到下一级。
        try {
            Intent intent = new Intent("android.intent.action.MANAGE_SPECIAL_APP_ACCESSES");
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(intent);
            return true;
        } catch (Exception ignored) {
        }
        // 2026-11-19 mbox/db 双机实测：直达「特殊应用权限」的 action 在两台 tv.settings
        // 上均未注册；但 AppsActivity 可直达 系统设置→应用 页（用户指定优先路径的第一站，
        // 两机同构，页内即有 特殊应用权限 入口）。显式组件启动，失败即 catch 走下一级。
        try {
            // 2026-11-19 用户要求（方案2）：直达 intent 全部解析失败时，落地应用页后由
            // 无障碍服务沿 特殊应用权限→通知使用权 自动走进目标页（到达即停）。
            // 仅在本服务已授权时打标记，否则留着 pending 会在服务将来启用时误触发。
            // 注意：必须先写标记再 startActivity——窗口 STATE_CHANGED 事件可能先于
            // startActivity 返回到达服务，写反了服务会错过唤醒（实测踩坑）。
            if (isAccessibilityServiceEnabled()) {
                getSharedPreferences("notif_access_nav", MODE_PRIVATE).edit()
                        .putBoolean("pending", true)
                        .putLong("ts", System.currentTimeMillis())
                        .putInt("steps", 0)
                        .apply();
            }
            Intent appsIntent = new Intent();
            appsIntent.setComponent(new ComponentName(
                    "com.android.tv.settings", "com.android.tv.settings.device.apps.AppsActivity"));
            appsIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(appsIntent);
            return true;
        } catch (Exception ignored) {
        }
        // 2026-11-19 mbox 实测：AppManagementActivity 接受 package: 数据 URI，可直达本应用的
        // 应用信息页（含通知开关与权限入口）。db 上该组件不可达（用户实测不生效），故排后。
        try {
            Intent tvIntent = new Intent();
            tvIntent.setComponent(new ComponentName(
                    "com.android.tv.settings", "com.android.tv.settings.device.apps.AppManagementActivity"));
            tvIntent.setData(Uri.parse("package:" + getPackageName()));
            tvIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(tvIntent);
            return true;
        } catch (Exception ignored) {
        }
        // 兜底：系统设置主页（由用户自行查找通知设置；不再触发无障碍层层自动点击）
        try {
            Intent tvIntent = new Intent(Intent.ACTION_MAIN);
            tvIntent.setComponent(new ComponentName(
                    "com.android.tv.settings", "com.android.tv.settings.MainSettings"));
            tvIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(tvIntent);
            return true;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    private boolean openAppNotificationSettings() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Intent intent = new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS);
                intent.putExtra(Settings.EXTRA_APP_PACKAGE, getPackageName());
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                if (intent.resolveActivity(getPackageManager()) != null) {
                    startActivity(intent);
                    return true;
                }
            }
            Intent intent = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS);
            intent.setData(Uri.parse("package:" + getPackageName()));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(intent);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    private List<Map<String, Object>> getActiveNotifications() {
        List<Map<String, Object>> list = new ArrayList<>();
        LauncherNotificationListenerService service = LauncherNotificationListenerService.getInstance();
        if (service == null) {
            return list;
        }
        try {
            StatusBarNotification[] sbns = service.getActiveNotifications();
            if (sbns != null) {
                for (StatusBarNotification sbn : sbns) {
                    Map<String, Object> map = new HashMap<>();
                    map.put("key", sbn.getKey());
                    map.put("packageName", sbn.getPackageName());
                    
                    android.app.Notification notification = sbn.getNotification();
                    String title = "";
                    String text = "";
                    if (notification != null && notification.extras != null) {
                        CharSequence titleChar = notification.extras.getCharSequence(android.app.Notification.EXTRA_TITLE);
                        CharSequence textChar = notification.extras.getCharSequence(android.app.Notification.EXTRA_TEXT);
                        if (titleChar != null) title = titleChar.toString();
                        if (textChar != null) text = textChar.toString();
                    }
                    map.put("title", title);
                    map.put("text", text);
                    map.put("isClearable", sbn.isClearable());
                    list.add(map);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    private boolean dismissNotification(String key) {
        LauncherNotificationListenerService service = LauncherNotificationListenerService.getInstance();
        if (service == null || key == null) {
            return false;
        }
        try {
            service.cancelNotification(key);
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    private boolean dismissAllNotifications() {
        LauncherNotificationListenerService service = LauncherNotificationListenerService.getInstance();
        if (service == null) {
            return false;
        }
        try {
            service.cancelAllNotifications();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    private boolean checkOverlayPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            return Settings.canDrawOverlays(this);
        }
        return true;
    }

    private boolean requestOverlayPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                Intent intent = new Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                        Uri.parse("package:" + getPackageName()));
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                startActivity(intent);
                return true;
            } catch (Exception e) {
                try {
                    Intent intent = new Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION);
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                    startActivity(intent);
                    return true;
                } catch (Exception ex) {
                    ex.printStackTrace();
                    return false;
                }
            }
        }
        return true;
    }

    private static String cursorStringOrEmpty(android.database.Cursor cursor, String column) {
        String val = cursor.getString(cursor.getColumnIndexOrThrow(column));
        return val != null ? val : "";
    }

    private List<Map<String, Object>> getWatchNextPrograms() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return Collections.emptyList();
        }
        return getWatchNextProgramsApi26();
    }

    @RequiresApi(Build.VERSION_CODES.O)
    private List<Map<String, Object>> getWatchNextProgramsApi26() {
        List<Map<String, Object>> list = new ArrayList<>();

        String[] projection = {
            TvContract.WatchNextPrograms._ID,
            TvContract.WatchNextPrograms.COLUMN_PACKAGE_NAME,
            TvContract.WatchNextPrograms.COLUMN_TITLE,
            TvContract.WatchNextPrograms.COLUMN_SHORT_DESCRIPTION,
            TvContract.WatchNextPrograms.COLUMN_LONG_DESCRIPTION,
            TvContract.WatchNextPrograms.COLUMN_EPISODE_TITLE,
            TvContract.WatchNextPrograms.COLUMN_WATCH_NEXT_TYPE,
            TvContract.WatchNextPrograms.COLUMN_LAST_ENGAGEMENT_TIME_UTC_MILLIS,
            TvContract.WatchNextPrograms.COLUMN_LAST_PLAYBACK_POSITION_MILLIS,
            TvContract.WatchNextPrograms.COLUMN_DURATION_MILLIS,
            TvContract.WatchNextPrograms.COLUMN_INTENT_URI,
            TvContract.WatchNextPrograms.COLUMN_POSTER_ART_URI,
            TvContract.WatchNextPrograms.COLUMN_THUMBNAIL_URI
        };

        try (android.database.Cursor cursor = getContentResolver().query(
                TvContract.WatchNextPrograms.CONTENT_URI,
                projection,
                null,
                null,
                TvContract.WatchNextPrograms.COLUMN_LAST_ENGAGEMENT_TIME_UTC_MILLIS + " DESC")) {

            if (cursor == null) {
                return list;
            }

            final int maxFetch = 100;
            int row = 0;
            while (row < maxFetch && cursor.moveToNext()) {
                row++;

                long time = 0;
                int timeCol = cursor.getColumnIndex(TvContract.WatchNextPrograms.COLUMN_LAST_ENGAGEMENT_TIME_UTC_MILLIS);
                if (timeCol != -1 && !cursor.isNull(timeCol)) {
                    time = cursor.getLong(timeCol);
                    if (time > 0 && time < 10000000000L) {
                        time *= 1000L;
                    }
                }

                String poster = cursorStringOrEmpty(cursor, TvContract.WatchNextPrograms.COLUMN_POSTER_ART_URI);
                if (poster.isEmpty()) {
                    poster = cursorStringOrEmpty(cursor, TvContract.WatchNextPrograms.COLUMN_THUMBNAIL_URI);
                }

                String title = cursorStringOrEmpty(cursor, TvContract.WatchNextPrograms.COLUMN_TITLE);
                String episodeTitle = cursorStringOrEmpty(cursor, TvContract.WatchNextPrograms.COLUMN_EPISODE_TITLE);
                if (title.isEmpty() && !episodeTitle.isEmpty()) {
                    title = episodeTitle;
                }

                String shortDesc = cursorStringOrEmpty(cursor, TvContract.WatchNextPrograms.COLUMN_SHORT_DESCRIPTION);
                String longDesc = cursorStringOrEmpty(cursor, TvContract.WatchNextPrograms.COLUMN_LONG_DESCRIPTION);

                String description = shortDesc;
                if (description.isEmpty() || description.trim().equalsIgnoreCase(title.trim())) {
                    if (!longDesc.isEmpty() && !longDesc.trim().equalsIgnoreCase(title.trim())) {
                        description = longDesc;
                    } else if (!episodeTitle.isEmpty() && !episodeTitle.trim().equalsIgnoreCase(title.trim())) {
                        description = episodeTitle;
                    }
                }

                Map<String, Object> map = new HashMap<>();
                map.put("id", cursor.getLong(cursor.getColumnIndexOrThrow(TvContract.WatchNextPrograms._ID)));
                map.put("packageName", cursorStringOrEmpty(cursor, TvContract.WatchNextPrograms.COLUMN_PACKAGE_NAME));
                map.put("title", title);
                map.put("description", description);
                map.put("watchNextType", cursor.getInt(cursor.getColumnIndexOrThrow(TvContract.WatchNextPrograms.COLUMN_WATCH_NEXT_TYPE)));
                map.put("lastEngagementTime", time);
                map.put("playbackPosition", cursor.getLong(cursor.getColumnIndexOrThrow(TvContract.WatchNextPrograms.COLUMN_LAST_PLAYBACK_POSITION_MILLIS)));
                map.put("duration", cursor.getLong(cursor.getColumnIndexOrThrow(TvContract.WatchNextPrograms.COLUMN_DURATION_MILLIS)));
                map.put("intentUri", cursorStringOrEmpty(cursor, TvContract.WatchNextPrograms.COLUMN_INTENT_URI));
                map.put("posterArtUri", poster);
                list.add(map);
            }

            // Explicitly sort descending by last engagement time (most recently watched first),
            // and fallback to ID descending if timestamps are identical.
            list.sort((a, b) -> {
                long timeA = (Long) a.get("lastEngagementTime");
                long timeB = (Long) b.get("lastEngagementTime");
                if (timeA != timeB) {
                    return Long.compare(timeB, timeA);
                }
                long idA = (Long) a.get("id");
                long idB = (Long) b.get("id");
                return Long.compare(idB, idA);
            });

            if (list.size() > 20) {
                list = new ArrayList<>(list.subList(0, 20));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    private boolean deleteWatchNextProgram(long id) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return false;
        }
        return deleteWatchNextProgramApi26(id);
    }

    @RequiresApi(Build.VERSION_CODES.O)
    private boolean deleteWatchNextProgramApi26(long id) {
        try {
            Uri uri = TvContract.buildWatchNextProgramUri(id);
            int rowsDeleted = getContentResolver().delete(uri, null, null);
            return rowsDeleted > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    private boolean launchWatchNextProgram(String intentUri) {
        if (intentUri == null || intentUri.isEmpty()) {
            return false;
        }
        try {
            Intent intent = Intent.parseUri(intentUri, Intent.URI_INTENT_SCHEME);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            intent.setSelector(null);
            return tryStartActivity(intent);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    private boolean isAccessibilityServiceEnabled() {
        String service = getPackageName() + "/" + LauncherAccessibilityService.class.getName();
        int accessibilityEnabled = 0;
        try {
            accessibilityEnabled = Settings.Secure.getInt(
                getContentResolver(),
                Settings.Secure.ACCESSIBILITY_ENABLED
            );
        } catch (Settings.SettingNotFoundException e) {
            e.printStackTrace();
        }

        if (accessibilityEnabled == 1) {
            String settingValue = Settings.Secure.getString(
                getContentResolver(),
                Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
            );
            if (settingValue != null) {
                String[] services = settingValue.split(":");
                for (String s : services) {
                    if (s.equalsIgnoreCase(service)) {
                        return true;
                    }
                }
            }
        }
        return false;
    }

    private boolean openAccessibilitySettings() {
        // 2026-11-19 用户要求：Home 修复优先进入原生设置页面，裁剪的「系统设置」
        // 只作兜底。链：原生无障碍页 → 原生设置主页 → 隐式无障碍（厂商路由）
        // → 隐式 SETTINGS（db 盒=当贝裁剪设置兜底；mbox=原生 MainSettings）。
        // 2026-11-21 用户要求「直达」：尝试 AOSP 私有 extra 定位高亮本服务。
        // mbox 实测结论：该 Amlogic ROM 无独立 AccessibilityActivity，且冷启动
        // 忽略 :settings:fragment / fragment_args_key（仅部分 AOSP/Google TV ROM
        // 生效，本机表现为打开系统设置主页）。extras 无害，保留以惠及支持的 ROM。
        String svcFlat = new ComponentName(
                getPackageName(), "com.leanbitlab.ltvL.LauncherAccessibilityService")
                .flattenToString();
        String[][] components = {
                {"com.android.tv.settings", "com.android.tv.settings.accessibility.AccessibilityActivity"},
                {"com.android.settings", "com.android.settings.Settings$AccessibilitySettingsActivity"},
                {"com.android.tv.settings", "com.android.tv.settings.MainSettings"},
                {"com.android.settings", "com.android.settings.Settings"},
        };
        for (String[] c : components) {
            try {
                Intent intent = new Intent();
                intent.setComponent(new ComponentName(c[0], c[1]));
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                intent.putExtra(":settings:fragment_args_key", svcFlat);
                intent.putExtra(":settings:show_fragment_args_key", true);
                if (tryStartActivity(intent)) return true;
            } catch (Exception ignored) {}
        }
        // 隐式无障碍：部分 ROM 把它路由到真无障碍页
        try {
            Intent intent = new Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            intent.putExtra(":settings:fragment_args_key", svcFlat);
            intent.putExtra(":settings:show_fragment_args_key", true);
            if (tryStartActivity(intent)) return true;
        } catch (Exception ignored) {}
        // 兜底：隐式 SETTINGS
        try {
            Intent intent = new Intent(Settings.ACTION_SETTINGS);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            return tryStartActivity(intent);
        } catch (Exception ignored) {}
        return false;
    }

    private boolean checkWatchNextPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            return checkSelfPermission("com.android.providers.tv.permission.READ_WRITE_WATCH_NEXT_PROGRAMS") == PackageManager.PERMISSION_GRANTED
                || checkSelfPermission("android.permission.READ_TV_LISTINGS") == PackageManager.PERMISSION_GRANTED;
        }
        return true;
    }



    private String getLatestWeatherData() {
        android.content.SharedPreferences prefs = getSharedPreferences(WeatherReceiver.PREFS_NAME, Context.MODE_PRIVATE);
        return prefs.getString(WeatherReceiver.KEY_WEATHER_JSON, null);
    }

    private boolean isBreezyWeatherInstalled() {
        try {
            getPackageManager().getPackageInfo("org.breezyweather", 0);
            return true;
        } catch (PackageManager.NameNotFoundException e) {
            return false;
        }
    }

    private boolean openBreezyWeather() {
        try {
            Intent launchIntent = getPackageManager().getLaunchIntentForPackage("org.breezyweather");
            if (launchIntent != null) {
                launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                startActivity(launchIntent);
                return true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    private boolean checkStoragePermission() {
        if (Build.VERSION.SDK_INT >= 33) {
            return checkSelfPermission("android.permission.READ_MEDIA_IMAGES") == PackageManager.PERMISSION_GRANTED;
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            return checkSelfPermission("android.permission.READ_EXTERNAL_STORAGE") == PackageManager.PERMISSION_GRANTED;
        }
        return true;
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, @NonNull String[] permissions, @NonNull int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == 1002) {
            if (pendingPermissionResult != null) {
                boolean granted = grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED;
                pendingPermissionResult.success(granted);
                pendingPermissionResult = null;
            }
            return;
        }
        if (requestCode == 1003) {
            if (pendingPermissionResult != null) {
                boolean granted = grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED;
                pendingPermissionResult.success(granted);
                pendingPermissionResult = null;
            }
            return;
        }
        // 2026-11-15 本机安装存储访问门（API 30-32 运行时权限）
        if (requestCode == REQ_READ_STORAGE) {
            if (pendingPermissionResult != null) {
                // 2026-11-18：请求可能含 READ+WRITE 两项，全部授予才算成功。
                boolean granted = grantResults.length > 0;
                for (int r : grantResults) {
                    if (r != PackageManager.PERMISSION_GRANTED) { granted = false; break; }
                }
                pendingPermissionResult.success(granted);
                pendingPermissionResult = null;
            }
        }
    }
}
