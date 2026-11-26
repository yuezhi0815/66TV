package com.leanbitlab.ltvL;

import android.accessibilityservice.AccessibilityService;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Handler;
import android.os.Looper;
import android.view.KeyEvent;
import android.view.accessibility.AccessibilityEvent;
import android.view.accessibility.AccessibilityNodeInfo;

/**
 * 2026-11-19 用户要求（方案2）：直达 intent 优先（原生 ROM 一步直达）；
 * 在 mbox/db 这类无直达入口的 ROM 上，落地 系统设置→应用 页（AppsActivity）
 * 的同时打标记（notif_access_nav/pending），由本服务沿
 * 特殊应用权限 → 通知使用权 自动走进目标页，到达即停，开关由用户手动拨。
 * 链路匹配文字配中英文双份别名；行文本精确匹配，防止误点包含同词的其它行。
 * 未授权无障碍时本服务不运行，用户停在应用页，手动按 2 下即可（非回归）。
 * 2026-11-19 修复：fragment 切换只发 CONTENT_CHANGED 且列表异步加载，事件驱动一步
 * 后常常静默卡死；改为事件唤醒 + Handler 每 1.2s 轮询（仅操作 tv.settings 窗口）。
 * 安全约束：仅消费自家标记内的 20 秒窗口、最多 6 步、步间最小间隔 900ms，
 * 到达目标页或超时即清除标记；绝不点击「通知使用权」以外的开关项。
 */
public class LauncherAccessibilityService extends AccessibilityService {
    private static final String PREFS = "notif_access_nav";
    private static final long TIMEOUT_MS = 20000;
    private static final int MAX_STEPS = 6;
    private static final long MIN_STEP_INTERVAL_MS = 900;

    private long mLastActionAt = 0;
    private final Handler mHandler = new Handler(Looper.getMainLooper());
    private final Runnable mNavTask = new Runnable() {
        @Override
        public void run() {
            tryStep();
        }
    };

    @Override
    public void onAccessibilityEvent(AccessibilityEvent event) {
        int type = event.getEventType();
        if (type != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED
                && type != AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED) {
            return;
        }
        if (event.getPackageName() == null
                || !event.getPackageName().toString().startsWith("com.android.tv.settings")) {
            return;
        }
        SharedPreferences sp = getSharedPreferences(PREFS, MODE_PRIVATE);
        if (!sp.getBoolean("pending", false)) {
            return;
        }
        // 事件只负责唤醒；实际步骤由 mNavTask 每 ~1.2s 轮询执行（见 tryStep）。
        mHandler.removeCallbacks(mNavTask);
        mHandler.postDelayed(mNavTask, 300);
    }

    private void tryStep() {
        SharedPreferences sp = getSharedPreferences(PREFS, MODE_PRIVATE);
        if (!sp.getBoolean("pending", false)) {
            return;
        }
        long now = System.currentTimeMillis();
        if (now - sp.getLong("ts", 0) > TIMEOUT_MS) {
            clear(sp);
            return;
        }
        int steps = sp.getInt("steps", 0);
        if (steps >= MAX_STEPS) {
            clear(sp);
            return;
        }
        AccessibilityNodeInfo root = getRootInActiveWindow();
        // 只允许操作系统设置窗口，防止轮询期间误点 launcher 里的同名项。
        if (root == null
                || root.getPackageName() == null
                || !root.getPackageName().toString().startsWith("com.android.tv.settings")) {
            scheduleRetry();
            return;
        }
        // 2026-11-19 终点=通知使用权页本身（标题「通知使用权」+ 本应用行「66TV」），
        // 到达即停，开关由用户手动拨。双文本判定防止把 特殊应用权限页 上的
        // 「通知使用权」行误判为已到达。
        if (hasAnyTextNode(root, PAGE_TITLE_ALIASES) && hasTextNode(root, "66TV")) {
            clear(sp); // 已到达通知使用权页,开关由用户手动操作
            return;
        }
        if (now - mLastActionAt >= MIN_STEP_INTERVAL_MS && steps < CHAIN.length) {
            // 2026-11-19 步进式固定链路：每步只认本步目标（多语言别名），点击成功才进位；
            // 步内节点缺席则下轮重试（页面异步加载会自愈），天然防跨页误点。
            for (String alias : CHAIN[steps]) {
                if (clickNode(root, alias)) {
                    mLastActionAt = now;
                    sp.edit().putInt("steps", steps + 1).apply();
                    break;
                }
            }
        }
        scheduleRetry();
    }

    /** 终点页标题别名（中/英文 tv.settings 字符串）。 */
    private static final String[] PAGE_TITLE_ALIASES = {"通知使用权", "Notification access"};

    /**
     * 自动导航固定链路（步内为中/英文别名，点击成功才进位）。
     * 起点=系统设置→应用 页（AppsActivity），故首步直接点 特殊应用权限 行。
     */
    private static final String[][] CHAIN = {
            {"特殊应用权限", "Special app access", "Special access"},
            {"通知使用权", "Notification access"},
    };

    private void scheduleRetry() {
        mHandler.removeCallbacks(mNavTask);
        mHandler.postDelayed(mNavTask, 1200);
    }

    private boolean hasTextNode(AccessibilityNodeInfo root, String text) {
        for (AccessibilityNodeInfo node : root.findAccessibilityNodeInfosByText(text)) {
            if (node == null) continue;
            CharSequence t = node.getText();
            if (t != null && t.toString().trim().equals(text)) {
                return true;
            }
        }
        return false;
    }

    /** 任一代名精确匹配即视为命中。 */
    private boolean hasAnyTextNode(AccessibilityNodeInfo root, String[] aliases) {
        for (String alias : aliases) {
            if (hasTextNode(root, alias)) {
                return true;
            }
        }
        return false;
    }

    private boolean clickNode(AccessibilityNodeInfo root, String text) {
        for (AccessibilityNodeInfo node : root.findAccessibilityNodeInfosByText(text)) {
            if (node == null) continue;
            // 精确匹配叶子文本，防止误点包含该词的其它分组标题
            CharSequence t = node.getText();
            if (t == null || !t.toString().trim().equals(text)) {
                continue;
            }
            AccessibilityNodeInfo actionNode = node;
            while (actionNode != null && !actionNode.isClickable()) {
                actionNode = actionNode.getParent();
            }
            if (actionNode != null && actionNode.performAction(AccessibilityNodeInfo.ACTION_CLICK)) {
                return true;
            }
        }
        return false;
    }

    private void clear(SharedPreferences sp) {
        mHandler.removeCallbacks(mNavTask);
        sp.edit().putBoolean("pending", false).putInt("steps", 0).apply();
    }

    @Override
    public void onInterrupt() {
        // Not used
    }

    @Override
    protected boolean onKeyEvent(KeyEvent event) {
        if (event.getKeyCode() == KeyEvent.KEYCODE_HOME) {
            if (event.getAction() == KeyEvent.ACTION_DOWN) {
                Intent intent = new Intent(this, MainActivity.class);
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
                startActivity(intent);
            }
            return true; // Consume Home key event
        }
        return super.onKeyEvent(event);
    }
}
