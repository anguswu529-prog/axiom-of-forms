# 文境・方圓（AXIOM OF FORMS）

東方粉彩 2.5D 開放庭院幾何空間解謎冒險。全作無須額外素材，以 Godot 4.7.2 程式繪圖、著色器與五聲音階即時合成聲景打造。

---

## 立即下載試玩（Windows 免安裝單檔 Demo）

前往最新發布頁下載即可遊玩，無需安裝 Godot 或任何執行環境：

- **發布下載頁**：https://github.com/anguswu529-prog/axiom-of-forms/releases/latest
- **單檔直開版**：下載 `AxiomOfForms.exe`，雙擊即可開始遊玩。
- **輕量壓縮版**：下載 `AxiomOfForms-v1.8.0-Win64.zip`，解壓縮後雙擊 `AxiomOfForms.exe` 即可遊玩。

> 提醒：因本試玩版為個人獨立作品未購置商業程式碼簽章憑證，首次開啟時 Windows Defender SmartScreen 可能會跳出藍色「Windows 已保護您的電腦」提示，點選 **「其他資訊」→「仍要執行」** 即可正常進入遊戲。存檔會自動保存在本機使用者目錄，不需管理者權限。

---

## 畫面預覽

| 第壹章・《無規矩，不成方圓》 | 第捌章・《一分為二，合二為一》 | 終局・雲頂飛簷重閣 |
| :---: | :---: | :---: |
| ![第壹章](docs/screenshots/ch1_fangyuan.png) | ![第捌章](docs/screenshots/ch8_split_unite.png) | ![雲頂重閣](docs/screenshots/summit_pavilion.png) |

---

## 完整開放內容（v1.8.0 Demo）

1. **主線十境無縫連通**：十道源自古典哲思的獨立空間法則，並內建雙面代價機制（實石執器、鏡阻墨柱、曜光浮橋、實石立樁、零重疊潮汐、禁攜鼎合一、阻星石屏與星樞光閘等），以及 10 處隱藏「失落殘頁墨碑」裏謎題。
2. **裏十境・宗師試煉**：可於主選單「選擇章節 → 裏十境・宗師試煉」直接進入 10 道高難度進階挑戰關卡。
3. **文境造景・Axiom Forge 工坊**：內建關卡編輯器，支援十種法則自由造景、作者通關驗證、一鍵匯出圖片卷軸卡與 `AXF1:` 分享碼互換關卡。

---

## 操作方式（支援鍵盤與手把）

| 功能 | 鍵盤操作 | 手把操作 |
| :--- | :--- | :--- |
| 360 度連續移動 | `W A S D` 或 `方向鍵` | 左搖桿 / 十字鍵 |
| 執起／安放器物（或設陽環） | `Space` 或 `E` | `A` |
| 切換空間法則（旋轉／切鏡／翻轉／分影／投月環） | `Q` | `X` / `RB` |
| 退墨悔步（支援最多 500 步，長按連續倒帶） | `Z` 或 `Backspace` | `B` |
| 續墨重做 | `Y` / `Ctrl+Y` / `Ctrl+Shift+Z` | — |
| 題意三階點撥（方向微提示 → 關鍵機制 → 完整思路） | `H` | `Y` |
| 俯瞰全局視角 | `Tab` | `LB` |
| 重置本境 | `R` | `Back` |
| 暫停與選單 | `Esc` | `Start` |

---

## 從原始碼啟動（開發者）

- 引擎版本：**Godot 4.7.2 (GL Compatibility)**
- 開啟 `project.godot` 即可執行；無頭全二十關自動化模擬回歸測試指令：

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/test_continuous_sim.gd
```

## 授權與致謝

- 內嵌備援字型 `assets/fonts/YujiSyuku-Regular.ttf` 採用 **SIL Open Font License 1.1**（詳見 `assets/fonts/OFL_YujiSyuku.txt`）。
