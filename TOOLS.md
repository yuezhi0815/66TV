
## APK 打包（用户约定 2026-12-03）

- 一律 `scripts/build_apk.sh release`（mbox 只用 release；debug 仅排查时临时用）。签名环境变量在 `scripts/keystore.env`（gitignored，勿入库）。
- 产物命名：`66TV_<versionCode>_<release|debug>.apk`（ABI 分包带 `_<abi>` 后缀），位于 `build/app/outputs/flutter-apk/`。
- 版本号/版本名：`android/app/build.gradle` 里固定 `versionCode`/`versionName`（当前 10 / "1.0"），升版改这两行；`pubspec.yaml` 的 version 保持合法 semver（1.0.0+10）。
- 降级安装：`adb install -r -d`（versionCode 回退时必需，如 8114→10）。
- 升级自检：启动时查 gitee releases 最新发行版。**发布约定：release 的 tag = 新包的 versionCode（整数）**；整数 tag 跟本机 versionCode 比，带小数 tag（如 "1.1"）回退跟 versionName 比。tag ≤ 当前 versionCode 不弹窗。版本概要取 release body 展示在弹窗里。
- 产物形态（用户 2026-12-03 定稿）：只出一个 **arm32+arm64 通用包**（`66TV_<code>_release.apk`），不再按 ABI 分包。splits 已在 build.gradle 关掉（enable false）。
- 时间戳：构建一律带 BUILD_TAG（状态栏左上角显示构建时间；用户 2026-12-03 明确更新包也要带）；仅用户特别要求无时间戳时才用 `./scripts/build_apk.sh release nots`。
