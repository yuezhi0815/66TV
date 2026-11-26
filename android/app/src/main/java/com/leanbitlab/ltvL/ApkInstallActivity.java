package com.leanbitlab.ltvL;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.util.Log;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * 系统级 APK 安装入口（2026-11-24 用户要求「安装功能暴露给系统」）。
 *
 * manifest 注册 ACTION_VIEW + application/vnd.android.package-archive
 * （content/file 两 scheme）。文件管理器/浏览器点开 .apk 时，系统选择器
 * 里出现 66TV，选「始终」后所有 apk 都走自家统一安装卡片。
 *
 * 本 Activity 透明（Translucent.NoTitleBar）：把 content:// 流复制到缓存
 * 目录后拉起 MainActivity 并 finish；Flutter 层经
 * consumePendingApkInstall channel 拉取待装路径，弹统一安装卡片。
 * 同进程静态队列传递，与 InstallTrampolineActivity 跳板模式一致。
 */
public class ApkInstallActivity extends Activity {
    private static final String TAG = "LTV-INSTALL";

    /** 待安装 apk 路径队列（进程级，Flutter consume 后清空）。 */
    private static final List<String> sPendingPaths = new ArrayList<>();

    static synchronized List<String> drainPending() {
        if (sPendingPaths.isEmpty()) return Collections.emptyList();
        final List<String> out = new ArrayList<>(sPendingPaths);
        sPendingPaths.clear();
        return out;
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        final Uri data = getIntent() != null ? getIntent().getData() : null;
        if (data == null) {
            Log.w(TAG, "no data uri, finish");
            finish();
            return;
        }
        Log.i(TAG, "incoming apk uri: " + data);
        final File out = new File(getCacheDir(), "incoming_install.apk");
        // 复制放后台线程； granting 的读权限对本 Activity 有效，
        // openInputStream 直接可读。file:// scheme contentResolver 同样支持。
        new Thread(() -> {
            try (InputStream in = getContentResolver().openInputStream(data);
                 OutputStream os = new FileOutputStream(out)) {
                if (in == null) throw new IllegalStateException("openInputStream null");
                final byte[] buf = new byte[256 * 1024];
                int n;
                while ((n = in.read(buf)) > 0) os.write(buf, 0, n);
                os.flush();
                synchronized (ApkInstallActivity.class) {
                    sPendingPaths.add(out.getAbsolutePath());
                }
                Log.i(TAG, "incoming apk copied: " + out.length() + " bytes");
            } catch (Exception e) {
                Log.e(TAG, "copy incoming apk failed", e);
                out.delete();
            }
            runOnUiThread(() -> {
                final Intent home = new Intent(ApkInstallActivity.this, MainActivity.class);
                home.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                startActivity(home);
                finish();
            });
        }, "apk-incoming-copy").start();
    }
}
