/* ============================================================================
   cine2d.js — Reproductor de cine histórico 2D (Canvas2D, sin WebGL)
   Lee window.CINEMA.scenes, dibuja ilustraciones fluidas (Scene2D), reproduce
   narrativa + subtítulos, y muestra encuestas que MANEJAN ERRORES:
   opción inválida -> mensaje + resalta la válida (verde) y la elegida (roja)
   + audio que indica cuál era la correcta.
   ========================================================================== */
(function () {
  "use strict";

  function showError(m) { const e = document.getElementById("cinema-error"); if (e) { e.style.display = "block"; e.textContent += m + "\n"; } console.error(m); }
  window.onerror = (m, s, l, c) => showError("ERROR: " + m + " @ " + l + ":" + c);
  window.addEventListener("unhandledrejection", e => showError("PROMISE: " + (e.reason && e.reason.message || e.reason)));

  const C = window.CINEMA || { scenes: [] };
  if (!C.scenes || !C.scenes.length) { showError("No hay escenas en window.CINEMA"); return; }

  /* ------------------------------ Sonido ---------------------------------- */
  const Sound = {
    ctx: null, muted: false,
    init() { try { this.ctx = new (window.AudioContext || window.webkitAudioContext)(); } catch (e) {} },
    resume() { if (this.ctx && this.ctx.state === "suspended") this.ctx.resume(); },
    play(url) { if (this.muted || !url) return; const a = new Audio(); a.src = url; a.volume = 0.8; a.play().catch(() => {}); },
    /* E-fix: speak(text, url) — si hay audio pre-generado (voz neuronal) se
       reproduce el mp3; si falla, cae a la síntesis del navegador. */
    speak(text, url) {
      if (this.muted || (!text && !url)) return;
      if (url) {
        const a = new Audio();
        a.src = url; a.volume = 0.85;
        a.onerror = () => { if (text) this.speakText(text); };
        a.play().catch(() => { if (text) this.speakText(text); });
        return;
      }
      this.speakText(text);
    },
    speakText(text) {
      if (this.muted || !window.speechSynthesis || !text) return;
      try {
        window.speechSynthesis.cancel();
        const u = new SpeechSynthesisUtterance(text);
        u.lang = "es-ES"; u.rate = 0.95;
        window.speechSynthesis.speak(u);
      } catch (e) {}
    }
  };

  /* Narrador por beats: dice CADA línea (subtítulo) de la escena, en orden,
     sin cortarse, para que se narre todo el guion y no solo la intro. */
  const Narrator = {
    queue: [], speaking: false, enabled: true,
    clear() { this.queue.length = 0; if (window.speechSynthesis) window.speechSynthesis.cancel(); this.speaking = false; },
    say(text, url) {
      if (!this.enabled || !text) return;
      this.queue.push({ text: text, url: url || null });
      this.pump();
    },
    pump() {
      if (this.speaking) return;
      const item = this.queue.shift();
      if (item == null) return;
      if (item.url) {
        const a = new Audio();
        a.src = item.url; a.volume = 0.85;
        a.onended = () => { this.speaking = false; this.pump(); };
        a.onerror = () => { this.speaking = false; this.speakText(item.text); };
        this.speaking = true;
        a.play().catch(() => { this.speaking = false; this.speakText(item.text); });
      } else {
        this.speakText(item.text);
      }
    },
    speakText(text) {
      if (!window.speechSynthesis) { this.speaking = false; return; }
      this.speaking = true;
      const u = new SpeechSynthesisUtterance(text);
      u.lang = "es-ES"; u.rate = 0.95;
      u.onend = () => { this.speaking = false; this.pump(); };
      u.onerror = () => { this.speaking = false; this.pump(); };
      try { window.speechSynthesis.speak(u); } catch (e) { this.speaking = false; this.pump(); }
    }
  };

  /* --------------------------- preparar escenas --------------------------- */
  function splitSentences(t) {
    return (t || "").split(/(?<=[.!?])\s+/).map(s => s.trim()).filter(s => s.length > 2);
  }
  function beatUrl(s, idx) {
    return (s && s.position != null) ? "/audio/scenes/" + s.position + "/b" + idx + ".mp3" : null;
  }
  function buildScene(scene) {
    if (scene._ready) return;
    let raw = [];
    const scriptObj = (scene.script && typeof scene.script === "object") ? scene.script : null;
    const beats = (scriptObj && Array.isArray(scriptObj.beats)) ? scriptObj.beats
                : (Array.isArray(scene.script) ? scene.script : null);
    const speakerMap = {};
    const speakerNames = [];
    let spSeq = 0;
    function spIndex(name) {
      if (name == null || name === "") { if (!(0 in speakerNames)) speakerNames[0] = "narrador"; return 0; }
      if (!(name in speakerMap)) { speakerMap[name] = spSeq++; speakerNames[speakerMap[name]] = name; }
      return speakerMap[name];
    }
    if (beats && beats.length) {
      beats.forEach(b => {
        const txt = b.text || b.subtitle || b.narrative || b.line;
        if (!txt) return;
        raw.push({ text: txt, sp: spIndex(b.speaker), spName: b.speaker, dur: b.duration || null });
      });
    }
    if (!raw.length) {
      const sents = splitSentences(scene.narrative);
      sents.forEach(t => raw.push({ text: t, sp: 0, dur: null }));
    }
    if (!raw.length) raw.push({ text: scene.narrative || scene.title || "", sp: 0, dur: 5 });
    raw.forEach(b => { b.dur = b.dur || Math.max(3, Math.min(9, b.text.length / 14 + 2.5)); });

    let spCount = spSeq;
    if (spCount < 1) spCount = 1;
    if (spCount > 6) spCount = 6;
    if (!beats) spCount = 1; // narrador único si no hay guion con personajes

    const chars = [];
    for (let i = 0; i < spCount; i++) {
      const xFrac = spCount === 1 ? 0.5 : 0.32 + 0.36 * (i / (spCount - 1));
      const charId = (window.Scene2D && Scene2D.resolveCharId) ? Scene2D.resolveCharId(speakerNames[i] || "narrador") : "narrador";
      chars.push({ charId, paletteIndex: i, xFrac, hFrac: 0.40 + (i % 2) * 0.04, footFrac: 0.9, facing: xFrac < 0.5 ? 1 : -1 });
    }
    let total = 0; raw.forEach(b => total += b.dur);
    scene._beats = raw; scene._chars = chars; scene._total = total; scene._ready = true; scene._correct = false;
  }
  C.scenes.forEach(buildScene);

  /* ------------------------------- estado --------------------------------- */
  const canvas = document.getElementById("cinema-canvas");
  const ctx = canvas.getContext("2d");
  let W = 0, H = 0;
  function resize() {
    W = canvas.width = window.innerWidth; H = canvas.height = window.innerHeight;
    if (window.Scene2D) Scene2D.clearCache();
  }
  resize();
  window.addEventListener("resize", resize);

  const st = { sceneIdx: 0, elapsed: 0, beatIdx: 0, paused: false, started: false, quizActive: false, lastSub: -1, last: 0, videoPlaying: false };
  let videoEscenaId = null;

  /* transición crossfade entre escenas */
  let prevFrameCanvas = null;
  let transitionAlpha = 0;
  const TRANSITION_DURATION = 0.5;

  /* easing para Ken Burns */
  function easeInOutCubic(x) { return x < 0.5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2; }

  function scene() { return C.scenes[st.sceneIdx]; }

  function setText(id, t) { const el = document.getElementById(id); if (el) el.textContent = t || ""; }
  function hideQuiz() { const q = document.getElementById("cinema-quiz"); if (q) q.style.display = "none"; }
  function hideSpeak() { const q = document.getElementById("cinema-speak"); if (q) q.style.display = "none"; }
  /* E-fix (Cap. 5, hallazgo H-05): la retroalimentación textual del quiz se escribía en un
     bloque oculto (solo se percibía por color y audio). setFb la escribe y muestra el bloque. */
  function setFb(id, t) { const el = document.getElementById(id); if (el) { el.textContent = t || ""; el.classList.toggle("show", !!t); } }
  function hideSub() { const sub = document.getElementById("cinema-subtitle"); if (sub) sub.classList.remove("show"); }

  function enterScene(i) {
    /* capturar frame actual para crossfade */
    if (st.started && canvas.width > 0 && canvas.height > 0) {
      prevFrameCanvas = document.createElement("canvas");
      prevFrameCanvas.width = canvas.width;
      prevFrameCanvas.height = canvas.height;
      prevFrameCanvas.getContext("2d").drawImage(canvas, 0, 0);
      transitionAlpha = 1;
    }
    st.sceneIdx = i; st.elapsed = 0; st.beatIdx = 0; st.quizActive = false; st.lastSub = -1;
    const s = scene();
    window.CINE_SCENE_ID = s.id; /* E-fix: permite saber qué hecho está en pantalla (p. ej. reproductor documental) */
    setText("cinema-chapter", s.chapter ? "Capítulo " + s.chapter : "");
    setText("cinema-title", s.title || "");
    setText("cinema-subtitle", "");
    hideQuiz(); hideSpeak();
    const fade = document.getElementById("cinema-fade"); if (fade) { fade.style.opacity = "0"; fade.style.display = "none"; }
    // Narración por beats: se dice cada línea del guion conforme aparece su subtítulo.
    Narrator.clear();
    /* E-fix: si la escena tiene video generado, este reemplaza la animación 2D.
       Al terminar el video (o al saltarlo) se continúa con el quiz/pregunta abierta. */
    if (s.scene_video_url) { st.lastSub = st.beatIdx; abrirVideoEscena(s); }
    else cerrarVideoEscena();
  }

  /* -------- video de escena (sustituto de la animación 2D) -------- */
  function abrirVideoEscena(s) {
    const el = document.getElementById("cinema-scenevideoplayer");
    const ov = document.getElementById("cinema-scenevideo");
    if (!el || !ov || !s.scene_video_url) return;
    st.videoPlaying = true; st.paused = true;
    hideSub(); setText("cinema-subtitle", "");
    setText("scenevideo-title", (s.chapter ? "Cap. " + s.chapter + " · " : "") + (s.title || ""));
    videoEscenaId = s.id;
    el.onended = () => { if (String(videoEscenaId) === String(scene().id)) terminarVideoEscena(s); };
    el.onerror = () => { if (String(videoEscenaId) === String(scene().id)) { el.onerror = null; terminarVideoEscena(s); } };
    el.src = s.scene_video_url;
    ov.style.display = "flex";
    /* E-fix: controles por encima del overlay para pausar/salir durante el video */
    ["cinema-controls", "cinema-topbar"].forEach(id => {
      const c = document.getElementById(id); if (c) c.classList.add("above-video");
    });
    el.play().catch(() => {});
  }
  function terminarVideoEscena(s) {
    st.videoPlaying = false;
    const el = document.getElementById("cinema-scenevideoplayer");
    const ov = document.getElementById("cinema-scenevideo");
    if (el) { el.pause(); el.onended = null; el.onerror = null; }
    if (ov) ov.style.display = "none";
    ["cinema-controls", "cinema-topbar"].forEach(id => {
      const c = document.getElementById(id); if (c) c.classList.remove("above-video");
    });
    st.elapsed = s._total;
    onSceneEnd();
  }
  function saltarVideoEscena() {
    if (!st.videoPlaying) return;
    terminarVideoEscena(scene());
  }
  function cerrarVideoEscena() {
    if (!st.videoPlaying) {
      const ov = document.getElementById("cinema-scenevideo");
      if (ov) ov.style.display = "none";
      return;
    }
    /* E-fix: si la escena cambió (navegación ⏮/⏭) solo se cierra el overlay,
       sin saltar al cuestionario de la escena equivocada */
    if (String(videoEscenaId) !== String(scene().id)) {
      st.videoPlaying = false;
      const el = document.getElementById("cinema-scenevideoplayer");
      const ov = document.getElementById("cinema-scenevideo");
      if (el) { el.pause(); el.onended = null; el.onerror = null; }
      if (ov) ov.style.display = "none";
      ["cinema-controls", "cinema-topbar"].forEach(id => {
        const c = document.getElementById(id); if (c) c.classList.remove("above-video");
      });
      st.paused = false;
      return;
    }
    terminarVideoEscena(scene());
  }

  /* ------------------------------- bucle ---------------------------------- */
  function loop(now) {
    if (!st.started) return;
    const dt = Math.min((now - st.last) / 1000, 0.05); st.last = now;
    const s = scene();
    if (!st.paused && !st.quizActive) {
      st.elapsed += dt;
      if (st.elapsed >= s._total) { st.elapsed = s._total; onSceneEnd(); }
      // beat actual
      let acc = 0, bi = 0;
      for (let k = 0; k < s._beats.length; k++) { acc += s._beats[k].dur; if (st.elapsed < acc) { bi = k; break; } bi = k; }
      if (bi !== st.beatIdx) { st.beatIdx = bi; }
    }
    drawFrame(now, s);
    requestAnimationFrame(loop);
  }

  function drawFrame(now, s) {
    const rawProgress = s._total ? Math.min(1, st.elapsed / s._total) : 0;
    const progress = easeInOutCubic(rawProgress);
    const scale = 1 + 0.10 * progress;
    const panX = Math.sin(progress * Math.PI * 1.5) * W * 0.03;
    const panY = -progress * H * 0.02;
    ctx.clearRect(0, 0, W, H);
    const bg = window.Scene2D.getBackground(s.environment_type, W, H);
    ctx.save();
    ctx.translate(W / 2 + panX, H / 2 + panY);
    ctx.scale(scale, scale);
    ctx.translate(-W / 2, -H / 2);
    ctx.drawImage(bg, 0, 0, W, H);
    window.Scene2D.drawClouds(ctx, W, H, now / 1000, H * 0.62, s.environment_type);
    if (window.Scene2D.drawEnvDynamic) window.Scene2D.drawEnvDynamic(s.environment_type, ctx, W, H, now / 1000);
    const b = s._beats[st.beatIdx] || s._beats[0];
    if (!st.videoPlaying && st.beatIdx !== st.lastSub) {
      const sub = document.getElementById("cinema-subtitle");
      if (sub) { sub.textContent = b ? b.text : ""; sub.classList.add("show"); }
      if (!st.quizActive) Narrator.say(b ? b.text : "", b ? beatUrl(s, st.beatIdx) : null);
      st.lastSub = st.beatIdx;
    }
    /* fade de entrada de personajes (0.8s) */
    const charAlpha = Math.min(1, st.elapsed / 0.8);
    s._chars.forEach((c, idx) => {
      const x = c.xFrac * W, footY = c.footFrac * H, h = c.hFrac * H;
      const talking = !st.quizActive && idx === (b ? b.sp : 0);
      if (window.Scene2D.drawCharacterById) window.Scene2D.drawCharacterById(c.charId, ctx, x, footY, h, talking, now / 1000, c.facing, charAlpha);
      else window.Scene2D.drawCharacter(ctx, x, footY, h, window.Scene2D.charPalette(c.paletteIndex), talking, now / 1000, c.facing, charAlpha);
    });
    ctx.restore();
    /* crossfade: dibujar frame anterior con alpha decreciente */
    if (prevFrameCanvas && transitionAlpha > 0) {
      ctx.globalAlpha = transitionAlpha;
      ctx.drawImage(prevFrameCanvas, 0, 0, W, H);
      ctx.globalAlpha = 1;
      transitionAlpha -= (1 / TRANSITION_DURATION) * (1 / 60);
      if (transitionAlpha <= 0) { prevFrameCanvas = null; transitionAlpha = 0; }
    }
  }

  /* ------------------------------- encuesta ------------------------------- */
  function onSceneEnd() {
    st.quizActive = true;
    Narrator.clear(); /* E-fix: la narración de la escena se detiene cuando abre la encuesta */
    if (scene().questions && scene().questions.length) showQuiz(scene());
    else if (scene().pregunta_abierta) showSpeak(scene());
    else nextScene();
  }

  function showQuiz(s) {
    const qs = s.questions || [];
    if (!qs.length) { nextScene(); return; }
    const q = qs[0];
    const box = document.getElementById("cinema-quiz");
    setText("quiz-scene", s.title || "");
    setText("quiz-question", q.question || q.q || q.pregunta || "");
    setFb("quiz-feedback", "");
    hideSub(); /* E-fix: el subtítulo de la escena no compite con la tarjeta del quiz */
    const opts = document.getElementById("quiz-options");
    opts.innerHTML = "";
    const options = q.options || q.opciones || [];
    const correctIdx = (q.correct != null ? q.correct : (q.answer != null ? q.answer : q.correcta));
    let selected = null;
    const nextBtn = document.getElementById("quiz-next");
    if (nextBtn) nextBtn.classList.add("d-none");

    options.forEach((opt, i) => {
      const btn = document.createElement("button");
      btn.type = "button"; btn.className = "quiz-option"; btn.textContent = opt;
      btn.onclick = () => {
        selected = i;
        // limpiar estados previos
        Array.from(opts.children).forEach(c => c.classList.remove("correct", "wrong"));
        if (i === correctIdx) {
          btn.classList.add("correct");
          setFb("quiz-feedback", "¡Correcto!");
          Sound.speak("¡Correcto!", "/audio/feedback/correcto.mp3");
          s._correct = true;
          if (nextBtn) nextBtn.classList.remove("d-none");
        } else {
          // ERROR: señalar la elegida (roja) y la válida (verde) + audio
          btn.classList.add("wrong");
          if (opts.children[correctIdx]) opts.children[correctIdx].classList.add("correct");
          const msg = "Respuesta incorrecta. La opción correcta es: " + options[correctIdx] + ".";
          setFb("quiz-feedback", msg);
          Sound.speak(msg, "/audio/feedback/incorrecto.mp3");
          if (nextBtn) nextBtn.classList.remove("d-none");
        }
      };
      opts.appendChild(btn);
    });

    if (nextBtn) nextBtn.onclick = () => {
      if (selected == null) { setFb("quiz-feedback", "Selecciona una opción para continuar."); Sound.speak("Selecciona una opción para continuar.", "/audio/feedback/selecciona.mp3"); return; }
      box.style.display = "none";
      if (s.pregunta_abierta) showSpeak(s); else nextScene();
    };
    box.style.display = "flex";
  }

  /* cuadro "explícalo con tus palabras" (opcional, con audio de feedback) */
  function showSpeak(s) {
    const box = document.getElementById("cinema-speak");
    const pa = s.pregunta_abierta || {};
    setText("speak-scene", s.title || "");
    setText("speak-objetivo", s.objetivo || "");
    setText("speak-question", pa.pregunta || pa.question || "Explica con tus palabras lo que acabas de ver.");
    setText("speak-hint", "");
    setFb("speak-feedback", "");
    hideSub(); /* E-fix: el subtítulo no compite con la hoja de pregunta abierta */
    const ta = document.getElementById("speak-answer"); if (ta) ta.value = "";
    const nextBtn = document.getElementById("speak-next");
    if (nextBtn) nextBtn.onclick = () => {
      const ans = (ta && ta.value || "").trim();
      if (!ans) { setFb("speak-feedback", "Escribe tu respuesta para continuar."); Sound.speak("Escribe tu respuesta para continuar.", "/audio/feedback/escribe.mp3"); return; }
      fetch("/cine/evaluate", {
        method: "POST",
        headers: { "Content-Type": "application/json", "X-CSRF-Token": csrf() },
        body: JSON.stringify({ scene_id: s.id, answer: ans, used_hints: 0 })
      }).then(r => r.json()).then(d => {
        const fb = d.feedback || (d.etiqueta === "correcta" ? "¡Muy bien!" : "Sigue practicando.");
        /* E-fix: feedback pre-generado solo para los mensajes fijos; los
           personalizados del servidor siguen con la síntesis del navegador */
        const fbUrl = d.feedback ? null : (d.etiqueta === "correcta" ? "/audio/feedback/muybien.mp3" : "/audio/feedback/sigue.mp3");
        setFb("speak-feedback", fb + (d.respuesta_esperada ? "  ·  Respuesta esperada: " + d.respuesta_esperada : ""));
        Sound.speak(fb, fbUrl);
        setTimeout(() => { box.style.display = "none"; nextScene(); }, 1600);
      }).catch(() => { box.style.display = "none"; nextScene(); });
    };
    box.style.display = "flex";
  }

  function csrf() {
    const m = document.querySelector("meta[name=csrf-token]");
    return m ? m.content : "";
  }

  /* ------------------------------ navegación ----------------------------- */
  function nextScene() {
    if (st.sceneIdx < C.scenes.length - 1) enterScene(st.sceneIdx + 1);
    else showResults();
  }
  function prevScene() { if (st.sceneIdx > 0) enterScene(st.sceneIdx - 1); }
  function showResults() {
    const total = C.scenes.length;
    const ok = C.scenes.filter(s => s._correct).length;
    const box = document.getElementById("cinema-results");
    setText("results-title", "Recorrido completado");
    setText("results-score", ok + " / " + total + " aciertos");
    setText("results-detail", ok === total ? "¡Perfecto! Dominas el recorrido." : "Repasa las escenas que fallaste para mejorar.");
    setText("results-points", "");
    if (box) box.style.display = "flex";
    // gamificación best-effort
    if (C.routeId) {
      fetch("/recorridos/" + C.routeId + "/complete", {
        method: "POST", headers: { "Content-Type": "application/json", "X-CSRF-Token": csrf() },
        body: JSON.stringify({ correct: ok, total: total })
      }).then(r => r.json()).then(d => {
        if (d.total_points == null) return;
        /* E-fix EF-12: en invitado los puntos son de sesión y se avisa (antes la banda quedaba vacía) */
        const etiqueta = d.local ? "Puntos de esta sesión: " + d.total_points + " (inicia sesión para guardarlos)" : "Puntos: " + d.total_points;
        setText("results-points", etiqueta);
      }).catch(() => {});
    }
  }

  /* ------------------------------ controles ------------------------------ */
  function wireControls() {
    const ctr = document.getElementById("cinema-controls");
    if (ctr && !document.getElementById("btn-prev")) {
      const prev = document.createElement("button"); prev.id = "btn-prev"; prev.title = "Escena anterior"; prev.type = "button"; prev.textContent = "⏮";
      prev.setAttribute("aria-label", "Escena anterior"); /* E-fix: nombre accesible explícito (los iconos no se anuncian con title) */
      const next = document.createElement("button"); next.id = "btn-next"; next.title = "Siguiente escena"; next.type = "button"; next.textContent = "⏭";
      next.setAttribute("aria-label", "Siguiente escena");
      ctr.insertBefore(prev, ctr.firstChild); ctr.appendChild(next);
      prev.onclick = prevScene; next.onclick = nextScene;
    }
    const sb = document.getElementById("btn-sound"); if (sb) { sb.setAttribute("aria-label", "Sonido y narración"); sb.onclick = () => { Sound.muted = !Sound.muted; Narrator.enabled = !Sound.muted; sb.textContent = Sound.muted ? "🔇" : "🔊"; sb.setAttribute("aria-label", Sound.muted ? "Activar sonido y narración" : "Silenciar sonido y narración"); if (!Sound.muted) Sound.speak(""); }; }
    const pb = document.getElementById("btn-pause"); if (pb) { pb.setAttribute("aria-label", "Pausar o reproducir"); pb.onclick = () => { if (st.videoPlaying) { const el = document.getElementById("cinema-scenevideoplayer"); if (el) { if (el.paused) el.play().catch(() => {}); else el.pause(); } return; } st.paused = !st.paused; pb.textContent = st.paused ? "▶" : "⏸"; pb.setAttribute("aria-label", st.paused ? "Reproducir" : "Pausar"); }; }
    const rb = document.getElementById("btn-restart"); if (rb) { rb.setAttribute("aria-label", "Reiniciar escena"); rb.onclick = () => enterScene(st.sceneIdx); }
    /* E-fix: saltar el video de la escena pasa directo al cuestionario */
    const svClose = document.getElementById("btn-scenevideo-close"); if (svClose) svClose.onclick = saltarVideoEscena;
    const svSkip = document.getElementById("btn-scenevideo-skip"); if (svSkip) svSkip.onclick = saltarVideoEscena;
    const rep = document.getElementById("btn-replay"); if (rep) rep.onclick = () => { C.scenes.forEach(s => s._correct = false); enterScene(0); if (document.getElementById("cinema-results")) document.getElementById("cinema-results").style.display = "none"; };
    const hub = document.getElementById("btn-hub"); if (hub) hub.onclick = () => { location.href = "/recorridos"; };
    window.addEventListener("keydown", e => {
      const t = e.target;
      if (t && (t.tagName === "TEXTAREA" || t.tagName === "INPUT" || t.isContentEditable)) return;
      if (e.code === "Space") { e.preventDefault(); if (st.videoPlaying) { saltarVideoEscena(); return; } st.paused = !st.paused; if (pb) pb.textContent = st.paused ? "▶" : "⏸"; }
      else if (e.code === "Escape" && st.videoPlaying) { saltarVideoEscena(); }
      else if (e.code === "ArrowRight") nextScene();
      else if (e.code === "ArrowLeft") prevScene();
    });
  }

  /* --------------------------- arranque ---------------------------------- */
  function startCinema() {
    Sound.init(); Sound.resume();
    wireControls();
    const ls = document.getElementById("loading-screen");
    if (ls) ls.style.display = "none";
    const fade = document.getElementById("cinema-fade"); if (fade) { fade.style.opacity = "0"; fade.style.display = "none"; }
    st.started = true; st.last = performance.now();
    enterScene(0);
    requestAnimationFrame(loop);
  }

  function setupPlayButton() {
    const ls = document.getElementById("loading-screen");
    if (!ls) { startCinema(); return; }
    ls.innerHTML = `
      <button id="cine-play" aria-label="Reproducir" style="
        width:120px;height:120px;border-radius:50%;border:none;cursor:pointer;
        background:radial-gradient(circle at 35% 30%, #ffd76b, #c79a2a);
        box-shadow:0 10px 40px rgba(0,0,0,.6);display:flex;align-items:center;justify-content:center;
        font-size:54px;color:#1a1a1a;transition:transform .15s;">
        <span style="margin-left:8px;">&#9658;</span>
      </button>
      <div class="text-white-50 small mt-3">Toca para comenzar el recorrido</div>`;
    const btn = document.getElementById("cine-play");
    if (btn) { btn.onmouseenter = () => btn.style.transform = "scale(1.06)"; btn.onmouseleave = () => btn.style.transform = "scale(1)"; btn.onclick = startCinema; }
  }

  if (C.autostart) startCinema();
  else setupPlayButton();
})();
