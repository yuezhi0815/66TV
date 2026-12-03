<div align="center">

![66TV](docs/images/banner.png)

一款免费、无广告、注重隐私的 Android TV 桌面（Launcher）

基于 [LTvLauncher](https://github.com/leanbitlab-org/LtvLauncher) 深度定制，专注于影视观看场景的电视桌面体验。

[Screenshots](#-截图) • [特色功能](#-66tv-的特色) • [使用指南](#-使用指南)

</div>

---

## 🧬 66TV 与 LTvLauncher 的关系

三者的继承关系如下：

```
FLauncher（原版，etienn01）
    └── LTvLauncher（LeanBitLab 维护的增强分支）
            └── 66TV（本项目：面向影视观看场景的定制版）
```

- **FLauncher** 是最早的开源 Android TV 桌面，提供了基础的电视桌面能力。
- **LTvLauncher** 在 FLauncher 基础上大幅增强：继续观看聚合、状态栏与天气集成、全局通知浮层、主题引擎、OLED 屏保、输入源切换等。
- **66TV** 是在 LTvLauncher 之上的二次定制分支，继承了 LTvLauncher 的全部能力的基础上，增加如下功能：
  - **整合了ShellTV**：增加热播推荐，并整合ShellTV的视频播放能力，可以直接跳转点播或直播；
  - **增加首页概念**：将桌面分为首页和应用页；
  - **更完善的壁纸系统**：首页壁纸轮转（可接入远程图片池），并可在系统屏保期间保持轮转以驱动屏保换图；
  - **应用安装功能**：集成应用安装功能。

因此可以简单理解为：**66TV = LTvLauncher（= FLauncher 增强版）+ 影视观看场景定制**。感谢上游 [LeanBitLab](https://github.com/leanbitlab-org) 与 [FLauncher](https://github.com/osrosal/flauncher) 的开源工作。

---

## 📸 截图

<table>
  <tr>
    <td align="center"><b>主界面</b></td>
    <td align="center"><b>影视详情</b></td>
    <td align="center"><b>应用分类</b></td>
    <td align="center"><b>应用安装</b></td>
  </tr>
  <tr>
    <td><img src="docs/images/screenshot_1.png" width="180" alt="Home Screen"/></td>
    <td><img src="docs/images/screenshot_2.png" width="180" alt="Movie Detail"/></td>
    <td><img src="docs/images/screenshot_3.png" width="180" alt="App Categories"/></td>
    <td><img src="docs/images/screenshot_4.png" width="180" alt="Install App"/></td>
  </tr>
</table>

---


## 📥 使用指南

### 安装

66TV 与 LTvLauncher 一样基于 Flutter 构建，提供 universal / arm64-v8a / armeabi-v7a 三种包：

| 文件 | 适用设备 | 架构 |
|:---|:---|:---|
| `universal-release.apk` | 任意 Android TV / Fire TV 设备（推荐） | Universal |
| `arm64-v8a-release.apk` | Chromecast with Google TV、Nvidia Shield、新款智能电视 | 64 位 ARM |
| `armeabi-v7a-release.apk` | Fire TV Stick（Lite/4K/4K Max）、老款电视与盒子 | 32 位 ARM |

请到 [Releases](../../releases) 页面下载最新版本。

### 设为默认桌面

#### 方法一：系统设置（推荐）

1. 打开 **设置 → 无障碍（辅助功能）**；
2. 选择「设为默认桌面 / 主屏幕应用」，将桌面切换为 **66TV**。

> [!NOTE]
> **Google TV** 设备的原生桌面（`com.google.android.apps.tv.launcherx`）以优先级 2 注册了 HOME intent，会覆盖第三方桌面选择。如果按 Home 键仍回到原桌面，请使用方法二。

#### 方法二：Home 键修复（Google TV / Fire TV）

1. 打开 66TV 的 **设置 → 无障碍**；
2. 选择 **Home 键修复（Google TV）**；
3. 在系统无障碍服务列表中开启 66TV 的服务。

启用后，Home 键按下时会自动拦截并回到 66TV 主界面。

#### 方法三：按键重映射（Key Mapper）

1. 安装 [Key Mapper](https://github.com/keymapperorg/KeyMapper)；
2. 为遥控器的 **Home 键** 创建触发条件；
3. 将动作绑定到「启动 66TV」。

#### 方法四：ADB 禁用原生桌面（进阶）

> [!WARNING]
> 禁用系统组件存在风险，操作前请确保电视已开启 ADB 调试。

```shell
adb connect <tv-ip-address>

# 禁用 Google TV 原生桌面
adb shell pm disable-user --user 0 com.google.android.apps.tv.launcherx
# 防止设置向导自动重新启用
adb shell pm disable-user --user 0 com.google.android.tungsten.setupwraith
```

如需恢复：

```shell
adb shell pm enable com.google.android.apps.tv.launcherx
adb shell pm enable com.google.android.tungsten.setupwraith
```

### 日常使用建议

- **壁纸**：在「设置 → 壁纸」中选择本地图片或配置远程图片池，开启轮转后首页与屏保都会自动换图。
- **分类整理**：长按/进入设置中的「应用」分类，可重命名、隐藏、排序，按网格或横排布局展示。
- **备份**：重要配置（分类、壁纸、主题等）建议定期在设置中导出备份。

---

## 🙏 致谢

- [FLauncher](https://github.com/osrosal/flauncher) — 原始项目
- [LTvLauncher](https://github.com/leanbitlab-org/LtvLauncher) — 直接上游
- [Flutter](https://flutter.dev) / [Drift](https://drift.simonbinder.eu/) 等优秀的开源生态

## 📄 License

本项目沿用上游的 [GPL v3](LICENSE) 开源协议。
