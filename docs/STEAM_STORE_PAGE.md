# 《文境・方圓》（AXIOM OF FORMS）Steam ＆ itch.io 商業發行文案與上架手冊

## 1. Steam 商店短簡介（Short Description，限 300 字元內）

### 繁體中文（zh-TW）
《文境・方圓》是一款東方粉彩幾何空間解謎遊戲。從成語典故化出十道空間法則——規矩成地、坐井觀天、鏡花水月、有無相生、一葉障目、咫尺天涯。含無縫連境主線五十境、宗師試煉二十選與雙法自造工坊（共 70 關），零過場白幕直登雲頂。

### English (en)
AXIOM OF FORMS is an Eastern pastel spatial puzzle adventure where classical proverbs become physical laws of geometry. Bend reflections, carve shadows, invert solids and voids, and fold starlight across 50 seamless realms, 20 Master Trials (70 levels), and a dual-law Axiom Forge level editor.

### 日本語 (ja)
『文境・方円』は、東洋パステル調の庭園で古典の言葉が「空間法則」へと具現化する幾何パズルゲーム。鏡面反射、陰陽反転、潮汐、星環転移など十の法則を操り、シームレスに繋がる本編五十境・宗師試練二十選（全70境）・二法対応の文境工房を踏破しよう。

### 简体中文 (zh-CN)
《文境・方圆》是一款东方粉彩几何空间解谜游戏。由成语典故化出十道空间法则——规矩成地、坐井观天、镜花水月、有无相生、一叶障目、咫尺天涯。包含无缝连境主线五十境、宗师试炼二十选与双法自造工坊（共 70 关）。

---

## 2. Steam 商店核心賣點（About This Game）

- **十道獨創空間幾何法則**：規矩拓界（0°／45° 旋轉）、坐井觀天（視界融壁）、鏡花水月（縱橫倒影成橋）、有無相生（虛實翻轉）、一葉障目（陽橋與葉影雙刃）、曲徑通幽（反弧繞石）、水落石出（潮汐浮筏）、一分為二（雙影連閘）、咫尺天涯（陽月星環折躍）、萬象歸一。
- **無縫連境五十境＋宗師試煉二十選（共 70 關）**：主線五十座空中庭園（全五幕含雙法耦合與太虛乾坤終極境）由 50 座連境雲橋一氣呵成相連，零載入黑幕；每境藏有「失落殘頁」隱藏裏謎題。
- **文境工坊（Axiom Forge）與 Steam 工作坊**：內建可視化庭院編輯器，支援作者自證封印、`AXF1:` 防篡改分享短碼、捲軸名片匯出與 Steam 工作坊一鍵訂閱。
- **友善操作與高幀率**：60 FPS 穩定運行、500 步悔步／重做、三段式無劇透點撥、鍵盤與手把自動切換、四語系即時切換（繁中／EN／日本語／简中）。

---

## 3. 推薦 Steam 標籤（Tags，依演算法權重排序）

1. Puzzle（解謎）
2. Sokoban / Spatial Puzzle（空間解謎）
3. Minimalist（極簡）
4. Relaxing / Cozy（放鬆）
5. Level Editor（關卡編輯器）
6. Indie（獨立）
7. Singleplayer（單人）
8. Stylized / Hand-drawn（風格化）

---

## 4. 30 秒高轉換率預告片分鏡腳本（Steam / itch.io 通用）

- **0:00–0:03（破題鉤子）**：直接切入第壹境「圓規＋45° 斜矩」凌空成橋，無靜態 Logo 開場。
- **0:03–0:10（三法連切）**：第參境「轉鏡倒影成橋」-> 第肆境「陰陽翻轉牆地互換」-> 第伍境「一葉遮日消隱山岩」。
- **0:10–0:18（高階法則）**：第捌境「分身合鳴開閘」-> 第玖境「定陽投月星門折躍」-> 無縫跨過雲橋飛簷。
- **0:18–0:24（文境工坊）**：快速拖曳造景、作者自證、匯出捲軸名片／Steam 工作坊。
- **0:24–0:30（標題收尾）**：書法主標《文境・方圓 AXIOM OF FORMS》＋「免費試玩版現已開放／立即加入願望清單」。

---

## 5. Steamworks 上架與發行檢查表（台灣個人開發者）

1. **帳號與稅務**：繳交 US\$100 Steam Direct 費用 -> 完成身分驗證與 W-8BEN 稅務訪談 -> 綁定本名外幣帳戶。
2. **技術串接**：取得正式 App ID 後，於 `autoload/steam_bridge.gd` 替換 `STEAM_APP_ID`，並將對應 Godot 4.7 之 GodotSteam GDExtension 置入 `addons/godotsteam/`。
3. **雙版本匯出**：
   - 正式版：`Windows Desktop`（輸出 `build/AxiomOfForms.exe`）
   - 免費試玩版：`Windows Desktop (Demo)`（內建 `custom_features="demo"`，鎖定前 4 境並顯示願望清單引導，輸出 `build/AxiomOfForms-Demo.exe`）
4. **授權合規**：發行包隨附 `LICENSE_THIRD_PARTY.txt`（Godot MIT + Yuji Syuku SIL OFL 1.1），遊戲內「偏好設定」底部已標註完整授權聲明。
5. **檔期門禁**：商店頁公開「即將推出」至少 14 天、付費後至少 21 天方能按下發售；發售前報名當季 Steam 新品節衝刺願望清單。
