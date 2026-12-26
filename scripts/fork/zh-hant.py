#!/usr/bin/env python3
"""Regenerate Resources/zh-Hant.lproj from zh-Hans with OpenCC plus Taiwan wording fixes.

Run after syncing upstream. Edit TERMS instead of the generated files.
"""
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
SOURCE = ROOT / "Resources" / "zh-Hans.lproj"
TARGET = ROOT / "Resources" / "zh-Hant.lproj"
FILES = ["Localizable.strings", "InfoPlist.strings", "VirtualMicrophoneSetup.md"]

# Applied in order to the OpenCC s2twp output.
TERMS = [
    ("輔助功能（新名稱：裝置控制和資料訪問）", "輔助使用（新名稱：裝置控制與資料存取）"),
    ("裝置控制和資料訪問", "裝置控制與資料存取"),
    ("輔助功能", "輔助使用"),
    ("隱私與安全性", "隱私權與安全性"),
    ("聚焦搜尋", "Spotlight"),
    ("訪達", "Finder"),
    ("許可權", "權限"),
    ("無障礙", "輔助使用"),
    ("全域性", "全域"),
    ("語音識別", "語音辨識"),
    ("識別", "辨識"),
    ("文本", "文字"),
    ("配置", "設定"),
    ("訪問官網", "造訪官網"),
    ("訪問", "存取"),
    ("已通過藍牙", "已透過藍牙"),
    ("= \"應用\";", "= \"套用\";"),
    ("選單欄", "選單列"),
    ("遠端適配", "遠端支援"),
    ("適配", "支援"),
    ("響應", "回應"),
    ("檢測", "偵測"),
    ("當前", "目前"),
    ("日誌", "紀錄"),
    ("查詢遙控器", "搜尋遙控器"),
    ("超時", "逾時"),
    ("重啟", "重新啟動"),
    ("斷開", "中斷"),
    ("自定義", "自訂"),
    ("反饋", "回饋"),
    ("退出應用", "結束應用"),
    ("應用協議", "應用通訊協定"),
    ("粘貼", "貼上"),
]


def opencc(path: pathlib.Path) -> str:
    return subprocess.run(
        ["opencc", "-c", "s2twp.json", "-i", str(path)],
        check=True, capture_output=True, text=True, encoding="utf-8",
    ).stdout


def convert(text: str) -> str:
    for old, new in TERMS:
        text = text.replace(old, new)
    # "通过" means "via" unless it reports a passed check.
    text = re.sub(r'(?<![已未試證測])通過(?![後"；，。]|語音測試後)', "透過", text)
    # "应用" means an app here (the verb "apply" is handled in TERMS).
    text = re.sub(r"應用(?!程式)", "App", text)
    # Keep a half-width space between Chinese text and "App".
    text = re.sub(r"(?<=[\u4e00-\u9fff])App", " App", text)
    return re.sub(r"App(?=[\u4e00-\u9fff])", "App ", text)


def main() -> None:
    if not shutil.which("opencc"):
        sys.exit("opencc is required: brew install opencc")
    TARGET.mkdir(parents=True, exist_ok=True)
    for name in FILES:
        (TARGET / name).write_text(convert(opencc(SOURCE / name)), encoding="utf-8")
    # Menu bar icon style names live outside the lproj folders.
    for path in (ROOT / "Resources" / "MenuBarIcons").glob("*.chs.txt"):
        target = path.with_name(path.name.replace(".chs.", ".cht."))
        target.write_text(convert(opencc(path)), encoding="utf-8")


if __name__ == "__main__":
    main()
