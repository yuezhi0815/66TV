#!/usr/bin/env bash
# 66TV APK 打包脚本
# 用法: scripts/build_apk.sh [release|debug] [nots]   （默认 release；nots=无时间戳正式包）
#
# 产物命名约定（用户 2026-12-03 定）:
#   66TV_<versionCode>_<release|debug>.apk（只出一个 arm32+arm64 通用包，不分 ABI）
# 时间戳：默认注入 BUILD_TAG（状态栏左上角显示）；带 nots 则不注入、状态栏不显示。
#
# 签名环境变量：优先从环境读取，否则 source 同目录 keystore.env（gitignore，
# 勿入库）。flutter 构建会把产物复制成 app-*.apk，构建完在此统一改名。
set -euo pipefail
cd "$(dirname "$0")/.."

MODE="${1:-release}"
# 交互 shell 外（cron/精简 PATH）可能找不到 flutter，兜底加上 SDK 路径。
command -v flutter >/dev/null 2>&1 || export PATH="$PATH:/opt/flutter/bin"
case "$MODE" in
  release|debug) ;;
  *) echo "用法: $0 [release|debug]" >&2; exit 2 ;;
esac

ENV_FILE="$(dirname "$0")/keystore.env"
if [ -f "$ENV_FILE" ]; then
  set -a; source "$ENV_FILE"; set +a
fi
: "${KEYSTORE_FILE:?need KEYSTORE_FILE (env or scripts/keystore.env)}"
: "${KEYSTORE_PASSWORD:?need KEYSTORE_PASSWORD}"
: "${KEY_ALIAS:?need KEY_ALIAS}"
: "${KEY_PASSWORD:?need KEY_PASSWORD}"
export FLAUNCHER_KEYSTORE_PASSWORD="${FLAUNCHER_KEYSTORE_PASSWORD:-$KEYSTORE_PASSWORD}"
export FLAUNCHER_SIGNING_KEY_PASSWORD="${FLAUNCHER_SIGNING_KEY_PASSWORD:-$KEY_PASSWORD}"
export FLAUNCHER_SIGNING_KEY_ALIAS="${FLAUNCHER_SIGNING_KEY_ALIAS:-$KEY_ALIAS}"

NOTS="${2:-}"

DART_DEFINES=()
# 默认注入构建时间戳（状态栏左上角显示）；nots = 正式出包，不带时间戳。
if [ "$NOTS" != "nots" ]; then
  DART_DEFINES+=("--dart-define=BUILD_TAG=$(date +%m%d-%H%M)")
fi
flutter build apk "--$MODE" "${DART_DEFINES[@]}"

CODE=$(grep -E '^\s*versionCode\s+[0-9]+' android/app/build.gradle | grep -oE '[0-9]+' | head -1)
OUT="build/app/outputs/flutter-apk"
shopt -s nullglob
renamed=()
for f in "$OUT"/app*.apk; do
  base=$(basename "$f" .apk)
  rest=${base#app}
  rest=${rest#-}
  case "$rest" in
    *"-$MODE") abi=${rest%-"$MODE"} ;;
    "$MODE")   abi="" ;;
    *)         continue ;;
  esac
  new="66TV_${CODE}_${MODE}"
  [ -n "$abi" ] && new="${new}_${abi}"
  rm -f "$OUT/${new}.apk"
  mv "$f" "$OUT/${new}.apk"
  renamed+=("$new.apk")
done
[ "${#renamed[@]}" -gt 0 ] || { echo "未找到 app*.apk 产物" >&2; exit 1; }
printf '产物:\n'; ls -la "$OUT"/66TV_*.apk
