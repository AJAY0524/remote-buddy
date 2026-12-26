# 虛擬麥克風設定說明

## 1. 工作原理與裝置資訊
遙控搭子（Remote Buddy）使用基於 BlackHole v0.7.3 構建的獨立雙聲道虛擬麥克風驅動，裝置名稱為 **Remote Buddy Mic**，UID 為 `BuddyMic2ch_UID`。
- 遙控搭子會將藍牙遙控器傳來的語音固定輸出到 **Remote Buddy Mic**，不提供其他音訊輸出或 BlackHole 回退。
- 該驅動完全獨立，不會替換或影響你電腦上已安裝的 BlackHole 或其他音訊驅動。

## 2. 安裝方法
- 從本專案 GitHub Releases 下載完整安裝包（Apple Silicon 晶片下載 `*_macOS_arm64.pkg`，Intel 晶片下載 `*_macOS_intel.pkg`），一次即可同時安裝 App 與虛擬麥克風驅動，無需單獨安裝驅動。
- **安裝位置**：App 安裝在 `/Applications/Remote Buddy.app`，驅動安裝在 `/Library/Audio/Plug-Ins/HAL/RemoteBuddyMic.driver`。
- **安裝提示**：安裝過程需要管理員授權，並會重新啟動系統音訊服務（Core Audio），期間播放或錄音可能會短暫中斷。首次嚮導會在連線遙控器並測試按鍵後自動偵測驅動與輸出是否就緒；如果未偵測到裝置，請點選“重新整理偵測”或按提示重新啟動 Mac。

## 3. 在語音輸入工具中使用
1. 在微信輸入法、豆包、騰訊Chatterfly、Voice Buddy、網易叭哥說、Typeless 或 macOS 聽寫等輸入工具中，麥克風優先選「自動偵測」或「自動選擇」；沒有自動選項時，選 **Remote Buddy Mic**。然後按首次嚮導設定好語音快捷鍵。
2. 如需調整音量大小，可在“遙控器連線”頁面按遙控器分別調整麥克風增益。
3. 驗證時，請先點選任意可輸入的文字框，再按住語音鍵說話、鬆開結束（或使用已設定的點按切換模式），確認能夠正常辨識並輸入文字。

騰訊Chatterfly 僅整合按住說話、鬆開結束，請開啟其“快捷鍵全域可用”並關閉遙控搭子的點按模式。

## 4. 簽名說明與開源原始碼
目前安裝包（PKG）未經過 Apple 公證（Notarized）且未簽名；App 與驅動使用專案固定的自簽名證書，線上更新包另有本專案 Sparkle 簽名驗證。對應驅動原始碼、補丁和許可說明見：https://github.com/zfdang/remote-buddy/blob/main/docs/source-code.md 。

## 5. 如何解除安裝
如需解除安裝，請下載通用解除安裝包（Uninstaller PKG）並用 macOS“安裝器”開啟。預設會移除 App、虛擬麥克風驅動以及目前使用者的設定、紀錄和快取（你可以在安裝過程中取消勾選刪除個人資料）。解除安裝需要管理員授權並會重新啟動 Core Audio。詳見：https://github.com/zfdang/remote-buddy/blob/main/docs/uninstall.md 。
