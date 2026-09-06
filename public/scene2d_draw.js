/* ============================================================================
   scene2d_draw.js — Ilustración histórica 2D (Canvas2D, sin WebGL)
   Dibuja personajes y ambientes (environment_type) con formas vectoriales,
   sombreado horneado y perfiles reales (CHAR_PROFILES / ENV_PROFILES) basados
   en docs/personajes.md y docs/escenografia.md. El fondo estático se cachea en
   un offscreen canvas (1 vez por escena/tamaño); las capas dinámicas
   (olas, fuego, niebla, multitud, banderas) se redibujan por frame.
   ========================================================================== */
(function () {
  "use strict";

  const Scene2D = {};

  /* ----------------------------- utilidades ------------------------------- */
  function hex(n) {
    if (typeof n === "string") return n;
    return "#" + (n & 0xffffff).toString(16).padStart(6, "0");
  }
  function lerpHex(a, b, t) {
    a = typeof a === "string" ? parseInt(a.slice(1), 16) : a;
    b = typeof b === "string" ? parseInt(b.slice(1), 16) : b;
    const ar = (a >> 16) & 255, ag = (a >> 8) & 255, ab = a & 255;
    const br = (b >> 16) & 255, bg = (b >> 8) & 255, bb = b & 255;
    const r = Math.round(ar + (br - ar) * t);
    const g = Math.round(ag + (bg - ag) * t);
    const bl = Math.round(ab + (bb - ab) * t);
    return "#" + ((r << 16) | (g << 8) | bl).toString(16).padStart(6, "0");
  }
  function shade(c, amt) { return lerpHex(c, amt < 0 ? "#000000" : "#ffffff", Math.abs(amt)); }
  function roundRect(ctx, x, y, w, h, r) {
    r = Math.min(r, w / 2, h / 2);
    ctx.beginPath();
    ctx.moveTo(x + r, y);
    ctx.arcTo(x + w, y, x + w, y + h, r);
    ctx.arcTo(x + w, y + h, x, y + h, r);
    ctx.arcTo(x, y + h, x, y, r);
    ctx.arcTo(x, y, x + w, y, r);
    ctx.closePath();
  }
  function ellipse(ctx, x, y, rx, ry) { ctx.beginPath(); ctx.ellipse(x, y, rx, ry, 0, 0, Math.PI * 2); ctx.fill(); }

  /* ======================================================================
     PERFILES DE PERSONAJES  (docs/personajes.md)
     skin/hair/shirt/pants en HEX; features: beard, mustache, glasses,
     hat (boina|quepis|yarey), star, gender, heightScale, gesture.
     ====================================================================== */
  const OLIVE = "#4B5320", OLIVE_D = "#3B4520", GOLD = "#D4AF37", BLACK = "#1A1A1A";
  const CHAR_PROFILES = {
    fidel:       { skin:"#C8996B", hair:BLACK, beard:true, hat:"boina", hatColor:BLACK, shirt:OLIVE, pants:OLIVE_D, gender:"m", h:1.07, gesture:"fist" },
    raul:        { skin:"#C8996B", hair:"#2B2B2B", beard:true, hat:"quepis", shirt:OLIVE, pants:OLIVE_D, gender:"m", h:0.93, gesture:"salute" },
    che:         { skin:"#C8996B", hair:"#5B3A29", beard:true, mustache:true, hat:"boina", hatColor:BLACK, star:true, shirt:OLIVE, pants:OLIVE_D, gender:"m", h:0.99, gesture:"cigar" },
    camilo:      { skin:"#C8996B", hair:BLACK, beard:true, beardLight:true, hat:"yarey", shirt:OLIVE, pants:OLIVE_D, gender:"m", h:1.0, gesture:"hatwave" },
    almeida:     { skin:"#8D5524", hair:BLACK, beard:true, shirt:OLIVE, pants:OLIVE_D, gender:"m", h:0.99, gesture:"fist" },
    abel:        { skin:"#C8996B", hair:BLACK, beard:false, shirt:OLIVE, pants:OLIVE_D, gender:"m", h:0.98, gesture:"none" },
    faustino:    { skin:"#C8996B", hair:"#2B2B2B", beard:true, shirt:OLIVE, pants:OLIVE_D, gender:"m", h:0.98, gesture:"none" },
    rene:        { skin:"#C8996B", hair:BLACK, beard:true, beardLight:true, shirt:OLIVE, pants:OLIVE_D, gender:"m", h:0.98, gesture:"none" },
    ameijeiras:  { skin:"#8D5524", hair:"#2B2B2B", beard:true, hat:"quepis", shirt:OLIVE, pants:OLIVE_D, gender:"m", h:0.9, gesture:"salute" },
    lionel:      { skin:"#C8996B", hair:"#2B2B2B", beard:false, glasses:true, shirt:"#F5F5F0", pants:"#1F1F1F", gender:"m", h:1.0, gesture:"none" },
    haydee:      { skin:"#C8996B", hair:"#2B2118", beard:false, shirt:"#B56576", pants:"#8C7A93", gender:"f", h:0.96, gesture:"none" },
    melba:       { skin:"#A9744F", hair:"#2B2118", beard:false, shirt:"#6E6E8A", pants:"#C0B0A0", gender:"f", h:0.98, gesture:"none" },
    celia:       { skin:"#C8996B", hair:"#2B2118", beard:false, shirt:OLIVE, pants:OLIVE_D, gender:"f", h:0.96, gesture:"none" },
    vilma:       { skin:"#C8996B", hair:"#2B2118", beard:false, shirt:OLIVE, pants:OLIVE_D, gender:"f", h:0.98, gesture:"none" },
    tete:        { skin:"#C8996B", hair:"#2B2118", beard:false, shirt:OLIVE, pants:OLIVE_D, gender:"f", h:0.9, gesture:"none" },
    anabetancourt:{ skin:"#C8996B", hair:"#3A2A1A", beard:false, shirt:"#C9B79C", pants:"#F0EAE0", gender:"f", h:0.96, gesture:"none" },
    frank:       { skin:"#C8996B", hair:BLACK, beard:false, shirt:"#E8E2D0", pants:"#2C2C34", bracelet:"#B22222", gender:"m", h:0.96, gesture:"none" },
    echeverria:  { skin:"#E8C9A0", hair:BLACK, beard:false, shirt:"#E8E2D0", pants:"#3A3A40", gender:"m", h:1.0, gesture:"armup" },
    fructuoso:   { skin:"#C8996B", hair:BLACK, beard:false, shirt:"#3A3A40", pants:"#E8E2D0", gender:"m", h:1.04, gesture:"fist" },
    hart:        { skin:"#C8996B", hair:"#3A2A1A", beard:false, shirt:"#F5F5F0", pants:"#2B2B2B", gender:"m", h:0.97, gesture:"none" },
    carlosrafael:{ skin:"#C8996B", hair:"#2B2B2B", beard:false, glasses:true, shirt:"#F5F5F0", pants:"#333333", gender:"m", h:0.95, gesture:"none" },
    dorticos:    { skin:"#C8996B", hair:"#2B2B2B", beard:false, glasses:true, shirt:"#F5F5F0", pants:"#2B2B2B", gender:"m", h:0.96, gesture:"none" },
    blas:        { skin:"#C8996B", hair:"#3A3A3A", beard:false, glasses:true, bald:true, shirt:"#F5F5F0", pants:"#333333", gender:"m", h:0.94, gesture:"point" },
    batista:     { skin:"#8D6E4E", hair:"#1A1A1A", beard:false, mustache:true, hat:"quepis", hairStyle:"curly", shirt:OLIVE, pants:OLIVE_D, gold:true, gender:"m", h:0.95, gesture:"none" },
    eisenhower:  { skin:"#E8C9A0", hair:"#D9D9D9", beard:false, mustache:true, bald:true, shirt:"#B7A26A", pants:"#1F2A44", gender:"m", h:1.0, gesture:"none" },
    kennedy:     { skin:"#F2D2B6", hair:"#5A3A24", beard:false, shirt:"#FFFFFF", pants:"#2E2E33", tie:"#6E1F2A", gender:"m", h:1.03, gesture:"armup" },
    jruschov:    { skin:"#DDB89A", hair:"#BFBFBF", beard:false, bald:true, shirt:"#F5F5F0", pants:"#2B2B2B", tie:"#7A2E1E", gender:"m", h:0.9, gesture:"fist" },
    narrador:    { skin:"#C8996B", hair:BLACK, beard:false, shirt:"#F5F5F0", pants:"#3A3A40", tie:"#6E1F2A", gender:"m", h:1.0, gesture:"none" },
    pueblo:      { skin:"#9A6E45", hair:"#1A1A1A", beard:false, shirt:"#E8E2D0", pants:"#2C2C34", gender:"m", h:0.96, gesture:"none" },
    campesino:   { skin:"#8A5A33", hair:BLACK, beard:false, hat:"yarey", shirt:"#D8CBA8", pants:"#5A6B32", gender:"m", h:0.98, gesture:"hatwave" },
    maestro:     { skin:"#C8996B", hair:"#1A1A1A", beard:false, shirt:"#EAF0E8", pants:"#9C8E5A", gender:"m", h:0.98, gesture:"point" },
    locutor:     { skin:"#C8996B", hair:"#1A1A1A", beard:false, shirt:"#FFFFFF", pants:"#9A9A9A", tie:"#1F4E79", gender:"m", h:1.0, gesture:"none" },
    miliciano:   { skin:"#8A5A33", hair:"#1A1A1A", beard:true, beardLight:true, hat:"boina", hatColor:OLIVE_D, shirt:OLIVE, pants:OLIVE_D, gender:"m", h:0.98, gesture:"fist" }
  };
  Scene2D.CHAR_PROFILES = CHAR_PROFILES;

  /* Mapeo alt-name → clave de perfil (robusto a mayúsculas/acentos) */
  const SPEAKER_ALIASES = [
    [/fidel|castro|comandante/, "fidel"],
    [/ra[uú]l/, "raul"],
    [/che|guevara|ernesto/, "che"],
    [/camilo|cienfuegos/, "camilo"],
    [/almeida/, "almeida"],
    [/abel|santamar[ií]a/, "abel"],
    [/faustino/, "faustino"],
    [/rene|ramos latour|daniel/, "rene"],
    [/ameijeiras|tomegu[ií]n/, "ameijeiras"],
    [/lionel|soto/, "lionel"],
    [/hayd[eé]e|santamar[ií]a/, "haydee"],
    [/melba|hern/, "melba"],
    [/celia|s[aá]nchez/, "celia"],
    [/vilma|esp[ií]n/, "vilma"],
    [/tet[eé]|puebla/, "tete"],
    [/ana betancourt|anabetancourt/, "anabetancourt"],
    [/frank|pa[ií]s/, "frank"],
    [/echeverr|manzanita/, "echeverria"],
    [/fructuoso/, "fructuoso"],
    [/hart/, "hart"],
    [/carlos rafael/, "carlosrafael"],
    [/dortic|osvaldo/, "dorticos"],
    [/blas|roca/, "blas"],
    [/batista/, "batista"],
    [/eisenhower|ike/, "eisenhower"],
    [/kennedy/, "kennedy"],
    [/jruschov|khrushchev|nikita/, "jruschov"],
    [/narrad|voice|voz/, "narrador"],
    [/pueblo|multitud|gente/, "pueblo"],
    [/campesino|guajiro/, "campesino"],
    [/maestro|alfabet|conrado/, "maestro"],
    [/locutor|radio/, "locutor"],
    [/miliciano|milicia/, "miliciano"]
  ];
  Scene2D.resolveCharId = function (name) {
    if (!name) return "narrador";
    const n = String(name).toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "");
    for (const [re, id] of SPEAKER_ALIASES) if (re.test(n)) return id;
    return "narrador";
  };

  /* --------------------------- pintar figura ------------------------------ */
  function paintFigure(o) {
    const ctx = o.ctx, footY = o.footY;
    const H = o.H * (o.h || 1);
    const facing = o.facing || 1;
    const t = o.t || 0;
    if (o.alpha != null && o.alpha < 1) ctx.globalAlpha = o.alpha;
    const skin = o.skin || "#C8996B";
    const skinShade = shade(skin, -0.12);
    const shirt = o.shirt || "#4B5320";
    const pants = o.pants || "#3B4520";
    const hair = o.hair || "#1A1A1A";
    const isF = o.gender === "f";
    const sway = Math.sin(t * 0.8) * H * 0.005;
    const cx = o.cx + sway;
    const breath = Math.sin(t * 2.2) * H * 0.012;
    const topY = footY - H;
    const headR = H * 0.115;
    const headCY = topY + headR + breath * 0.5;
    const neckH = H * 0.045;
    const shoulderY = headCY + neckH + H * 0.02 + breath;
    const hipY = footY - H * 0.42;
    const torsoW = H * (isF ? 0.19 : 0.22);
    const legW = H * 0.085;

    // sombra de contacto
    ctx.fillStyle = "rgba(0,0,0,0.22)";
    ellipse(ctx, cx, footY + H * 0.01, torsoW * 1.1, H * 0.035);

    // piernas / falda
    if (isF) {
      const skirtBot = footY - H * 0.16;
      ctx.fillStyle = pants;
      ctx.beginPath();
      ctx.moveTo(cx - torsoW * 0.5, hipY);
      ctx.lineTo(cx + torsoW * 0.5, hipY);
      ctx.lineTo(cx + torsoW * 0.95, skirtBot);
      ctx.lineTo(cx - torsoW * 0.95, skirtBot);
      ctx.closePath(); ctx.fill();
      ctx.fillStyle = skin;
      roundRect(ctx, cx - torsoW * 0.42 - legW * 0.2, skirtBot, legW, footY - skirtBot, legW * 0.4); ctx.fill();
      roundRect(ctx, cx + torsoW * 0.42 - legW * 0.8, skirtBot, legW, footY - skirtBot, legW * 0.4); ctx.fill();
      ctx.fillStyle = shade(hair === BLACK ? "#5b3b1e" : hair, 0.1);
      roundRect(ctx, cx - torsoW * 0.42 - legW * 0.25, footY - H * 0.04, legW * 1.25, H * 0.04, H * 0.02); ctx.fill();
      roundRect(ctx, cx + torsoW * 0.42 - legW * 0.85, footY - H * 0.04, legW * 1.25, H * 0.04, H * 0.02); ctx.fill();
    } else {
      ctx.fillStyle = pants;
      roundRect(ctx, cx - torsoW * 0.5 - legW * 0.2, hipY, legW, footY - hipY, legW * 0.4); ctx.fill();
      roundRect(ctx, cx + torsoW * 0.5 - legW * 0.8, hipY, legW, footY - hipY, legW * 0.4); ctx.fill();
      ctx.fillStyle = shade(hair, 0.1);
      roundRect(ctx, cx - torsoW * 0.5 - legW * 0.25, footY - H * 0.04, legW * 1.25, H * 0.04, H * 0.02); ctx.fill();
      roundRect(ctx, cx + torsoW * 0.5 - legW * 0.85, footY - H * 0.04, legW * 1.25, H * 0.04, H * 0.02); ctx.fill();
    }

    // torso (camisa) con sombreado lateral
    const grad = ctx.createLinearGradient(cx - torsoW, shoulderY, cx + torsoW, shoulderY);
    grad.addColorStop(0, shirt); grad.addColorStop(1, shade(shirt, -0.22));
    ctx.fillStyle = grad;
    ctx.beginPath();
    ctx.moveTo(cx - torsoW * 0.5, shoulderY);
    ctx.lineTo(cx + torsoW * 0.5, shoulderY);
    if (isF) { ctx.lineTo(cx + torsoW * 0.58, hipY); ctx.lineTo(cx - torsoW * 0.58, hipY); }
    else { ctx.lineTo(cx + torsoW * 0.62, hipY); ctx.lineTo(cx - torsoW * 0.62, hipY); }
    ctx.closePath(); ctx.fill();

    const armW = H * 0.07;
    const armR = cx + torsoW * 0.5, armL = cx - torsoW * 0.5;
    const gesture = o.gesture || "none";
    const swing = Math.sin(t * 7) * H * 0.04;

    // brazo izquierdo (libre)
    function drawArmL(raise) {
      if (raise) {
        ctx.save(); ctx.translate(armL, shoulderY + H * 0.02);
        ctx.rotate(-2.1); roundRect(ctx, -armW * 0.5, 0, armW, H * 0.34, armW * 0.5); ctx.fill();
        ctx.fillStyle = skin; ellipse(ctx, 0, H * 0.34, armW * 0.6, armW * 0.6);
        ctx.restore();
      } else {
        const sy = raise ? 0 : swing;
        ctx.fillStyle = shirt;
        roundRect(ctx, armL - armW * 0.5, shoulderY + H * 0.02 + sy, armW, H * 0.3, armW * 0.5); ctx.fill();
        ctx.fillStyle = skin; ellipse(ctx, armL, shoulderY + H * 0.32 + sy, armW * 0.55, armW * 0.55);
      }
    }
    function drawArmR(raise, fist) {
      const sy = raise ? 0 : swing;
      ctx.save(); ctx.translate(armR, shoulderY + H * 0.03 + sy);
      if (raise) ctx.rotate(-2.2);
      roundRect(ctx, -armW * 0.5, 0, armW, H * (raise ? 0.34 : 0.3), armW * 0.5); ctx.fill();
      ctx.fillStyle = skin;
      if (fist) ellipse(ctx, 0, H * 0.34, armW * 0.62, armW * 0.62);
      else ellipse(ctx, 0, H * (raise ? 0.34 : 0.3), armW * 0.55, armW * 0.55);
      ctx.restore();
    }

    if (gesture === "fist" || gesture === "armup" || gesture === "salute" || gesture === "point") {
      drawArmL(false);
      drawArmR(true, gesture === "fist");
      if (gesture === "point") { // dedo índice
        ctx.save(); ctx.translate(armR, shoulderY + H * 0.03); ctx.rotate(-2.2);
        ctx.strokeStyle = skin; ctx.lineWidth = armW * 0.5; ctx.lineCap = "round";
        ctx.beginPath(); ctx.moveTo(0, H * 0.3); ctx.lineTo(0, H * 0.42); ctx.stroke(); ctx.restore();
      }
      if (gesture === "cigar") { drawArmL(false); drawArmR(false, false); }
    } else if (gesture === "cigar") {
      drawArmL(false); drawArmR(false, false);
    } else if (gesture === "hatwave") {
      drawArmL(false); drawArmR(true, false);
    } else {
      drawArmL(false); drawArmR(o.talking, false);
      // brazo derecho semilevantado al hablar
      if (o.talking && gesture === "none") { /* ya cubierto por drawArmR(talking) */ }
    }
    if (o.talking && gesture === "none") { drawArmR(true, false); }

    // cuello
    ctx.fillStyle = skin;
    roundRect(ctx, cx - H * 0.04, headCY + headR * 0.4, H * 0.08, neckH, H * 0.02); ctx.fill();

    // cabeza (con tilt sutil)
    const headTilt = Math.sin(t * 1.3) * 0.03;
    ctx.save();
    ctx.translate(cx, headCY);
    ctx.rotate(headTilt);
    ctx.translate(-cx, -headCY);
    ctx.fillStyle = skin;
    ellipse(ctx, cx, headCY, headR, headR);
    ctx.fillStyle = skinShade;
    ellipse(ctx, cx + headR * 0.45 * facing, headCY + headR * 0.1, headR * 0.7, headR * 0.7);
    ctx.fillStyle = skin;
    ellipse(ctx, cx, headCY, headR, headR);

    // pelo (estilo)
    if (!o.bald) {
      ctx.fillStyle = hair;
      if (isF) {
        // pelo largo recogido: media luna + mechones a los lados
        ctx.beginPath();
        ctx.arc(cx, headCY - headR * 0.15, headR * 1.02, Math.PI * 1.05, Math.PI * 2.0);
        ctx.lineTo(cx + headR * 1.05, headCY - headR * 0.1);
        ctx.arc(cx, headCY, headR * 1.02, 0, Math.PI * 0.95, true);
        ctx.closePath(); ctx.fill();
        ctx.fillRect(cx - headR * 1.05, headCY, headR * 0.35, headR * 1.6);
        ctx.fillRect(cx + headR * 0.7, headCY, headR * 0.35, headR * 1.6);
      } else if (o.hairStyle === "curly") {
        for (let i = 0; i < 7; i++) {
          const a = Math.PI + (Math.PI * i) / 6;
          ellipse(ctx, cx + Math.cos(a) * headR * 0.95, headCY - headR * 0.2 + Math.sin(a) * headR * 0.6, headR * 0.32, headR * 0.32);
        }
      } else {
        ctx.beginPath();
        ctx.arc(cx, headCY - headR * 0.15, headR, Math.PI * 1.05, Math.PI * 2.0);
        ctx.lineTo(cx + headR, headCY - headR * 0.1);
        ctx.arc(cx, headCY, headR, 0, Math.PI * 0.95, true);
        ctx.closePath(); ctx.fill();
      }
      // frente
      ctx.fillStyle = skin;
      ctx.beginPath(); ctx.arc(cx, headCY + headR * 0.05, headR * 0.92, Math.PI * 1.5, Math.PI * 2.0); ctx.fill();
      ctx.beginPath(); ctx.arc(cx, headCY + headR * 0.05, headR * 0.92, 0, Math.PI * 0.5); ctx.fill();
    }

    // barba
    if (o.beard) {
      ctx.fillStyle = o.beardLight ? shade(hair, 0.25) : hair;
      ctx.beginPath();
      ctx.moveTo(cx - headR * 0.95, headCY + headR * 0.2);
      ctx.quadraticCurveTo(cx - headR * 0.7, headCY + headR * 1.25, cx, headCY + headR * 1.15);
      ctx.quadraticCurveTo(cx + headR * 0.7, headCY + headR * 1.25, cx + headR * 0.95, headCY + headR * 0.2);
      ctx.quadraticCurveTo(cx, headCY + headR * 0.55, cx - headR * 0.95, headCY + headR * 0.2);
      ctx.closePath(); ctx.fill();
    }

    // cara
    ctx.fillStyle = "#2b2b2b";
    const eyeY = headCY - headR * 0.05, eyeDx = headR * 0.42;
    ellipse(ctx, cx - eyeDx, eyeY, H * 0.013, H * 0.013);
    ellipse(ctx, cx + eyeDx, eyeY, H * 0.013, H * 0.013);
    // parpadeo (cada ~4.5s, 80ms de duración)
    const blink = Math.pow(Math.sin(t * 0.7), 80);
    if (blink > 0.01) {
      ctx.fillStyle = skin;
      ellipse(ctx, cx - eyeDx, eyeY, H * 0.016, H * 0.016 * blink);
      ellipse(ctx, cx + eyeDx, eyeY, H * 0.016, H * 0.016 * blink);
    }
    // cejas
    ctx.strokeStyle = shade(hair, -0.1); ctx.lineWidth = H * 0.01; ctx.lineCap = "round";
    ctx.beginPath(); ctx.moveTo(cx - eyeDx - H * 0.02, eyeY - H * 0.03); ctx.lineTo(cx - eyeDx + H * 0.02, eyeY - H * 0.035); ctx.stroke();
    ctx.beginPath(); ctx.moveTo(cx + eyeDx - H * 0.02, eyeY - H * 0.035); ctx.lineTo(cx + eyeDx + H * 0.02, eyeY - H * 0.03); ctx.stroke();
    // nariz
    ctx.strokeStyle = skinShade; ctx.lineWidth = H * 0.01;
    ctx.beginPath(); ctx.moveTo(cx + headR * 0.18 * facing, eyeY + H * 0.01); ctx.lineTo(cx + headR * 0.28 * facing, eyeY + H * 0.05); ctx.stroke();
    // mostacho
    if (o.mustache) {
      ctx.fillStyle = hair;
      ctx.beginPath(); ctx.ellipse(cx - headR * 0.12, eyeY + H * 0.05, headR * 0.18, H * 0.012, 0, 0, Math.PI * 2); ctx.fill();
      ctx.beginPath(); ctx.ellipse(cx + headR * 0.12, eyeY + H * 0.05, headR * 0.18, H * 0.012, 0, 0, Math.PI * 2); ctx.fill();
    }
    // boca (labios sincronizados al audio — ciclo de 3 fases)
    const my = headCY + headR * 0.42;
    if (o.talking) {
      const lipPhase = (t * 12) % (Math.PI * 2);
      let mo;
      if (lipPhase < Math.PI * 0.4) mo = H * 0.035;
      else if (lipPhase < Math.PI * 0.7) mo = H * 0.018;
      else mo = H * 0.006;
      ctx.fillStyle = "#7a2b2b"; ellipse(ctx, cx, my, H * 0.022, mo);
    } else {
      ctx.strokeStyle = "#7a2b2b"; ctx.lineWidth = H * 0.01;
      ctx.beginPath(); ctx.moveTo(cx - H * 0.022, my); ctx.lineTo(cx + H * 0.022, my); ctx.stroke();
    }
    // puro (Che)
    if (o.gesture === "cigar") {
      ctx.strokeStyle = "#6B4423"; ctx.lineWidth = H * 0.016; ctx.lineCap = "round";
      ctx.beginPath(); ctx.moveTo(cx + headR * 0.2, my); ctx.lineTo(cx + headR * 0.7, my - H * 0.01); ctx.stroke();
      ctx.fillStyle = "#D9D9D9"; ellipse(ctx, cx + headR * 0.72, my - H * 0.01, H * 0.01, H * 0.01);
    }

    // gafas
    if (o.glasses) {
      ctx.strokeStyle = "#1A1A1A"; ctx.lineWidth = Math.max(1.5, H * 0.006);
      ctx.beginPath(); ctx.arc(cx - eyeDx, eyeY, H * 0.026, 0, Math.PI * 2); ctx.stroke();
      ctx.beginPath(); ctx.arc(cx + eyeDx, eyeY, H * 0.026, 0, Math.PI * 2); ctx.stroke();
      ctx.beginPath(); ctx.moveTo(cx - eyeDx + H * 0.026, eyeY); ctx.lineTo(cx + eyeDx - H * 0.026, eyeY); ctx.stroke();
    }
    ctx.restore(); // fin del head tilt

    // brazalete (Rojo/negro) p.ej. Frank, miliciano
    if (o.bracelet) {
      ctx.fillStyle = o.bracelet;
      roundRect(ctx, armL - armW * 0.5, shoulderY + H * 0.1, armW, H * 0.03, 2); ctx.fill();
    }
    // corbata
    if (o.tie) {
      ctx.fillStyle = o.tie;
      ctx.beginPath();
      ctx.moveTo(cx - H * 0.02, shoulderY); ctx.lineTo(cx + H * 0.02, shoulderY);
      ctx.lineTo(cx + H * 0.035, shoulderY + H * 0.12); ctx.lineTo(cx, shoulderY + H * 0.18);
      ctx.lineTo(cx - H * 0.035, shoulderY + H * 0.12); ctx.closePath(); ctx.fill();
    }

    // sombrero / gorra
    if (o.hat === "boina") {
      ctx.fillStyle = o.hatColor || BLACK;
      ellipse(ctx, cx + headR * 0.15 * facing, headCY - headR * 0.95, headR * 1.15, headR * 0.55);
      if (o.star) {
        ctx.fillStyle = GOLD;
        drawStar(ctx, cx + headR * 0.15 * facing, headCY - headR * 0.95, headR * 0.34, headR * 0.15);
      }
    } else if (o.hat === "quepis") {
      ctx.fillStyle = o.hatColor || OLIVE_D;
      roundRect(ctx, cx - headR * 1.0, headCY - headR * 1.35, headR * 2.0, headR * 0.7, headR * 0.3); ctx.fill();
      ctx.fillStyle = shade(o.hatColor || OLIVE_D, -0.3);
      roundRect(ctx, cx - headR * 1.3, headCY - headR * 0.75, headR * 2.6, headR * 0.18, 2); ctx.fill();
    } else if (o.hat === "yarey") {
      ctx.fillStyle = "#C9A66B";
      ellipse(ctx, cx, headCY - headR * 0.9, headR * 1.9, headR * 0.5);
      ctx.fillStyle = shade("#C9A66B", -0.15);
      ellipse(ctx, cx, headCY - headR * 1.05, headR * 0.85, headR * 0.7);
    }
    // sombrero alzado (hatwave) en la mano
    if (o.gesture === "hatwave") {
      const hatWave = Math.sin(t * 3) * H * 0.03;
      ctx.fillStyle = "#C9A66B";
      ellipse(ctx, armR + H * 0.05, shoulderY - H * 0.3 + hatWave, headR * 1.6, headR * 0.42);
      ctx.fillStyle = shade("#C9A66B", -0.15);
      ellipse(ctx, armR + H * 0.05, shoulderY - H * 0.38 + hatWave, headR * 0.7, headR * 0.55);
    }
    if (o.alpha != null && o.alpha < 1) ctx.globalAlpha = 1;
  }

  function drawStar(ctx, cx, cy, R, r) {
    ctx.beginPath();
    for (let i = 0; i < 10; i++) {
      const ang = -Math.PI / 2 + i * Math.PI / 5;
      const rad = i % 2 === 0 ? R : r;
      ctx.lineTo(cx + Math.cos(ang) * rad, cy + Math.sin(ang) * rad);
    }
    ctx.closePath(); ctx.fill();
  }

  /* API pública: por clave de perfil */
  Scene2D.drawCharacterById = function (id, ctx, cx, footY, H, talking, t, facing, alpha) {
    const p = CHAR_PROFILES[id] || CHAR_PROFILES.narrador;
    const o = Object.assign({}, p, { ctx, cx, footY, H, talking: !!talking, t: t || 0, facing: facing || 1, alpha: alpha });
    paintFigure(o);
  };

  /* API heredada: por paleta [shirt,pants,hair] */
  Scene2D.charPalette = (i) => {
    const P = [["#3e6b3e","#5a4630","#2d4d2d"],["#8d6e63","#4e342e","#6d4c41"],
               ["#757575","#37474f","#455a64"],["#b71c1c","#263238","#1b1b1b"],["#f5f5f5","#263238","#37474f"]];
    return P[((i % P.length) + P.length) % P.length];
  };
  Scene2D.drawCharacter = function (ctx, cx, footY, H, palette, talking, t, facing, alpha) {
    palette = palette || Scene2D.charPalette(0);
    const o = { skin:"#C8996B", hair: hex(palette[2]), shirt: hex(palette[0]), pants: hex(palette[1]),
                gender:"m", h:1, ctx, cx, footY, H, talking: !!talking, t: t || 0, facing: facing || 1, alpha: alpha };
    paintFigure(o);
  };

  /* ======================================================================
     PERFILES DE ESCENARIO (docs/escenografia.md) — 13 environment_type
     ====================================================================== */
  const ENV_PROFILES = {
    ciudad:       { sky:["#4FB0D9","#BFE3F2"], ground:"#9A9A90", dynamic:"flag",   flag:"#B22222" },
    sierra:       { sky:["#3E8EBC","#A9CFC0"], ground:"#4a5a32", dynamic:"fog" },
    playa:        { sky:["#8FD3EF","#E8F6FF"], ground:"#EDE4C8", dynamic:"waves", sea:true },
    moncada:      { sky:["#5CB3D9","#FFE6A0"], ground:"#8A8A7B", dynamic:"flag",   flag:"#B22222" },
    fortaleza:    { sky:["#6FBEDC","#FFE9B0"], ground:"#A89A7C", dynamic:"flag",   flag:"#B22222" },
    internacional:{ sky:["#9FB0BC","#DCE6EC"], ground:"#2a3550", dynamic:"flag",   flag:"#4B92D9" },
    palacio:      { sky:["#7FC3DF","#FFF6E0"], ground:"#E0DBCE", dynamic:"flag",   flag:"#B22222" },
    campamento:   { sky:["#57A0C4","#FFD98A"], ground:"#6E5A3A", dynamic:"fire" },
    bosque:       { sky:["#9AD7EC","#EAF4A0"], ground:"#3a4a2a", dynamic:"leaves" },
    escuela:      { sky:["#86CDEE","#FBEFC2"], ground:"#C9D98C", dynamic:"none" },
    plaza:        { sky:["#7EC8E3","#FFF1BE"], ground:"#9A9A90", dynamic:"crowd" },
    mar:          { sky:["#6FC3E0","#FFF6C8"], ground:"#23B5C0", dynamic:"waves", sea:true, deep:"#0E5C7A" },
    campo:        { sky:["#74C0E0","#FFF0B0"], ground:"#8A5A33", dynamic:"leaves" }
  };
  Scene2D.ENV_PROFILES = ENV_PROFILES;

  /* ----------------------------- props 2D -------------------------------- */
  function propTree(ctx, x, baseY, s, tint) {
    ctx.fillStyle = "#5b3b1e";
    roundRect(ctx, x - s * 0.06, baseY - s * 0.5, s * 0.12, s * 0.5, s * 0.04); ctx.fill();
    const greens = tint || ["#2e7d32", "#388e3c", "#1b5e20"];
    [[-0.18, -0.55, 0.34], [0.16, -0.62, 0.3], [0, -0.78, 0.36]].forEach((c, i) => {
      ctx.fillStyle = greens[i % greens.length];
      ellipse(ctx, x + c[0] * s, baseY + c[1] * s, c[2] * s, c[2] * s);
    });
  }
  function propMountain(ctx, x, baseY, s, snow) {
    ctx.fillStyle = "#5a6b4a";
    ctx.beginPath(); ctx.moveTo(x - s * 0.6, baseY); ctx.lineTo(x, baseY - s); ctx.lineTo(x + s * 0.6, baseY); ctx.closePath(); ctx.fill();
    ctx.fillStyle = shade("#5a6b4a", -0.18);
    ctx.beginPath(); ctx.moveTo(x, baseY - s); ctx.lineTo(x + s * 0.6, baseY); ctx.lineTo(x + s * 0.2, baseY); ctx.closePath(); ctx.fill();
    if (snow) { ctx.fillStyle = "#eef3f7"; ctx.beginPath(); ctx.moveTo(x, baseY - s); ctx.lineTo(x - s * 0.12, baseY - s * 0.78); ctx.lineTo(x + s * 0.12, baseY - s * 0.78); ctx.closePath(); ctx.fill(); }
  }
  function propBuilding(ctx, x, baseY, w, h, body, roof) {
    body = body || "#8a8f98"; roof = roof || "#5a4630";
    ctx.fillStyle = shade(body, -0.15); roundRect(ctx, x - w / 2, baseY - h, w, h, w * 0.04); ctx.fill();
    ctx.fillStyle = body; roundRect(ctx, x - w / 2, baseY - h, w * 0.85, h, w * 0.04); ctx.fill();
    ctx.fillStyle = roof;
    ctx.beginPath(); ctx.moveTo(x - w * 0.56, baseY - h); ctx.lineTo(x, baseY - h - w * 0.35); ctx.lineTo(x + w * 0.56, baseY - h); ctx.closePath(); ctx.fill();
    ctx.fillStyle = shade(roof, 0.25);
    roundRect(ctx, x - w * 0.09, baseY - h * 0.32, w * 0.18, h * 0.32, w * 0.03); ctx.fill();
    ctx.fillStyle = "#cfe3ff";
    const rows = Math.max(1, Math.floor(h / (w * 0.5)));
    for (let r = 0; r < rows; r++) for (let c = 0; c < 2; c++) {
      const wy = baseY - h + h * 0.18 + r * h * 0.32;
      if (wy > baseY - h * 0.36) continue;
      roundRect(ctx, x - w * 0.32 + c * w * 0.34, wy, w * 0.18, h * 0.16, w * 0.02); ctx.fill();
    }
  }
  function propBoat(ctx, x, baseY, s) {
    ctx.fillStyle = "#6d4c41";
    ctx.beginPath(); ctx.moveTo(x - s * 0.5, baseY); ctx.quadraticCurveTo(x, baseY + s * 0.25, x + s * 0.5, baseY); ctx.lineTo(x + s * 0.32, baseY - s * 0.18); ctx.lineTo(x - s * 0.32, baseY - s * 0.18); ctx.closePath(); ctx.fill();
    ctx.strokeStyle = "#4e342e"; ctx.lineWidth = s * 0.04;
    ctx.beginPath(); ctx.moveTo(x, baseY - s * 0.18); ctx.lineTo(x, baseY - s * 0.7); ctx.stroke();
    ctx.fillStyle = "#f5f5f5";
    ctx.beginPath(); ctx.moveTo(x + s * 0.03, baseY - s * 0.22); ctx.lineTo(x + s * 0.03, baseY - s * 0.66); ctx.lineTo(x + s * 0.45, baseY - s * 0.34); ctx.closePath(); ctx.fill();
  }
  function propWall(ctx, x, baseY, w, h, color) {
    color = color || "#7a6f5c";
    ctx.fillStyle = color; roundRect(ctx, x - w / 2, baseY - h, w, h, 2); ctx.fill();
    ctx.strokeStyle = "rgba(0,0,0,0.25)"; ctx.lineWidth = 2;
    for (let yy = baseY - h; yy < baseY; yy += h / 6) { ctx.beginPath(); ctx.moveTo(x - w / 2, yy); ctx.lineTo(x + w / 2, yy); ctx.stroke(); }
    ctx.fillStyle = shade(color, -0.1);
    for (let xx = x - w / 2; xx < x + w / 2; xx += w / 12) roundRect(ctx, xx, baseY - h - w * 0.06, w / 16, w * 0.06, 1); ctx.fill();
  }
  function propColumn(ctx, x, baseY, h) {
    ctx.fillStyle = "#d9d2c2"; roundRect(ctx, x - h * 0.05, baseY - h, h * 0.1, h, h * 0.02); ctx.fill();
    ctx.fillStyle = "#c7bfac";
    roundRect(ctx, x - h * 0.08, baseY - h - h * 0.04, h * 0.16, h * 0.05, 2); ctx.fill();
    roundRect(ctx, x - h * 0.07, baseY - h * 0.03, h * 0.14, h * 0.03, 2); ctx.fill();
  }
  function propArch(ctx, x, baseY, s) {
    ctx.fillStyle = "#cfc7b4";
    ctx.beginPath(); ctx.arc(x, baseY, s * 0.5, Math.PI, Math.PI * 2); ctx.lineTo(x + s * 0.5, baseY - s * 0.7); ctx.lineTo(x - s * 0.5, baseY - s * 0.7); ctx.closePath(); ctx.fill();
    ctx.fillStyle = "#a89c7d";
    ctx.beginPath(); ctx.arc(x, baseY, s * 0.36, Math.PI, Math.PI * 2); ctx.lineTo(x + s * 0.36, baseY - s * 0.45); ctx.lineTo(x - s * 0.36, baseY - s * 0.45); ctx.closePath(); ctx.fill();
  }
  function propDesk(ctx, x, baseY, s) {
    ctx.fillStyle = "#8d6e63"; roundRect(ctx, x - s * 0.22, baseY - s * 0.3, s * 0.44, s * 0.12, s * 0.02); ctx.fill();
    ctx.fillStyle = "#5d4037";
    roundRect(ctx, x - s * 0.2, baseY - s * 0.18, s * 0.05, s * 0.18, 1); ctx.fill();
    roundRect(ctx, x + s * 0.15, baseY - s * 0.18, s * 0.05, s * 0.18, 1); ctx.fill();
  }
  function propTent(ctx, x, baseY, s) {
    ctx.fillStyle = "#b08d57";
    ctx.beginPath(); ctx.moveTo(x - s * 0.5, baseY); ctx.lineTo(x, baseY - s * 0.6); ctx.lineTo(x + s * 0.5, baseY); ctx.closePath(); ctx.fill();
    ctx.fillStyle = "#7a5c34";
    ctx.beginPath(); ctx.moveTo(x - s * 0.5, baseY); ctx.lineTo(x, baseY - s * 0.6); ctx.lineTo(x - s * 0.1, baseY); ctx.closePath(); ctx.fill();
    ctx.fillStyle = "#2b1d0e";
    ctx.beginPath(); ctx.moveTo(x - s * 0.12, baseY); ctx.lineTo(x, baseY - s * 0.28); ctx.lineTo(x + s * 0.12, baseY); ctx.closePath(); ctx.fill();
  }
  function propFlag(ctx, x, baseY, h, color) {
    ctx.strokeStyle = "#cfd8dc"; ctx.lineWidth = h * 0.02;
    ctx.beginPath(); ctx.moveTo(x, baseY); ctx.lineTo(x, baseY - h); ctx.stroke();
    ctx.fillStyle = color || "#b71c1c";
    ctx.beginPath(); ctx.moveTo(x, baseY - h); ctx.lineTo(x + h * 0.5, baseY - h * 0.82); ctx.lineTo(x, baseY - h * 0.64); ctx.closePath(); ctx.fill();
  }
  function propBohio(ctx, x, baseY, s) {
    ctx.fillStyle = "#8B5A2B"; roundRect(ctx, x - s * 0.4, baseY - s * 0.4, s * 0.8, s * 0.4, 2); ctx.fill();
    ctx.fillStyle = "#B89A5A";
    ctx.beginPath(); ctx.moveTo(x - s * 0.5, baseY - s * 0.4); ctx.lineTo(x, baseY - s * 0.85); ctx.lineTo(x + s * 0.5, baseY - s * 0.4); ctx.closePath(); ctx.fill();
  }
  function propCana(ctx, x, baseY, s) {
    ctx.strokeStyle = "#5A9E3C"; ctx.lineWidth = s * 0.05; ctx.lineCap = "round";
    for (let i = -1; i <= 1; i++) {
      ctx.beginPath(); ctx.moveTo(x + i * s * 0.18, baseY); ctx.lineTo(x + i * s * 0.18, baseY - s * 0.9); ctx.stroke();
    }
    ctx.strokeStyle = "#C9B36A"; ctx.lineWidth = s * 0.03;
    for (let i = -1; i <= 1; i++) { ctx.beginPath(); ctx.moveTo(x + i * s * 0.18, baseY - s * 0.9); ctx.lineTo(x + i * s * 0.24, baseY - s * 1.05); ctx.stroke(); }
  }
  function propMonument(ctx, x, baseY, h) {
    ctx.fillStyle = "#EDEAE0";
    ctx.beginPath(); ctx.moveTo(x - h * 0.12, baseY); ctx.lineTo(x - h * 0.06, baseY - h); ctx.lineTo(x + h * 0.06, baseY - h); ctx.lineTo(x + h * 0.12, baseY); ctx.closePath(); ctx.fill();
    ctx.fillStyle = GOLD; drawStar(ctx, x, baseY - h * 0.92, h * 0.1, h * 0.045);
  }

  /* ------------------------ ambiente (fondo) ----------------------------- */
  let ctx0 = null;
  function drawSky(p, w, h, horizon) {
    const g = ctx0.createLinearGradient(0, 0, 0, horizon);
    g.addColorStop(0, p.sky[0]); g.addColorStop(1, p.sky[1]);
    ctx0.fillStyle = g; ctx0.fillRect(0, 0, w, horizon);
    if (p.sky[0] === "#9FB0BC") { // internacional noche/oficina fría
      ctx0.fillStyle = "rgba(255,255,255,0.6)";
      for (let i = 0; i < 70; i++) { const sx = (i * 73) % w, sy = (i * 137 % 1000) / 1000 * horizon * 0.85; ctx0.globalAlpha = 0.4 + (i % 4) / 8; ctx0.fillRect(sx, sy, 1.4, 1.4); }
      ctx0.globalAlpha = 1;
    } else {
      const sunX = (p.sea) ? w * 0.78 : w * 0.22;
      const sg = ctx0.createRadialGradient(sunX, horizon * 0.28, 4, sunX, horizon * 0.28, h * 0.18);
      sg.addColorStop(0, "rgba(255,247,214,0.95)"); sg.addColorStop(1, "rgba(255,247,214,0)");
      ctx0.fillStyle = sg; ellipse(ctx0, sunX, horizon * 0.28, h * 0.18, h * 0.18);
      ctx0.fillStyle = "#fff6cf"; ellipse(ctx0, sunX, horizon * 0.28, h * 0.035, h * 0.035);
    }
  }
  function drawGround(p, w, h, horizon) {
    const gc = p.ground;
    const g = ctx0.createLinearGradient(0, horizon, 0, h);
    g.addColorStop(0, shade(gc, 0.12)); g.addColorStop(1, shade(gc, -0.25));
    ctx0.fillStyle = g; ctx0.fillRect(0, horizon, w, h - horizon);
  }
  function drawSea(w, h, horizon, p) {
    const g = ctx0.createLinearGradient(0, horizon, 0, h);
    g.addColorStop(0, p.ground); g.addColorStop(1, p.deep || "#0a3a66");
    ctx0.fillStyle = g; ctx0.fillRect(0, horizon, w, h - horizon);
  }

  function buildProps(env, w, h, horizon) {
    const P = []; const by = h;
    switch (env) {
      case "playa":
        P.push(() => drawSea(w, h, horizon, ENV_PROFILES.playa));
        P.push(() => propTree(ctx0, w * 0.12, horizon + (h - horizon) * 0.25, h * 0.22, ["#2e7d32", "#43a047", "#1b5e20"]));
        P.push(() => propTree(ctx0, w * 0.86, horizon + (h - horizon) * 0.3, h * 0.18));
        P.push(() => propBoat(ctx0, w * 0.55, horizon + (h - horizon) * 0.5, h * 0.16));
        break;
      case "mar":
        P.push(() => drawSea(w, h, horizon, ENV_PROFILES.mar));
        P.push(() => propTree(ctx0, w * 0.92, horizon - h * 0.04, h * 0.2));
        break;
      case "sierra":
        P.push(() => propMountain(ctx0, w * 0.25, horizon + 6, h * 0.5, true));
        P.push(() => propMountain(ctx0, w * 0.72, horizon + 6, h * 0.62, true));
        P.push(() => propTree(ctx0, w * 0.1, horizon + (h - horizon) * 0.3, h * 0.2));
        P.push(() => propTree(ctx0, w * 0.9, horizon + (h - horizon) * 0.35, h * 0.22));
        break;
      case "bosque":
        for (let i = 0; i < 5; i++) P.push(() => propTree(ctx0, w * (0.1 + i * 0.2), horizon + (h - horizon) * (0.2 + (i % 2) * 0.2), h * (0.22 + (i % 3) * 0.04)));
        break;
      case "ciudad":
        P.push(() => propBuilding(ctx0, w * 0.2, by, w * 0.16, h * 0.34, "#7c8794", "#A8432B"));
        P.push(() => propBuilding(ctx0, w * 0.45, by, w * 0.2, h * 0.46, "#8b929c", "#9C3B28"));
        P.push(() => propBuilding(ctx0, w * 0.72, by, w * 0.18, h * 0.4, "#707a86", "#9C3B28"));
        P.push(() => propBuilding(ctx0, w * 0.9, by, w * 0.14, h * 0.3, "#828a95", "#9C3B28"));
        break;
      case "moncada":
        P.push(() => propWall(ctx0, w * 0.5, by, w * 0.72, h * 0.16, "#E0BE4E"));
        P.push(() => propColumn(ctx0, w * 0.16, by, h * 0.34));
        P.push(() => propColumn(ctx0, w * 0.84, by, h * 0.34));
        P.push(() => propFlag(ctx0, w * 0.5, by, h * 0.42, "#b71c1c"));
        break;
      case "fortaleza":
        P.push(() => propWall(ctx0, w * 0.5, by, w * 0.7, h * 0.16, "#A89A7C"));
        P.push(() => propColumn(ctx0, w * 0.16, by, h * 0.34));
        P.push(() => propColumn(ctx0, w * 0.84, by, h * 0.34));
        P.push(() => propFlag(ctx0, w * 0.5, by, h * 0.42, "#b71c1c"));
        break;
      case "campamento":
        P.push(() => propTent(ctx0, w * 0.28, by, h * 0.26));
        P.push(() => propTent(ctx0, w * 0.72, by, h * 0.26));
        P.push(() => propBohio(ctx0, w * 0.5, by, h * 0.3));
        P.push(() => propTree(ctx0, w * 0.1, horizon + (h - horizon) * 0.3, h * 0.18));
        P.push(() => propTree(ctx0, w * 0.92, horizon + (h - horizon) * 0.3, h * 0.2));
        break;
      case "palacio":
        P.push(() => propArch(ctx0, w * 0.32, by, h * 0.4));
        P.push(() => propArch(ctx0, w * 0.68, by, h * 0.4));
        P.push(() => propBuilding(ctx0, w * 0.5, by, w * 0.3, h * 0.28, "#F0EEE6", "#B5492E"));
        break;
      case "escuela":
        P.push(() => propBuilding(ctx0, w * 0.5, by, w * 0.4, h * 0.32, "#C9D98C", "#7A4F2A"));
        P.push(() => propDesk(ctx0, w * 0.32, by, h * 0.12));
        P.push(() => propDesk(ctx0, w * 0.68, by, h * 0.12));
        break;
      case "plaza":
        P.push(() => propMonument(ctx0, w * 0.5, by, h * 0.5));
        P.push(() => propBuilding(ctx0, w * 0.12, by, w * 0.16, h * 0.3, "#9aa0a8", "#5e6670"));
        P.push(() => propBuilding(ctx0, w * 0.88, by, w * 0.16, h * 0.3, "#9aa0a8", "#5e6670"));
        break;
      case "internacional":
        P.push(() => propBuilding(ctx0, w * 0.5, by, w * 0.34, h * 0.4, "#3a4a6b", "#222c44"));
        P.push(() => propFlag(ctx0, w * 0.5, by, h * 0.5, "#4B92D9"));
        break;
      case "campo":
        P.push(() => propCana(ctx0, w * 0.2, by, h * 0.5));
        P.push(() => propCana(ctx0, w * 0.55, by, h * 0.5));
        P.push(() => propCana(ctx0, w * 0.85, by, h * 0.5));
        P.push(() => propBohio(ctx0, w * 0.4, by, h * 0.26));
        break;
      default:
        P.push(() => propBuilding(ctx0, w * 0.3, by, w * 0.16, h * 0.3, "#8a8f98", "#565d66"));
        P.push(() => propTree(ctx0, w * 0.82, horizon + (h - horizon) * 0.3, h * 0.2));
    }
    return P;
  }

  const _cache = new Map();
  function getBackground(env, w, h) {
    const key = env + "@" + w + "x" + h;
    if (_cache.has(key)) return _cache.get(key);
    const cv = document.createElement("canvas");
    cv.width = w; cv.height = h;
    const ctx = cv.getContext("2d"); ctx0 = ctx;
    const p = ENV_PROFILES[env] || ENV_PROFILES.ciudad;
    const horizon = Math.round(h * 0.62);
    drawSky(p, w, h, horizon);
    if (!p.sea) drawGround(p, w, h, horizon);
    const props = buildProps(env, w, h, horizon);
    props.forEach(fn => fn());
    const vg = ctx.createRadialGradient(w / 2, h / 2, h * 0.3, w / 2, h / 2, h * 0.75);
    vg.addColorStop(0, "rgba(0,0,0,0)"); vg.addColorStop(1, "rgba(0,0,0,0.28)");
    ctx.fillStyle = vg; ctx.fillRect(0, 0, w, h);
    _cache.set(key, cv);
    return cv;
  }
  Scene2D.getBackground = getBackground;
  Scene2D.clearCache = () => _cache.clear();

  /* --------------------- capas dinámicas (por frame) --------------------- */
  function drawClouds(ctx, w, h, t, horizon) {
    if (arguments[5] === "internacional") return;
    ctx.fillStyle = "rgba(255,255,255,0.5)";
    for (let i = 0; i < 4; i++) {
      const cx = ((t * (8 + i * 4) + i * w * 0.4) % (w + 300)) - 150;
      const cy = horizon * (0.2 + i * 0.12);
      ctx.globalAlpha = 0.35 + i * 0.08;
      ctx.beginPath();
      ctx.ellipse(cx, cy, 60, 22, 0, 0, Math.PI * 2);
      ctx.ellipse(cx + 40, cy + 6, 44, 18, 0, 0, Math.PI * 2);
      ctx.ellipse(cx - 40, cy + 8, 40, 16, 0, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.globalAlpha = 1;
  }

  function drawWaves(ctx, w, h, horizon, t) {
    ctx.strokeStyle = "rgba(255,255,255,0.35)"; ctx.lineWidth = 2;
    for (let i = 0; i < 5; i++) {
      const yy = horizon + (h - horizon) * (i + 1) / 6;
      ctx.beginPath();
      for (let x = 0; x <= w; x += 24) {
        const y = yy + Math.sin(x * 0.03 + t * 1.5 + i) * 4;
        if (x === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      }
      ctx.stroke();
    }
    const gx = w * 0.78 + Math.sin(t) * 20, gy = horizon * 0.28;
    ctx.fillStyle = "rgba(255,255,255," + (0.35 + 0.2 * Math.sin(t * 2)) + ")";
    ellipse(ctx, gx, gy + 30 + Math.sin(t * 2) * 6, 40, 10);
  }
  function drawFire(ctx, w, h, horizon, t) {
    const fx = w * 0.5, fy = h - h * 0.06;
    for (let i = 0; i < 3; i++) {
      const fl = (0.6 + 0.4 * Math.sin(t * 6 + i)) * h * 0.06;
      ctx.fillStyle = i === 0 ? "#ffd24a" : (i === 1 ? "#ff8c1a" : "#e8521a");
      ctx.beginPath();
      ctx.moveTo(fx - 14 + i * 4, fy);
      ctx.quadraticCurveTo(fx + i * 4, fy - fl, fx + 14 + i * 4, fy);
      ctx.closePath(); ctx.fill();
    }
    ctx.fillStyle = "rgba(120,120,120,0.18)";
    for (let i = 0; i < 3; i++) { const sy = fy - h * 0.08 - ((t * 30 + i * 40) % 120); ellipse(ctx, fx + Math.sin(t + i) * 20, sy, 18, 14); }
  }
  function drawFog(ctx, w, h, horizon, t) {
    ctx.fillStyle = "rgba(235,244,230,0.10)";
    for (let i = 0; i < 3; i++) {
      const cx = ((t * (12 + i * 6) + i * w * 0.5) % (w + 400)) - 200;
      ellipse(ctx, cx, horizon + (h - horizon) * (0.3 + i * 0.2), 160, 50);
    }
  }
  function drawLeaves(ctx, w, h, horizon, t) {
    ctx.strokeStyle = "rgba(220,240,200,0.25)"; ctx.lineWidth = 3; ctx.lineCap = "round";
    for (let i = 0; i < 6; i++) {
      const x = (i * 0.17 + 0.05) * w, y = horizon * (0.5 + (i % 3) * 0.15);
      const a = Math.sin(t * 2 + i) * 0.2;
      ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + 30 * Math.cos(a), y + 30 * Math.sin(a)); ctx.stroke();
    }
  }
  function drawCrowd(ctx, w, h, horizon, t) {
    for (let i = 0; i < 18; i++) {
      const x = (i + 0.5) / 18 * w;
      const col = i % 2 ? "#2E5FA3" : "#C0392B";
      ctx.strokeStyle = "#cfd8dc"; ctx.lineWidth = 2;
      ctx.beginPath(); ctx.moveTo(x, horizon - 6); ctx.lineTo(x, horizon - h * 0.12); ctx.stroke();
      ctx.fillStyle = col;
      const fw = 16 + 3 * Math.sin(t * 3 + i);
      ctx.beginPath(); ctx.moveTo(x, horizon - h * 0.12); ctx.lineTo(x + fw, horizon - h * 0.1); ctx.lineTo(x, horizon - h * 0.08); ctx.closePath(); ctx.fill();
    }
    ctx.fillStyle = "rgba(255,255,255,0.5)";
    for (let i = 0; i < 30; i++) { const x = (i * 53 + (t * 30)) % w; const y = horizon * 0.6 + ((i * 31) % (horizon * 0.3)); ellipse(ctx, x, y, 2, 2); }
  }
  function drawFlagWave(ctx, w, h, horizon, t, color) {
    const fx = w * 0.9, fy = horizon - h * 0.02;
    ctx.strokeStyle = "#cfd8dc"; ctx.lineWidth = h * 0.012;
    ctx.beginPath(); ctx.moveTo(fx, fy); ctx.lineTo(fx, fy - h * 0.32); ctx.stroke();
    ctx.fillStyle = color || "#b71c1c";
    ctx.beginPath(); ctx.moveTo(fx, fy - h * 0.32);
    for (let s = 0; s <= 10; s++) { const xx = fx + s / 10 * h * 0.22; const yy = fy - h * 0.32 + Math.sin(s * 0.6 + t * 3) * 4; ctx.lineTo(xx, yy); }
    for (let s = 10; s >= 0; s--) { const xx = fx + s / 10 * h * 0.22; const yy = fy - h * 0.2 + Math.sin(s * 0.6 + t * 3) * 4; ctx.lineTo(xx, yy); }
    ctx.closePath(); ctx.fill();
  }

  Scene2D.drawClouds = drawClouds;
  Scene2D.drawEnvDynamic = function (env, ctx, w, h, t) {
    const p = ENV_PROFILES[env] || ENV_PROFILES.ciudad;
    const horizon = Math.round(h * 0.62);
    switch (p.dynamic) {
      case "waves": drawWaves(ctx, w, h, horizon, t); break;
      case "fire": drawFire(ctx, w, h, horizon, t); break;
      case "fog": drawFog(ctx, w, h, horizon, t); break;
      case "leaves": drawLeaves(ctx, w, h, horizon, t); break;
      case "crowd": drawCrowd(ctx, w, h, horizon, t); break;
      case "flag": drawFlagWave(ctx, w, h, horizon, t, p.flag); break;
      default: break;
    }
  };

  window.Scene2D = Scene2D;
})();
