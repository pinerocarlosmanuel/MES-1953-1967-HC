// Captura las 60 escenas del cine a .webm usando el ventana estable de swiftshader
// (la escena se corrompe ~9s, así que grabamos solo ~6.5s tras iniciar).
// Uso: node scripts/capture_scenes.mjs [count] [start]
import { chromium } from "playwright-core";
import fs from "fs";

const ROUTE = 1;
const BASE = `http://127.0.0.1:3001/recorridos/${ROUTE}`;
const OUT = "/home/iades/Desktop/Proyecto MES Historia/Desarrollo/rutas_historicas/public/videos/scenes";
fs.mkdirSync(OUT, { recursive: true });

const CHROME = process.env.CHROME_BIN ||
  "/home/iades/.cache/ms-playwright/chromium-1208/chrome-linux64/chrome";

const COUNT = parseInt(process.argv[2] || "60", 10);
const START = parseInt(process.argv[3] || "0", 10);

const ARGS = [
  "--no-sandbox", "--disable-dev-shm-usage",
  "--use-gl=angle", "--use-angle=swiftshader",
  "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--enable-webgl"
];

for (let i = START; i < START + COUNT; i++) {
  const id0 = await sceneIdAt(i).catch(() => null);
  if (id0 != null && fs.existsSync(`${OUT}/${id0}.webm`)) {
    console.log(`SKIP scene ${i} -> ${id0}.webm (ya existe)`);
    continue;
  }
  let browser;
  try {
    browser = await chromium.launch({ executablePath: CHROME, args: ARGS });
    const ctx = await browser.newContext({ viewport: { width: 1280, height: 720 } });
    const page = await ctx.newPage();
    const errs = [];
    page.on("pageerror", e => errs.push(e.message));
    await page.goto(`${BASE}?scene=${i}&autostart=1`, { waitUntil: "domcontentloaded", timeout: 30000 });
    await page.waitForFunction(() => {
      const l = document.getElementById("loading-screen");
      return !l || l.style.display === "none";
    }, { timeout: 20000 });
    await page.waitForTimeout(350);
    const b64 = await page.evaluate(async () => {
      const cv = document.getElementById("cinema-canvas");
      if (!cv) return null;
      const stream = cv.captureStream(30);
      const mime = MediaRecorder.isTypeSupported("video/webm;codecs=vp9")
        ? "video/webm;codecs=vp9" : "video/webm";
      const rec = new MediaRecorder(stream, { mimeType: mime, videoBitsPerSecond: 2500000 });
      const chunks = [];
      rec.ondataavailable = e => { if (e.data && e.data.size) chunks.push(e.data); };
      const done = new Promise(res => { rec.onstop = res; });
      rec.start();
      await new Promise(r => setTimeout(r, 6500));
      rec.stop();
      await done;
      const blob = new Blob(chunks, { type: "video/webm" });
      const buf = await blob.arrayBuffer();
      let bin = "";
      const bytes = new Uint8Array(buf);
      const step = 0x8000;
      for (let p = 0; p < bytes.length; p += step) {
        bin += String.fromCharCode.apply(null, bytes.subarray(p, p + step));
      }
      return btoa(bin);
    });
    const id = await page.evaluate(() =>
      (window.CINEMA && window.CINEMA.scenes[0] && window.CINEMA.scenes[0].id) || i
    ).catch(() => i);
    if (b64) {
      fs.writeFileSync(`${OUT}/${id}.webm`, Buffer.from(b64, "base64"));
      console.log(`OK scene ${i} -> ${id}.webm (${(b64.length * 0.75 / 1024).toFixed(0)} KB)`);
    } else {
      console.log(`FAIL scene ${i}: no canvas/video`);
    }
    if (errs.length) console.log(`  pageerrors: ${errs.slice(0, 3).join(" | ")}`);
    await ctx.close();
  } catch (e) {
    console.log(`ERR scene ${i}: ${e.message}`);
  } finally {
    if (browser) await browser.close().catch(() => {});
  }
}

console.log("DONE");

async function sceneIdAt(i) {
  const html = await (await fetch(`${BASE}?scene=${i}`)).text();
  const ids = [...html.matchAll(/"id":(\d+)/g)].map(m => +m[1]);
  return ids[i] ?? null;
}
