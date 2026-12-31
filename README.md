# 幻域星靈錄：科芬協議

瀏覽器版角色養成與回合制戰鬥遊戲。

- 線上遊戲：https://4d-a11y.github.io/anime-clicker/
- GitHub：https://github.com/4d-a11y/anime-clicker

## 專案結構

- `index.html`：目前遊戲主程式（原生 HTML/CSS/JavaScript）。
- `data.json`：角色基本資料、語音文字與故事內容。
- `images/characters/`：角色 WebP 立繪與卡片縮圖。
- `animations/`：角色動畫製作規格、蒼翼弓使 Spine rig blueprint 與資產驗證規則。
- `scripts/validate-spine-assets.mjs`：Spine 匯出資產驗證。
- `scripts/test-spine-assets.mjs`：Spine 資產驗證器測試。
- `backend-config.js`：可選 Supabase 公開客戶端設定（預設空白）。
- `BACKEND_SETUP.md`：排行榜後端設定與安全注意事項。
- `animations/browser-rigging-editor-evaluation.md`：瀏覽器骨骼動畫工具評估與 Rive/Spine 相容性限制。

## 本機執行

可使用 Python 啟動靜態伺服器：

```bash
python3 -m http.server 4173
```

再開啟 http://localhost:4173/ 。請使用 HTTP 伺服器，不要直接以 file:// 開啟，因為角色資料透過 fetch 載入。

## 目前功能

- 15 名角色、六種元素與角色故事/語音文字。
- 30 把武器：14 把三星武器加入常駐祈願、8 把四星與 8 把五星武器可由兌換所取得；含裝備、升級、精煉與圖鑑。
- 四人編隊、普攻/戰技/終結技/防禦、SP、能量、弱點與韌性擊破。
- 主線關卡、深淵、祈願、角色養成、武器、每日任務與本機存檔。
- 手機版版面、匯入/匯出備份與瀏覽器自動化 Smoke Test。
- 戰鬥角色動態目前使用 CSS 立繪動畫；已建立 Spine adapter 接口與蒼翼弓使製作規格。

## 角色動畫製作狀態

目前沒有可用的 Colab/ComfyUI 長駐網頁環境。蒼翼弓使仍在 Spine 分件素材交付前置階段；Rive 僅列為瀏覽器骨骼編輯器候選，尚未完成技術驗證或切換遊戲 runtime。詳見 `animations/browser-rigging-editor-evaluation.md`。

## 尚未完成的整合

- 雲端排行榜需要建立 Supabase 專案、資料表與安全 RLS/Edge Function 政策；目前預設只顯示真實本機紀錄。
- 雲端帳號與跨裝置存檔尚未實作；localStorage 與本機匯入/匯出仍是正式存檔方式。
- 蒼翼弓使尚無可播放的 Spine JSON/atlas/PNG 匯出資產與正式 runtime bundle；未達 runtime-ready 前會使用 CSS 立繪 fallback。
- 角色目前 15 名，距離原先規劃的 20 名仍差 5 名；新增角色需同步完成美術、資料、技能、語音與故事。武器 30 把目標已達成。
- 自動化瀏覽器測試以 Chromium 為主，尚未等同 iOS Safari/Android 實機驗收。

## 自動測試

GitHub Actions workflow：`.github/workflows/game-smoke-test.yml`。它會執行 Spine 資產驗證器 fixture、角色/戰鬥 source assertions 與 Playwright 瀏覽器 Smoke Test。

Spine 資產交付前請先閱讀 `animations/runtime-adapter-contract.md` 與 `animations/README.md`。