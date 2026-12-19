// Gera build/app/: copia o código do app e embute o Ruffle (WebAssembly "vanilla") e o SWF como data: URLs em arquivos .js.
// Motivo: na TV o app abre via file://, onde fetch/XHR de arquivos locais não é confiável.
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const out = path.join(root, 'build', 'app');
const ruffleDir = path.join(root, 'node_modules', '@ruffle-rs', 'ruffle');
if (!fs.existsSync(path.join(ruffleDir, 'ruffle.js'))) throw new Error('Ruffle não encontrado: rode "npm install" antes.');

fs.rmSync(out, {recursive: true, force: true});          // só apaga a própria pasta de build
fs.mkdirSync(path.join(out, 'data'), {recursive: true});

// código do app + arquivos webOS (appinfo, ícones)
for (const f of fs.readdirSync(path.join(root, 'src', 'app'))) fs.copyFileSync(path.join(root, 'src', 'app', f), path.join(out, f));
for (const f of fs.readdirSync(path.join(root, 'src', 'webos'))) fs.copyFileSync(path.join(root, 'src', 'webos', f), path.join(out, f));

// Ruffle (JS) + WebAssembly compatível com Chromium 94 (sem extensões: reference-types só chega no Chromium 96)
fs.copyFileSync(path.join(ruffleDir, 'ruffle.js'), path.join(out, 'ruffle.js'));
const wasm = fs.readdirSync(ruffleDir).find(f => /^ruffle_web-wasm_mvp_bg\..+\.wasm$/.test(f));
if (!wasm) throw new Error('wasm "mvp" do Ruffle não encontrado (versão do pacote mudou?)');
const b64 = f => fs.readFileSync(f).toString('base64');
fs.writeFileSync(path.join(out, 'data', 'wasm.js'), `window.__WASM_URL="data:application/wasm;base64,${b64(path.join(ruffleDir, wasm))}";\n`);
const swfPath = path.join(root, 'assets', (fs.existsSync(path.join(root, 'assets', '1123-4p.swf')) && process.env.SWF !== 'orig') ? '1123-4p.swf' : '1123.swf');   // SWF=orig força o original
console.log('  SWF:', path.basename(swfPath));
fs.writeFileSync(path.join(out, 'data', 'swf.js'), `window.__SWF_URL="data:application/x-shockwave-flash;base64,${b64(swfPath)}";\n`);

const kb = f => (fs.statSync(f).size / 1024).toFixed(0) + ' KB';
console.log('build/app pronto:');
for (const f of ['index.html', 'bridge.js', 'appinfo.json', 'ruffle.js', 'data/wasm.js', 'data/swf.js']) console.log('  ', f.padEnd(14), kb(path.join(out, f)));
