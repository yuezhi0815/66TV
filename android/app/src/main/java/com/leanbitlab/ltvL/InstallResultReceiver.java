package com.leanbitlab.ltvL;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;

import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;

/**
 * 安装结果接收器（2026-11-15；2026-11-16 逻辑下沉为静态方法）
 *
 * session.commit 的回调默认指向这里（广播形式）。db 当贝 ROM 有广播门会
 * 掐掉它（见 InstallTrampolineActivity 类注释），故实际回调已改用
 * InstallTrampolineActivity（Activity 形式）。本接收器保留两种用途：
 * 1) 老代码/其它路径若仍发广播给本类，逻辑一致可用；
 * 2) handleSessionCallback 是 trampoline 与 receiver 共用的处理核心。
 */
public class InstallResultReceiver extends BroadcastReceiver {
    private static final String TAG = "LTV-INSTALL";
    public static final String RESULT_FILE = "install_result.json";

    @Override
    public void onReceive(Context context, Intent intent) {
        handleSessionCallback(context, intent);
    }

    /**
     * 处理 PackageInstaller session 回调：STATUS_PENDING_USER_ACTION 时拉起
     * 系统确认页；任何情况下都把结果写进 JSON 文件供 Flutter 轮询。
     * 同时把全部 extras 打到 logcat（tag=LTV-INSTALL）便于诊断。
     */
    public static void handleSessionCallback(Context context, Intent intent) {
        int status = intent.getIntExtra("android.intent.extra.RESULT_CODE",
                intent.getIntExtra("android.content.pm.extra.STATUS", -999));
        String message = intent.getStringExtra("android.content.pm.extra.STATUS_MESSAGE");
        String packageName = intent.getStringExtra("android.content.pm.extra.PACKAGE_NAME");
        int legacy = intent.getIntExtra("android.content.pm.extra.LEGACY_STATUS", Integer.MIN_VALUE);

        BundleDumper.dump(TAG, intent);

        // 2026-11-15 STATUS_PENDING_USER_ACTION(-1)：系统要求显示确认安装界面，
        // 必须立即拉起（F-Droid 同款做法），用户确认后系统会再发一次最终结果的广播。
        if (status == android.content.pm.PackageInstaller.STATUS_PENDING_USER_ACTION) {
            try {
                android.content.Intent confirm = intent.getParcelableExtra("android.intent.extra.INTENT");
                if (confirm != null) {
                    confirm.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK);
                    context.startActivity(confirm);
                    Log.i(TAG, "confirm UI launched");
                }
            } catch (Exception e) {
                Log.e(TAG, "launch confirm UI failed", e);
            }
        }

        try {
            JSONObject json = new JSONObject();
            json.put("status", status);
            json.put("statusMessage", message == null ? "" : message);
            json.put("legacyStatus", legacy);
            json.put("packageName", packageName == null ? "" : packageName);
            File out = new File(context.getFilesDir(), RESULT_FILE);
            try (FileOutputStream fos = new FileOutputStream(out)) {
                fos.write(json.toString().getBytes("UTF-8"));
            }
            Log.i(TAG, "result written: " + json);
        } catch (Exception e) {
            Log.e(TAG, "write result failed", e);
        }
    }

    static class BundleDumper {
        static void dump(String tag, Intent intent) {
            try {
                android.os.Bundle ex = intent.getExtras();
                if (ex == null) {
                    Log.i(tag, "no extras, action=" + intent.getAction());
                    return;
                }
                StringBuilder sb = new StringBuilder("extras: ");
                for (String key : ex.keySet()) {
                    sb.append(key).append('=').append(ex.get(key)).append(" | ");
                }
                Log.i(tag, sb.toString());
            } catch (Exception e) {
                Log.e(tag, "dump failed", e);
            }
        }
    }
}
