# rime-quick5-assist

小狼毫（Rime Weasel）速成輸入法調校設定 —— 由 **Gemini Neon（流盈）** 協助調校與維護。

## 核心特色

1. **繁體語言模型與連打**（quick5.custom.yaml）
   - 掛載 grammar:/hant（zh-hant-t-essay-bgw），支援整句連打與個人詞頻記憶。
2. **原生聯想詞引擎**（predictor + predict.db）
   - 打完字後自動預測下一個常用字／詞，接近手機 Gboard 與 macOS 速成手感。
3. **聯想窗按鍵體驗修正**（lua/quiet_ctrl.lua）
   - Esc：立即關閉聯想視窗，不會自己重新彈出。
   - BackSpace / Delete：立即關閉聯想視窗並直接刪字，不吃按鍵。
   - Ctrl / Alt：按快捷鍵時自動暫停聯想，避免複製貼上時彈窗干擾；開始輸入英文字母後自動恢復。
4. **輕量級個人聯想自動學習**（lua/user_predict.lua）
   - 僅在純聯想窗彈出時生效，完全不干涉正常打字排序。
   - 自動記錄常用接續詞到 user_predict.txt，下次打出相同詞時將最常用的前 3 個接續詞排在最前（標記 ★）。

---

## 安裝與配置步驟（Windows 小狼毫）

### 前置需求
- 已安裝 **小狼毫（Weasel）** 並已具備 quick5（速成）方案。
- Rime 使用者目錄內需有繁體文法檔（zh-hant-t-essay-bgw.gram）與聯想資料庫（predict.db）。

### 1. 下載並放置檔案
1. 打開小狼毫使用者資料夾（預設路徑：%APPDATA%\Rime，即 C:\Users\<你的使用者名稱>\AppData\Roaming\Rime）。
2. 將本倉庫的檔案放到對應位置：
   - quick5.custom.yaml → 放到 %APPDATA%\Rime\quick5.custom.yaml
   - lua/quiet_ctrl.lua → 放到 %APPDATA%\Rime\lua\quiet_ctrl.lua
   - lua/user_predict.lua → 放到 %APPDATA%\Rime\lua\user_predict.lua

### 2. 重新部署
- 在 Windows 右下角系統匣的小狼毫圖示上按右鍵 → 點選 **「重新部署」**，等待幾秒鐘即可生效。

---

## 使用方式

- **正常打字與聯想**：切換至「速成」輸入法，打出一個字或詞上屏後，候選框會自動跳出下一個聯想字／詞，可直接按數字鍵或空白鍵連選。
- **關閉聯想視窗**：不需要聯想時，按 Esc 即可立刻關閉；若要刪字，直接按 BackSpace 就會關窗並同時刪字。
- **暫時開關聯想功能**：按 F4 叫出方案選單，即可切換「聯想開／聯想關」。
- **管理個人學習詞庫**：個人常用詞對會自動儲存在 %APPDATA%\Rime\user_predict.txt（純文字格式），隨時可用記事本開啟修改或刪除不需要的紀錄。