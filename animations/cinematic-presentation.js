/* Native cinematic battle presentation. Visual only; never changes combat state. */
(function () {
  "use strict";
  if (window.GameCinematicPresentation) return;
  const timers = new Set();
  const styleId = "cinematic-presentation-styles";
  const reducedMotion = () => window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const css = [
    ".battle-shell.cine-camera-hit{animation:cineCameraHit .32s ease-out}",
    ".battle-shell.cine-camera-skill{animation:cineCameraSkill .55s ease-out}",
    ".battle-shell.cine-camera-ult{animation:cineCameraUlt .82s ease-out}",
    ".b-unit.cine-actor-attack{animation:cineActorAttack .34s ease-out}",
    ".b-unit.cine-actor-skill{animation:cineActorSkill .48s ease-out}",
    ".b-unit.cine-actor-ult{animation:cineActorUlt .7s ease-out}",
    ".b-unit.cine-actor-hit{animation:cineActorHit .28s ease-out}",
    ".b-unit.cine-actor-defend{animation:cineActorDefend .48s ease-out}",
    ".b-enemy.cine-enemy-impact{animation:cineEnemyImpact .32s ease-out}",
    ".cinematic-fx-layer{position:absolute;inset:0;z-index:40;overflow:hidden;pointer-events:none;border-radius:inherit;contain:layout paint}",
    ".cine-skill-title{position:absolute;left:50%;top:23%;transform:translate(-50%,-50%) scale(.88);max-width:88%;padding:8px 18px;border:1px solid rgba(137,224,255,.75);border-left:3px solid #8ceaff;border-right:3px solid #8ceaff;background:linear-gradient(90deg,transparent,rgba(4,20,43,.94) 18%,rgba(8,38,68,.96) 50%,rgba(4,20,43,.94) 82%,transparent);color:#e8fbff;text-align:center;font-size:clamp(12px,3.4vw,17px);font-weight:900;letter-spacing:.12em;text-shadow:0 0 14px #42cfff,0 2px 4px #001;white-space:nowrap;opacity:0;animation:cineTitleIn .72s ease-out forwards}",
    ".cine-skill-title small{display:block;margin-bottom:3px;color:#7de5ff;font-size:9px;letter-spacing:.2em}",
    ".cine-bow-draw{position:absolute;z-index:2;width:34px;height:54px;transform:translate(-50%,-50%) scaleX(.35);transform-origin:center;opacity:0;filter:drop-shadow(0 0 5px #5bdcff);animation:cineBowDraw .34s ease-out forwards}",
    ".cine-bow-draw svg{width:100%;height:100%;overflow:visible}",
    ".cine-bow-draw path{fill:none;stroke:#c9f7ff;stroke-width:2.4;stroke-linecap:round;stroke-linejoin:round}",
    "@keyframes cineBowDraw{0%{opacity:0;transform:translate(-50%,-50%) scaleX(.25)}35%{opacity:1;transform:translate(-50%,-50%) scaleX(1.08)}70%{opacity:1;transform:translate(-50%,-50%) scaleX(.92)}100%{opacity:0;transform:translate(-50%,-50%) scaleX(.35)}}",
    ".cine-arrow{position:absolute;z-index:3;height:5px;border-radius:4px;background:linear-gradient(90deg,rgba(125,224,255,.08),#d9fbff 72%,#fff);box-shadow:0 0 8px 2px #53cfff;transform-origin:0 50%;opacity:0;transition:transform .24s cubic-bezier(.18,.72,.2,1),opacity .04s linear}",
    ".cine-arrow:before{content:' ';position:absolute;left:12%;right:16%;top:1px;height:3px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.95));filter:blur(2px)}",
    ".cine-arrow:after{content:' ';position:absolute;right:-2px;top:50%;width:0;height:0;border-top:7px solid transparent;border-bottom:7px solid transparent;border-left:15px solid #e8fbff;transform:translateY(-50%);filter:drop-shadow(0 0 5px #4fd8ff)}",
    ".cine-impact{position:absolute;z-index:3;width:42px;height:42px;border-radius:50%;border:2px solid #c9f8ff;box-shadow:0 0 10px #65dcff,inset 0 0 14px #50bfff;transform:translate(-50%,-50%) scale(.2);opacity:0;animation:cineImpact .42s ease-out forwards}",
    ".cine-impact:before,.cine-impact:after{content:'';position:absolute;left:50%;top:50%;width:58px;height:2px;background:linear-gradient(90deg,transparent,#d8fbff,transparent);transform:translate(-50%,-50%) rotate(45deg)}",
    ".cine-impact:after{transform:translate(-50%,-50%) rotate(-45deg)}",
    ".cine-shield-ring{position:absolute;z-index:3;width:70px;height:70px;border-radius:50%;border:2px solid rgba(119,225,255,.9);box-shadow:0 0 18px #45cfff,inset 0 0 18px rgba(69,207,255,.4);transform:translate(-50%,-50%) scale(.55);opacity:0;animation:cineShield .5s ease-out forwards}",
    ".cine-charge-aura{position:absolute;z-index:1;width:86px;height:86px;border:1px solid rgba(113,226,255,.8);border-radius:50%;transform:translate(-50%,-50%) scale(.55);opacity:0;box-shadow:0 0 18px rgba(65,204,255,.48),inset 0 0 18px rgba(65,204,255,.24);animation:cineCharge .82s ease-out forwards}",
    ".cine-charge-aura:before,.cine-charge-aura:after{content:' ';position:absolute;inset:8px;border:1px dashed rgba(191,246,255,.82);border-radius:50%;transform:rotate(28deg)}",
    ".cine-charge-aura:after{inset:17px;border-style:solid;transform:rotate(-34deg)}",
    ".cine-charge-ultimate{width:118px;height:118px;border-width:2px;box-shadow:0 0 28px rgba(75,202,255,.72),inset 0 0 26px rgba(75,202,255,.4)}",
    ".cine-charge-particle{position:absolute;left:50%;top:-5px;width:6px;height:6px;border-radius:50%;background:#e6fcff;box-shadow:0 0 10px 3px #54d9ff;transform-origin:0 48px;animation:cineOrbit .7s linear infinite}",
    ".cine-charge-ultimate .cine-charge-particle{transform-origin:0 64px;width:8px;height:8px}",
    ".cine-ult-flash{position:absolute;inset:0;z-index:4;pointer-events:none;opacity:0;background:radial-gradient(circle at var(--impact-x,50%) var(--impact-y,50%),rgba(190,246,255,.7),rgba(57,165,255,.18) 18%,transparent 58%),rgba(1,8,24,.42);animation:cineUltFlash .72s ease-out forwards}",
    ".cine-ult-flash:after{content:' ';position:absolute;left:50%;top:50%;width:150%;height:2px;background:linear-gradient(90deg,transparent,#e4fbff,transparent);box-shadow:0 0 22px #52cfff;transform:translate(-50%,-50%) rotate(-18deg);animation:cineUltRay .72s ease-out forwards}",
    "@keyframes cineCharge{0%{opacity:0;transform:translate(-50%,-50%) scale(.42) rotate(-35deg)}28%{opacity:1}100%{opacity:0;transform:translate(-50%,-50%) scale(1.3) rotate(75deg)}}",
    "@keyframes cineOrbit{from{transform:rotate(0deg) translateX(34px)}to{transform:rotate(360deg) translateX(34px)}}",
    "@keyframes cineUltFlash{0%,100%{opacity:0}18%{opacity:1}48%{opacity:.8}}",
    "@keyframes cineUltRay{0%{opacity:0;transform:translate(-50%,-50%) rotate(-18deg) scaleX(.1)}28%{opacity:1}100%{opacity:0;transform:translate(-50%,-50%) rotate(-18deg) scaleX(1.1)}}",
    "@keyframes cineCameraHit{0%,100%{transform:translateX(0)}25%{transform:translateX(-4px)}55%{transform:translateX(3px)}78%{transform:translateX(-2px)}}",
    "@keyframes cineCameraSkill{0%,100%{filter:none}35%{filter:brightness(1.18) saturate(1.2)}}",
    "@keyframes cineCameraUlt{0%{filter:brightness(1)}22%{filter:brightness(1.35) saturate(1.35)}100%{filter:brightness(1)}}",
    "@keyframes cineActorAttack{0%{transform:translateX(0)}42%{transform:translateX(9px) scale(1.04)}100%{transform:translateX(0)}}",
    "@keyframes cineActorSkill{0%,100%{filter:none;transform:translateY(0)}45%{filter:brightness(1.55) drop-shadow(0 0 9px #55dfff);transform:translateY(-5px)}}",
    "@keyframes cineActorUlt{0%,100%{filter:none;transform:scale(1)}32%{filter:brightness(1.8) drop-shadow(0 0 15px #4bd8ff);transform:scale(1.08)}60%{transform:scale(1.03)}}",
    "@keyframes cineActorHit{0%,100%{filter:none;transform:translateX(0)}30%{filter:brightness(2) sepia(.3);transform:translateX(-5px)}60%{transform:translateX(3px)}}",
    "@keyframes cineActorDefend{0%,100%{filter:none}45%{filter:brightness(1.6) drop-shadow(0 0 12px #5bdcff)}}",
    "@keyframes cineEnemyImpact{0%,100%{filter:none}35%{filter:brightness(1.9) saturate(1.5)}}",
    "@keyframes cineTitleIn{0%{opacity:0;transform:translate(-50%,-50%) scale(.78)}18%{opacity:1;transform:translate(-50%,-50%) scale(1.03)}35%{transform:translate(-50%,-50%) scale(1)}78%{opacity:1}100%{opacity:0;transform:translate(-50%,-58%) scale(1)}}",
    "@keyframes cineImpact{0%{opacity:0;transform:translate(-50%,-50%) scale(.2)}25%{opacity:1}100%{opacity:0;transform:translate(-50%,-50%) scale(1.65)}}",
    "@keyframes cineShield{0%{opacity:0;transform:translate(-50%,-50%) scale(.55)}25%{opacity:1}100%{opacity:0;transform:translate(-50%,-50%) scale(1.25)}}",
    "@media(prefers-reduced-motion:reduce){.battle-shell.cine-camera-hit,.battle-shell.cine-camera-skill,.battle-shell.cine-camera-ult,.b-unit.cine-actor-attack,.b-unit.cine-actor-skill,.b-unit.cine-actor-ult,.b-unit.cine-actor-hit,.b-unit.cine-actor-defend,.b-enemy.cine-enemy-impact{animation-duration:.01ms}.cine-skill-title,.cine-arrow,.cine-impact,.cine-shield-ring{animation-duration:.01ms;transition-duration:.01ms}}"
  ].join("\n");

  function addStyles() {
    if (document.getElementById(styleId)) return;
    const style = document.createElement("style");
    style.id = styleId;
    style.textContent = css;
    document.head.appendChild(style);
  }
  function later(fn, ms) {
    const id = window.setTimeout(function () {
      timers.delete(id);
      try { fn(); } catch (error) { console.warn("[Cinematic presentation]", error); }
    }, ms);
    timers.add(id);
    return id;
  }
  function getLayer(shell) {
    let layer = shell.querySelector(":scope > .cinematic-fx-layer");
    if (!layer) {
      layer = document.createElement("div");
      layer.className = "cinematic-fx-layer";
      layer.setAttribute("aria-hidden", "true");
      shell.appendChild(layer);
    }
    return layer;
  }
  function animateClass(el, className, duration) {
    if (!el) return;
    el.classList.remove(className);
    void el.offsetWidth;
    el.classList.add(className);
    later(function () { el.classList.remove(className); }, duration);
  }
  function centerInShell(el, shell) {
    if (!el || !shell) return null;
    const a = el.getBoundingClientRect();
    const b = shell.getBoundingClientRect();
    if (!a.width || !a.height || !b.width || !b.height) return null;
    return { x: a.left + a.width / 2 - b.left, y: a.top + a.height / 2 - b.top };
  }
  function addImpact(layer, point, className) {
    if (!point) return;
    const node = document.createElement("div");
    node.className = className;
    node.style.left = point.x + "px";
    node.style.top = point.y + "px";
    layer.appendChild(node);
    later(function () { node.remove(); }, 650);
  }
  function showTitle(layer, unit, motion, skillName) {
    if (motion !== "skill" && motion !== "ult") return;
    const title = document.createElement("div");
    title.className = "cine-skill-title";
    const small = document.createElement("small");
    small.textContent = motion === "ult" ? "ULTIMATE ART" : "TACTICAL SKILL";
    const name = document.createElement("span");
    name.textContent = skillName || (unit && unit.name) || "未命名技能";
    title.append(small, name);
    layer.appendChild(title);
    later(function () { title.remove(); }, 820);
  }
  function archerBowCue(layer, actor, shell) {
    const image = actor && actor.querySelector("img");
    const point = centerInShell(image || actor, shell);
    if (!point) return null;
    const rect = (image || actor).getBoundingClientRect();
    const shellRect = shell.getBoundingClientRect();
    const cue = document.createElement("div");
    cue.className = "cine-bow-draw";
    cue.style.left = (rect.left - shellRect.left + rect.width * .78) + "px";
    cue.style.top = (rect.top - shellRect.top + rect.height * .43) + "px";
    cue.innerHTML = '<svg viewBox="0 0 34 54" aria-hidden="true"><path d="M7 3 Q31 27 7 51 M7 3 L7 51 M7 27 L29 27"/></svg>';
    layer.appendChild(cue);
    later(function () { cue.remove(); }, 420);
    return {
      x: rect.left - shellRect.left + rect.width * .78,
      y: rect.top - shellRect.top + rect.height * .43
    };
  }
  function chargeAura(layer, point, motion) {
    if (!point || reducedMotion()) return;
    const aura = document.createElement("div");
    aura.className = "cine-charge-aura" + (motion === "ult" ? " cine-charge-ultimate" : "");
    aura.style.left = point.x + "px";
    aura.style.top = point.y + "px";
    for (let i = 0; i < 3; i++) {
      const particle = document.createElement("span");
      particle.className = "cine-charge-particle";
      particle.style.animationDelay = (i * -0.22) + "s";
      aura.appendChild(particle);
    }
    layer.appendChild(aura);
    later(function () { aura.remove(); }, motion === "ult" ? 1050 : 900);
  }
  function ultimateFlash(layer, point) {
    if (!point || reducedMotion()) return;
    const flash = document.createElement("div");
    flash.className = "cine-ult-flash";
    flash.style.setProperty("--impact-x", point.x + "px");
    flash.style.setProperty("--impact-y", point.y + "px");
    layer.appendChild(flash);
    later(function () { flash.remove(); }, 760);
  }
  function projectile(layer, from, to, motion, onImpact) {
    if (!from || !to || reducedMotion()) {
      addImpact(layer, to, "cine-impact");
      if (typeof onImpact === "function") onImpact();
      return;
    }
    const dx = to.x - from.x;
    const dy = to.y - from.y;
    const distance = Math.max(1, Math.hypot(dx, dy));
    const angle = Math.atan2(dy, dx) * 180 / Math.PI;
    const arrow = document.createElement("div");
    arrow.className = "cine-arrow";
    arrow.style.left = from.x + "px";
    arrow.style.top = from.y + "px";
    arrow.style.width = distance + "px";
    arrow.style.transform = "rotate(" + angle + "deg) scaleX(0)";
    layer.appendChild(arrow);
    void arrow.offsetWidth;
    arrow.style.opacity = "1";
    arrow.style.transform = "rotate(" + angle + "deg) scaleX(1)";
    later(function () {
      arrow.remove();
      addImpact(layer, to, "cine-impact");
      if (typeof onImpact === "function") onImpact();
    }, motion === "ult" ? 290 : 235);
  }
  function play(args) {
    if (!args || !args.container || !document.body.contains(args.container)) return false;
    const shell = args.container.closest(".battle-shell");
    if (!shell) return false;
    addStyles();
    const layer = getLayer(shell);
    const motion = ["attack", "skill", "ult", "defend", "hit"].includes(args.motion) ? args.motion : "attack";
    const actor = args.container;
    let impactNotified = false;
    function notifyImpact() {
      if (impactNotified) return;
      impactNotified = true;
      if (typeof CustomEvent === "function") {
        actor.dispatchEvent(new CustomEvent("gamecinematicimpact", { detail: { motion: motion } }));
      }
    }
    const boss = shell.querySelector("#bossOrb");
    const enemy = shell.querySelector("#bEnemyWrap");
    animateClass(actor, "cine-actor-" + motion, reducedMotion() ? 90 : 700);
    if (motion === "hit") {
      animateClass(shell, "cine-camera-hit", 360);
      return true;
    }
    if (motion === "defend") {
      addImpact(layer, centerInShell(actor, shell), "cine-shield-ring");
      return true;
    }
    animateClass(shell, motion === "attack" ? "cine-camera-hit" : motion === "skill" ? "cine-camera-skill" : "cine-camera-ult",
      motion === "ult" ? 860 : motion === "skill" ? 600 : 360);
    showTitle(layer, args.unit, motion, args.skillName);
    const from = Number(args.characterId) === 1 && motion !== "defend" ? (archerBowCue(layer, actor, shell) || centerInShell(actor, shell)) : centerInShell(actor, shell);
    const to = centerInShell(boss || enemy, shell);
    if (motion === "skill" || motion === "ult") chargeAura(layer, from, motion);
    if (motion === "ult" && !reducedMotion()) {
      ultimateFlash(layer, to);
      later(function () { projectile(layer, from, to, "ult", notifyImpact); }, 210);
      later(function () { projectile(layer, from, to, "ult", notifyImpact); }, 300);
      later(function () { projectile(layer, from, to, "ult", notifyImpact); }, 390);
    } else {
      later(function () { projectile(layer, from, to, motion, notifyImpact); }, motion === "skill" ? 180 : 110);
    }
    if (enemy) later(function () { animateClass(enemy, "cine-enemy-impact", 360); }, motion === "ult" ? 450 : 330);
    return true;
  }
  function clear() {
    for (const id of timers) window.clearTimeout(id);
    timers.clear();
    document.querySelectorAll(".cinematic-fx-layer").forEach(function (node) { node.remove(); });
    document.querySelectorAll(".cine-bow-draw").forEach(function (node) { node.remove(); });
    document.querySelectorAll("[class*='cine-actor-'],.cine-camera-hit,.cine-camera-skill,.cine-camera-ult,.cine-enemy-impact").forEach(function (node) {
      Array.from(node.classList).filter(function (name) { return name.indexOf("cine-") === 0; }).forEach(function (name) { node.classList.remove(name); });
    });
  }
  window.GameCinematicPresentation = Object.freeze({ play: play, clear: clear, version: "1.2.0" });
})();