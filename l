<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover" />
  <title>七騎士 Re:BIRTH — 1v1 動態輪換 × IndexedDB 零卡死工坊</title>
  <style>
    :root {
      --bg-deep: #050814;
      --bg-panel: rgba(11, 16, 33, 0.95);
      --gold-1: #fce39a;
      --gold-2: #d49b38;
      --cyan-1: #38bdf8;
      --cyan-2: #7dd3fc;
      --rose-1: #fb7185;
      --emerald-1: #4ade80;
      --purple-1: #c084fc;
      --text-main: #f3f6fc;
      --text-sub: #94a3b8;
      --border-gold: rgba(252, 227, 154, 0.28);
    }

    * {
      box-sizing: border-box;
      -webkit-tap-highlight-color: transparent;
      user-select: none;
      -webkit-user-select: none;
    }

    html, body {
      margin: 0;
      padding: 0;
      width: 100%;
      height: 100dvh;
      overflow: hidden;
      background: radial-gradient(circle at 50% 15%, #162145 0%, #03050c 100%);
      font-family: -apple-system, BlinkMacSystemFont, "PingFang TC", "Microsoft JhengHei", "Noto Sans TC", sans-serif;
      color: var(--text-main);
      touch-action: manipulation;
    }

    #app-shell {
      position: relative;
      width: 100%;
      max-width: 460px;
      height: 100dvh;
      margin: 0 auto;
      background: var(--bg-deep);
      overflow: hidden;
      display: flex;
      flex-direction: column;
      padding-top: env(safe-area-inset-top);
      padding-bottom: env(safe-area-inset-bottom);
    }

    @media (min-width: 520px) and (min-height: 680px) {
      body {
        display: flex;
        align-items: center;
        justify-content: center;
      }
      #app-shell {
        height: min(95dvh, 910px);
        border-radius: 26px;
        border: 1px solid rgba(252, 227, 154, 0.35);
        box-shadow: 0 0 70px rgba(0, 0, 0, 0.95);
        padding-top: 0;
        padding-bottom: 0;
      }
    }

    .glass {
      background: var(--bg-panel);
      backdrop-filter: blur(10px);
      -webkit-backdrop-filter: blur(10px);
      border: 1px solid var(--border-gold);
    }
    .gold-text {
      background: linear-gradient(180deg, #fff8e1 0%, #f5c863 55%, #b87a1d 100%);
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
    }
    .hidden { display: none !important; }
    .checker-bg {
      background-image:
        linear-gradient(45deg, #1e293b 25%, transparent 25%),
        linear-gradient(-45deg, #1e293b 25%, transparent 25%),
        linear-gradient(45deg, transparent 75%, #1e293b 75%),
        linear-gradient(-45deg, transparent 75%, #1e293b 75%);
      background-size: 12px 12px;
      background-position: 0 0, 0 6px, 6px -6px, -6px 0;
      background-color: #0f172a;
    }

    /* Buttons */
    .btn {
      border: none;
      border-radius: 10px;
      font-family: inherit;
      font-weight: 800;
      cursor: pointer;
      transition: transform 0.1s ease, filter 0.15s ease;
      display: inline-flex;
      align-items: center;
      justify-content: center;
      gap: 3px;
    }
    .btn:active { transform: scale(0.94); }
    .btn-gold {
      background: linear-gradient(180deg, #fde047 0%, #f59e0b 100%);
      color: #0f172a;
      box-shadow: 0 2px 10px rgba(245, 158, 11, 0.35);
    }
    .btn-sky {
      background: linear-gradient(180deg, #38bdf8 0%, #0284c7 100%);
      color: #fff;
    }
    .btn-rose {
      background: linear-gradient(180deg, #fb7185 0%, #be123c 100%);
      color: #fff;
    }
    .btn-glass {
      background: rgba(15, 23, 42, 0.92);
      border: 1px solid rgba(252, 227, 154, 0.25);
      color: #e2e8f0;
    }
    .btn-xs { padding: 5px 7px; font-size: 10px; }
    .btn-xxs { padding: 3px 6px; font-size: 9.5px; border-radius: 8px; }
    .btn-active {
      color: var(--gold-1) !important;
      border-color: rgba(252, 227, 154, 0.85) !important;
      background: rgba(250, 204, 21, 0.16) !important;
    }

    /* ================= 1. TOP HUD (58px left safe area) ================= */
    #top-hud {
      flex-shrink: 0;
      z-index: 25;
      padding: 7px 8px 5px 58px;
      background: linear-gradient(to bottom, rgba(4, 7, 16, 0.98) 70%, rgba(5, 8, 20, 0.88) 100%);
      border-bottom: 1px solid rgba(252, 227, 154, 0.18);
      display: flex;
      flex-direction: column;
      gap: 4px;
    }
    .hud-row {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 4px;
    }
    #db-badge {
      font-size: 9px;
      font-weight: 800;
      color: var(--emerald-1);
      background: rgba(74, 222, 128, 0.12);
      border: 1px solid rgba(74, 222, 128, 0.35);
      border-radius: 99px;
      padding: 1px 7px;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }

    /* ================= 2. TURN ORDER TIMELINE ================= */
    #turn-timeline-wrap {
      padding: 4px 8px 5px;
      background: rgba(8, 12, 26, 0.96);
      border-bottom: 1px solid rgba(148, 163, 184, 0.15);
      display: flex;
      align-items: center;
      gap: 5px;
      flex-shrink: 0;
    }
    .timeline-label {
      font-size: 9px;
      font-weight: 900;
      color: var(--gold-1);
      flex-shrink: 0;
      line-height: 1.15;
    }
    #turn-timeline {
      display: flex;
      align-items: center;
      gap: 4px;
      overflow-x: auto;
      scrollbar-width: none;
      flex: 1;
    }
    #turn-timeline::-webkit-scrollbar { display: none; }
    .turn-slot {
      position: relative;
      flex-shrink: 0;
      width: 44px;
      height: 34px;
      border-radius: 9px;
      background: #0f172a;
      border: 1.5px solid #334155;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      overflow: hidden;
    }
    .turn-slot.ally { border-color: var(--cyan-1); }
    .turn-slot.enemy { border-color: var(--rose-1); }
    .turn-slot.now {
      width: 52px;
      border-width: 2px;
      border-color: var(--gold-1);
      box-shadow: 0 0 10px rgba(252, 227, 154, 0.55);
      background: linear-gradient(180deg, rgba(250, 204, 21, 0.22), #0f172a);
    }
    .turn-slot-tag {
      position: absolute;
      top: 0; left: 0; right: 0;
      font-size: 7.5px;
      font-weight: 900;
      text-align: center;
      background: rgba(0, 0, 0, 0.8);
      color: #cbd5e1;
      line-height: 1.25;
    }
    .turn-slot.now .turn-slot-tag {
      background: var(--gold-1);
      color: #0f172a;
    }
    .turn-slot-name {
      margin-top: 9px;
      font-size: 8.5px;
      font-weight: 900;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
      max-width: 48px;
    }

    /* ================= 3. 5-ENEMY MINI ROSTER ================= */
    #enemy-roster {
      display: grid;
      grid-template-columns: repeat(5, 1fr);
      gap: 4px;
      padding: 4px 6px 5px;
      background: rgba(14, 8, 24, 0.94);
      border-bottom: 1px solid rgba(251, 113, 133, 0.24);
      flex-shrink: 0;
    }
    .enemy-mini {
      position: relative;
      border-radius: 9px;
      padding: 3px 4px;
      background: rgba(24, 14, 34, 0.92);
      border: 1px solid rgba(251, 113, 133, 0.3);
      display: flex;
      flex-direction: column;
      gap: 2px;
      cursor: pointer;
      transition: transform 0.1s ease, border-color 0.15s ease;
    }
    .enemy-mini:active { transform: scale(0.95); }
    .enemy-mini.active-enemy {
      border-color: var(--rose-1);
      box-shadow: 0 0 10px rgba(251, 113, 133, 0.65);
      background: linear-gradient(180deg, rgba(159, 18, 57, 0.45), rgba(24, 14, 34, 0.95));
    }
    .enemy-mini.dead { opacity: 0.34; filter: grayscale(1); }
    .mini-hp-track {
      width: 100%;
      height: 4px;
      background: #1e293b;
      border-radius: 4px;
      overflow: hidden;
    }
    .mini-hp-fill { height: 100%; transition: width 0.2s ease; }

    /* ================= 4. CENTRAL 1v1 + AOE STAGE ================= */
    #stage-wrap {
      position: relative;
      flex: 1;
      min-height: 0;
      width: 100%;
      overflow: hidden;
      background: #060914;
    }
    #battle-canvas {
      position: absolute;
      inset: 0;
      width: 100%;
      height: 100%;
      display: block;
      cursor: pointer;
    }

    #tag-banner {
      position: absolute;
      top: 10px;
      left: 50%;
      transform: translateX(-50%) scale(0.85);
      z-index: 30;
      padding: 5px 14px;
      border-radius: 99px;
      background: linear-gradient(90deg, rgba(14, 116, 144, 0.96), rgba(15, 23, 42, 0.96));
      border: 1.5px solid var(--gold-1);
      color: #fff;
      font-size: 11px;
      font-weight: 900;
      white-space: nowrap;
      opacity: 0;
      pointer-events: none;
      transition: opacity 0.18s ease, transform 0.2s cubic-bezier(0.16, 1, 0.3, 1);
      box-shadow: 0 4px 18px rgba(0, 0, 0, 0.7);
    }
    #tag-banner.show {
      opacity: 1;
      transform: translateX(-50%) scale(1);
    }

    /* Slanted Assist / Counter Cut-in Banner */
    #assist-banner {
      position: absolute;
      left: 0; right: 0;
      top: 18%;
      z-index: 36;
      padding: 6px 14px;
      background: linear-gradient(90deg, rgba(2, 132, 199, 0.95) 0%, rgba(15, 23, 42, 0.92) 70%, transparent 100%);
      border-top: 2px solid #7dd3fc;
      border-bottom: 2px solid #7dd3fc;
      color: #fff;
      font-weight: 900;
      font-size: 13px;
      display: flex;
      align-items: center;
      gap: 8px;
      pointer-events: none;
      opacity: 0;
      transform: translateX(-100%) skewY(-4deg);
      transition: transform 0.18s cubic-bezier(0.16, 1, 0.3, 1), opacity 0.15s ease;
    }
    #assist-banner.show {
      opacity: 1;
      transform: translateX(0) skewY(-4deg);
    }

    /* L2 Horizontal Cut-in Banner */
    #l2-banner {
      position: absolute;
      left: 0; right: 0;
      top: 28%;
      z-index: 38;
      padding: 8px 14px;
      background: linear-gradient(90deg, rgba(0, 0, 0, 0.96) 0%, rgba(15, 23, 60, 0.92) 72%, transparent 100%);
      border-top: 2px solid var(--gold-1);
      border-bottom: 2px solid var(--gold-1);
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 10px;
      pointer-events: none;
      opacity: 0;
      transform: translateX(-100%) skewY(-3deg);
      transition: transform 0.22s cubic-bezier(0.16, 1, 0.3, 1), opacity 0.18s ease;
    }
    #l2-banner.show {
      opacity: 1;
      transform: translateX(0) skewY(-3deg);
    }

    /* ================= 5. BOTTOM COMMAND DECK + 5-HERO BENCH ================= */
    #bottom-deck {
      flex-shrink: 0;
      z-index: 25;
      padding: 5px 6px 8px;
      background: linear-gradient(to top, rgba(3, 5, 12, 0.99) 70%, rgba(8, 12, 28, 0.95) 100%);
      border-top: 1px solid rgba(252, 227, 154, 0.25);
      display: flex;
      flex-direction: column;
      gap: 5px;
    }
    .cmd-top-row {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 6px;
    }
    .active-hero-tag {
      font-size: 10.5px;
      font-weight: 900;
      color: var(--cyan-2);
      display: flex;
      align-items: center;
      gap: 4px;
      min-width: 0;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }
    .queue-box {
      display: flex;
      align-items: center;
      gap: 3px;
      padding: 2px 5px;
      border-radius: 9px;
      flex-shrink: 0;
    }
    .q-slot {
      width: 24px;
      height: 22px;
      border-radius: 6px;
      background: #0f172a;
      border: 1px solid #475569;
      color: #64748b;
      font-size: 9px;
      font-weight: 900;
      display: flex;
      align-items: center;
      justify-content: center;
      cursor: pointer;
    }
    .q-slot.filled {
      background: rgba(250, 204, 21, 0.22);
      border-color: var(--gold-1);
      color: #fff;
    }

    #active-cmd-grid {
      display: grid;
      grid-template-columns: 0.88fr 1.15fr 1.25fr;
      gap: 5px;
    }
    .cmd-btn {
      position: relative;
      height: 46px;
      border-radius: 12px;
      border: 1.5px solid #475569;
      background: linear-gradient(180deg, #1e293b 0%, #090d1a 100%);
      color: #fff;
      padding: 3px 6px;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      cursor: pointer;
      overflow: hidden;
    }
    .cmd-btn:active { transform: scale(0.95); }
    .cmd-btn.basic {
      border-color: var(--cyan-1);
      background: linear-gradient(180deg, rgba(14, 116, 144, 0.55) 0%, #082f49 100%);
    }
    .cmd-btn.l2 { border-color: rgba(125, 211, 252, 0.65); }
    .cmd-btn.l3 {
      border-color: rgba(252, 227, 154, 0.8);
      background: linear-gradient(180deg, rgba(180, 83, 9, 0.42) 0%, #1c1008 100%);
      box-shadow: inset 0 0 12px rgba(250, 204, 21, 0.22);
    }
    .cmd-btn.queued {
      border-color: var(--gold-1);
      box-shadow: 0 0 12px rgba(252, 227, 154, 0.85);
    }
    .cmd-btn.on-cd { filter: grayscale(0.8) brightness(0.55); }
    .cmd-cd-mask {
      position: absolute;
      inset: 0;
      background: rgba(0, 0, 0, 0.68);
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 13px;
      font-weight: 900;
      color: #fff;
    }
    .cmd-qbadge {
      position: absolute;
      top: 2px; right: 3px;
      background: #facc15;
      color: #0f172a;
      font-size: 8.5px;
      font-weight: 900;
      padding: 0 4px;
      border-radius: 99px;
    }

    /* 5-Hero Bench Bar */
    #ally-bench {
      display: grid;
      grid-template-columns: repeat(5, 1fr);
      gap: 4px;
    }
    .bench-card {
      position: relative;
      border-radius: 11px;
      padding: 4px 3px;
      background: rgba(15, 23, 42, 0.92);
      border: 1.5px solid #334155;
      display: flex;
      flex-direction: column;
      align-items: center;
      gap: 2px;
      cursor: pointer;
      transition: transform 0.1s ease, border-color 0.15s ease;
    }
    .bench-card:active { transform: scale(0.94); }
    .bench-card.on-stage {
      border-color: var(--gold-1);
      background: linear-gradient(180deg, rgba(250, 204, 21, 0.22), rgba(15, 23, 42, 0.96));
      box-shadow: 0 0 12px rgba(252, 227, 154, 0.45);
    }
    .bench-card.swap-locked { border-color: #475569; opacity: 0.82; }
    .bench-card.dead { opacity: 0.34; filter: grayscale(1); }
    .bench-avatar {
      width: 28px; height: 28px;
      border-radius: 50%;
      border: 1.5px solid #64748b;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 13px;
      overflow: hidden;
      background: #020617;
    }
    .bench-card.on-stage .bench-avatar { border-color: var(--gold-1); }
    .bench-rank {
      position: absolute;
      top: 2px; right: 2px;
      font-size: 7.5px;
      font-weight: 900;
      padding: 0 3px;
      border-radius: 4px;
      background: #1e293b;
      color: var(--cyan-2);
    }
    .bench-card.on-stage .bench-rank {
      background: var(--gold-1);
      color: #0f172a;
    }
    .cd-dots { display: flex; gap: 3px; margin-top: 1px; }
    .cd-dot { width: 6px; height: 6px; border-radius: 50%; background: #334155; }
    .cd-dot.ready-l2 { background: #38bdf8; box-shadow: 0 0 4px #38bdf8; }
    .cd-dot.ready-l3 { background: #facc15; box-shadow: 0 0 4px #facc15; }

    /* ================= ZERO-FREEZE L3 CUT-IN OVERLAY ================= */
    #cutin-overlay {
      position: absolute;
      inset: 0;
      z-index: 90000;
      background: #000;
      display: none;
      pointer-events: none;
      overflow: hidden;
    }
    #cutin-overlay.active {
      display: flex;
      flex-direction: column;
      justify-content: center;
      align-items: center;
      pointer-events: auto;
    }
    #cutin-canvas {
      position: absolute;
      inset: 0;
      width: 100%;
      height: 100%;
      display: block;
      z-index: 90001;
    }
    #cutin-video {
      position: absolute;
      inset: 0;
      width: 100%;
      height: 100%;
      object-fit: cover;
      pointer-events: none;
      z-index: 90002;
      display: none;
    }
    #cutin-hud-top {
      position: absolute;
      top: 0; left: 0; right: 0;
      z-index: 99999;
      padding: 12px 12px 18px 58px;
      background: linear-gradient(to bottom, rgba(0, 0, 0, 0.92), transparent);
      display: flex;
      align-items: center;
      justify-content: space-between;
      pointer-events: auto;
    }
    #btn-cutin-close {
      padding: 7px 14px;
      border-radius: 99px;
      background: rgba(244, 63, 94, 0.95);
      border: 1.5px solid #fecdd3;
      color: #fff;
      font-size: 11px;
      font-weight: 900;
      cursor: pointer;
      box-shadow: 0 0 16px rgba(244, 63, 94, 0.65);
    }
    #cutin-hud-bottom {
      position: absolute;
      bottom: 0; left: 0; right: 0;
      z-index: 99998;
      padding: 18px 16px 16px;
      background: linear-gradient(to top, rgba(0, 0, 0, 0.95), transparent);
      pointer-events: none;
    }
    .cutin-prog-track {
      width: 100%;
      height: 6px;
      background: rgba(30, 41, 59, 0.9);
      border-radius: 99px;
      overflow: hidden;
      border: 1px solid rgba(252, 227, 154, 0.35);
      margin-top: 6px;
    }
    #cutin-prog-fill {
      height: 100%;
      width: 0%;
      background: linear-gradient(90deg, #38bdf8, #fde047, #fff);
    }

    #white-flash {
      position: absolute;
      inset: 0;
      z-index: 999999;
      background: #fff;
      opacity: 0;
      pointer-events: none;
    }

    /* Modals */
    .modal-backdrop {
      position: absolute;
      inset: 0;
      z-index: 50000;
      background: rgba(3, 5, 12, 0.92);
      backdrop-filter: blur(8px);
      -webkit-backdrop-filter: blur(8px);
      display: flex;
      flex-direction: column;
      padding: 44px 10px 12px;
    }
    .modal-card {
      width: 100%;
      max-width: 440px;
      max-height: 100%;
      margin: auto;
      border-radius: 22px;
      padding: 14px;
      display: flex;
      flex-direction: column;
      overflow: hidden;
    }
    .modal-scroll {
      flex: 1;
      overflow-y: auto;
      padding-right: 2px;
      display: flex;
      flex-direction: column;
      gap: 9px;
    }

    #toast {
      position: absolute;
      top: 64px;
      left: 50%;
      transform: translateX(-50%) translateY(-10px);
      z-index: 999995;
      padding: 7px 14px;
      border-radius: 99px;
      background: rgba(15, 23, 42, 0.96);
      border: 1px solid var(--gold-1);
      color: var(--gold-1);
      font-size: 11px;
      font-weight: 800;
      opacity: 0;
      pointer-events: none;
      transition: opacity 0.2s ease, transform 0.2s ease;
      white-space: nowrap;
    }
    #toast.show {
      opacity: 1;
      transform: translateX(-50%) translateY(0);
    }

    @keyframes pulseGold {
      0%, 100% { box-shadow: 0 0 8px rgba(252, 227, 154, 0.35); }
      50% { box-shadow: 0 0 22px rgba(252, 227, 154, 0.95); }
    }
    .glow-pulse { animation: pulseGold 1.6s infinite ease-in-out; }
  </style>
</head>
<body>
  <div id="app-shell">
    <!-- Hidden Scanner Video for Low-Memory MP4 Frame Baking -->
    <video id="scanner-video" muted playsinline webkit-playsinline x5-playsinline preload="auto" disablePictureInPicture
           style="position:fixed; left:-9999px; top:0; width:160px; height:90px; opacity:0.01; pointer-events:none;"></video>
    <input id="json-import-input" type="file" accept=".json,application/json" class="hidden" />

    <!-- 1. TOP HUD (58px left safe area) -->
    <div id="top-hud">
      <div class="hud-row">
        <div style="display:flex; gap:3px; align-items:center; flex-wrap:wrap;">
          <button id="btn-relay-mode" class="btn btn-glass btn-xxs btn-active">輪換:依序上場</button>
          <button id="btn-auto-mode" class="btn btn-glass btn-xxs">🎯手動</button>
          <button id="btn-speed" class="btn btn-glass btn-xxs">1x</button>
          <button id="btn-skip-l3" class="btn btn-glass btn-xxs">跳過大招</button>
        </div>
        <div style="display:flex; gap:3px; align-items:center;">
          <button id="btn-workshop" class="btn btn-gold btn-xs">📦 工坊</button>
          <button id="btn-guide" class="btn btn-glass btn-xs">📖</button>
          <button id="btn-mute" class="btn btn-glass btn-xxs">🔊</button>
        </div>
      </div>
      <div class="hud-row">
        <div id="db-badge">💾 本機存檔就緒 (0 角色)</div>
        <div id="spd-initiative-badge" style="font-size:9px; color:var(--cyan-2); font-weight:800;">⚡ 總攻速先手計算中</div>
      </div>
    </div>

    <!-- 2. SPEED-BASED TURN ORDER TIMELINE -->
    <div id="turn-timeline-wrap">
      <div class="timeline-label">行動<br>順序</div>
      <div id="turn-timeline"></div>
    </div>

    <!-- 3. COMPACT 5-ENEMY MINI ROSTER -->
    <div id="enemy-roster"></div>

    <!-- 4. CENTRAL 1v1 + AOE DYNAMIC STAGE -->
    <div id="stage-wrap">
      <canvas id="battle-canvas"></canvas>
      <div id="tag-banner">「蒼翼弓使 登場！」</div>
      <div id="assist-banner">⚡ 援護反擊！</div>

      <!-- L2 Horizontal Cut-in Banner -->
      <div id="l2-banner">
        <div style="display:flex; align-items:center; gap:10px;">
          <img id="l2-avatar" class="hidden" style="width:48px; height:48px; border-radius:12px; object-fit:cover; border:2px solid var(--gold-1); background:#0f172a;" alt="" />
          <div>
            <div id="l2-hero-name" style="font-size:11px; font-weight:800; color:var(--gold-1);">蒼翼弓使 · 技能發動</div>
            <div id="l2-skill-name" style="font-size:19px; font-weight:900; color:#fff;">破風連射</div>
          </div>
        </div>
        <div id="l2-tag" style="padding:3px 8px; border-radius:6px; background:rgba(250,204,21,0.2); border:1px solid var(--gold-1); font-size:10px; font-weight:900; color:#fef08a;">3連矢·破防</div>
      </div>
    </div>

    <!-- 5. ACTIVE COMMAND DECK + 3-SLOT QUEUE + 5-HERO BENCH -->
    <div id="bottom-deck">
      <div class="cmd-top-row">
        <div id="active-hero-label" class="active-hero-tag">💧 蒼翼弓使 上場中</div>
        <div style="display:flex; align-items:center; gap:4px;">
          <span style="font-size:9px; color:var(--text-sub); font-weight:800;">預約</span>
          <div class="glass queue-box" title="點擊可取消預約">
            <div id="q-0" class="q-slot">1</div>
            <div id="q-1" class="q-slot">2</div>
            <div id="q-2" class="q-slot">3</div>
          </div>
        </div>
      </div>
      <div id="active-cmd-grid"></div>
      <div id="ally-bench"></div>
    </div>

    <!-- ZERO-FREEZE L3 CUT-IN OVERLAY -->
    <div id="cutin-overlay" aria-hidden="true">
      <canvas id="cutin-canvas"></canvas>
      <video id="cutin-video" muted playsinline webkit-playsinline x5-playsinline preload="auto" disablePictureInPicture></video>

      <div id="cutin-hud-top">
        <div style="display:flex; align-items:center; gap:6px;">
          <span style="padding:2px 7px; border-radius:6px; background:rgba(250,204,21,0.22); border:1px solid var(--gold-1); font-size:10px; font-weight:900; color:#fef08a;">L3 終極奧義</span>
          <span id="cutin-hero-label" style="font-size:12px; font-weight:900; color:#fff;">蒼翼弓使</span>
        </div>
        <button id="btn-cutin-close">✕ 跳過 / 關閉</button>
      </div>

      <div id="cutin-hud-bottom">
        <div style="display:flex; justify-content:space-between; align-items:flex-end;">
          <div>
            <div id="cutin-quote-label" style="font-size:11px; font-weight:700; color:var(--gold-1);">「蒼翼所指，星墜蒼穹！」</div>
            <div id="cutin-skill-label" style="font-size:21px; font-weight:900; color:#fff; text-shadow:0 2px 10px #000;">星墜蒼穹矢</div>
          </div>
          <div id="cutin-timer-label" style="font-size:11px; font-weight:900; color:var(--cyan-2); font-family:monospace;">2.6s</div>
        </div>
        <div class="cutin-prog-track"><div id="cutin-prog-fill"></div></div>
      </div>
    </div>

    <div id="white-flash"></div>
    <div id="toast"></div>

    <!-- START OVERLAY -->
    <div id="start-overlay" class="modal-backdrop" style="z-index:60000; padding-top:48px;">
      <div class="modal-card glass" style="gap:11px; text-align:center;">
        <div>
          <div style="font-size:10px; letter-spacing:2px; color:var(--gold-1); opacity:0.85;">SEVEN KNIGHTS Re:BIRTH</div>
          <h1 class="gold-text" style="margin:4px 0; font-size:20px; font-weight:900;">1v1 動態輪換 × IndexedDB 存檔工坊</h1>
          <p style="margin:0; font-size:10.5px; color:var(--text-sub); line-height:1.5;">
            全 10 角色欄位皆可匯入存檔 · AOE 動態滑入 · 離場援護 · 換人冷卻 · 低記憶體零卡死烘焙
          </p>
        </div>

        <div style="background:rgba(15,23,42,0.92); border:1px solid #334155; border-radius:14px; padding:10px; text-align:left; font-size:10.5px; color:#cbd5e1; display:flex; flex-direction:column; gap:5px;">
          <div>💾 <b>IndexedDB 自動存檔</b>：套用素材自動持久化，支援 JSON 角色包匯出/匯入</div>
          <div>💥 <b>AOE 動態滑入＋離場援護</b>：全體技鏡頭拉遠滑入受擊，非在場隊友可閃入援護反擊</div>
          <div>🏹 <b>非等速 4 格＋Additive 發光去灰邊</b>：拉弓蓄力推鏡、放箭後座力與無灰邊青光特效</div>
          <div>🎞️ <b>低記憶體 MP4 烘焙</b>：420×236 JPEG 壓縮＋650ms 逾時保護＋對拍音效＋3.6s 看門狗</div>
        </div>

        <button id="btn-start-battle" class="btn btn-gold glow-pulse" style="width:100%; padding:13px; font-size:13.5px; border-radius:14px;">
          點擊開始對決（解鎖音效與自動載入存檔）
        </button>
      </div>
    </div>

    <!-- SMART ASSET WORKSHOP MODAL -->
    <div id="workshop-modal" class="modal-backdrop hidden">
      <div class="modal-card glass" style="height:100%;">
        <div style="display:flex; align-items:center; justify-content:space-between; padding-bottom:8px; border-bottom:1px solid rgba(148,163,184,0.2);">
          <div>
            <div class="gold-text" style="font-size:13.5px; font-weight:900;">📦 智慧素材工坊（全10角色 · IndexedDB 存檔）</div>
            <div id="ws-db-status" style="font-size:9.5px; color:var(--emerald-1);">💾 已自動載入本機存檔 (0 角色)</div>
          </div>
          <button id="btn-close-workshop" class="btn btn-glass" style="width:28px; height:28px; border-radius:50%;">✕</button>
        </div>

        <div class="modal-scroll" style="margin-top:8px;">
          <!-- Target 10-Hero Assignment + Settings -->
          <div style="background:rgba(15,23,42,0.94); border:1px solid #334155; border-radius:14px; padding:9px; display:flex; flex-direction:column; gap:7px;">
            <div style="display:flex; align-items:center; gap:6px;">
              <span style="font-size:10.5px; font-weight:800; color:var(--gold-1); flex-shrink:0;">指派欄位：</span>
              <select id="ws-hero-select" style="flex:1; background:#020617; color:#fff; border:1px solid var(--border-gold); border-radius:8px; padding:4px 8px; font-size:11px; font-weight:700;"></select>
            </div>
            <div style="display:flex; align-items:center; gap:5px; flex-wrap:wrap;">
              <span style="font-size:10px; color:#cbd5e1;">去背容差:<b id="ws-tol-val" style="color:var(--cyan-2); margin-left:2px;">36</b></span>
              <input id="ws-tol-slider" type="range" min="16" max="80" value="36" style="flex:1; min-width:65px;" />
              <button id="btn-ws-rerun" class="btn btn-glass btn-xxs">重算</button>
              <button id="btn-ws-additive" class="btn btn-glass btn-xxs btn-active">✨發光去灰邊:開</button>
            </div>
            <div style="display:flex; gap:4px; flex-wrap:wrap;">
              <button id="btn-ws-demo" class="btn btn-sky btn-xxs">⚡ 載入範例素材包</button>
              <button id="btn-ws-export" class="btn btn-glass btn-xxs">📤 匯出角色包</button>
              <button id="btn-ws-import" class="btn btn-glass btn-xxs">📥 匯入角色包</button>
              <button id="btn-ws-clear-db" class="btn btn-rose btn-xxs">🗑️ 清除存檔</button>
              <button id="btn-ws-python" class="btn btn-glass btn-xxs" style="color:#4ade80; border-color:rgba(74,222,128,0.4);">🐍 Python</button>
            </div>
          </div>

          <label style="display:block; border:2px dashed rgba(252,227,154,0.45); background:rgba(250,204,21,0.05); border-radius:14px; padding:10px; text-align:center; cursor:pointer;">
            <div style="font-size:11.5px; font-weight:900; color:#fef3c7;">📂 批次上傳立繪 / 4格攻擊圖 / 拆件表 / 規劃圖 / 大招 MP4</div>
            <div style="font-size:9.5px; color:var(--text-sub); margin-top:2px;">自動過濾 Spine 規劃圖 · 亮度去灰緣 · 低記憶體 420×236 JPEG 烘焙</div>
            <input id="ws-file-input" type="file" multiple accept="image/*,video/mp4,video/webm,video/quicktime" class="hidden" />
          </label>

          <!-- Live Sandbox Preview -->
          <div style="background:rgba(15,23,42,0.95); border:1px solid rgba(56,189,248,0.4); border-radius:14px; padding:8px;">
            <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:6px;">
              <span style="font-size:10.5px; font-weight:900; color:var(--cyan-2);">🎯 工坊即時試射沙盒（非等速4格＋發光箭環）</span>
              <div style="display:flex; gap:4px;">
                <button id="btn-sandbox-shoot" class="btn btn-sky btn-xxs">▶ 試射4格+發光箭環</button>
                <button id="btn-sandbox-ult" class="btn btn-gold btn-xxs">🎬 試播安全大招</button>
              </div>
            </div>
            <canvas id="sandbox-canvas" width="380" height="120" style="width:100%; height:102px; border-radius:10px; background:#0b1124; border:1px solid #334155; display:block;"></canvas>
          </div>

          <div id="ws-status" class="hidden" style="font-size:11px; font-weight:800; color:#fef08a; background:rgba(250,204,21,0.14); border:1px solid rgba(250,204,21,0.4); border-radius:10px; padding:7px; text-align:center;">處理中...</div>
          <div id="ws-results" style="display:flex; flex-direction:column; gap:8px;"></div>
        </div>

        <div style="display:flex; gap:6px; padding-top:8px; border-top:1px solid rgba(148,163,184,0.2);">
          <button id="btn-ws-clear" class="btn btn-glass" style="padding:10px 12px; font-size:11px;">清空列表</button>
          <button id="btn-ws-apply" class="btn btn-gold" style="flex:1; padding:10px; font-size:11.5px;">✅ 套用並寫入本機存檔（蒼翼弓使）</button>
        </div>
      </div>
    </div>

    <!-- GUIDE / CODEX MODAL -->
    <div id="guide-modal" class="modal-backdrop hidden">
      <div class="modal-card glass" style="height:86dvh;">
        <div style="display:flex; justify-content:space-between; align-items:center; padding-bottom:8px; border-bottom:1px solid rgba(148,163,184,0.2);">
          <div class="gold-text" style="font-size:14px; font-weight:900;">📖 英雄詞條圖鑑與 1v1 動態輪換機制</div>
          <button id="btn-close-guide" class="btn btn-glass" style="width:28px; height:28px; border-radius:50%;">✕</button>
        </div>
        <div id="guide-content" class="modal-scroll" style="margin-top:8px; font-size:11px; color:#cbd5e1;"></div>
      </div>
    </div>

    <!-- PYTHON OFFLINE SCRIPT MODAL -->
    <div id="python-modal" class="modal-backdrop hidden" style="z-index:70000;">
      <div class="modal-card glass" style="gap:8px; max-height:86dvh;">
        <div style="display:flex; justify-content:space-between; align-items:center;">
          <div class="gold-text" style="font-size:13px; font-weight:900;">🐍 本機 Python (OpenCV + FFmpeg) 離線批處理腳本</div>
          <button id="btn-close-python" class="btn btn-glass" style="width:28px; height:28px; border-radius:50%;">✕</button>
        </div>
        <textarea id="python-code-box" readonly style="width:100%; height:250px; background:#020617; color:#a7f3d0; border:1px solid #334155; border-radius:10px; padding:8px; font-family:monospace; font-size:10px; resize:none;"></textarea>
        <button id="btn-copy-python" class="btn btn-gold" style="width:100%; padding:10px; font-size:12px;">📋 一鍵複製 Python 腳本</button>
      </div>
    </div>

    <!-- RESULT OVERLAY -->
    <div id="result-overlay" class="modal-backdrop hidden" style="z-index:65000;">
      <div class="modal-card glass" style="text-align:center; gap:10px; max-width:320px;">
        <div id="res-icon" style="font-size:44px;">🏆</div>
        <h2 id="res-title" class="gold-text" style="margin:0; font-size:24px; font-weight:900;">競技場勝利！</h2>
        <div style="font-size:11px; color:var(--text-sub);">所有 IndexedDB 存檔與匯入素材均完整保留</div>
        <div style="background:rgba(15,23,42,0.85); border-radius:12px; padding:10px; font-size:11.5px; display:flex; flex-direction:column; gap:5px;">
          <div style="display:flex; justify-content:space-between;"><span style="color:var(--text-sub);">累計總傷害</span><b id="stat-dmg" style="color:var(--gold-1);">0</b></div>
          <div style="display:flex; justify-content:space-between;"><span style="color:var(--text-sub);">速攻 / 援護反擊</span><b id="stat-proc" style="color:var(--cyan-2);">0 / 0</b></div>
          <div style="display:flex; justify-content:space-between;"><span style="color:var(--text-sub);">輪換登場 / L3 大招</span><b id="stat-ult" style="color:var(--rose-1);">0 / 0</b></div>
        </div>
        <button id="btn-replay" class="btn btn-gold glow-pulse" style="width:100%; padding:12px; font-size:13px;">再戰一局</button>
      </div>
    </div>
  </div>

  <script>
    /**
     * ============================================================================
     * MODULAR ARCHITECTURE:
     * 1. ROSTER & CONSTANTS (10 Heroes: 5 Allies + 5 Enemies)
     * 2. AudioEngine (Web Audio API + L3 Cutscene Beat Sync)
     * 3. AssetDB (IndexedDB `7K_Rebirth_AssetDB` + JSON Pack Export/Import)
     * 4. AssetWorkshop (10-Slot Assignment, Luminance De-fringe, Low-Mem MP4 Baker)
     * 5. StageRenderer (2.0x Rig/Portrait Breathing, Additive VFX, AOE Slide-in, Zero-Freeze L3)
     * 6. BattleEngine (1v1 Relay, AOE Multi-Target, Assist Cut-in, Swap CD, 4-Frame Rhythm)
     * ============================================================================
     */

    const ELEMENTS = {
      fire:  { name: '火', icon: '🔥', color: '#fb7185', glow: '#e11d48' },
      earth: { name: '地', icon: '🌿', color: '#4ade80', glow: '#16a34a' },
      water: { name: '水', icon: '💧', color: '#38bdf8', glow: '#0284c7' },
      light: { name: '光', icon: '✨', color: '#fde047', glow: '#ca8a04' },
      dark:  { name: '暗', icon: '🌑', color: '#c084fc', glow: '#7e22ce' }
    };

    function getElementAdv(a, d) {
      if ((a === 'fire' && d === 'earth') || (a === 'earth' && d === 'water') || (a === 'water' && d === 'fire') ||
          (a === 'light' && d === 'dark') || (a === 'dark' && d === 'light')) return { mult: 1.3, label: '克制' };
      if ((a === 'earth' && d === 'fire') || (a === 'water' && d === 'earth') || (a === 'fire' && d === 'water')) return { mult: 0.8, label: '抵抗' };
      return { mult: 1.0, label: '' };
    }

    // 5 Allies (ID 0..4)
    const ALLY_ROSTER = [
      {
        id: 0, name: '蒼翼弓使', fullName: '蒼翼弓使・凱爾', role: '攻擊型', element: 'water', rigType: 'archer', melee: false,
        color: '#38bdf8', accent: '#e0f2fe', hair: '#e2e8f0', cape: '#0e7490', armor: '#1e293b',
        maxHp: 4300, atk: 600, def: 240, spd: 37, critRate: 0.44, lethalRate: 0.36, counterRate: 0.28, blockRate: 0.14,
        voidShieldInit: 3,
        skills: [
          { slot: 0, name: '破風連射', cdMax: 3, level: 'L2', targets: 1, hits: 3, mult: 1.8, pierce: true, debuff: { type: 'defDown', turns: 2, chance: 1.0 }, tag: '單體3連·貫穿破防', quote: '鎖定目標，破風連射！' },
          { slot: 1, name: '星墜蒼穹矢', cdMax: 5, level: 'L3', targets: 5, hits: 4, mult: 2.2, pierce: true, alwaysCrit: true, buffReduce: 2, tag: '全體AOE·貫穿·推進-2T', quote: '蒼翼所指，星墜蒼穹！' }
        ]
      },
      {
        id: 1, name: '路迪', fullName: '光之騎士・路迪', role: '防禦型', element: 'light', rigType: 'knight', melee: true,
        color: '#facc15', accent: '#fef9c3', hair: '#fde68a', cape: '#1d4ed8', armor: '#cbd5e1',
        maxHp: 6000, atk: 375, def: 450, spd: 23, critRate: 0.16, lethalRate: 0.15, counterRate: 0.48, blockRate: 0.50,
        voidShieldInit: 0,
        skills: [
          { slot: 0, name: '突擊盾擊', cdMax: 3, level: 'L2', targets: 1, hits: 2, mult: 2.0, debuff: { type: 'stun', turns: 2, chance: 0.9 }, tag: '單體·眩暈2T', quote: '以盾為誓，絕不後退！' },
          { slot: 1, name: '守護領域', cdMax: 5, level: 'L3', isSupport: true, buffs: [{ type: 'dmgReduce', turns: 2 }], shieldAmt: 1650, tag: '全軍減傷·護盾', quote: '聖光領域，守護全軍！' }
        ]
      },
      {
        id: 2, name: '妍熙', fullName: '末日魔眼・妍熙', role: '魔法型', element: 'fire', rigType: 'mage', melee: false,
        color: '#fb7185', accent: '#ffe4e6', hair: '#fce7f3', cape: '#881337', armor: '#312e81',
        maxHp: 3900, atk: 560, def: 220, spd: 30, critRate: 0.34, lethalRate: 0.32, counterRate: 0.18, blockRate: 0.15,
        voidShieldInit: 2,
        skills: [
          { slot: 0, name: '星隕墜落', cdMax: 3, level: 'L2', targets: 3, hits: 2, mult: 1.75, debuff: { type: 'burn', turns: 2, chance: 0.95 }, tag: '3目標AOE·灼燒', quote: '墜落吧，星辰的餘燼！' },
          { slot: 1, name: '終末審判', cdMax: 5, level: 'L3', targets: 5, hits: 3, mult: 2.0, pierce: true, ignoreDef: true, tag: '全體AOE·無視防禦', quote: '終末審判，抹消一切！' }
        ]
      },
      {
        id: 3, name: '麗娜', fullName: '治癒旋律・麗娜', role: '支援型', element: 'earth', rigType: 'bard', melee: false,
        color: '#4ade80', accent: '#dcfce7', hair: '#a7f3d0', cape: '#065f46', armor: '#f8fafc',
        maxHp: 4600, atk: 345, def: 290, spd: 26, critRate: 0.14, lethalRate: 0.14, counterRate: 0.15, blockRate: 0.28,
        voidShieldInit: 0,
        skills: [
          { slot: 0, name: '行軍讚歌', cdMax: 3, level: 'L2', isSupport: true, healPct: 0.32, buffs: [{ type: 'atkUp', turns: 3 }], tag: '全隊滑入回血·增傷', quote: '奏響勝利的行軍讚歌！' },
          { slot: 1, name: '淨化之音', cdMax: 5, level: 'L3', isSupport: true, cleanse: true, shieldAmt: 1450, tag: '解異常·全軍護盾', quote: '願純淨旋律撫平傷痛！' }
        ]
      },
      {
        id: 4, name: '艾斯', fullName: '月光劍聖・艾斯', role: '萬能型', element: 'dark', rigType: 'samurai', melee: true,
        color: '#c084fc', accent: '#f3e8ff', hair: '#f1f5f9', cape: '#3b0764', armor: '#0f172a',
        maxHp: 4500, atk: 585, def: 265, spd: 34, critRate: 0.40, lethalRate: 0.32, counterRate: 0.36, blockRate: 0.20,
        voidShieldInit: 2, hasImmortalityPassive: true,
        skills: [
          { slot: 0, name: '月光斬', cdMax: 3, level: 'L2', targets: 1, hits: 2, mult: 2.1, buffReduce: 2, tag: '單體高傷·推進-2T', quote: '一閃月光，斬斷虛妄！' },
          { slot: 1, name: '叢雲斬月', cdMax: 5, level: 'L3', targets: 5, hits: 4, mult: 2.1, pierce: true, debuff: { type: 'defDown', turns: 2, chance: 0.9 }, tag: '全體AOE·貫穿破防', quote: '月華如刃，萬象俱滅！' }
        ]
      }
    ];

    // 5 Enemies (ID 5..9)
    const ENEMY_ROSTER = [
      {
        id: 5, name: '黑暗騎士', fullName: '黑暗騎士・戴倫茲', role: '攻擊型', element: 'dark', rigType: 'samurai', melee: true,
        color: '#c084fc', accent: '#f3e8ff', hair: '#d8b4fe', cape: '#3b0764', armor: '#1e1b4b',
        maxHp: 4700, atk: 465, def: 225, spd: 31, critRate: 0.28, lethalRate: 0.22, counterRate: 0.24, blockRate: 0.16,
        voidShieldInit: 2, hasImmortalityPassive: true,
        skills: [
          { slot: 0, name: '冥界裂空斬', cdMax: 3, level: 'L2', targets: 1, hits: 2, mult: 1.5, pierce: true, tag: '單體·貫穿', quote: '撕裂光明！' },
          { slot: 1, name: '深淵滅世斬', cdMax: 5, level: 'L3', targets: 5, hits: 3, mult: 1.65, buffReduce: 2, tag: '全體AOE·推進-2T', quote: '墜入永恆深淵！' }
        ]
      },
      {
        id: 6, name: '魔導師', fullName: '緋紅魔導師', role: '魔法型', element: 'fire', rigType: 'mage', melee: false,
        color: '#f43f5e', accent: '#ffe4e6', hair: '#fda4af', cape: '#9f1239', armor: '#27132a',
        maxHp: 4200, atk: 455, def: 210, spd: 28, critRate: 0.26, lethalRate: 0.25, counterRate: 0.12, blockRate: 0.15,
        voidShieldInit: 2,
        skills: [
          { slot: 0, name: '煉獄火雨', cdMax: 3, level: 'L2', targets: 3, hits: 2, mult: 1.45, debuff: { type: 'burn', turns: 2, chance: 0.85 }, tag: '3目標AOE·灼燒', quote: '燃燒殆盡吧！' },
          { slot: 1, name: '紅蓮審判', cdMax: 5, level: 'L3', targets: 5, hits: 3, mult: 1.55, ignoreDef: true, tag: '全體AOE·無視防禦', quote: '感受紅蓮之怒！' }
        ]
      },
      {
        id: 7, name: '暗影刺客', fullName: '暗影刺客・影刃', role: '萬能型', element: 'light', rigType: 'archer', melee: false,
        color: '#f59e0b', accent: '#fef3c7', hair: '#fde047', cape: '#78350f', armor: '#1c1917',
        maxHp: 4400, atk: 420, def: 255, spd: 27, critRate: 0.28, lethalRate: 0.24, counterRate: 0.24, blockRate: 0.20,
        voidShieldInit: 0,
        skills: [
          { slot: 0, name: '破甲貫箭', cdMax: 3, level: 'L2', targets: 1, hits: 2, mult: 1.65, debuff: { type: 'defDown', turns: 2, chance: 0.85 }, tag: '單體·破防', quote: '瓦解防禦！' },
          { slot: 1, name: '耀光箭雨', cdMax: 5, level: 'L3', targets: 5, hits: 3, mult: 1.5, tag: '全體AOE箭雨', quote: '接受裁決！' }
        ]
      },
      {
        id: 8, name: '重裝領主', fullName: '黑鐵重裝領主', role: '防禦型', element: 'earth', rigType: 'knight', melee: true,
        color: '#94a3b8', accent: '#e2e8f0', hair: '#64748b', cape: '#334155', armor: '#1e293b',
        maxHp: 5600, atk: 315, def: 385, spd: 20, critRate: 0.14, lethalRate: 0.12, counterRate: 0.35, blockRate: 0.38,
        voidShieldInit: 0,
        skills: [
          { slot: 0, name: '鐵壁衝撞', cdMax: 3, level: 'L2', targets: 1, hits: 2, mult: 1.55, debuff: { type: 'stun', turns: 2, chance: 0.65 }, tag: '單體·眩暈', quote: '粉碎防線！' },
          { slot: 1, name: '鋼鐵壁壘', cdMax: 5, level: 'L3', isSupport: true, shieldAmt: 1150, tag: '全軍護盾', quote: '銅牆鐵壁！' }
        ]
      },
      {
        id: 9, name: '深淵祭司', fullName: '冰霜深淵祭司', role: '支援型', element: 'water', rigType: 'bard', melee: false,
        color: '#06b6d4', accent: '#cffafe', hair: '#bae6fd', cape: '#155e75', armor: '#0f172a',
        maxHp: 4400, atk: 300, def: 265, spd: 22, critRate: 0.12, lethalRate: 0.12, counterRate: 0.12, blockRate: 0.24,
        voidShieldInit: 0,
        skills: [
          { slot: 0, name: '冰泉祈禱', cdMax: 3, level: 'L2', isSupport: true, healPct: 0.24, cleanse: true, tag: '全隊回血·淨化', quote: '寒冰療癒傷痛！' },
          { slot: 1, name: '極寒庇護', cdMax: 5, level: 'L3', isSupport: true, shieldAmt: 950, tag: '全軍護盾', quote: '霜雪降臨！' }
        ]
      }
    ];

    const ALL_ROSTER = [...ALLY_ROSTER, ...ENEMY_ROSTER]; // 10 Hero Slots (ID 0..9)

    // ============================================================================
    // MODULE 1: AudioEngine (Web Audio API + L3 Cutscene Beat Sync)
    // ============================================================================
    const AudioEngine = {
      ctx: null,
      muted: false,
      init() {
        try {
          if (!this.ctx) this.ctx = new (window.AudioContext || window.webkitAudioContext)();
          if (this.ctx.state === 'suspended') this.ctx.resume();
        } catch (e) {}
      },
      tone(f1, f2, dur, type = 'triangle', vol = 0.14) {
        if (this.muted || !this.ctx) return;
        const t = this.ctx.currentTime;
        const osc = this.ctx.createOscillator(), g = this.ctx.createGain();
        osc.type = type;
        osc.frequency.setValueAtTime(f1, t);
        osc.frequency.exponentialRampToValueAtTime(Math.max(24, f2), t + dur);
        g.gain.setValueAtTime(vol, t);
        g.gain.exponentialRampToValueAtTime(0.001, t + dur);
        osc.connect(g); g.connect(this.ctx.destination);
        osc.start(t); osc.stop(t + dur + 0.02);
      },
      click() { this.tone(780, 1200, 0.05, 'triangle', 0.09); },
      tagIn() { this.tone(320, 960, 0.16, 'sine', 0.16); this.tone(180, 520, 0.14, 'triangle', 0.12); },
      assist() { this.tone(540, 1420, 0.18, 'sawtooth', 0.14); },
      bowDraw() { this.tone(240, 620, 0.24, 'sine', 0.13); },
      bowSnap() { this.tone(1520, 240, 0.16, 'sine', 0.22); this.tone(520, 140, 0.12, 'triangle', 0.15); },
      swordSwing() { this.tone(920, 160, 0.14, 'sawtooth', 0.15); },
      magicCast() { this.tone(360, 980, 0.28, 'sine', 0.15); },
      hit(crit) { this.tone(crit ? 290 : 170, 38, 0.15, crit ? 'sawtooth' : 'square', crit ? 0.24 : 0.14); },
      block() { this.tone(560, 300, 0.1, 'sine', 0.15); },
      heal() { this.tone(440, 880, 0.26, 'sine', 0.14); },
      cutinStart() { this.tone(200, 860, 0.36, 'sine', 0.20); },
      cutinCharge() { this.tone(320, 1280, 0.42, 'triangle', 0.18); },
      cutinPeak() { this.tone(180, 42, 0.38, 'sawtooth', 0.28); this.tone(680, 140, 0.26, 'square', 0.14); },
      cutinFlash() { this.tone(145, 24, 0.65, 'sine', 0.36); this.tone(310, 48, 0.35, 'sawtooth', 0.2); }
    };

    // ============================================================================
    // MODULE 2: AssetDB (IndexedDB Persistence + JSON Pack Export/Import)
    // ============================================================================
    const heroAssets = ALL_ROSTER.map(() => ({
      portrait: null, portraitUrl: null,
      avatarUrl: null,
      attackFrames: null, attackFrameUrls: null,
      projectile: null, projectileUrl: null,
      hitVfx: null, hitVfxUrl: null,
      exprIdleUrl: null, exprShoutUrl: null, exprHurtUrl: null,
      video: null, // { bakedFrames: Image[], bakedUrls: string[], start, end, speed, fitMode, kbSize }
      additiveGlow: true
    }));

    function loadImgAsync(url) {
      return new Promise(res => {
        if (!url) { res(null); return; }
        const img = new Image();
        img.onload = () => res(img);
        img.onerror = () => res(null);
        img.src = url;
      });
    }

    const AssetDB = {
      dbName: '7K_Rebirth_AssetDB',
      storeName: 'heroAssets',
      db: null,

      init() {
        return new Promise(res => {
          try {
            const req = indexedDB.open(this.dbName, 1);
            req.onupgradeneeded = e => {
              const db = e.target.result;
              if (!db.objectStoreNames.contains(this.storeName)) {
                db.createObjectStore(this.storeName, { keyPath: 'heroId' });
              }
            };
            req.onsuccess = e => { this.db = e.target.result; res(true); };
            req.onerror = () => res(false);
          } catch (e) { res(false); }
        });
      },

      async saveHero(heroId) {
        if (!this.db) return;
        const a = heroAssets[heroId];
        const record = {
          heroId,
          portraitUrl: a.portraitUrl || null,
          avatarUrl: a.avatarUrl || null,
          attackFrameUrls: a.attackFrameUrls || null,
          projectileUrl: a.projectileUrl || null,
          hitVfxUrl: a.hitVfxUrl || null,
          exprIdleUrl: a.exprIdleUrl || null,
          exprShoutUrl: a.exprShoutUrl || null,
          exprHurtUrl: a.exprHurtUrl || null,
          additiveGlow: a.additiveGlow !== false,
          videoMeta: a.video ? {
            bakedUrls: a.video.bakedUrls || null,
            start: a.video.start,
            end: a.video.end,
            speed: a.video.speed,
            fitMode: a.video.fitMode || 'pan',
            kbSize: a.video.kbSize || 0
          } : null
        };
        return new Promise(res => {
          try {
            const tx = this.db.transaction(this.storeName, 'readwrite');
            tx.objectStore(this.storeName).put(record);
            tx.oncomplete = () => { this.updateBadge(); res(true); };
            tx.onerror = () => res(false);
          } catch (e) { res(false); }
        });
      },

      async hydrateRecord(rec) {
        const a = heroAssets[rec.heroId];
        if (!a) return false;
        a.portraitUrl = rec.portraitUrl;
        a.portrait = await loadImgAsync(rec.portraitUrl);
        a.avatarUrl = rec.avatarUrl;
        a.attackFrameUrls = rec.attackFrameUrls;
        if (rec.attackFrameUrls && rec.attackFrameUrls.length) {
          a.attackFrames = (await Promise.all(rec.attackFrameUrls.map(loadImgAsync))).filter(Boolean);
        } else a.attackFrames = null;
        a.projectileUrl = rec.projectileUrl;
        a.projectile = await loadImgAsync(rec.projectileUrl);
        a.hitVfxUrl = rec.hitVfxUrl;
        a.hitVfx = await loadImgAsync(rec.hitVfxUrl);
        a.exprIdleUrl = rec.exprIdleUrl;
        a.exprShoutUrl = rec.exprShoutUrl;
        a.exprHurtUrl = rec.exprHurtUrl;
        a.additiveGlow = rec.additiveGlow !== false;
        if (rec.videoMeta && rec.videoMeta.bakedUrls && rec.videoMeta.bakedUrls.length) {
          const imgs = (await Promise.all(rec.videoMeta.bakedUrls.map(loadImgAsync))).filter(Boolean);
          a.video = { ...rec.videoMeta, bakedFrames: imgs };
        } else a.video = null;
        return true;
      },

      async loadAll() {
        if (!this.db) return 0;
        return new Promise(res => {
          try {
            const tx = this.db.transaction(this.storeName, 'readonly');
            const req = tx.objectStore(this.storeName).getAll();
            req.onsuccess = async () => {
              const rows = req.result || [];
              let loaded = 0;
              for (const r of rows) {
                if (await this.hydrateRecord(r)) loaded++;
              }
              this.updateBadge();
              res(loaded);
            };
            req.onerror = () => res(0);
          } catch (e) { res(0); }
        });
      },

      async clearAll() {
        heroAssets.forEach(a => {
          a.portrait = a.portraitUrl = a.avatarUrl = a.attackFrames = a.attackFrameUrls = null;
          a.projectile = a.projectileUrl = a.hitVfx = a.hitVfxUrl = null;
          a.exprIdleUrl = a.exprShoutUrl = a.exprHurtUrl = a.video = null;
        });
        if (this.db) {
          await new Promise(res => {
            try {
              const tx = this.db.transaction(this.storeName, 'readwrite');
              tx.objectStore(this.storeName).clear();
              tx.oncomplete = () => res(true);
              tx.onerror = () => res(false);
            } catch (e) { res(false); }
          });
        }
        this.updateBadge();
      },

      countSaved() {
        return heroAssets.filter(a => a.portrait || a.attackFrames || a.projectile || a.video).length;
      },

      updateBadge() {
        const n = this.countSaved();
        const txt = `💾 已自動載入本機存檔 (${n} 角色)`;
        const b1 = document.getElementById('db-badge');
        const b2 = document.getElementById('ws-db-status');
        if (b1) b1.textContent = txt;
        if (b2) b2.textContent = txt;
      },

      exportJSON() {
        const records = [];
        heroAssets.forEach((a, heroId) => {
          if (a.portraitUrl || a.attackFrameUrls || a.projectileUrl || a.video?.bakedUrls) {
            records.push({
              heroId,
              portraitUrl: a.portraitUrl, avatarUrl: a.avatarUrl,
              attackFrameUrls: a.attackFrameUrls,
              projectileUrl: a.projectileUrl, hitVfxUrl: a.hitVfxUrl,
              exprIdleUrl: a.exprIdleUrl, exprShoutUrl: a.exprShoutUrl, exprHurtUrl: a.exprHurtUrl,
              additiveGlow: a.additiveGlow,
              videoMeta: a.video ? { bakedUrls: a.video.bakedUrls, start: a.video.start, end: a.video.end, speed: a.video.speed, fitMode: a.video.fitMode, kbSize: a.video.kbSize } : null
            });
          }
        });
        const blob = new Blob([JSON.stringify({ version: 4, records })], { type: 'application/json' });
        const url = URL.createObjectURL(blob);
        const link = document.createElement('a');
        link.href = url; link.download = `7K_HeroPack_${Date.now()}.json`;
        link.click();
        setTimeout(() => URL.revokeObjectURL(url), 1000);
      },

      async importJSON(file) {
        const text = await file.text();
        const parsed = JSON.parse(text);
        const list = parsed.records || [];
        let count = 0;
        for (const r of list) {
          if (await this.hydrateRecord(r)) {
            await this.saveHero(r.heroId);
            count++;
          }
        }
        return count;
      }
    };

    // ============================================================================
    // GLOBAL BATTLE STATE
    // ============================================================================
    const state = {
      started: false,
      mode: 'IDLE', // IDLE | WAIT_PLAYER | BUSY | CUTIN_PLAYING | ENDED
      relayMode: 'auto', // 'auto' | 'manual'
      autoBattle: false,
      skipL3: false,
      speed: 1,
      activeAllyId: 0,
      activeEnemyId: 5,
      manualSwapCd: 0, // 1-turn tactical cooldown on manual substitution
      allies: [],
      enemies: [],
      skillQueue: [],

      // AOE Dynamic Slide-In & Assist State
      aoeSlideTargets: new Set(), // unit IDs temporarily slid onto stage
      assistUnit: null, // { unit, x, y, life, maxLife }

      // Stage VFX & Camera
      particles: [], afterimages: [], projectiles: [], hitRings: [],
      slashArcs: [], meteors: [], healPillars: [], castCircles: [], floatingTexts: [],
      shake: { mag: 0, vertical: false },
      camera: { zoom: 1, targetZoom: 1, panX: 0, targetPanX: 0, panY: 0, targetPanY: 0 },
      hitStopTimer: 0,
      spotlightAlpha: 0,

      // Stats
      totalDmg: 0, speedProcs: 0, counterProcs: 0, tagIns: 0, ultCount: 0,
      activeCutin: null,
      actionWatchdog: null
    };

    // --- DOM REFS ---
    const stageWrap = document.getElementById('stage-wrap');
    const battleCanvas = document.getElementById('battle-canvas');
    const bCtx = battleCanvas.getContext('2d');
    const cutinOverlay = document.getElementById('cutin-overlay');
    const cutinCanvas = document.getElementById('cutin-canvas');
    const cCtx = cutinCanvas.getContext('2d');
    const cutinVideo = document.getElementById('cutin-video');
    const scannerVideo = document.getElementById('scanner-video');
    const whiteFlash = document.getElementById('white-flash');
    const l2Banner = document.getElementById('l2-banner');
    const tagBanner = document.getElementById('tag-banner');
    const assistBanner = document.getElementById('assist-banner');

    function showToast(msg) {
      const t = document.getElementById('toast');
      t.textContent = msg;
      t.classList.add('show');
      clearTimeout(t._tid);
      t._tid = setTimeout(() => t.classList.remove('show'), 2200);
    }

    function showTagBanner(text) {
      tagBanner.textContent = text;
      tagBanner.classList.add('show');
      clearTimeout(tagBanner._tid);
      tagBanner._tid = setTimeout(() => tagBanner.classList.remove('show'), 1050);
    }

    function showAssistBanner(text) {
      assistBanner.textContent = text;
      assistBanner.classList.add('show');
      clearTimeout(assistBanner._tid);
      assistBanner._tid = setTimeout(() => assistBanner.classList.remove('show'), 850);
    }

    let cw = 390, ch = 360, dpr = 1;
    function resizeCanvases() {
      const rect = stageWrap.getBoundingClientRect();
      cw = Math.max(240, rect.width);
      ch = Math.max(200, rect.height);
      dpr = Math.min(window.devicePixelRatio || 1, 2);
      battleCanvas.width = Math.floor(cw * dpr);
      battleCanvas.height = Math.floor(ch * dpr);
      bCtx.setTransform(dpr, 0, 0, dpr, 0, 0);

      const shellRect = document.getElementById('app-shell').getBoundingClientRect();
      cutinCanvas.width = Math.floor(shellRect.width * dpr);
      cutinCanvas.height = Math.floor(shellRect.height * dpr);
      cCtx.setTransform(dpr, 0, 0, dpr, 0, 0);
      BattleEngine.updateAnchors();
    }
    window.addEventListener('resize', resizeCanvases);

    // ============================================================================
    // MODULE 3: StageRenderer (2.0x Rig, Portrait Breathing, Additive VFX, L3)
    // ============================================================================
    const StageRenderer = {
      drawRig(ctx, u, now) {
        const dir = u.side === 'ally' ? 1 : -1;
        const t = now * 0.0045 + u.bobPhase;
        const breath = Math.sin(t) * 2.2;
        const capeSway = Math.sin(t * 1.4) * 5.5 + (u.recoilX * -0.45);
        const hairSway = Math.sin(t * 1.8 + 0.6) * 2.4;
        const flash = u.flashTimer > 0;

        let torsoLean = 0, frontArmAng = 0.25, backArmAng = -0.3, bowDraw = 0;
        if (u.poseState === 'charge') { torsoLean = -0.14 * dir; frontArmAng = -0.05; backArmAng = -0.75; bowDraw = 1.0; }
        else if (u.poseState === 'release') { torsoLean = -0.22 * dir; frontArmAng = -0.18; backArmAng = -1.25; bowDraw = 0.0; }
        else if (u.poseState === 'slash') { torsoLean = 0.28 * dir; frontArmAng = 1.3; backArmAng = -0.9; }
        else if (u.poseState === 'cast') { torsoLean = -0.08 * dir; frontArmAng = -1.25; backArmAng = -1.1; }

        ctx.save();
        // Flowing Twin Cloak
        ctx.fillStyle = flash ? '#fff' : u.cape;
        ctx.beginPath();
        ctx.moveTo(-6 * dir, -38 + breath);
        ctx.quadraticCurveTo(-28 * dir + capeSway, -20, -25 * dir + capeSway * 1.4, -2);
        ctx.lineTo(-10 * dir + capeSway * 0.7, -6);
        ctx.lineTo(-4 * dir, -24 + breath);
        ctx.closePath(); ctx.fill();

        ctx.fillStyle = flash ? '#fff' : u.accent;
        ctx.globalAlpha = flash ? 1 : 0.75;
        ctx.beginPath();
        ctx.moveTo(-4 * dir, -36 + breath);
        ctx.quadraticCurveTo(-19 * dir + capeSway * 0.8, -16, -15 * dir + capeSway, -1);
        ctx.lineTo(-2 * dir, -10);
        ctx.closePath(); ctx.fill();
        ctx.globalAlpha = 1;

        // Legs
        ctx.strokeStyle = flash ? '#fff' : '#0f172a'; ctx.lineWidth = 5.5; ctx.lineCap = 'round';
        ctx.beginPath(); ctx.moveTo(-4 * dir, -20); ctx.lineTo(-8 * dir, -10); ctx.lineTo(-7 * dir, 0); ctx.stroke();
        ctx.beginPath(); ctx.moveTo(4 * dir, -20); ctx.lineTo(7 * dir, -10); ctx.lineTo(8 * dir, 0); ctx.stroke();
        ctx.strokeStyle = flash ? '#fff' : u.color; ctx.lineWidth = 2;
        ctx.beginPath(); ctx.moveTo(-9 * dir, -4); ctx.lineTo(-5 * dir, -4); ctx.moveTo(6 * dir, -4); ctx.lineTo(10 * dir, -4); ctx.stroke();

        // Torso Pivot
        ctx.translate(0, -20 + breath);
        ctx.rotate(torsoLean);

        if (u.rigType === 'archer' && !flash) {
          ctx.save(); ctx.translate(-8 * dir, -16); ctx.rotate(-0.35 * dir);
          ctx.fillStyle = '#475569'; ctx.fillRect(-3, -12, 6, 16);
          ctx.strokeStyle = '#e0f2fe'; ctx.lineWidth = 1.5;
          ctx.beginPath(); ctx.moveTo(-1, -12); ctx.lineTo(-2, -18); ctx.moveTo(2, -12); ctx.lineTo(3, -17); ctx.stroke();
          ctx.restore();
        }

        ctx.fillStyle = flash ? '#fff' : u.armor;
        ctx.beginPath(); ctx.moveTo(-9, -20); ctx.lineTo(9, -20); ctx.lineTo(7, 2); ctx.lineTo(-7, 2); ctx.closePath(); ctx.fill();
        ctx.strokeStyle = flash ? '#fff' : u.color; ctx.lineWidth = 1.5; ctx.stroke();
        ctx.fillStyle = flash ? '#fff' : u.accent;
        ctx.beginPath(); ctx.ellipse(-7 * dir, -18, 6, 3.8, -0.25 * dir, 0, Math.PI * 2); ctx.fill();

        // Head + Hair Bangs
        ctx.save(); ctx.translate(0, -28);
        ctx.fillStyle = flash ? '#fff' : '#fde6d2';
        ctx.beginPath(); ctx.arc(0, 0, 8.2, 0, Math.PI * 2); ctx.fill();
        ctx.fillStyle = flash ? '#fff' : u.hair;
        ctx.beginPath();
        ctx.arc(0, -2, 9, Math.PI * 0.85, Math.PI * 2.15);
        ctx.lineTo(8 * dir + hairSway * 0.5, 2);
        ctx.lineTo(2 * dir + hairSway, -2);
        ctx.lineTo(-8 * dir, 3);
        ctx.closePath(); ctx.fill();
        if (!flash) { ctx.fillStyle = u.color; ctx.fillRect(2 * dir, -1, 2.8 * dir, 1.8); }
        ctx.restore();

        // Front Arm + Weapon
        ctx.save(); ctx.translate(5 * dir, -16); ctx.rotate(frontArmAng * dir);
        ctx.strokeStyle = flash ? '#fff' : u.armor; ctx.lineWidth = 4.5;
        ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(13 * dir, 0); ctx.stroke();
        ctx.translate(13 * dir, 0);

        if (u.rigType === 'archer') {
          ctx.strokeStyle = flash ? '#fff' : '#94a3b8'; ctx.lineWidth = 2.8;
          ctx.beginPath(); ctx.arc(-4 * dir, 0, 17, dir > 0 ? -1.2 : Math.PI - 1.2, dir > 0 ? 1.2 : Math.PI + 1.2); ctx.stroke();
          const pullX = (2 - bowDraw * 13) * dir;
          ctx.strokeStyle = bowDraw > 0 ? '#7dd3fc' : '#e2e8f0'; ctx.lineWidth = 1.4;
          ctx.beginPath(); ctx.moveTo(2 * dir, -15); ctx.lineTo(pullX, 0); ctx.lineTo(2 * dir, 15); ctx.stroke();
          if (bowDraw > 0.2) {
            ctx.save(); ctx.shadowColor = '#38bdf8'; ctx.shadowBlur = 10;
            ctx.strokeStyle = '#38bdf8'; ctx.lineWidth = 2.6;
            ctx.beginPath(); ctx.moveTo(pullX, 0); ctx.lineTo(24 * dir, 0); ctx.stroke();
            ctx.fillStyle = '#e0f2fe';
            ctx.beginPath(); ctx.moveTo(28 * dir, 0); ctx.lineTo(21 * dir, -4); ctx.lineTo(21 * dir, 4); ctx.closePath(); ctx.fill();
            ctx.restore();
          }
        } else if (u.rigType === 'samurai') {
          ctx.save(); ctx.shadowColor = u.color; ctx.shadowBlur = 10;
          ctx.strokeStyle = flash ? '#fff' : u.accent; ctx.lineWidth = 3.2;
          ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(26 * dir, -24); ctx.stroke(); ctx.restore();
        } else if (u.rigType === 'knight') {
          ctx.fillStyle = flash ? '#fff' : u.color; ctx.strokeStyle = '#fff'; ctx.lineWidth = 1.5;
          ctx.beginPath(); ctx.moveTo(0, -13); ctx.lineTo(12 * dir, -9); ctx.lineTo(10 * dir, 10); ctx.lineTo(0, 14); ctx.closePath(); ctx.fill(); ctx.stroke();
        } else if (u.rigType === 'mage') {
          ctx.strokeStyle = flash ? '#fff' : '#e2e8f0'; ctx.lineWidth = 2.5;
          ctx.beginPath(); ctx.moveTo(0, 14); ctx.lineTo(4 * dir, -24); ctx.stroke();
          ctx.fillStyle = flash ? '#fff' : u.color; ctx.beginPath(); ctx.arc(4 * dir, -26, 6, 0, Math.PI * 2); ctx.fill();
        } else {
          ctx.strokeStyle = flash ? '#fff' : '#fde047'; ctx.lineWidth = 2.2;
          ctx.beginPath(); ctx.arc(4 * dir, -6, 10, 0, Math.PI * 1.4); ctx.stroke();
        }
        ctx.restore();

        // Back Arm
        ctx.save(); ctx.translate(-4 * dir, -16); ctx.rotate(backArmAng * dir);
        ctx.strokeStyle = flash ? '#fff' : u.armor; ctx.lineWidth = 4;
        ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(11 * dir, 0); ctx.stroke();
        ctx.restore();

        ctx.restore();
      },

      drawPhysicalArrow(ctx, p) {
        const px = p.x + (p.tx - p.x) * p.progress;
        const py = p.y + (p.ty - p.y) * p.progress;
        const ang = Math.atan2(p.ty - p.y, p.tx - p.x);
        ctx.save();
        ctx.translate(px, py); ctx.rotate(ang);
        if (p.additive) ctx.globalCompositeOperation = 'lighter';

        ctx.strokeStyle = p.color; ctx.lineWidth = 2.5; ctx.globalAlpha = 0.78;
        ctx.beginPath();
        for (let x = -64; x <= -12; x += 4) {
          const y = Math.sin((x + p.progress * 180) * 0.18) * 7;
          if (x === -64) ctx.moveTo(x, y); else ctx.lineTo(x, y);
        }
        ctx.stroke(); ctx.globalAlpha = 1;

        if (p.img) {
          const w = 96, h = Math.max(24, (p.img.height / Math.max(1, p.img.width)) * w);
          ctx.drawImage(p.img, -w * 0.55, -h * 0.5, w, h);
        } else {
          ctx.shadowColor = p.color; ctx.shadowBlur = 14;
          ctx.strokeStyle = '#e0f2fe'; ctx.lineWidth = 3.6;
          ctx.beginPath(); ctx.moveTo(-34, 0); ctx.lineTo(20, 0); ctx.stroke();
          ctx.fillStyle = '#38bdf8';
          ctx.beginPath(); ctx.moveTo(-34, 0); ctx.lineTo(-44, -9); ctx.lineTo(-26, -2); ctx.closePath(); ctx.fill();
          ctx.beginPath(); ctx.moveTo(-34, 0); ctx.lineTo(-44, 9); ctx.lineTo(-26, 2); ctx.closePath(); ctx.fill();
          ctx.fillStyle = '#ffffff';
          ctx.beginPath(); ctx.moveTo(32, 0); ctx.lineTo(14, -8); ctx.lineTo(18, 0); ctx.lineTo(14, 8); ctx.closePath(); ctx.fill();
        }
        ctx.restore();
      },

      drawUnit(u, now, scaleMult = 1.0) {
        const isAlly = u.side === 'ally';
        const ux = u.x + u.offsetX + u.recoilX + u.tagOffsetX;
        const uy = u.y + u.offsetY;

        // Ground Shadow + Stage Ring
        bCtx.save();
        bCtx.fillStyle = 'rgba(0,0,0,0.6)';
        bCtx.beginPath(); bCtx.ellipse(ux, uy + 10, 40 * scaleMult, 12 * scaleMult, 0, 0, Math.PI * 2); bCtx.fill();
        bCtx.strokeStyle = isAlly ? '#38bdf8' : '#fb7185'; bCtx.lineWidth = 2.2;
        bCtx.beginPath(); bCtx.ellipse(ux, uy + 10, 44 * scaleMult, 13 * scaleMult, 0, 0, Math.PI * 2); bCtx.stroke();
        bCtx.restore();

        const asset = heroAssets[u.id];
        let spriteImg = null;
        if (asset) {
          if (u.animFrame >= 0 && asset.attackFrames && asset.attackFrames[u.animFrame]) spriteImg = asset.attackFrames[u.animFrame];
          else if (asset.portrait) spriteImg = asset.portrait;
        }

        let topY = uy - 140 * scaleMult;
        if (spriteImg) {
          // Foot-anchored subtle breathing & cloak shimmer for static portraits
          const breathScaleY = 1 + Math.sin(now * 0.004 + u.bobPhase) * 0.018;
          const breathScaleX = 1 - Math.sin(now * 0.004 + u.bobPhase) * 0.008;
          const targetH = Math.min(182, ch * 0.55) * scaleMult;
          const sc = targetH / Math.max(1, spriteImg.height);
          const drawW = spriteImg.width * sc;
          bCtx.save();
          bCtx.translate(ux, uy + 10);
          const faceDir = isAlly ? 1 : -1;
          bCtx.scale(faceDir * u.scaleX * breathScaleX, u.scaleY * breathScaleY);
          if (u.flashTimer > 0) bCtx.filter = 'brightness(3.5)';
          bCtx.drawImage(spriteImg, -drawW * 0.5, -targetH, drawW, targetH);
          bCtx.restore();
          topY = uy + 10 - targetH - 12;
        } else {
          bCtx.save();
          bCtx.translate(ux, uy + 10);
          bCtx.scale(2.0 * scaleMult * u.scaleX, 2.0 * scaleMult * u.scaleY);
          this.drawRig(bCtx, u, now);
          bCtx.restore();
        }

        // Overhead HP Bar + Name + Buffs
        const bw = 88 * scaleMult, bx = ux - bw / 2, by = Math.max(22, topY);
        bCtx.font = `900 ${Math.round(10.5 * scaleMult)}px sans-serif`; bCtx.textAlign = 'center';
        bCtx.fillStyle = '#fff'; bCtx.fillText(`${ELEMENTS[u.element].icon} ${u.name}`, ux, by - 12);
        bCtx.fillStyle = 'rgba(0,0,0,0.88)'; bCtx.fillRect(bx - 1, by - 1, bw + 2, 9);
        bCtx.fillStyle = isAlly ? '#4ade80' : '#f43f5e';
        bCtx.fillRect(bx, by, bw * Math.max(0, u.hp / u.maxHp), 7);
        if (u.shield > 0) { bCtx.fillStyle = '#fff'; bCtx.fillRect(bx, by, bw * Math.min(1, u.shield / u.maxHp), 3); }

        const tags = [];
        if (u.voidShield > 0) tags.push(`🛡×${u.voidShield}`);
        if (u.tagBonusAtk > 0) tags.push('攻+10%');
        if (u.buffs.immortal > 0) tags.push(`不死${u.buffs.immortal}`);
        if (u.buffs.dmgReduce > 0) tags.push(`減傷${u.buffs.dmgReduce}`);
        if (u.debuffs.defDown > 0) tags.push(`破防${u.debuffs.defDown}`);
        if (u.debuffs.burn > 0) tags.push(`灼燒${u.debuffs.burn}`);
        if (u.debuffs.stun > 0) tags.push(`眩暈${u.debuffs.stun}`);
        if (tags.length) {
          bCtx.font = 'bold 9px sans-serif'; bCtx.fillStyle = '#fde047';
          bCtx.fillText(tags.slice(0, 3).join(' '), ux, by + 18);
        }
      },

      drawBattlefield(now) {
        bCtx.save();
        bCtx.clearRect(0, 0, cw, ch);

        bCtx.translate(cw * 0.5 + state.camera.panX, ch * 0.55 + state.camera.panY);
        bCtx.scale(state.camera.zoom, state.camera.zoom);
        if (state.shake.mag > 0.2) {
          const sx = (Math.random() - 0.5) * state.shake.mag * (state.shake.vertical ? 0.5 : 1.9);
          const sy = (Math.random() - 0.5) * state.shake.mag * (state.shake.vertical ? 2.2 : 1.0);
          bCtx.translate(sx, sy);
        }
        bCtx.translate(-cw * 0.5, -ch * 0.55);

        // Arena Backdrop
        const bg = bCtx.createLinearGradient(0, 0, 0, ch);
        bg.addColorStop(0, '#070c1c'); bg.addColorStop(0.55, '#142042'); bg.addColorStop(0.75, '#0b1226'); bg.addColorStop(1, '#04060d');
        bCtx.fillStyle = bg; bCtx.fillRect(-100, -100, cw + 200, ch + 200);

        // Spotlight Floor Rings
        bCtx.strokeStyle = 'rgba(252, 227, 154, 0.14)'; bCtx.lineWidth = 1.5;
        bCtx.beginPath(); bCtx.ellipse(cw * 0.5, ch * 0.77, cw * 0.48, ch * 0.13, 0, 0, Math.PI * 2); bCtx.stroke();
        bCtx.strokeStyle = 'rgba(56, 189, 248, 0.12)'; bCtx.lineWidth = 1;
        bCtx.beginPath(); bCtx.ellipse(cw * 0.5, ch * 0.77, cw * 0.36, ch * 0.09, 0, 0, Math.PI * 2); bCtx.stroke();

        if (state.spotlightAlpha > 0.01) {
          bCtx.fillStyle = `rgba(0,0,0,${state.spotlightAlpha})`;
          bCtx.fillRect(-100, -100, cw + 200, ch + 200);
        }

        state.afterimages.forEach(a => {
          bCtx.save(); bCtx.globalAlpha = Math.max(0, a.life * 2); bCtx.fillStyle = a.color;
          bCtx.beginPath(); bCtx.ellipse(a.x, a.y, 22, 46, 0, 0, Math.PI * 2); bCtx.fill(); bCtx.restore();
        });
        state.castCircles.forEach(c => {
          const p = 1 - (c.life / c.maxLife);
          bCtx.save(); bCtx.globalAlpha = Math.max(0, 1 - p); bCtx.strokeStyle = c.color; bCtx.lineWidth = 3;
          bCtx.beginPath(); bCtx.ellipse(c.x, c.y, 32 + p * 46, 11 + p * 16, 0, 0, Math.PI * 2); bCtx.stroke(); bCtx.restore();
        });

        // Draw AOE Slide-In Benched Units (back row staggered)
        [...state.allies, ...state.enemies].forEach(u => {
          if (u.alive && state.aoeSlideTargets.has(u.id) && u.id !== state.activeAllyId && u.id !== state.activeEnemyId) {
            this.drawUnit(u, now, 0.82);
          }
        });

        // Draw Active 1v1 Heroes at 2.0x Heroic Scale
        const activeEnemy = BattleEngine.getUnit(state.activeEnemyId);
        const activeAlly = BattleEngine.getUnit(state.activeAllyId);
        if (activeEnemy && activeEnemy.alive) this.drawUnit(activeEnemy, now, 1.0);
        if (activeAlly && activeAlly.alive) this.drawUnit(activeAlly, now, 1.0);

        // Draw Off-Stage Assist Unit if active
        if (state.assistUnit && state.assistUnit.life > 0) {
          this.drawUnit(state.assistUnit.unit, now, 0.92);
        }

        // Projectiles & VFX (Additive Glow)
        state.projectiles.forEach(p => this.drawPhysicalArrow(bCtx, p));
        state.meteors.forEach(m => {
          const mx = m.x + (m.tx - m.x) * m.progress, my = m.y + (m.ty - m.y) * m.progress;
          bCtx.save(); bCtx.globalCompositeOperation = 'lighter';
          bCtx.fillStyle = m.color; bCtx.shadowColor = m.color; bCtx.shadowBlur = 18;
          bCtx.beginPath(); bCtx.moveTo(mx, my + 16); bCtx.lineTo(mx - 10, my - 8); bCtx.lineTo(mx, my - 26); bCtx.lineTo(mx + 10, my - 8); bCtx.closePath(); bCtx.fill(); bCtx.restore();
        });
        state.healPillars.forEach(h => {
          const a = Math.max(0, h.life / h.maxLife);
          bCtx.save(); bCtx.globalCompositeOperation = 'lighter'; bCtx.globalAlpha = a * 0.72;
          const hg = bCtx.createLinearGradient(h.x, h.y, h.x, h.y - 140);
          hg.addColorStop(0, h.color); hg.addColorStop(1, 'transparent');
          bCtx.fillStyle = hg; bCtx.fillRect(h.x - 28, h.y - 140, 56, 140); bCtx.restore();
        });
        state.hitRings.forEach(r => {
          const p = 1 - (r.life / r.maxLife), sc = 0.6 + p * 1.25;
          bCtx.save();
          if (r.additive) bCtx.globalCompositeOperation = 'lighter';
          bCtx.globalAlpha = Math.max(0, 1 - p);
          bCtx.translate(r.x, r.y); bCtx.rotate(r.rot + p * 2.4); bCtx.scale(sc, sc);
          if (r.img) bCtx.drawImage(r.img, -46, -46, 92, 92);
          else { bCtx.strokeStyle = r.color; bCtx.lineWidth = 5; bCtx.beginPath(); bCtx.arc(0, 0, 34, 0, Math.PI * 2); bCtx.stroke(); }
          bCtx.restore();
        });
        state.slashArcs.forEach(s => {
          bCtx.save(); bCtx.globalCompositeOperation = 'lighter'; bCtx.globalAlpha = Math.max(0, s.life * 4);
          bCtx.translate(s.x, s.y); bCtx.scale(s.dir || 1, 1);
          bCtx.strokeStyle = '#fff'; bCtx.shadowColor = s.color; bCtx.shadowBlur = 16; bCtx.lineWidth = 9;
          bCtx.beginPath(); bCtx.arc(0, 0, 48, -1.1, 1.1); bCtx.stroke(); bCtx.restore();
        });
        state.particles.forEach(p => {
          bCtx.fillStyle = p.color; bCtx.globalAlpha = Math.max(0, p.life * 1.8);
          bCtx.beginPath(); bCtx.arc(p.x, p.y, p.r, 0, Math.PI * 2); bCtx.fill();
        });
        bCtx.globalAlpha = 1;
        state.floatingTexts.forEach(ft => {
          bCtx.save(); bCtx.globalAlpha = Math.min(1, ft.life * 1.8); bCtx.textAlign = 'center';
          if (ft.sub) { bCtx.font = '900 11px sans-serif'; bCtx.fillStyle = '#fde047'; bCtx.fillText(ft.sub, ft.x, ft.y - ft.size); }
          bCtx.font = `900 ${ft.size}px sans-serif`;
          bCtx.lineWidth = 3.5; bCtx.strokeStyle = 'rgba(0,0,0,0.92)';
          bCtx.strokeText(ft.text, ft.x, ft.y); bCtx.fillStyle = ft.color; bCtx.fillText(ft.text, ft.x, ft.y);
          bCtx.restore();
        });

        bCtx.restore();
      },

      drawCutinFrame(now) {
        const c = state.activeCutin;
        if (!c || c.finished) return;
        const elapsed = now - c.startTime;
        const prog = Math.min(1, elapsed / c.duration);
        const rem = Math.max(0, (c.duration - elapsed) / 1000);
        document.getElementById('cutin-prog-fill').style.width = `${prog * 100}%`;
        document.getElementById('cutin-timer-label').textContent = `${rem.toFixed(1)}s`;

        // Synchronized Web Audio beats for silent baked frames
        if (!c.beat35 && prog >= 0.35) { c.beat35 = true; AudioEngine.cutinCharge(); }
        if (!c.beat75 && prog >= 0.75) { c.beat75 = true; AudioEngine.cutinPeak(); }

        const sw = cutinCanvas.width / dpr, sh = cutinCanvas.height / dpr;

        if (c.mode === 'baked') {
          const frame = c.frames[Math.min(c.frames.length - 1, Math.floor(prog * c.frames.length))];
          cCtx.clearRect(0, 0, sw, sh); cCtx.fillStyle = '#000'; cCtx.fillRect(0, 0, sw, sh);
          if (c.fitMode === 'widescreen') {
            const sc = sw / frame.width, dh = frame.height * sc;
            cCtx.drawImage(frame, 0, (sh - dh) * 0.5, sw, dh);
          } else {
            // Smart Full-Screen Pan (16:9 horizontal pan across progress)
            const sc = Math.max(sw / frame.width, sh / frame.height), dw = frame.width * sc, dh = frame.height * sc;
            cCtx.drawImage(frame, (sw - dw) * (0.18 + prog * 0.64), (sh - dh) * 0.5, dw, dh);
          }
          if (prog >= 0.98) BattleEngine.finishCutIn();
        } else if (c.mode === 'video') {
          if (elapsed >= c.duration || cutinVideo.ended) BattleEngine.finishCutIn();
        } else {
          const el = ELEMENTS[c.caster.element];
          cCtx.save(); cCtx.clearRect(0, 0, sw, sh);
          const bg = cCtx.createRadialGradient(sw * 0.5, sh * 0.45, 20, sw * 0.5, sh * 0.45, sh * 0.78);
          bg.addColorStop(0, el.glow); bg.addColorStop(0.55, '#090d1e'); bg.addColorStop(1, '#02040a');
          cCtx.fillStyle = bg; cCtx.fillRect(0, 0, sw, sh);
          cCtx.strokeStyle = `${el.color}88`;
          for (let i = 0; i < 20; i++) {
            const off = ((now * 1.6 + i * 87) % (sw + sh)) - sh * 0.3;
            cCtx.lineWidth = (i % 3) + 1;
            cCtx.beginPath(); cCtx.moveTo(off - 100, 0); cCtx.lineTo(off + 220, sh); cCtx.stroke();
          }
          cCtx.save(); cCtx.translate(sw * 0.5, sh * 0.38); cCtx.rotate(-0.07);
          cCtx.fillStyle = 'rgba(4,7,16,0.92)'; cCtx.fillRect(-sw, -54, sw * 2, 108);
          cCtx.strokeStyle = '#fce39a'; cCtx.lineWidth = 3; cCtx.strokeRect(-sw, -54, sw * 2, 108);
          const slide = (1 - Math.min(1, prog * 4)) * 110;
          cCtx.fillStyle = el.color;
          cCtx.beginPath(); cCtx.moveTo(-76 + slide, 0); cCtx.quadraticCurveTo(slide, -28, 82 + slide, -6); cCtx.quadraticCurveTo(slide, 20, -76 + slide, 0); cCtx.fill();
          cCtx.fillStyle = '#fff'; cCtx.beginPath(); cCtx.arc(10 + slide, -4, 11, 0, Math.PI * 2); cCtx.fill();
          cCtx.restore();
          if (prog > 0.78) { cCtx.fillStyle = `rgba(255,255,255,${Math.min(1, ((prog - 0.78) / 0.22) * 1.3)})`; cCtx.fillRect(0, 0, sw, sh); }
          cCtx.restore();
          if (prog >= 0.98) BattleEngine.finishCutIn();
        }
      }
    };

    // ============================================================================
    // MODULE 4: BattleEngine (1v1 Relay, AOE Slide-in, Assist, Swap CD, 4-Frame)
    // ============================================================================
    const BattleEngine = {
      getUnit(id) {
        return state.allies.find(u => u.id === id) || state.enemies.find(u => u.id === id);
      },

      createUnit(tpl, side) {
        return {
          ...tpl, side,
          hp: tpl.maxHp, shield: 0,
          voidShield: tpl.voidShieldInit || 0,
          immortalityUsed: false, alive: true,
          buffs: {}, debuffs: {},
          cds: [0, 1],
          atb: tpl.spd * 12,
          tagBonusAtk: 0,
          baseX: 0, baseY: 0, x: 0, y: 0,
          offsetX: 0, offsetY: 0, recoilX: 0, tagOffsetX: 0,
          scaleX: 1, scaleY: 1,
          flashTimer: 0, hurtTimer: 0, bobPhase: Math.random() * Math.PI * 2,
          acting: false, animFrame: -1, poseState: 'idle'
        };
      },

      updateAnchors() {
        state.allies.forEach(u => {
          u.baseX = cw * 0.27; u.baseY = ch * 0.76;
          if (!u.acting && !state.aoeSlideTargets.has(u.id)) { u.x = u.baseX; u.y = u.baseY; }
        });
        state.enemies.forEach(u => {
          u.baseX = cw * 0.73; u.baseY = ch * 0.72;
          if (!u.acting && !state.aoeSlideTargets.has(u.id)) { u.x = u.baseX; u.y = u.baseY; }
        });
      },

      initBattle() {
        state.allies = ALLY_ROSTER.map(t => this.createUnit(t, 'ally'));
        state.enemies = ENEMY_ROSTER.map(t => this.createUnit(t, 'enemy'));
        state.activeAllyId = 0;
        state.activeEnemyId = 5;
        state.manualSwapCd = 0;
        state.skillQueue = [];
        state.aoeSlideTargets.clear();
        state.assistUnit = null;
        state.particles = []; state.afterimages = []; state.projectiles = [];
        state.hitRings = []; state.slashArcs = []; state.meteors = [];
        state.healPillars = []; state.castCircles = []; state.floatingTexts = [];
        state.totalDmg = 0; state.speedProcs = 0; state.counterProcs = 0; state.tagIns = 0; state.ultCount = 0;
        state.activeCutin = null; state.spotlightAlpha = 0; state.hitStopTimer = 0;
        state.camera = { zoom: 1, targetZoom: 1, panX: 0, targetPanX: 0, panY: 0, targetPanY: 0 };

        // Total Speed Initiative bonus
        const allySpd = state.allies.reduce((s, u) => s + u.spd, 0);
        const enemySpd = state.enemies.reduce((s, u) => s + u.spd, 0);
        if (allySpd >= enemySpd) state.allies.forEach(u => u.atb += 80);
        else state.enemies.forEach(u => u.atb += 80);
        document.getElementById('spd-initiative-badge').textContent = `⚡ 總攻速 ${allySpd} vs ${enemySpd} (${allySpd >= enemySpd ? '我方先手' : '敵方先手'})`;

        this.updateAnchors();
        document.getElementById('result-overlay').classList.add('hidden');
        state.mode = 'BUSY';
        this.renderUI();
        setTimeout(() => this.beginNextTurn(), 350);
      },

      predictTurnOrder(count = 6) {
        const alive = [...state.allies, ...state.enemies].filter(u => u.alive);
        if (!alive.length) return [];
        const sim = alive.map(u => ({ id: u.id, side: u.side, name: u.name, spd: u.spd, atb: u.atb, element: u.element }));
        const order = [];
        for (let step = 0; step < count; step++) {
          let best = null, minTicks = Infinity;
          for (const s of sim) {
            const ticks = Math.max(0, (1000 - s.atb) / Math.max(1, s.spd));
            if (ticks < minTicks) { minTicks = ticks; best = s; }
          }
          if (!best) break;
          for (const s of sim) s.atb += s.spd * minTicks;
          best.atb -= 1000;
          order.push({ id: best.id, side: best.side, name: best.name, element: best.element });
        }
        return order;
      },

      advanceTurnOrder() {
        const alive = [...state.allies, ...state.enemies].filter(u => u.alive);
        if (!alive.length) return null;
        let best = null, minTicks = Infinity;
        for (const u of alive) {
          const ticks = Math.max(0, (1000 - u.atb) / Math.max(1, u.spd));
          if (ticks < minTicks) { minTicks = ticks; best = u; }
        }
        for (const u of alive) u.atb += u.spd * minTicks;
        best.atb -= 1000;
        return best;
      },

      tagIn(side, newId, suffix = '登場！', grantBonus = false, onDone = null) {
        const unit = this.getUnit(newId);
        if (!unit || !unit.alive) { if (onDone) onDone(); return; }
        const curId = side === 'ally' ? state.activeAllyId : state.activeEnemyId;
        if (curId === newId) { if (onDone) onDone(); return; }

        const oldUnit = this.getUnit(curId);
        const dir = side === 'ally' ? 1 : -1;
        AudioEngine.tagIn();
        state.tagIns++;

        if (oldUnit) {
          for (let k = 0; k < 3; k++) state.afterimages.push({ x: oldUnit.baseX - dir * (k * 26), y: oldUnit.baseY - 40, color: oldUnit.color, life: 0.25 });
        }

        if (side === 'ally') state.activeAllyId = newId;
        else state.activeEnemyId = newId;

        unit.x = unit.baseX; unit.y = unit.baseY;
        unit.tagOffsetX = -dir * 165;
        if (grantBonus && side === 'ally') {
          unit.tagBonusAtk = 0.10;
          this.spawnText(unit.baseX, unit.baseY - 125, '替換增益 攻+10%!', '#fde047', 13);
        }
        state.castCircles.push({ x: unit.baseX, y: unit.baseY + 8, color: unit.color, life: 0.35, maxLife: 0.35 });
        this.spawnParticles(unit.baseX, unit.baseY - 20, unit.color, 18, 180);
        showTagBanner(`「${unit.name} ${suffix}」`);
        this.renderUI();
        setTimeout(() => { if (onDone) onDone(); }, 270 / state.speed);
      },

      beginNextTurn() {
        if (this.checkEnd()) return;

        // 1. Check 3-Slot Skill Queue
        while (state.skillQueue.length > 0) {
          const q = state.skillQueue.shift();
          const hero = this.getUnit(q.heroId);
          if (hero && hero.alive && !hero.debuffs.stun && hero.cds[q.skillSlot] <= 0) {
            state.mode = 'BUSY';
            this.renderUI();
            this.tagIn('ally', hero.id, '預約登場！', false, () => {
              this.executeSkill(hero, q.skillSlot, () => this.finishTurn(hero));
            });
            return;
          }
        }

        // 2. Advance Turn Order
        const next = this.advanceTurnOrder();
        if (!next) return;
        for (let s = 0; s < 2; s++) if (next.cds[s] > 0) next.cds[s] = Math.max(0, next.cds[s] - 1);

        if (next.side === 'ally') {
          if (state.manualSwapCd > 0) state.manualSwapCd--;
          const runAlly = (actor) => {
            if (actor.debuffs.stun > 0) {
              this.spawnText(actor.baseX, actor.baseY - 115, '眩暈跳過!', '#fde047', 15);
              this.tickStatuses(actor);
              setTimeout(() => this.beginNextTurn(), 480 / state.speed);
              return;
            }
            if (state.autoBattle) {
              state.mode = 'BUSY'; this.renderUI();
              if (actor.cds[1] <= 0) this.executeSkill(actor, 1, () => this.finishTurn(actor));
              else if (actor.cds[0] <= 0) this.executeSkill(actor, 0, () => this.finishTurn(actor));
              else this.executeNormalAttack(actor, false, false, () => this.finishTurn(actor));
            } else {
              state.mode = 'WAIT_PLAYER';
              this.renderUI();
            }
          };

          if (state.relayMode === 'auto' && next.id !== state.activeAllyId) {
            state.mode = 'BUSY';
            this.tagIn('ally', next.id, '依序登場！', false, () => runAlly(next));
          } else {
            let active = this.getUnit(state.activeAllyId);
            if (!active || !active.alive) {
              active = next;
              this.tagIn('ally', next.id, '補位登場！', false, () => runAlly(active));
            } else runAlly(active);
          }
        } else {
          state.mode = 'BUSY';
          this.tagIn('enemy', next.id, '敵軍上場！', false, () => {
            if (next.debuffs.stun > 0) {
              this.spawnText(next.baseX, next.baseY - 115, '眩暈跳過!', '#fde047', 15);
              this.tickStatuses(next);
              setTimeout(() => this.beginNextTurn(), 480 / state.speed);
              return;
            }
            if (next.cds[1] <= 0) this.executeSkill(next, 1, () => this.finishTurn(next));
            else if (next.cds[0] <= 0) this.executeSkill(next, 0, () => this.finishTurn(next));
            else this.executeNormalAttack(next, false, false, () => this.finishTurn(next));
          });
        }
      },

      finishTurn(actor) {
        if (state.mode === 'ENDED') return;
        actor.tagBonusAtk = 0;
        this.tickStatuses(actor);
        if (this.checkEnd()) return;

        const curAlly = this.getUnit(state.activeAllyId);
        if (!curAlly || !curAlly.alive) {
          const nextA = state.allies.filter(u => u.alive).sort((a, b) => b.spd - a.spd)[0];
          if (nextA) this.tagIn('ally', nextA.id, '緊急補位！', true);
        }
        const curEnemy = this.getUnit(state.activeEnemyId);
        if (!curEnemy || !curEnemy.alive) {
          const nextE = state.enemies.filter(u => u.alive).sort((a, b) => b.spd - a.spd)[0];
          if (nextE) this.tagIn('enemy', nextE.id, '敵軍接替！', false);
        }

        this.renderUI();
        setTimeout(() => this.beginNextTurn(), 340 / state.speed);
      },

      // --- OFF-STAGE ASSIST / COUNTER CUT-IN ---
      triggerOffstageAssist(attacker, onDone) {
        const benched = state.allies.filter(u => u.alive && u.id !== state.activeAllyId && !u.debuffs.stun);
        if (!benched.length || Math.random() > 0.34) { if (onDone) onDone(); return; }
        const helper = benched[Math.floor(Math.random() * benched.length)];
        state.counterProcs++;
        AudioEngine.assist();
        showAssistBanner(`⚡ 離場援護反擊 · ${helper.name} 閃入支援！`);

        helper.x = cw * 0.16; helper.y = ch * 0.62;
        helper.tagOffsetX = -120;
        helper.poseState = helper.rigType === 'archer' ? 'release' : 'slash';
        state.assistUnit = { unit: helper, life: 0.55, maxLife: 0.55 };

        setTimeout(() => {
          if (attacker.alive) {
            state.projectiles.push({
              x: helper.x + 36, y: helper.y - 52, tx: attacker.x, ty: attacker.y - 54,
              color: helper.color, img: heroAssets[helper.id]?.projectile || null,
              additive: heroAssets[helper.id]?.additiveGlow !== false, progress: 0, duration: 0.16
            });
            this.resolveHit(helper, attacker, { mult: 0.72, isLethal: false });
            this.triggerShake(7, false);
          }
        }, 160 / state.speed);

        setTimeout(() => {
          helper.poseState = 'idle';
          state.assistUnit = null;
          this.renderUI();
          if (onDone) onDone();
        }, 520 / state.speed);
      },

      // --- NON-UNIFORM 4-FRAME RHYTHM & NORMAL ATTACK ---
      executeNormalAttack(attacker, isSpeedFollowup = false, isCounter = false, onDone = null) {
        const target = attacker.side === 'ally' ? this.getUnit(state.activeEnemyId) : this.getUnit(state.activeAllyId);
        if (!target || !target.alive) { if (onDone) onDone(); return; }

        const isLethal = Math.random() < attacker.lethalRate;
        if (isSpeedFollowup) { state.speedProcs++; this.spawnText(attacker.baseX, attacker.baseY - 125, '速攻!', '#fde047', 17); }
        if (isCounter) { state.counterProcs++; this.spawnText(attacker.baseX, attacker.baseY - 125, '反擊!', '#38bdf8', 17); }

        attacker.acting = true;
        const asset = heroAssets[attacker.id];
        const dir = attacker.side === 'ally' ? 1 : -1;
        const spd = state.speed;
        let done = false;

        const finish = () => {
          if (done) return; done = true;
          clearTimeout(state.actionWatchdog);
          attacker.acting = false; attacker.animFrame = -1; attacker.poseState = 'idle';
          attacker.x = attacker.baseX; attacker.y = attacker.baseY;
          attacker.offsetX = 0; attacker.scaleX = 1; attacker.scaleY = 1;
          this.resetCamera(); this.renderUI();
          if (this.checkEnd()) return;

          // Off-stage ally assist counter when enemy attacks!
          if (!isCounter && attacker.side === 'enemy' && attacker.alive) {
            this.triggerOffstageAssist(attacker, () => {
              if (!isSpeedFollowup && attacker.alive && !attacker.debuffs.stun && Math.random() < (attacker.spd / 115)) {
                this.executeNormalAttack(attacker, true, false, onDone);
              } else if (onDone) onDone();
            });
            return;
          }

          if (!isCounter && target.alive && !target.debuffs.stun && Math.random() < target.counterRate) {
            this.executeNormalAttack(target, false, true, () => {
              if (!isSpeedFollowup && attacker.alive && !attacker.debuffs.stun && Math.random() < (attacker.spd / 110)) {
                this.executeNormalAttack(attacker, true, false, onDone);
              } else if (onDone) onDone();
            });
            return;
          }
          if (!isSpeedFollowup && !isCounter && attacker.alive && !attacker.debuffs.stun && Math.random() < (attacker.spd / 110)) {
            this.executeNormalAttack(attacker, true, false, onDone);
            return;
          }
          if (onDone) onDone();
        };

        clearTimeout(state.actionWatchdog);
        state.actionWatchdog = setTimeout(finish, 2000);

        if (attacker.rigType === 'archer' || (asset?.attackFrames && asset.attackFrames.length >= 2)) {
          // Non-uniform 4-frame curve: 90ms -> 260ms -> 110ms -> 170ms
          // Frame 0: Step forward (90ms)
          attacker.animFrame = asset?.attackFrames ? 0 : -1;
          attacker.offsetX = dir * 8;

          setTimeout(() => {
            if (state.mode === 'ENDED') return;
            // Frame 1: Full draw tension (260ms) + camera push-in 1.18x
            attacker.poseState = 'charge';
            attacker.animFrame = asset?.attackFrames ? Math.min(1, asset.attackFrames.length - 1) : -1;
            attacker.offsetX = -dir * 12; attacker.scaleX = 0.94; attacker.scaleY = 1.06;
            this.focusCamera(attacker.baseX, attacker.baseY - 40, 1.18);
            AudioEngine.bowDraw();
            state.castCircles.push({ x: attacker.baseX, y: attacker.baseY + 8, color: '#38bdf8', life: 0.28, maxLife: 0.28 });
            this.spawnParticles(attacker.baseX + dir * 24, attacker.baseY - 58, '#7dd3fc', 10, 95);
          }, 90 / spd);

          setTimeout(() => {
            if (state.mode === 'ENDED') return;
            // Frame 2: Release + recoil (110ms) + physical additive arrow
            attacker.poseState = 'release';
            attacker.animFrame = asset?.attackFrames ? Math.min(2, asset.attackFrames.length - 1) : -1;
            attacker.offsetX = -dir * 22; attacker.scaleX = 1.09; attacker.scaleY = 0.92;
            this.focusCamera(target.baseX, target.baseY - 40, 1.14);
            AudioEngine.bowSnap();
            state.projectiles.push({
              x: attacker.baseX + dir * 42, y: attacker.baseY - 62,
              tx: target.baseX, ty: target.baseY - 58,
              color: ELEMENTS[attacker.element].color,
              img: asset?.projectile || null,
              additive: asset?.additiveGlow !== false,
              progress: 0, duration: 0.16 / spd
            });
          }, 350 / spd);

          setTimeout(() => {
            if (state.mode === 'ENDED') return;
            // Impact: 65ms Hit-stop + rotating additive hit ring + Frame 3 recovery (170ms)
            attacker.poseState = 'idle';
            attacker.animFrame = asset?.attackFrames ? Math.min(3, asset.attackFrames.length - 1) : -1;
            attacker.offsetX = 0; attacker.scaleX = 1; attacker.scaleY = 1;
            state.hitStopTimer = 0.065;
            this.triggerShake(9.5, false);
            this.resolveHit(attacker, target, { mult: 1.0, isLethal });
          }, 510 / spd);

          setTimeout(finish, 680 / spd);
        } else if (attacker.melee) {
          this.focusCamera(target.baseX, target.baseY - 40, 1.16);
          const tx = target.baseX - dir * 64, ty = target.baseY;
          for (let k = 1; k <= 3; k++) {
            const r = k / 4;
            state.afterimages.push({ x: attacker.baseX + (tx - attacker.baseX) * r, y: attacker.baseY - 45, color: attacker.color, life: 0.26 });
          }
          attacker.x = tx; attacker.y = ty; attacker.poseState = 'charge'; AudioEngine.swordSwing();
          setTimeout(() => {
            if (state.mode === 'ENDED') return;
            attacker.poseState = 'slash';
            state.slashArcs.push({ x: target.baseX, y: target.baseY - 52, color: attacker.color, life: 0.26, dir });
            state.hitStopTimer = 0.065; this.triggerShake(8.5, false);
            this.resolveHit(attacker, target, { mult: 1.0, isLethal });
          }, 180 / spd);
          setTimeout(finish, 460 / spd);
        } else {
          this.focusCamera(target.baseX, target.baseY - 40, 1.14);
          attacker.poseState = 'cast'; AudioEngine.magicCast();
          state.castCircles.push({ x: target.baseX, y: target.baseY + 8, color: attacker.color, life: 0.42, maxLife: 0.42 });
          state.meteors.push({ x: target.baseX - 36 * dir, y: target.baseY - 200, tx: target.baseX, ty: target.baseY - 52, color: attacker.color, progress: 0, duration: 0.26 / spd });
          setTimeout(() => {
            if (state.mode === 'ENDED') return;
            state.hitStopTimer = 0.065; this.triggerShake(8, true);
            this.resolveHit(attacker, target, { mult: 1.0, isLethal });
          }, 280 / spd);
          setTimeout(finish, 540 / spd);
        }
      },

      // --- AOE DYNAMIC MULTI-TARGET SLIDE-IN ---
      setupAoeFormation(units, side) {
        state.aoeSlideTargets.clear();
        const dir = side === 'enemy' ? 1 : -1;
        const baseX = side === 'enemy' ? cw * 0.73 : cw * 0.27;
        const offsets = [
          { dx: 0, dy: 0 },
          { dx: dir * 56, dy: -52 },
          { dx: -dir * 42, dy: -66 },
          { dx: dir * 72, dy: 28 },
          { dx: -dir * 48, dy: 24 }
        ];
        let idx = 1;
        units.forEach(u => {
          state.aoeSlideTargets.add(u.id);
          if (u.id === state.activeAllyId || u.id === state.activeEnemyId) {
            u.x = u.baseX; u.y = u.baseY;
          } else {
            const off = offsets[idx % offsets.length];
            idx++;
            u.x = baseX + off.dx;
            u.y = ch * 0.72 + off.dy;
            u.tagOffsetX = dir * 180; // slides in smoothly from side!
          }
        });
        state.camera.targetZoom = 0.72;
        state.camera.targetPanX = 0;
        state.camera.targetPanY = 0;
      },

      clearAoeFormation() {
        state.aoeSlideTargets.clear();
        this.updateAnchors();
        this.resetCamera();
      },

      executeSkill(caster, skillSlot, onDone) {
        const skill = caster.skills[skillSlot];
        caster.cds[skillSlot] = skill.cdMax;
        this.renderUI();

        if (skill.level === 'L3' && !state.skipL3) {
          state.ultCount++;
          this.startL3Cutin(caster, skill, false, null, () => {
            this.applySkillEffects(caster, skill, onDone);
          });
        } else {
          state.spotlightAlpha = 0.54;
          this.focusCamera(caster.baseX, caster.baseY - 40, 1.16);
          this.showL2Banner(caster, skill);
          AudioEngine.cutinStart();
          caster.poseState = caster.rigType === 'archer' ? 'charge' : 'cast';
          setTimeout(() => {
            l2Banner.classList.remove('show');
            this.applySkillEffects(caster, skill, () => {
              caster.poseState = 'idle'; state.spotlightAlpha = 0; this.resetCamera();
              if (onDone) onDone();
            });
          }, 560 / state.speed);
        }
      },

      showL2Banner(caster, skill) {
        const av = document.getElementById('l2-avatar');
        const asset = heroAssets[caster.id];
        const imgUrl = asset?.exprShoutUrl || asset?.avatarUrl;
        if (imgUrl) { av.src = imgUrl; av.classList.remove('hidden'); } else { av.classList.add('hidden'); }
        document.getElementById('l2-hero-name').textContent = `${ELEMENTS[caster.element].icon} ${caster.fullName || caster.name} · 技能發動`;
        document.getElementById('l2-skill-name').textContent = skill.name;
        document.getElementById('l2-tag').textContent = skill.tag;
        l2Banner.classList.add('show');
      },

      startL3Cutin(caster, skill, isWorkshopPreview = false, customVideoCfg = null, onPayoff = null) {
        const prevMode = state.mode;
        state.mode = 'CUTIN_PLAYING';
        AudioEngine.cutinStart();

        document.getElementById('cutin-hero-label').textContent = caster.fullName || caster.name;
        document.getElementById('cutin-quote-label').textContent = `「${skill.quote}」`;
        document.getElementById('cutin-skill-label').textContent = skill.name;
        document.getElementById('cutin-prog-fill').style.width = '0%';

        const vInfo = customVideoCfg || heroAssets[caster.id]?.video || null;
        cutinOverlay.classList.add('active');

        // Priority 1: Low-Memory Baked Canvas Frames
        if (vInfo && vInfo.bakedFrames && vInfo.bakedFrames.length >= 4) {
          cutinVideo.style.display = 'none';
          const durMs = Math.max(1800, Math.min(3400, ((vInfo.end - vInfo.start) / (vInfo.speed || 1.5)) * 1000));
          const watchdog = setTimeout(() => this.finishCutIn(), Math.min(3600, durMs + 250));
          state.activeCutin = {
            mode: 'baked', caster, skill, isWorkshopPreview, prevMode, onPayoff,
            frames: vInfo.bakedFrames, fitMode: vInfo.fitMode || 'pan',
            startTime: performance.now(), duration: durMs, watchdog, finished: false,
            beat35: false, beat75: false
          };
          return;
        }

        // Priority 2: Inline Muted Video + Hard 3.6s Wall-Clock Watchdog
        if (vInfo && vInfo.url) {
          const speed = Math.max(1.0, Math.min(2.0, vInfo.speed || 1.5));
          const startT = Math.max(0, vInfo.start || 2.0);
          const endT = Math.max(startT + 1.5, vInfo.end || Math.min(vInfo.duration || 8.5, startT + 4.5));
          const durMs = Math.max(1800, Math.min(3400, ((endT - startT) / speed) * 1000));
          cutinVideo.style.display = 'block';
          cutinVideo.muted = true; cutinVideo.playsInline = true; cutinVideo.controls = false;
          if (cutinVideo.src !== vInfo.url) { cutinVideo.src = vInfo.url; cutinVideo.load(); }
          try { cutinVideo.currentTime = startT; } catch (e) {}
          cutinVideo.playbackRate = speed;
          const p = cutinVideo.play(); if (p && p.catch) p.catch(() => {});
          const watchdog = setTimeout(() => this.finishCutIn(), 3600);
          state.activeCutin = { mode: 'video', caster, skill, isWorkshopPreview, prevMode, onPayoff, startTime: performance.now(), duration: durMs, watchdog, finished: false, beat35: false, beat75: false };
          return;
        }

        // Priority 3: Built-in Procedural Anime Cutscene
        cutinVideo.style.display = 'none';
        const durMs = 2400;
        const watchdog = setTimeout(() => this.finishCutIn(), 3600);
        state.activeCutin = { mode: 'procedural', caster, skill, isWorkshopPreview, prevMode, onPayoff, startTime: performance.now(), duration: durMs, watchdog, finished: false, beat35: false, beat75: false };
      },

      finishCutIn() {
        const c = state.activeCutin;
        if (!c || c.finished) { cutinOverlay.classList.remove('active'); cutinVideo.style.display = 'none'; return; }
        c.finished = true;
        clearTimeout(c.watchdog);
        try { cutinVideo.pause(); } catch (e) {}
        cutinVideo.style.display = 'none';
        cutinOverlay.classList.remove('active');
        state.activeCutin = null;

        whiteFlash.style.transition = 'none'; whiteFlash.style.opacity = '1';
        void whiteFlash.offsetWidth;
        whiteFlash.style.transition = 'opacity 260ms ease-out'; whiteFlash.style.opacity = '0';

        AudioEngine.cutinFlash();
        if (c.isWorkshopPreview) {
          state.mode = c.prevMode || 'WAIT_PLAYER';
          showToast('✅ 安全大招已自動白閃關閉！');
          return;
        }
        state.mode = 'BUSY';
        this.triggerShake(18, true);
        this.spawnParticles(cw * 0.5, ch * 0.5, ELEMENTS[c.caster.element].color, 48, 300);
        if (c.onPayoff) c.onPayoff();
      },

      applySkillEffects(caster, skill, onDone) {
        const allies = caster.side === 'ally' ? state.allies : state.enemies;
        const enemies = caster.side === 'ally' ? state.enemies : state.allies;
        const activeEnemy = caster.side === 'ally' ? this.getUnit(state.activeEnemyId) : this.getUnit(state.activeAllyId);

        if (skill.isSupport) {
          const aliveAllies = allies.filter(u => u.alive);
          this.setupAoeFormation(aliveAllies, caster.side);
          AudioEngine.heal();
          aliveAllies.forEach(t => {
            state.healPillars.push({ x: t.x, y: t.y, color: '#4ade80', life: 0.65, maxLife: 0.65 });
            if (skill.healPct) { const heal = Math.round(t.maxHp * skill.healPct); t.hp = Math.min(t.maxHp, t.hp + heal); this.spawnText(t.x, t.y - 88, `+${heal}`, '#4ade80', 16, '治癒'); }
            if (skill.cleanse) { t.debuffs = {}; this.spawnText(t.x, t.y - 110, '淨化!', '#38bdf8', 13); }
            if (skill.shieldAmt) { t.shield = Math.max(t.shield, skill.shieldAmt); this.spawnText(t.x, t.y - 102, `護盾+${skill.shieldAmt}`, '#e2e8f0', 13); }
            if (skill.buffs) skill.buffs.forEach(b => { t.buffs[b.type] = Math.max(t.buffs[b.type] || 0, b.turns); });
          });
          this.renderUI();
          setTimeout(() => { this.clearAoeFormation(); if (onDone) onDone(); }, 620 / state.speed);
          return;
        }

        const isAoe = (skill.targets || 1) >= 2;
        const aliveEnemies = enemies.filter(e => e.alive);
        const targets = isAoe ? aliveEnemies.slice(0, skill.targets) : (activeEnemy && activeEnemy.alive ? [activeEnemy] : aliveEnemies.slice(0, 1));
        if (!targets.length) { if (onDone) onDone(); return; }

        if (isAoe && targets.length > 1) {
          this.setupAoeFormation(targets, caster.side === 'ally' ? 'enemy' : 'ally');
        }

        const hits = skill.hits || 1, perHitMult = skill.mult / hits;
        const asset = heroAssets[caster.id];

        for (let h = 0; h < hits; h++) {
          setTimeout(() => {
            if (state.mode === 'ENDED') return;
            targets.forEach(t => {
              if (!t.alive) return;
              if (caster.rigType === 'archer') {
                state.projectiles.push({
                  x: caster.x + (caster.side === 'ally' ? 40 : -40), y: caster.y - 62,
                  tx: t.x, ty: t.y - 54, color: caster.color,
                  img: asset?.projectile || null, additive: asset?.additiveGlow !== false,
                  progress: 0, duration: 0.14
                });
              } else if (caster.rigType === 'mage') {
                state.meteors.push({ x: t.x - 30, y: t.y - 190, tx: t.x, ty: t.y - 50, color: caster.color, progress: 0, duration: 0.15 });
              } else {
                state.slashArcs.push({ x: t.x, y: t.y - 52, color: caster.color, life: 0.24, dir: caster.side === 'ally' ? 1 : -1 });
              }

              this.resolveHit(caster, t, { mult: perHitMult, pierce: !!skill.pierce, alwaysCrit: !!skill.alwaysCrit, ignoreDef: !!skill.ignoreDef, isUlt: skill.level === 'L3' });
              if (h === hits - 1 && t.alive) {
                if (skill.buffReduce) this.reduceBuffs(t, skill.buffReduce);
                if (skill.debuff && Math.random() < skill.debuff.chance) {
                  t.debuffs[skill.debuff.type] = Math.max(t.debuffs[skill.debuff.type] || 0, skill.debuff.turns);
                  this.spawnText(t.x, t.y - 115, { defDown: '破防!', burn: '灼燒!', stun: '眩暈!' }[skill.debuff.type], '#fde047', 13);
                }
              }
            });
            this.triggerShake(skill.level === 'L3' ? 12 : 7.5, true);
            this.renderUI();
            if (h === hits - 1) {
              setTimeout(() => { this.clearAoeFormation(); if (onDone) onDone(); }, 420 / state.speed);
            }
          }, (isAoe ? 220 : 40) + h * (135 / state.speed));
        }
      },

      resolveHit(attacker, target, opts = {}) {
        if (!target || !target.alive) return;
        const { mult = 1.0, pierce = false, alwaysCrit = false, ignoreDef = false, isLethal = false, isUlt = false } = opts;
        const asset = heroAssets[attacker.id];
        const visible = target.id === state.activeAllyId || target.id === state.activeEnemyId || state.aoeSlideTargets.has(target.id);

        if (visible) {
          state.hitRings.push({
            x: target.x, y: target.y - 54,
            img: asset?.hitVfx || null, additive: asset?.additiveGlow !== false,
            color: ELEMENTS[attacker.element].color, life: 0.36, maxLife: 0.36, rot: Math.random() * Math.PI
          });
          target.recoilX = target.side === 'enemy' ? 22 : -22;
        }

        if ((target.voidShield > 0 || target.buffs.immune > 0) && !pierce) {
          if (target.voidShield > 0) target.voidShield--;
          AudioEngine.block();
          if (visible) { this.spawnText(target.x, target.y - 95, '無效化!', '#93c5fd', 15); this.spawnParticles(target.x, target.y - 55, '#93c5fd', 12, 140); }
          return;
        }
        if (pierce && (target.voidShield > 0 || target.buffs.immune > 0) && visible) {
          this.spawnText(target.x, target.y - 122, '貫穿!', '#fb7185', 14);
        }

        const atkVal = attacker.atk * (1 + (attacker.tagBonusAtk || 0)) * (attacker.buffs.atkUp > 0 ? 1.35 : 1.0);
        const defVal = ignoreDef ? 0 : target.def * (target.debuffs.defDown > 0 ? 0.6 : 1.0);
        const el = getElementAdv(attacker.element, target.element);
        const isCrit = alwaysCrit || Math.random() < attacker.critRate;
        const isBlock = !isCrit && Math.random() < target.blockRate;

        let dmg = Math.max(55, (atkVal * 1.48 - defVal * 0.52)) * mult * el.mult;
        if (target.buffs.dmgReduce > 0) dmg *= 0.7;
        if (isCrit) dmg *= 1.6;
        if (isLethal) dmg *= 1.3;
        if (isBlock) dmg *= 0.5;
        dmg = Math.round(dmg * (0.94 + Math.random() * 0.12));

        this.applyRawHpLoss(target, dmg);
        target.flashTimer = 0.16;
        if (attacker.side === 'ally') state.totalDmg += dmg;

        if (visible) {
          if (isBlock) { AudioEngine.block(); this.spawnText(target.x, target.y - 82, dmg.toLocaleString(), '#60a5fa', 15, '格擋'); }
          else if (isCrit) { AudioEngine.hit(true); this.spawnText(target.x, target.y - 88, dmg.toLocaleString(), '#fb923c', isUlt ? 23 : 20, [isLethal ? '弱點' : '', el.label, '暴擊!'].filter(Boolean).join('·')); this.spawnParticles(target.x, target.y - 54, '#fb923c', 16, 200); }
          else if (isLethal) { AudioEngine.hit(true); this.spawnText(target.x, target.y - 86, dmg.toLocaleString(), '#38bdf8', 18, '弱點!'); }
          else { AudioEngine.hit(false); this.spawnText(target.x, target.y - 82, dmg.toLocaleString(), '#ffffff', 16, el.label); }
          this.spawnParticles(target.x, target.y - 54, ELEMENTS[attacker.element].color, isUlt ? 20 : 12, 175);
        }
      },

      applyRawHpLoss(target, dmg, color = null, badge = '') {
        if (!target.alive) return;
        let rem = dmg;
        if (target.shield > 0) { const abs = Math.min(target.shield, rem); target.shield -= abs; rem -= abs; }
        target.hp -= rem;
        target.hurtTimer = 0.55;
        if (target.hp <= 0) {
          if (target.buffs.immortal > 0) target.hp = 1;
          else if (target.hasImmortalityPassive && !target.immortalityUsed) {
            target.immortalityUsed = true; target.buffs.immortal = 2; target.hp = 1;
            this.spawnText(target.x, target.y - 118, '不死發動!', '#c084fc', 16);
          } else {
            target.hp = 0; target.alive = false;
            if (target.side === 'ally') state.skillQueue = state.skillQueue.filter(q => q.heroId !== target.id);
          }
        }
        if (badge) this.spawnText(target.x, target.y - 80, `-${dmg}`, color, 15, badge);
      },

      reduceBuffs(target, turns) {
        let reduced = false;
        Object.keys(target.buffs).forEach(k => {
          if (target.buffs[k] > 0) {
            target.buffs[k] -= turns; reduced = true;
            if (target.buffs[k] <= 0) {
              delete target.buffs[k];
              if (k === 'immortal' && target.hp <= 1) { target.hp = 0; target.alive = false; this.spawnText(target.x, target.y - 118, '不死解除!', '#f43f5e', 14); }
            }
          }
        });
        if (reduced) this.spawnText(target.x, target.y - 102, `推進-${turns}T!`, '#38bdf8', 13);
      },

      tickStatuses(unit) {
        if (!unit.alive) return;
        if (unit.debuffs.burn > 0) this.applyRawHpLoss(unit, Math.round(unit.maxHp * 0.08), '#fb7185', '灼燒');
        Object.keys(unit.buffs).forEach(k => {
          unit.buffs[k]--;
          if (unit.buffs[k] <= 0) { delete unit.buffs[k]; if (k === 'immortal' && unit.hp <= 1) { unit.hp = 0; unit.alive = false; } }
        });
        Object.keys(unit.debuffs).forEach(k => { unit.debuffs[k]--; if (unit.debuffs[k] <= 0) delete unit.debuffs[k]; });
      },

      checkEnd() {
        const allyAlive = state.allies.some(u => u.alive);
        const enemyAlive = state.enemies.some(u => u.alive);
        if (!allyAlive || !enemyAlive) {
          state.mode = 'ENDED';
          document.getElementById('res-icon').textContent = !enemyAlive ? '🏆' : '💀';
          document.getElementById('res-title').textContent = !enemyAlive ? '競技場勝利！' : '挑戰失敗';
          document.getElementById('stat-dmg').textContent = state.totalDmg.toLocaleString();
          document.getElementById('stat-proc').textContent = `${state.speedProcs} / ${state.counterProcs}`;
          document.getElementById('stat-ult').textContent = `${state.tagIns} / ${state.ultCount}`;
          document.getElementById('result-overlay').classList.remove('hidden');
          return true;
        }
        return false;
      },

      spawnText(x, y, text, color = '#fff', size = 16, sub = '') {
        state.floatingTexts.push({ x: x + (Math.random() - 0.5) * 20, y, vy: -56, text, sub, color, size, life: 0.95 });
      },
      spawnParticles(x, y, color, count = 16, speed = 190) {
        for (let i = 0; i < count; i++) {
          const a = Math.random() * Math.PI * 2, s = (0.35 + Math.random() * 0.85) * speed;
          state.particles.push({ x, y, vx: Math.cos(a) * s, vy: Math.sin(a) * s, r: Math.random() * 3.8 + 1.5, color, life: 0.36 + Math.random() * 0.3 });
        }
      },
      triggerShake(mag, vertical = false) { state.shake.mag = Math.max(state.shake.mag, mag); state.shake.vertical = vertical; },
      focusCamera(x, y, zoom = 1.18) { state.camera.targetZoom = zoom; state.camera.targetPanX = (cw * 0.5 - x) * 0.25; state.camera.targetPanY = (ch * 0.55 - y) * 0.14; },
      resetCamera() { state.camera.targetZoom = 1; state.camera.targetPanX = 0; state.camera.targetPanY = 0; },

      toggleQueue(heroId, skillSlot) {
        const idx = state.skillQueue.findIndex(q => q.heroId === heroId && q.skillSlot === skillSlot);
        if (idx !== -1) state.skillQueue.splice(idx, 1);
        else if (state.skillQueue.length < 3) state.skillQueue.push({ heroId, skillSlot });
        this.renderUI();
      },

      renderUI() {
        const order = this.predictTurnOrder(6);

        // 1. Timeline
        const tl = document.getElementById('turn-timeline');
        tl.innerHTML = '';
        order.forEach((o, i) => {
          const div = document.createElement('div');
          div.className = `turn-slot ${o.side} ${i === 0 ? 'now' : ''}`;
          div.innerHTML = `<div class="turn-slot-tag">${i === 0 ? 'NOW' : `#${i + 1}`}</div><div class="turn-slot-name">${ELEMENTS[o.element].icon}${o.name}</div>`;
          tl.appendChild(div);
        });

        // 2. 5-Enemy Mini Roster
        const er = document.getElementById('enemy-roster');
        er.innerHTML = '';
        state.enemies.forEach(e => {
          const isAct = e.id === state.activeEnemyId;
          const card = document.createElement('div');
          card.className = `enemy-mini ${isAct ? 'active-enemy' : ''} ${!e.alive ? 'dead' : ''}`;
          card.innerHTML = `
            <div style="display:flex; justify-content:space-between; align-items:center; font-size:8.5px; font-weight:900;">
              <span style="overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">${ELEMENTS[e.element].icon}${e.name}</span>
              ${isAct ? `<span style="color:#fb7185; font-size:8px;">🎯</span>` : ''}
            </div>
            <div class="mini-hp-track"><div class="mini-hp-fill" style="width:${Math.max(0, (e.hp / e.maxHp) * 100)}%; background:#f43f5e;"></div></div>
            <div style="font-size:7.5px; color:#cbd5e1; display:flex; justify-content:space-between;">
              <span>${e.voidShield > 0 ? `🛡${e.voidShield}` : (e.alive ? '待機' : '陣亡')}</span>
              <span style="color:#fde047;">${e.debuffs.defDown ? '破' : (e.debuffs.burn ? '灼' : (e.debuffs.stun ? '暈' : ''))}</span>
            </div>
          `;
          card.addEventListener('click', () => {
            if (!e.alive || state.mode === 'CUTIN_PLAYING' || state.mode === 'ENDED') return;
            AudioEngine.click();
            this.tagIn('enemy', e.id, '鎖定對決！', false);
          });
          er.appendChild(card);
        });

        // 3. Active Hero Command Deck
        const activeAlly = this.getUnit(state.activeAllyId);
        const label = document.getElementById('active-hero-label');
        const cmdGrid = document.getElementById('active-cmd-grid');
        if (activeAlly) {
          label.textContent = `${ELEMENTS[activeAlly.element].icon} ${activeAlly.name} 上場中 ${state.mode === 'WAIT_PLAYER' ? '· 請下達指令' : '· 演出中'}`;
          cmdGrid.innerHTML = '';

          const bBtn = document.createElement('button');
          bBtn.className = 'cmd-btn basic';
          bBtn.innerHTML = `<div style="font-size:12px; font-weight:900;">⚔️ 普攻</div><div style="font-size:8.5px; color:#bae6fd;">立即出擊</div>`;
          bBtn.addEventListener('click', () => {
            if (state.mode !== 'WAIT_PLAYER') return;
            AudioEngine.click(); state.mode = 'BUSY'; this.renderUI();
            this.executeNormalAttack(activeAlly, false, false, () => this.finishTurn(activeAlly));
          });
          cmdGrid.appendChild(bBtn);

          [0, 1].forEach(slot => {
            const sk = activeAlly.skills[slot], cd = activeAlly.cds[slot];
            const asset = heroAssets[activeAlly.id];
            const qIdx = state.skillQueue.findIndex(q => q.heroId === activeAlly.id && q.skillSlot === slot);
            const hasBaked = slot === 1 && !!asset?.video?.bakedFrames;
            const btn = document.createElement('button');
            btn.className = `cmd-btn ${slot === 1 ? 'l3' : 'l2'} ${qIdx !== -1 ? 'queued' : ''} ${cd > 0 ? 'on-cd' : ''}`;
            btn.innerHTML = `
              <div style="font-size:11px; font-weight:900; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:100%;">${slot === 1 ? '🌟' : '🔥'} ${sk.name}</div>
              <div style="font-size:8px; color:${hasBaked ? '#4ade80' : (slot === 1 ? '#fde047' : '#7dd3fc')};">${hasBaked ? '🎞️安全影格' : sk.tag}</div>
              ${qIdx !== -1 ? `<div class="cmd-qbadge">${qIdx + 1}</div>` : ''}
              ${cd > 0 ? `<div class="cmd-cd-mask">CD ${cd}</div>` : ''}
            `;
            btn.addEventListener('click', () => {
              if (cd > 0 || !activeAlly.alive || state.mode === 'ENDED') return;
              AudioEngine.click();
              if (state.mode === 'WAIT_PLAYER') {
                state.mode = 'BUSY'; this.renderUI();
                this.executeSkill(activeAlly, slot, () => this.finishTurn(activeAlly));
              } else this.toggleQueue(activeAlly.id, slot);
            });
            cmdGrid.appendChild(btn);
          });
        }

        // 4. 3-Slot Queue
        for (let i = 0; i < 3; i++) {
          const el = document.getElementById(`q-${i}`), item = state.skillQueue[i];
          if (item) { el.textContent = ELEMENTS[this.getUnit(item.heroId).element].icon; el.classList.add('filled'); }
          else { el.textContent = String(i + 1); el.classList.remove('filled'); }
        }

        // 5. 5-Hero Bench Bar (with 1-turn Swap Cooldown indicator)
        const bench = document.getElementById('ally-bench');
        bench.innerHTML = '';
        state.allies.forEach(h => {
          const isStage = h.id === state.activeAllyId;
          const rankIdx = order.findIndex(o => o.id === h.id);
          const rankText = isStage ? '上場' : (rankIdx === 0 ? '下位' : (rankIdx > 0 ? `#${rankIdx + 1}` : '待機'));
          const asset = heroAssets[h.id];
          const face = (h.hurtTimer > 0 && asset?.exprHurtUrl) ? asset.exprHurtUrl : (asset?.exprIdleUrl || asset?.avatarUrl);
          const swapLocked = !isStage && state.manualSwapCd > 0;

          const card = document.createElement('div');
          card.className = `bench-card ${isStage ? 'on-stage' : ''} ${swapLocked ? 'swap-locked' : ''} ${!h.alive ? 'dead' : ''}`;
          card.innerHTML = `
            <div class="bench-rank">${rankText}</div>
            <div class="bench-avatar">${face ? `<img src="${face}" style="width:100%; height:100%; object-fit:cover;" />` : ELEMENTS[h.element].icon}</div>
            <div style="font-size:8.5px; font-weight:900; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:100%;">${h.name}</div>
            <div class="mini-hp-track"><div class="mini-hp-fill" style="width:${Math.max(0, (h.hp / h.maxHp) * 100)}%; background:#4ade80;"></div></div>
            <div style="display:flex; align-items:center; justify-content:space-between; width:100%; font-size:7.5px; color:${swapLocked ? '#fb7185' : '#94a3b8'};">
              <span>${isStage ? (h.voidShield > 0 ? `🛡${h.voidShield}` : '控制中') : (swapLocked ? `換人CD:${state.manualSwapCd}` : '🔄換人')}</span>
              <div class="cd-dots">
                <div class="cd-dot ${h.cds[0] <= 0 && h.alive ? 'ready-l2' : ''}"></div>
                <div class="cd-dot ${h.cds[1] <= 0 && h.alive ? 'ready-l3' : ''}"></div>
              </div>
            </div>
          `;
          card.addEventListener('click', () => {
            if (!h.alive || state.mode === 'CUTIN_PLAYING' || state.mode === 'ENDED') return;
            if (isStage) { showToast(`${h.name} 已在場上！`); return; }
            if (state.mode === 'WAIT_PLAYER') {
              if (state.manualSwapCd > 0) {
                showToast(`⏳ 手動換人冷卻中 (剩 ${state.manualSwapCd} 回合)`);
                return;
              }
              state.manualSwapCd = 1;
              this.tagIn('ally', h.id, '替換上場！', true);
            } else {
              const slot = h.cds[1] <= 0 ? 1 : (h.cds[0] <= 0 ? 0 : -1);
              if (slot !== -1) {
                this.toggleQueue(h.id, slot);
                showToast(`已預約 ${h.name} 登場施放「${h.skills[slot].name}」`);
              } else showToast('該角色技能冷卻中');
            }
          });
          bench.appendChild(card);
        });
      }
    };

    // ============================================================================
    // MODULE 5: AssetWorkshop (10-Slot Assignment, Luminance De-fringe, Baker)
    // ============================================================================
    const AssetWorkshop = {
      tolerance: 36,
      additiveGlow: true,
      parsedItems: [],
      sandboxAnim: null,

      PART_ROLES: [
        { id: 'arrow',      label: '🏹 實體箭矢', color: '#38bdf8' },
        { id: 'ring',       label: '💥 命中光環', color: '#22d3ee' },
        { id: 'expr_shout', label: '😤 喊叫表情', color: '#fde047' },
        { id: 'expr_idle',  label: '🙂 待機表情', color: '#4ade80' },
        { id: 'expr_hurt',  label: '😣 受擊表情', color: '#fb7185' },
        { id: 'weapon',     label: '⚔️ 武器拆件', color: '#c084fc' },
        { id: 'ignore',     label: '✋ 忽略',     color: '#94a3b8' }
      ],

      initSelect() {
        const sel = document.getElementById('ws-hero-select');
        sel.innerHTML = '';
        ALL_ROSTER.forEach(h => {
          const sideTag = h.id < 5 ? '【我方】' : '【敵方】';
          const opt = document.createElement('option');
          opt.value = h.id;
          opt.textContent = `${sideTag}${ELEMENTS[h.element].icon} ${h.fullName} (${h.role})`;
          sel.appendChild(opt);
        });
        sel.addEventListener('change', () => {
          const h = ALL_ROSTER[Number(sel.value)] || ALL_ROSTER[0];
          document.getElementById('btn-ws-apply').textContent = `✅ 套用並寫入本機存檔（${h.name}）`;
        });
      },

      // Flood-fill background removal with cyan-glow protection
      chromaMatte(srcCanvas, tolerance = 36) {
        const w = srcCanvas.width, h = srcCanvas.height;
        const out = document.createElement('canvas'); out.width = w; out.height = h;
        const ctx = out.getContext('2d'); ctx.drawImage(srcCanvas, 0, 0);
        const imgData = ctx.getImageData(0, 0, w, h), d = imgData.data;
        const corners = [0, (w - 1) * 4, ((h - 1) * w) * 4, ((h - 1) * w + (w - 1)) * 4];
        let bgR = 0, bgG = 0, bgB = 0;
        corners.forEach(i => { bgR += d[i]; bgG += d[i + 1]; bgB += d[i + 2]; });
        bgR /= 4; bgG /= 4; bgB /= 4;
        const vis = new Uint8Array(w * h), q = new Int32Array(w * h);
        let head = 0, tail = 0;
        const dist = idx => Math.hypot(d[idx] - bgR, d[idx + 1] - bgG, d[idx + 2] - bgB);
        const isCyanGlow = idx => (d[idx + 2] - d[idx] > 28 && d[idx + 1] - d[idx] > 16);
        const push = (x, y) => { const p = y * w + x; if (vis[p]) return; const idx = p * 4; if (!isCyanGlow(idx) && dist(idx) <= tolerance) { vis[p] = 1; q[tail++] = p; } };
        for (let x = 0; x < w; x++) { push(x, 0); push(x, h - 1); }
        for (let y = 0; y < h; y++) { push(0, y); push(w - 1, y); }
        while (head < tail) {
          const p = q[head++], x = p % w, y = (p / w) | 0;
          d[p * 4 + 3] = 0;
          if (x > 0) push(x - 1, y); if (x < w - 1) push(x + 1, y);
          if (y > 0) push(x, y - 1); if (y < h - 1) push(x, y + 1);
        }
        ctx.putImageData(imgData, 0, 0);
        return out;
      },

      // Luminance De-fringe for glowing effects (eliminates gray halo on arrows/rings)
      defringeGlow(canvas) {
        const w = canvas.width, h = canvas.height;
        const out = document.createElement('canvas'); out.width = w; out.height = h;
        const ctx = out.getContext('2d'); ctx.drawImage(canvas, 0, 0);
        const imgData = ctx.getImageData(0, 0, w, h), d = imgData.data;
        for (let i = 0; i < d.length; i += 4) {
          if (d[i + 3] === 0) continue;
          const r = d[i], g = d[i + 1], b = d[i + 2];
          const maxC = Math.max(r, g, b), minC = Math.min(r, g, b);
          const sat = maxC - minC;
          if (sat < 24 && maxC < 235) {
            d[i + 3] = Math.round(d[i + 3] * (sat / 24) * 0.45);
          } else {
            d[i] = Math.min(255, Math.round(r * 0.85));
            d[i + 1] = Math.min(255, Math.round(g * 1.12));
            d[i + 2] = Math.min(255, Math.round(b * 1.18));
          }
        }
        ctx.putImageData(imgData, 0, 0);
        return out;
      },

      findDilatedCCL(canvas, rad = 3) {
        const sw = Math.min(240, canvas.width), sc = sw / canvas.width, sh = Math.max(1, Math.round(canvas.height * sc));
        const tmp = document.createElement('canvas'); tmp.width = sw; tmp.height = sh;
        const tCtx = tmp.getContext('2d'); tCtx.drawImage(canvas, 0, 0, sw, sh);
        const d = tCtx.getImageData(0, 0, sw, sh).data;
        const mask = new Uint8Array(sw * sh);
        for (let i = 0; i < sw * sh; i++) if (d[i * 4 + 3] >= 22) mask[i] = 1;
        const dil = new Uint8Array(sw * sh);
        if (rad > 0) {
          for (let y = 0; y < sh; y++) for (let x = 0; x < sw; x++) if (mask[y * sw + x]) {
            for (let dy = -rad; dy <= rad; dy++) { const ny = y + dy; if (ny < 0 || ny >= sh) continue; for (let dx = -rad; dx <= rad; dx++) { const nx = x + dx; if (nx >= 0 && nx < sw) dil[ny * sw + nx] = 1; } }
          }
        } else dil.set(mask);
        const vis = new Uint8Array(sw * sh), q = new Int32Array(sw * sh), boxes = [];
        for (let y = 0; y < sh; y++) for (let x = 0; x < sw; x++) {
          const idx = y * sw + x; if (vis[idx] || !dil[idx]) continue;
          let head = 0, tail = 0; vis[idx] = 1; q[tail++] = idx;
          let minX = sw, maxX = 0, minY = sh, maxY = 0, cnt = 0, cyan = 0, skin = 0;
          while (head < tail) {
            const p = q[head++], px = p % sw, py = (p / sw) | 0;
            if (mask[p]) {
              cnt++; if (px < minX) minX = px; if (px > maxX) maxX = px; if (py < minY) minY = py; if (py > maxY) maxY = py;
              const r = d[p * 4], g = d[p * 4 + 1], b = d[p * 4 + 2];
              if (b > 150 && g > 135 && (b + g - r * 1.3) > 130) cyan++;
              if (r > 180 && g > 130 && g < 230 && b > 100 && b < 210 && r > g && g > b) skin++;
            }
            for (const [nx, ny] of [[px - 1, py], [px + 1, py], [px, py - 1], [px, py + 1]]) {
              if (nx >= 0 && nx < sw && ny >= 0 && ny < sh) { const ni = ny * sw + nx; if (!vis[ni] && dil[ni]) { vis[ni] = 1; q[tail++] = ni; } }
            }
          }
          if (cnt >= 22 && maxX >= minX && maxY >= minY) {
            boxes.push({ x: Math.max(0, Math.floor(minX / sc) - 2), y: Math.max(0, Math.floor(minY / sc) - 2), w: Math.min(canvas.width, Math.ceil((maxX - minX + 1) / sc) + 4), h: Math.min(canvas.height, Math.ceil((maxY - minY + 1) / sc) + 4), area: cnt, cyanRatio: cyan / cnt, skinRatio: skin / cnt });
          }
        }
        return boxes.sort((a, b) => b.area - a.area);
      },

      crop(src, box) {
        const c = document.createElement('canvas'); c.width = Math.max(1, box.w); c.height = Math.max(1, box.h);
        c.getContext('2d').drawImage(src, box.x, box.y, box.w, box.h, 0, 0, box.w, box.h);
        return c;
      },

      sliceHorizontalFrames(clean, forcedCount = 0) {
        const w = clean.width, h = clean.height, d = clean.getContext('2d').getImageData(0, 0, w, h).data;
        const col = new Uint32Array(w);
        for (let x = 0; x < w; x++) { let c = 0; for (let y = 0; y < h; y++) if (d[(y * w + x) * 4 + 3] >= 26) c++; col[x] = c; }
        const trim = (x1, x2) => {
          let minX = x2, maxX = x1, minY = h, maxY = 0;
          for (let x = x1; x <= x2; x++) for (let y = 0; y < h; y++) if (d[(y * w + x) * 4 + 3] >= 26) {
            if (x < minX) minX = x; if (x > maxX) maxX = x; if (y < minY) minY = y; if (y > maxY) maxY = y;
          }
          return (maxX >= minX && maxY >= minY) ? { x: minX, y: minY, w: maxX - minX + 1, h: maxY - minY + 1 } : null;
        };
        let ranges = [];
        if (forcedCount > 0) {
          const step = w / forcedCount, cuts = [0];
          for (let i = 1; i < forcedCount; i++) {
            const mid = Math.round(i * step), r = Math.round(step * 0.16);
            let bx = mid, bv = Infinity;
            for (let x = Math.max(1, mid - r); x <= Math.min(w - 2, mid + r); x++) if (col[x] < bv) { bv = col[x]; bx = x; }
            cuts.push(bx);
          }
          cuts.push(w - 1);
          for (let i = 0; i < forcedCount; i++) ranges.push([cuts[i], cuts[i + 1]]);
        } else {
          let inSeg = false, s = 0;
          for (let x = 0; x < w; x++) {
            if (col[x] > 2 && !inSeg) { inSeg = true; s = x; }
            else if (col[x] <= 2 && inSeg) { inSeg = false; if (x - s > w * 0.06) ranges.push([s, x - 1]); }
          }
          if (inSeg && w - s > w * 0.06) ranges.push([s, w - 1]);
          const targetN = (w / h >= 1.55) ? 4 : Math.max(2, ranges.length);
          let guard = 0;
          while (guard++ < 6 && ranges.length < targetN) {
            let wi = -1, ww = 0;
            ranges.forEach((r, i) => { if (r[1] - r[0] > ww) { ww = r[1] - r[0]; wi = i; } });
            if (wi === -1 || ww < (w / targetN) * 1.3) break;
            const [a, b] = ranges[wi], mid = Math.round((a + b) / 2), span = Math.round((b - a) * 0.22);
            let bx = mid, bv = Infinity;
            for (let x = mid - span; x <= mid + span; x++) if (col[x] < bv) { bv = col[x]; bx = x; }
            ranges.splice(wi, 1, [a, bx], [bx + 1, b]);
          }
        }
        const boxes = ranges.map(r => trim(r[0], r[1])).filter(Boolean);
        const maxW = Math.max(...boxes.map(b => b.w), 1), maxH = Math.max(...boxes.map(b => b.h), 1);
        return boxes.map(b => {
          const crop = this.crop(clean, b), al = document.createElement('canvas'); al.width = maxW; al.height = maxH;
          al.getContext('2d').drawImage(crop, Math.round((maxW - crop.width) / 2), maxH - crop.height);
          return al;
        });
      },

      async analyzeImage(fileOrCanvas, name, fileKey, isDemo = false) {
        let src;
        if (fileOrCanvas instanceof HTMLCanvasElement) src = fileOrCanvas;
        else {
          const bmp = await createImageBitmap(fileOrCanvas);
          const sc = Math.min(1, 900 / Math.max(bmp.width, bmp.height));
          src = document.createElement('canvas'); src.width = Math.round(bmp.width * sc); src.height = Math.round(bmp.height * sc);
          src.getContext('2d').drawImage(bmp, 0, 0, src.width, src.height);
        }
        const clean = this.chromaMatte(src, this.tolerance);
        const rawBoxes = this.findDilatedCCL(clean, 0), dilBoxes = this.findDilatedCCL(clean, 3);
        const mainBoxes = dilBoxes.filter(b => b.area >= Math.max(26, (dilBoxes[0]?.area || 30) * 0.06));
        if (/rig|spine|plan|bone/i.test(name) || rawBoxes.length >= 16) return { kind: 'rigging_skip', name, fileKey, isDemo, src };
        if (mainBoxes.length === 1 && (clean.width / clean.height) < 1.45) {
          const crop = this.crop(clean, mainBoxes[0]), avS = Math.min(crop.width, Math.round(crop.height * 0.4));
          const av = document.createElement('canvas'); av.width = 120; av.height = 120;
          av.getContext('2d').drawImage(crop, (crop.width - avS) * 0.5, 0, avS, avS, 0, 0, 120, 120);
          return { kind: 'portrait', name, fileKey, isDemo, src, clean, canvas: crop, avatarUrl: av.toDataURL('image/png') };
        }
        const aspect = clean.width / clean.height;
        const bottoms = mainBoxes.map(b => b.y + b.h), tops = mainBoxes.map(b => b.y), heights = mainBoxes.map(b => b.h);
        if (aspect >= 1.45 && Math.max(...tops) < Math.min(...bottoms) && Math.min(...heights) >= clean.height * 0.48 && (Math.max(...bottoms) - Math.min(...bottoms)) < clean.height * 0.16) {
          const frames = this.sliceHorizontalFrames(clean, 0);
          return { kind: 'spritesheet', name, fileKey, isDemo, src, clean, frames, count: frames.length, overrideCount: 0 };
        }
        const parts = dilBoxes.slice(0, 12).map((b, i) => {
          let c = this.crop(clean, b), r = b.w / Math.max(1, b.h);
          let category = 'ignore';
          if (b.cyanRatio > 0.12 && r >= 1.9) { category = 'arrow'; c = this.defringeGlow(c); }
          else if (b.cyanRatio > 0.12 && r >= 0.6 && r <= 1.7) { category = 'ring'; c = this.defringeGlow(c); }
          else if (b.h / Math.max(1, b.w) >= 1.7) category = 'weapon';
          else if (b.skinRatio > 0.04 && r >= 0.65 && r <= 1.45) category = 'expr_idle';
          return { id: i, box: b, canvas: c, url: c.toDataURL('image/png'), category };
        });
        const exprs = parts.filter(p => p.category === 'expr_idle').sort((a, b) => a.box.x - b.box.x);
        if (exprs[1]) exprs[1].category = 'expr_shout';
        if (exprs[2]) exprs[2].category = 'expr_hurt';
        return { kind: 'parts', name, fileKey, isDemo, src, clean, parts };
      },

      async analyzeVideo(file, fileKey) {
        const url = URL.createObjectURL(file);
        scannerVideo.muted = true; scannerVideo.playsInline = true; scannerVideo.src = url; scannerVideo.load();
        await new Promise(res => { let d = false; const fin = () => { if (!d) { d = true; res(); } }; scannerVideo.onloadedmetadata = fin; setTimeout(fin, 1200); });
        const dur = Math.max(2, scannerVideo.duration || 10);
        return { kind: 'video', name: file.name, fileKey, url, duration: dur, start: Number((dur * 0.2).toFixed(1)), end: Number((dur * 0.85).toFixed(1)), speed: 1.5, fitMode: 'pan', bakedFrames: null, bakedUrls: null, kbSize: 0 };
      },

      // Low-Memory 420x236 JPEG Frame Baker with strict 650ms seek timeout
      async bakeLowMemFrames(item, progressCb) {
        scannerVideo.muted = true; scannerVideo.playsInline = true;
        if (scannerVideo.src !== item.url) { scannerVideo.src = item.url; scannerVideo.load(); }
        await new Promise(r => { if (scannerVideo.readyState >= 2) r(); else { scannerVideo.onloadeddata = r; setTimeout(r, 1000); } });

        const frameCount = 24, bw = 420, bh = 236;
        const fc = document.createElement('canvas'); fc.width = bw; fc.height = bh;
        const fCtx = fc.getContext('2d');
        const urls = [], imgs = [];
        let totalBytes = 0;

        for (let i = 0; i < frameCount; i++) {
          const t = item.start + (i / (frameCount - 1)) * Math.max(0.2, item.end - item.start);
          try {
            scannerVideo.currentTime = t;
            await new Promise(r => {
              let ok = false;
              const fin = () => { if (!ok) { ok = true; scannerVideo.removeEventListener('seeked', fin); requestAnimationFrame(r); } };
              scannerVideo.addEventListener('seeked', fin);
              setTimeout(fin, 650); // strict 650ms anti-hang timeout
            });
            fCtx.drawImage(scannerVideo, 0, 0, bw, bh);
            const dataUrl = fc.toDataURL('image/jpeg', 0.78);
            totalBytes += Math.round(dataUrl.length * 0.75);
            urls.push(dataUrl);
            imgs.push(await loadImgAsync(dataUrl));
          } catch (e) {}
          if (progressCb) progressCb(Math.round(((i + 1) / frameCount) * 100));
        }

        item.bakedUrls = urls;
        item.bakedFrames = imgs.filter(Boolean);
        item.kbSize = Math.round(totalBytes / 1024);
        return item.bakedFrames;
      },

      runSandboxShoot() {
        const sc = document.getElementById('sandbox-canvas'), ctx = sc.getContext('2d');
        let frames = null, proj = null, hitVfx = null;
        this.parsedItems.forEach(it => {
          if (it.kind === 'spritesheet') frames = it.frames;
          if (it.kind === 'parts') it.parts.forEach(p => { if (p.category === 'arrow') proj = p.canvas; if (p.category === 'ring') hitVfx = p.canvas; });
        });
        const startT = performance.now(); AudioEngine.bowDraw();
        let snapped = false, hitDone = false; cancelAnimationFrame(this.sandboxAnim);
        const step = now => {
          const el = now - startT;
          ctx.clearRect(0, 0, sc.width, sc.height); ctx.fillStyle = '#0b1124'; ctx.fillRect(0, 0, sc.width, sc.height);
          ctx.strokeStyle = 'rgba(252,227,154,0.18)'; ctx.beginPath(); ctx.moveTo(0, 102); ctx.lineTo(380, 102); ctx.stroke();
          const hitRecoil = (el > 510 && el < 720) ? Math.sin(((el - 510) / 210) * Math.PI) * 14 : 0;
          ctx.fillStyle = (el > 510 && el < 600) ? '#fff' : '#fb7185';
          ctx.beginPath(); ctx.arc(315 + hitRecoil, 62, 16, 0, Math.PI * 2); ctx.fill(); ctx.fillRect(305 + hitRecoil, 76, 20, 26);

          // Non-uniform rhythm: 0-90ms (F0), 90-350ms (F1), 350-510ms (F2), 510+ (F3)
          const fIdx = el < 90 ? 0 : (el < 350 ? 1 : (el < 510 ? 2 : 3));
          if (fIdx === 2 && !snapped) { snapped = true; AudioEngine.bowSnap(); }
          if (frames && frames.length) {
            const img = frames[Math.min(fIdx, frames.length - 1)], h = 84, w = img.width * (h / img.height);
            ctx.drawImage(img, 58 - w * 0.5, 102 - h, w, h);
          } else {
            ctx.save(); ctx.translate(65, 102);
            StageRenderer.drawRig(ctx, { ...ALLY_ROSTER[0], side: 'ally', bobPhase: 0, recoilX: 0, flashTimer: 0, poseState: fIdx === 1 ? 'charge' : (fIdx === 2 ? 'release' : 'idle') }, now);
            ctx.restore();
          }
          if (el >= 350 && el <= 510) {
            StageRenderer.drawPhysicalArrow(ctx, { x: 90, y: 66, tx: 315, ty: 66, color: '#38bdf8', img: proj, additive: this.additiveGlow, progress: (el - 350) / 160 });
          }
          if (el >= 510 && el <= 820) {
            if (!hitDone) { hitDone = true; AudioEngine.hit(true); }
            const p = (el - 510) / 310;
            ctx.save();
            if (this.additiveGlow) ctx.globalCompositeOperation = 'lighter';
            ctx.globalAlpha = 1 - p; ctx.translate(315, 66); ctx.rotate(p * 2.5); ctx.scale(0.6 + p, 0.6 + p);
            if (hitVfx) ctx.drawImage(hitVfx, -32, -32, 64, 64);
            else { ctx.strokeStyle = '#38bdf8'; ctx.lineWidth = 4; ctx.beginPath(); ctx.arc(0, 0, 24, 0, Math.PI * 2); ctx.stroke(); }
            ctx.restore();
          }
          if (el < 880) this.sandboxAnim = requestAnimationFrame(step);
        };
        this.sandboxAnim = requestAnimationFrame(step);
      },

      renderResults() {
        const wrap = document.getElementById('ws-results'); wrap.innerHTML = '';
        if (!this.parsedItems.length) {
          wrap.innerHTML = `<div style="text-align:center; font-size:11px; color:var(--text-sub); padding:14px;">尚未匯入素材，請點上方「批次上傳」或「⚡ 載入範例素材包」。</div>`;
          return;
        }
        this.parsedItems.forEach((item, idx) => {
          const card = document.createElement('div');
          card.style.cssText = 'background:rgba(15,23,42,0.95); border:1px solid #334155; border-radius:14px; padding:10px; display:flex; flex-direction:column; gap:7px;';
          if (item.kind === 'rigging_skip') {
            card.innerHTML = `<div style="font-size:11px; font-weight:900; color:#fbbf24;">📐 偵測到 Spine 規劃圖（已自動略過）</div>`;
          } else if (item.kind === 'portrait') {
            card.innerHTML = `<div style="font-size:11px; font-weight:900; color:#4ade80;">🧍 單人全身立繪（保色去背＋呼吸錨點）</div><div style="display:flex; align-items:center; gap:10px;"><div class="checker-bg" style="padding:4px; border-radius:10px;"><img src="${item.canvas.toDataURL()}" style="height:80px; display:block;" /></div><img src="${item.avatarUrl}" style="width:50px; height:50px; border-radius:50%; border:2px solid var(--gold-1); object-fit:cover;" /></div>`;
          } else if (item.kind === 'spritesheet') {
            card.innerHTML = `<div style="display:flex; justify-content:space-between; align-items:center;"><span style="font-size:11px; font-weight:900; color:var(--cyan-2);">🎞 攻擊序列（${item.count} 幀 · 非等速曲線）</span><div style="display:flex; gap:3px;">${[0, 4, 3, 2].map(n => `<button data-n="${n}" class="ws-fc btn btn-glass btn-xxs ${item.overrideCount === n ? 'btn-active' : ''}">${n === 0 ? '自動' : n + '格'}</button>`).join('')}</div></div><div style="display:flex; gap:6px; overflow-x:auto;">${item.frames.map(f => `<img src="${f.toDataURL()}" class="checker-bg" style="height:64px; border-radius:8px; border:1px solid #334155;" />`).join('')}</div>`;
            card.querySelectorAll('.ws-fc').forEach(b => b.addEventListener('click', () => { item.overrideCount = Number(b.dataset.n); item.frames = this.sliceHorizontalFrames(item.clean, item.overrideCount); item.count = item.frames.length; this.renderResults(); }));
          } else if (item.kind === 'parts') {
            card.innerHTML = `<div style="font-size:11px; font-weight:900; color:#c084fc;">🧩 拆件表（發光去灰邊 · 點標籤切換用途）</div><div id="ws-pg-${idx}" style="display:grid; grid-template-columns:repeat(3,1fr); gap:6px;"></div>`;
            const pg = card.querySelector(`#ws-pg-${idx}`);
            item.parts.forEach(pt => {
              const r = this.PART_ROLES.find(x => x.id === pt.category) || this.PART_ROLES[6];
              const cell = document.createElement('button');
              cell.style.cssText = 'background:#020617; border:1px solid #334155; border-radius:10px; padding:5px; cursor:pointer; display:flex; flex-direction:column; align-items:center; gap:4px;';
              cell.innerHTML = `<div class="checker-bg" style="width:100%; height:44px; border-radius:6px; display:flex; align-items:center; justify-content:center; padding:3px;"><img src="${pt.url}" style="max-width:100%; max-height:100%; object-fit:contain;" /></div><div style="font-size:8.5px; font-weight:900; color:${r.color};">${r.label}</div>`;
              cell.addEventListener('click', () => { AudioEngine.click(); pt.category = this.PART_ROLES[(this.PART_ROLES.findIndex(x => x.id === pt.category) + 1) % this.PART_ROLES.length].id; this.renderResults(); });
              pg.appendChild(cell);
            });
          } else if (item.kind === 'video') {
            const playDur = ((item.end - item.start) / item.speed).toFixed(1);
            card.innerHTML = `
              <div style="display:flex; justify-content:space-between; align-items:center;">
                <span style="font-size:11px; font-weight:900; color:var(--gold-1);">🎬 大招影片（實播 ${playDur}s）</span>
                <span style="font-size:9.5px; font-weight:800; color:${item.bakedFrames ? '#4ade80' : '#fbbf24'};">${item.bakedFrames ? `✅ ${item.bakedFrames.length}幀 (${item.kbSize}KB)` : '尚未烘焙'}</span>
              </div>
              <div style="display:grid; grid-template-columns:1fr 1fr; gap:6px; font-size:9.5px; color:#cbd5e1;">
                <label>起播 <b style="color:var(--cyan-2);">${item.start}s</b><input type="range" min="0" max="${(item.duration - 1.2).toFixed(1)}" step="0.1" value="${item.start}" style="width:100%;" class="ws-vs" /></label>
                <label>切出 <b style="color:var(--rose-1);">${item.end}s</b><input type="range" min="1.2" max="${item.duration.toFixed(1)}" step="0.1" value="${item.end}" style="width:100%;" class="ws-ve" /></label>
              </div>
              <div style="display:flex; gap:5px; flex-wrap:wrap;">
                <button class="ws-fit btn btn-glass btn-xxs btn-active">${item.fitMode === 'widescreen' ? '🎬 電影寬銀幕' : '📱 智慧滿版追焦'}</button>
                <button class="ws-bake btn btn-sky" style="flex:1; padding:7px; font-size:10px;">🎞️ 烘焙低記憶體安全影格</button>
                <button class="ws-vtest btn btn-gold" style="padding:7px 10px; font-size:10px;">▶ 試播</button>
              </div>
              <div class="ws-bake-bar hidden" style="height:6px; background:#0f172a; border-radius:99px; overflow:hidden;"><div class="ws-bake-fill" style="height:100%; width:0%; background:#4ade80;"></div></div>
            `;
            card.querySelector('.ws-vs').addEventListener('input', e => { item.start = Math.min(Number(e.target.value), item.end - 0.8); item.bakedFrames = null; this.renderResults(); });
            card.querySelector('.ws-ve').addEventListener('input', e => { item.end = Math.max(Number(e.target.value), item.start + 0.8); item.bakedFrames = null; this.renderResults(); });
            card.querySelector('.ws-fit').addEventListener('click', () => { item.fitMode = item.fitMode === 'widescreen' ? 'pan' : 'widescreen'; this.renderResults(); });
            card.querySelector('.ws-bake').addEventListener('click', async () => {
              const bar = card.querySelector('.ws-bake-bar'), fill = card.querySelector('.ws-bake-fill');
              bar.classList.remove('hidden');
              await this.bakeLowMemFrames(item, pct => { fill.style.width = `${pct}%`; });
              showToast(`✅ 烘焙完成 (${item.kbSize}KB JPEG)！`);
              this.renderResults();
            });
            card.querySelector('.ws-vtest').addEventListener('click', () => {
              AudioEngine.init();
              const h = ALL_ROSTER[Number(document.getElementById('ws-hero-select').value)] || ALL_ROSTER[0];
              BattleEngine.startL3Cutin(h, h.skills[1], true, item);
            });
          }
          wrap.appendChild(card);
        });
      }
    };

    // --- PYTHON SCRIPT & CODEX ---
    document.getElementById('python-code-box').value = `#!/usr/bin/env python3
# 七騎士 Re:BIRTH 離線批處理管線 (OpenCV + Pillow + FFmpeg)
import os, subprocess, cv2, numpy as np

def remove_bg_chroma_defringe(img_path, tol=36):
    img = cv2.imread(img_path, cv2.IMREAD_UNCHANGED)
    if img.shape[2] == 3: img = cv2.cvtColor(img, cv2.COLOR_BGR2BGRA)
    bg = np.mean([img[0,0,:3], img[0,-1,:3], img[-1,0,:3], img[-1,-1,:3]], axis=0)
    dist = np.linalg.norm(img[:,:,:3].astype(float) - bg, axis=2)
    cyan = (img[:,:,0].astype(int) - img[:,:,2].astype(int) > 28) & (img[:,:,1].astype(int) - img[:,:,2].astype(int) > 16)
    img[(dist <= tol) & (~cyan), 3] = 0
    return img

def bake_mp4_to_lowmem_jpeg(mp4_path, out_dir, start=2.0, dur=4.5, speed=1.5, fps=8):
    os.makedirs(out_dir, exist_ok=True)
    subprocess.run(["ffmpeg","-y","-ss",str(start),"-t",str(dur),"-i",mp4_path,"-vf",f"setpts=PTS/{speed},fps={fps},scale=420:236","-q:v","5",os.path.join(out_dir,"frame_%03d.jpg")], check=True)
`;

    document.getElementById('guide-content').innerHTML = `
      <div style="background:rgba(15,23,42,0.88); padding:10px; border-radius:12px; border:1px solid #334155;">
        <b style="color:#fde047;">🔄 1v1 動態輪換與核心機制</b><br>
        • <b>AOE 動態滑入</b>：施放 2～5 目標全體技或全隊群補時，鏡頭自動拉遠 0.72x 並讓離場隊友/敵人從側邊滑入承受打擊！<br>
        • <b>離場援護反擊</b>：敵人攻擊時，場下存活隊友有機率閃入側邊施放「援護反擊」，不打斷場上站位。<br>
        • <b>換人冷卻 (1T)</b>：點下方替換席可即時換人並獲得「攻+10% (1T)」，觸發 1 回合戰術冷卻防無腦狂切。<br>
        • <b>IndexedDB 自動存檔</b>：全 10 位我方與敵方角色欄位皆可於工坊套用素材並自動永久存檔。
      </div>
      ${ALL_ROSTER.map(h => `
        <div style="background:rgba(15,23,42,0.85); padding:8px; border-radius:12px; border:1px solid #334155;">
          <b style="color:${h.color};">${h.id < 5 ? '【我方】' : '【敵方】'}${ELEMENTS[h.element].icon} ${h.fullName}</b> (${h.role} · 速${h.spd})<br>
          • 1技 <b>${h.skills[0].name}</b>：${h.skills[0].tag}<br>
          • 2技 <b>${h.skills[1].name}</b>：${h.skills[1].tag}
        </div>
      `).join('')}
    `;

    // --- EVENT LISTENERS ---
    document.getElementById('btn-start-battle').addEventListener('click', () => {
      AudioEngine.init(); AudioEngine.click();
      document.getElementById('start-overlay').classList.add('hidden');
      state.started = true; resizeCanvases(); BattleEngine.initBattle();
    });
    document.getElementById('btn-relay-mode').addEventListener('click', e => {
      AudioEngine.click(); state.relayMode = state.relayMode === 'auto' ? 'manual' : 'auto';
      e.target.textContent = state.relayMode === 'auto' ? '輪換:依序上場' : '輪換:手動換人';
      showToast(state.relayMode === 'auto' ? '已切換：到順序自動上場' : '已切換：留場手動換人');
    });
    document.getElementById('btn-auto-mode').addEventListener('click', e => {
      AudioEngine.click(); state.autoBattle = !state.autoBattle;
      e.target.textContent = state.autoBattle ? '🤖自動' : '🎯手動';
      e.target.classList.toggle('btn-active', state.autoBattle);
      if (state.autoBattle && state.mode === 'WAIT_PLAYER') {
        const a = BattleEngine.getUnit(state.activeAllyId);
        if (a && a.alive) { state.mode = 'BUSY'; BattleEngine.executeNormalAttack(a, false, false, () => BattleEngine.finishTurn(a)); }
      }
    });
    document.getElementById('btn-speed').addEventListener('click', e => {
      AudioEngine.click(); state.speed = state.speed === 1 ? 2 : 1;
      e.target.textContent = `${state.speed}x`; e.target.classList.toggle('btn-active', state.speed > 1);
    });
    document.getElementById('btn-skip-l3').addEventListener('click', e => {
      AudioEngine.click(); state.skipL3 = !state.skipL3;
      e.target.classList.toggle('btn-active', state.skipL3);
      showToast(state.skipL3 ? '已開啟：跳過 L3 大招過場' : '已關閉：完整播放 L3 大招');
    });
    document.getElementById('btn-mute').addEventListener('click', e => { AudioEngine.muted = !AudioEngine.muted; e.target.textContent = AudioEngine.muted ? '🔇' : '🔊'; });
    document.getElementById('btn-guide').addEventListener('click', () => { AudioEngine.click(); document.getElementById('guide-modal').classList.remove('hidden'); });
    document.getElementById('btn-close-guide').addEventListener('click', () => document.getElementById('guide-modal').classList.add('hidden'));
    document.getElementById('btn-workshop').addEventListener('click', () => { AudioEngine.click(); AssetWorkshop.renderResults(); document.getElementById('workshop-modal').classList.remove('hidden'); });
    document.getElementById('btn-close-workshop').addEventListener('click', () => document.getElementById('workshop-modal').classList.add('hidden'));
    document.getElementById('btn-cutin-close').addEventListener('click', e => { e.stopPropagation(); BattleEngine.finishCutIn(); });
    cutinOverlay.addEventListener('click', () => BattleEngine.finishCutIn());

    document.getElementById('ws-tol-slider').addEventListener('input', e => { AssetWorkshop.tolerance = Number(e.target.value); document.getElementById('ws-tol-val').textContent = AssetWorkshop.tolerance; });
    document.getElementById('btn-ws-additive').addEventListener('click', e => {
      AssetWorkshop.additiveGlow = !AssetWorkshop.additiveGlow;
      e.target.textContent = AssetWorkshop.additiveGlow ? '✨發光去灰邊:開' : '✨發光去灰邊:關';
      e.target.classList.toggle('btn-active', AssetWorkshop.additiveGlow);
    });
    document.getElementById('btn-ws-rerun').addEventListener('click', async () => {
      for (let i = 0; i < AssetWorkshop.parsedItems.length; i++) {
        const it = AssetWorkshop.parsedItems[i];
        if (it.kind !== 'video' && it.src) AssetWorkshop.parsedItems[i] = await AssetWorkshop.analyzeImage(it.src, it.name, it.fileKey, it.isDemo);
      }
      AssetWorkshop.renderResults();
    });
    document.getElementById('btn-ws-demo').addEventListener('click', async () => {
      AudioEngine.init();
      const sheet = document.createElement('canvas'); sheet.width = 720; sheet.height = 240;
      const sc = sheet.getContext('2d'); sc.fillStyle = '#e2e5ec'; sc.fillRect(0, 0, 720, 240);
      for (let i = 0; i < 4; i++) { sc.save(); sc.translate(90 + i * 180, 215); sc.scale(2.2, 2.2); StageRenderer.drawRig(sc, { ...ALLY_ROSTER[0], side: 'ally', bobPhase: 0, recoilX: 0, flashTimer: 0, poseState: i === 1 ? 'charge' : (i === 2 ? 'release' : 'idle') }, 0); sc.restore(); }
      const parts = document.createElement('canvas'); parts.width = 500; parts.height = 220;
      const pc = parts.getContext('2d'); pc.fillStyle = '#e2e5ec'; pc.fillRect(0, 0, 500, 220);
      pc.fillStyle = '#38bdf8'; pc.fillRect(30, 55, 190, 12); pc.beginPath(); pc.moveTo(220, 44); pc.lineTo(255, 61); pc.lineTo(220, 78); pc.closePath(); pc.fill();
      pc.strokeStyle = '#38bdf8'; pc.lineWidth = 10; pc.beginPath(); pc.arc(390, 70, 38, 0, Math.PI * 2); pc.stroke();
      AssetWorkshop.parsedItems = [
        await AssetWorkshop.analyzeImage(sheet, '範例_4格拉弓.png', 'd_s', true),
        await AssetWorkshop.analyzeImage(parts, '範例_箭矢光環.png', 'd_p', true)
      ];
      AssetWorkshop.renderResults(); showToast('⚡ 已載入範例素材包！');
    });
    document.getElementById('btn-ws-export').addEventListener('click', () => { AssetDB.exportJSON(); showToast('📤 已匯出角色設定包 (.json)'); });
    document.getElementById('btn-ws-import').addEventListener('click', () => document.getElementById('json-import-input').click());
    document.getElementById('json-import-input').addEventListener('change', async e => {
      if (!e.target.files.length) return;
      try {
        const n = await AssetDB.importJSON(e.target.files[0]);
        BattleEngine.renderUI(); showToast(`📥 已成功匯入 ${n} 名角色設定！`);
      } catch (err) { showToast('❌ 匯入失敗，請確認 JSON 格式'); }
      e.target.value = '';
    });
    document.getElementById('btn-ws-clear-db').addEventListener('click', async () => {
      await AssetDB.clearAll(); BattleEngine.renderUI(); showToast('🗑️ 已清除本機 IndexedDB 存檔');
    });
    document.getElementById('btn-sandbox-shoot').addEventListener('click', () => { AudioEngine.init(); AssetWorkshop.runSandboxShoot(); });
    document.getElementById('btn-sandbox-ult').addEventListener('click', () => {
      AudioEngine.init();
      const vid = AssetWorkshop.parsedItems.find(it => it.kind === 'video') || null;
      const h = ALL_ROSTER[Number(document.getElementById('ws-hero-select').value)] || ALL_ROSTER[0];
      BattleEngine.startL3Cutin(h, h.skills[1], true, vid);
    });
    document.getElementById('ws-file-input').addEventListener('change', async e => {
      if (!e.target.files.length) return;
      const st = document.getElementById('ws-status'); st.classList.remove('hidden');
      AssetWorkshop.parsedItems = AssetWorkshop.parsedItems.filter(it => !it.isDemo);
      for (const f of Array.from(e.target.files)) {
        const key = `${f.name}_${f.size}`; if (AssetWorkshop.parsedItems.some(it => it.fileKey === key)) continue;
        st.textContent = `分析中：${f.name}...`;
        if (f.type.startsWith('video/')) AssetWorkshop.parsedItems.push(await AssetWorkshop.analyzeVideo(f, key));
        else if (f.type.startsWith('image/')) AssetWorkshop.parsedItems.push(await AssetWorkshop.analyzeImage(f, f.name, key, false));
      }
      st.classList.add('hidden'); AssetWorkshop.renderResults(); e.target.value = '';
    });
    document.getElementById('btn-ws-clear').addEventListener('click', () => { AssetWorkshop.parsedItems = []; AssetWorkshop.renderResults(); });
    document.getElementById('btn-ws-apply').addEventListener('click', async () => {
      const hid = Number(document.getElementById('ws-hero-select').value), target = heroAssets[hid];
      target.additiveGlow = AssetWorkshop.additiveGlow;
      AssetWorkshop.parsedItems.forEach(it => {
        if (it.kind === 'portrait') { target.portrait = it.canvas; target.portraitUrl = it.canvas.toDataURL('image/png'); target.avatarUrl = it.avatarUrl; }
        else if (it.kind === 'spritesheet') { target.attackFrames = it.frames; target.attackFrameUrls = it.frames.map(f => f.toDataURL('image/png')); if (!target.portrait) { target.portrait = it.frames[0]; target.portraitUrl = target.attackFrameUrls[0]; } }
        else if (it.kind === 'parts') it.parts.forEach(p => {
          if (p.category === 'arrow') { target.projectile = p.canvas; target.projectileUrl = p.url; }
          else if (p.category === 'ring') { target.hitVfx = p.canvas; target.hitVfxUrl = p.url; }
          else if (p.category === 'expr_idle') target.exprIdleUrl = p.url;
          else if (p.category === 'expr_shout') target.exprShoutUrl = p.url;
          else if (p.category === 'expr_hurt') target.exprHurtUrl = p.url;
        });
        else if (it.kind === 'video') target.video = { ...it };
      });
      await AssetDB.saveHero(hid);
      document.getElementById('workshop-modal').classList.add('hidden');
      BattleEngine.renderUI();
      showToast(`💾 已套用並存入 IndexedDB（${ALL_ROSTER[hid].name}）`);
    });
    document.getElementById('btn-ws-python').addEventListener('click', () => document.getElementById('python-modal').classList.remove('hidden'));
    document.getElementById('btn-close-python').addEventListener('click', () => document.getElementById('python-modal').classList.add('hidden'));
    document.getElementById('btn-copy-python').addEventListener('click', () => { const b = document.getElementById('python-code-box'); b.select(); document.execCommand('copy'); showToast('📋 已複製 Python 離線腳本！'); });
    [0, 1, 2].forEach(i => document.getElementById(`q-${i}`).addEventListener('click', () => { if (state.skillQueue[i]) { state.skillQueue.splice(i, 1); BattleEngine.renderUI(); } }));
    document.getElementById('btn-replay').addEventListener('click', () => BattleEngine.initBattle());

    // --- MAIN RENDER LOOP ---
    let lastTime = performance.now();
    function mainLoop(now) {
      requestAnimationFrame(mainLoop);
      const rawDt = Math.min(0.05, (now - lastTime) / 1000);
      lastTime = now;
      if (!state.started) return;

      if (state.mode === 'CUTIN_PLAYING' && state.activeCutin) {
        StageRenderer.drawCutinFrame(now);
        StageRenderer.drawBattlefield(now);
        return;
      }
      if (state.hitStopTimer > 0) { state.hitStopTimer -= rawDt; StageRenderer.drawBattlefield(now); return; }

      state.shake.mag *= Math.pow(0.04, rawDt);
      const camLerp = 1 - Math.pow(0.002, rawDt);
      state.camera.zoom += (state.camera.targetZoom - state.camera.zoom) * camLerp;
      state.camera.panX += (state.camera.targetPanX - state.camera.panX) * camLerp;
      state.camera.panY += (state.camera.targetPanY - state.camera.panY) * camLerp;

      if (state.assistUnit) {
        state.assistUnit.life -= rawDt;
        state.assistUnit.unit.tagOffsetX *= Math.pow(0.0005, rawDt);
        if (state.assistUnit.life <= 0) state.assistUnit = null;
      }

      state.projectiles = state.projectiles.filter(p => (p.progress += rawDt / (p.duration || 0.16)) < 1);
      state.meteors = state.meteors.filter(m => (m.progress += rawDt / (m.duration || 0.24)) < 1);
      state.healPillars = state.healPillars.filter(h => (h.life -= rawDt) > 0);
      state.hitRings = state.hitRings.filter(r => (r.life -= rawDt) > 0);
      state.afterimages = state.afterimages.filter(a => (a.life -= rawDt) > 0);
      state.castCircles = state.castCircles.filter(c => (c.life -= rawDt) > 0);
      state.slashArcs = state.slashArcs.filter(s => (s.life -= rawDt) > 0);
      state.particles = state.particles.filter(p => { p.x += p.vx * rawDt; p.y += p.vy * rawDt; return (p.life -= rawDt) > 0; });
      state.floatingTexts = state.floatingTexts.filter(f => { f.y += f.vy * rawDt; f.vy *= 0.94; return (f.life -= rawDt) > 0; });

      [...state.allies, ...state.enemies].forEach(u => {
        if (u.flashTimer > 0) u.flashTimer -= rawDt;
        if (u.hurtTimer > 0) u.hurtTimer -= rawDt;
        u.recoilX *= Math.pow(0.001, rawDt);
        u.tagOffsetX *= Math.pow(0.0005, rawDt);
        if (Math.abs(u.tagOffsetX) < 0.5) u.tagOffsetX = 0;
      });

      StageRenderer.drawBattlefield(now);
    }

    window.onload = async () => {
      AssetWorkshop.initSelect();
      resizeCanvases();
      await AssetDB.init();
      const restored = await AssetDB.loadAll();
      if (restored > 0) showToast(`💾 已自動還原 ${restored} 名角色素材！`);
      requestAnimationFrame(mainLoop);
    };
  </script>
</body>
</html>