package com.leanbitlab.ltvL;

import android.content.Context;
import android.os.Build;
import android.provider.Settings;
import android.util.Base64;

import java.nio.charset.StandardCharsets;

/**
 * 设备标识工具类，后续功能使用。
 */
public class DeviceUtils
{
    /**
     * 生成稳定设备标识：厂商-型号-ANDROID_ID（大写）。
     */
    public static String getDeviceId(Context context)
    {
        String androidId = Settings.Secure.getString(context.getContentResolver(), Settings.Secure.ANDROID_ID);
        return Build.MANUFACTURER.toUpperCase() + "-" + Build.MODEL + "-" + androidId;
    }

    /**
     * URL 安全 Base64 编码（UTF-8，无填充、无换行）。
     */
    public static String encodeBase64(String input)
    {
        byte[] bytes = input.getBytes(StandardCharsets.UTF_8);
        return Base64.encodeToString(bytes, Base64.URL_SAFE | Base64.NO_PADDING | Base64.NO_WRAP);
    }

    private DeviceUtils()
    {
        // 工具类，禁止实例化。
    }
}
