#!/usr/bin/env python3
"""生成 66TV 更新检查用的 version.json（gitee raw 静态文件，零 API 限流）。

用法：
  python3 scripts/update_version_json.py 11 \
      --name 66TV_11.apk \
      --notes "- 新功能 A\n- 修复 B"

参数：
  tag          发行标签（约定 = 目标 versionCode，纯整数）
  --code       versionCode，默认取 tag 的数字部分
  --name       versionName/发行名，默认 66TV_<tag>.apk
  --apk        APK 文件名，默认 66TV_<tag>_release.apk
  --notes      更新说明，支持 \n 换行
  --out        输出路径，默认仓库根 version.json
"""
import argparse
import json
import os
import re

REPO = "shelltv/66TV"
RAW_BASE = f"https://gitee.com/{REPO}/releases/download"


def main():
    p = argparse.ArgumentParser()
    p.add_argument("tag", help="发行标签（= 目标 versionCode，纯整数）")
    p.add_argument("--code", type=int, default=None)
    p.add_argument("--name", default=None)
    p.add_argument("--apk", default=None)
    p.add_argument("--notes", default="")
    p.add_argument("--out", default=None)
    args = p.parse_args()

    m = re.search(r"\d+", args.tag)
    code = args.code if args.code is not None else (int(m.group()) if m else 0)
    name = args.name or f"66TV_{args.tag}.apk"
    apk = args.apk or f"66TV_{args.tag}_release.apk"
    url = f"{RAW_BASE}/{args.tag}/{apk}"
    notes = args.notes.replace("\\n", "\n")

    data = {
        "tag": args.tag,
        "versionName": name,
        "versionCode": code,
        "notes": notes,
        "url": url,
    }

    here = os.path.dirname(os.path.abspath(__file__))
    out = args.out or os.path.join(here, "..", "version.json")
    with open(out, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")

    print(f"已写入 {os.path.abspath(out)}")
    print(json.dumps(data, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
