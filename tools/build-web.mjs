#!/usr/bin/env node
// Exporta el juego para Web en build/web, listo para Cloudflare Workers.
//
//   npm run build
//
// - En Linux (p. ej. el entorno de build de Cloudflare) descarga Godot y SOLO las
//   plantillas Web (~20 MB, con peticiones por rangos al .tpz de 1,2 GB).
// - En otros sistemas usa el Godot de la variable GODOT y las plantillas que tengas
//   instaladas desde el editor.
// - Cloudflare Workers no acepta archivos de más de 25 MiB: si index.wasm los supera
//   se sube comprimido (index.wasm.gz) y el HTML lo descomprime en el navegador
//   (ver html/head_include en export_presets.cfg).

import { spawnSync } from "node:child_process";
import { chmodSync, existsSync, mkdirSync, readFileSync, rmSync, statSync, unlinkSync, writeFileSync } from "node:fs";
import { homedir, platform } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { gzipSync, inflateRawSync } from "node:zlib";

const VERSION = "4.6";
const RELEASE = `https://github.com/godotengine/godot/releases/download/${VERSION}-stable`;
const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const CACHE = join(ROOT, ".cache", "godot");
const OUT = join(ROOT, "build", "web");
const MAX_ASSET_SIZE = 25 * 1024 * 1024;

function log(msg) {
  console.log(`[build-web] ${msg}`);
}

// ------------------------------------------------------------- lectura de ZIP
function findEntries(centralDir, count) {
  const entries = new Map();
  let p = 0;
  for (let i = 0; i < count; i++) {
    const method = centralDir.readUInt16LE(p + 10);
    const compSize = centralDir.readUInt32LE(p + 20);
    const nameLen = centralDir.readUInt16LE(p + 28);
    const extraLen = centralDir.readUInt16LE(p + 30);
    const commentLen = centralDir.readUInt16LE(p + 32);
    const offset = centralDir.readUInt32LE(p + 42);
    const name = centralDir.toString("utf8", p + 46, p + 46 + nameLen);
    entries.set(name, { method, compSize, offset });
    p += 46 + nameLen + extraLen + commentLen;
  }
  return entries;
}

function findEOCD(tail) {
  for (let i = tail.length - 22; i >= 0; i--) {
    if (tail.readUInt32LE(i) === 0x06054b50) {
      return { count: tail.readUInt16LE(i + 10), size: tail.readUInt32LE(i + 12), offset: tail.readUInt32LE(i + 16) };
    }
  }
  throw new Error("ZIP sin directorio central");
}

function decompress(entry, data) {
  return entry.method === 0 ? data : inflateRawSync(data);
}

// Lee entradas de un ZIP remoto sin descargarlo entero (HTTP Range).
async function readRemoteZip(url, names) {
  const head = await fetch(url, { method: "HEAD", redirect: "follow" });
  const finalUrl = head.url;
  const size = Number(head.headers.get("content-length"));
  const range = async (start, end) => {
    const res = await fetch(finalUrl, { headers: { Range: `bytes=${start}-${end}` } });
    if (res.status !== 206) throw new Error(`El servidor no admite rangos (${res.status})`);
    return Buffer.from(await res.arrayBuffer());
  };
  const tail = await range(Math.max(0, size - 65558), size - 1);
  const eocd = findEOCD(tail);
  const entries = findEntries(await range(eocd.offset, eocd.offset + eocd.size - 1), eocd.count);
  const result = {};
  for (const name of names) {
    const e = entries.get(name);
    if (!e) throw new Error(`No existe ${name} en ${url}`);
    const header = await range(e.offset, e.offset + 29);
    const dataStart = e.offset + 30 + header.readUInt16LE(26) + header.readUInt16LE(28);
    result[name] = decompress(e, await range(dataStart, dataStart + e.compSize - 1));
  }
  return result;
}

async function readZipFromUrl(url, name) {
  const res = await fetch(url);
  if (!res.ok) throw new Error(`Descarga fallida ${url}: ${res.status}`);
  const zip = Buffer.from(await res.arrayBuffer());
  const eocd = findEOCD(zip.subarray(Math.max(0, zip.length - 65558)));
  const e = findEntries(zip.subarray(eocd.offset, eocd.offset + eocd.size), eocd.count).get(name);
  const dataStart = e.offset + 30 + zip.readUInt16LE(e.offset + 26) + zip.readUInt16LE(e.offset + 28);
  return decompress(e, zip.subarray(dataStart, dataStart + e.compSize));
}

// ------------------------------------------------------------- Godot y plantillas
async function getGodot() {
  if (process.env.GODOT) return process.env.GODOT;
  if (platform() !== "linux") {
    throw new Error("Define la variable GODOT con la ruta a tu ejecutable de Godot 4.6.");
  }
  const bin = join(CACHE, `Godot_v${VERSION}-stable_linux.x86_64`);
  if (!existsSync(bin)) {
    log(`Descargando Godot ${VERSION}...`);
    mkdirSync(CACHE, { recursive: true });
    const name = `Godot_v${VERSION}-stable_linux.x86_64`;
    writeFileSync(bin, await readZipFromUrl(`${RELEASE}/${name}.zip`, name));
    chmodSync(bin, 0o755);
  }
  return bin;
}

async function ensureTemplates() {
  if (platform() !== "linux") return; // en Windows/macOS: instálalas desde el editor
  const dir = join(process.env.XDG_DATA_HOME || join(homedir(), ".local", "share"), "godot", "export_templates", `${VERSION}.stable`);
  const files = ["web_nothreads_release.zip", "web_nothreads_debug.zip"];
  if (files.every((f) => existsSync(join(dir, f)))) return;
  log("Descargando plantillas de exportación Web...");
  mkdirSync(dir, { recursive: true });
  const entries = await readRemoteZip(`${RELEASE}/Godot_v${VERSION}-stable_export_templates.tpz`, files.map((f) => `templates/${f}`));
  for (const f of files) writeFileSync(join(dir, f), entries[`templates/${f}`]);
}

function run(bin, args) {
  const r = spawnSync(bin, args, { cwd: ROOT, stdio: ["ignore", "pipe", "pipe"], encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
  const out = (r.stdout || "") + (r.stderr || "");
  const important = out.split("\n").filter((l) => /ERROR|error:/.test(l) && !/ObjectDB|resources still in use/.test(l));
  if (important.length) console.log(important.join("\n"));
  return r.status;
}

// Godot escanea todas las carpetas del proyecto: estas no deben importarse.
function ignoreForGodot(...dirs) {
  for (const d of dirs) {
    mkdirSync(join(ROOT, d), { recursive: true });
    writeFileSync(join(ROOT, d, ".gdignore"), "");
  }
}

// ------------------------------------------------------------- main
ignoreForGodot("node_modules", ".cache", "build");
const godot = await getGodot();
await ensureTemplates();

rmSync(OUT, { recursive: true, force: true });
mkdirSync(OUT, { recursive: true });
ignoreForGodot("build");

log("Importando recursos...");
run(godot, ["--headless", "--import"]);
log("Exportando (preset Web)...");
run(godot, ["--headless", "--export-release", "Web", join(OUT, "index.html")]);

const wasm = join(OUT, "index.wasm");
if (!existsSync(wasm) || !existsSync(join(OUT, "index.pck"))) {
  console.error("[build-web] La exportación falló: no se generó index.wasm / index.pck");
  process.exit(1);
}

if (statSync(wasm).size > MAX_ASSET_SIZE) {
  writeFileSync(`${wasm}.gz`, gzipSync(readFileSync(wasm), { level: 9 }));
  unlinkSync(wasm);
  log(`index.wasm comprimido: ${(statSync(`${wasm}.gz`).size / 1048576).toFixed(1)} MB`);
}

log("Listo en build/web");
