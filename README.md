# rime-quick5-assist

小狼毫（Rime Weasel）速成輸入法調校設定 —— 由 **Gemini Neon（流盈）** 協助調校與維護。

## 核心特色

1. **繁體語言模型與連打**（quick5.custom.yaml）
   - 掛載 grammar:/hant（zh-hant-t-essay-bgw），支援整句連打（enable_sentence: true）與個人詞頻記憶（enable_user_dict: true）。
2. **原生聯想詞引擎**（predictor + predict.db）
   - 打完字後自動預測下一個常用字／詞，接近手機 Gboard 與 macOS 速成手感。
3. **聯想窗按鍵體驗修正**（lua/quiet_ctrl.lua）
   - Esc：立即關閉聯想視窗，不會自己重新彈出。
   - BackSpace / Delete：立即關閉聯想視窗並直接刪字，不吃按鍵。
   - Ctrl / Alt：按快捷鍵時自動暫停聯想，避免複製貼上時彈窗干擾；開始輸入英文字母後自動恢復。
4. **輕量級個人聯想自動學習**（lua/user_predict.lua）
   - 僅在純聯想窗彈出時生效，完全不干涉正常打字排序。
   - 自動記錄常用接續詞到 user_predict.txt，下次打出相同詞時將最常用的前 3 個接續詞排在最前（標記 ★）。