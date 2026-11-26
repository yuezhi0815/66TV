package com.leanbitlab.ltvL;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import android.util.Log;

/**
 * 安装回调跳板（2026-11-16）
 *
 * session.commit 的 PendingIntent 改指向本 Activity（原方案是广播接收器）。
 * 原因：db（当贝 B3 Pro，Android 9）ROM 有定制广播门，logcat 实证：
 *   D renbo.gu: skip broadcast is: ComponentInfo{.../InstallResultReceiver}
 * 系统发来的 PENDING_USER_ACTION / 结果广播被整体掐掉，确认页永远不弹、
 * 结果永远不回传。而 Activity 形式的 PendingIntent 走 startActivity 路径，
 * 不受该广播门影响。AOSP 文档允许 session 回调用任意 PendingIntent。
 *
 * 本 Activity 透明、立即 finish；处理逻辑与 InstallResultReceiver 共用
 * {@link InstallResultReceiver#handleSessionCallback(Context, Intent)}。
 */
public class InstallTrampolineActivity extends Activity {
    private static final String TAG = "LTV-INSTALL";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        Log.i(TAG, "trampoline onCreate");
        try {
            InstallResultReceiver.handleSessionCallback(getApplicationContext(), getIntent());
        } catch (Exception e) {
            Log.e(TAG, "trampoline handle failed", e);
        } finally {
            finish();
        }
    }
}
