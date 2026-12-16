// Empacota build/app/ em um .ipk (ar + tar.gz) com o MESMO layout dos pacotes que já instalaram e abriram na TV LG
// (nomes do ar com "/" final, caminhos "./usr/palm/...", pastas 0755 e arquivos 0644). Sem dependências externas.
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';
import {fileURLToPath} from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const appDir = path.join(root, 'build', 'app');
if (!fs.existsSync(path.join(appDir, 'index.html'))) throw new Error('build/app não existe: rode "npm run build" antes.');
const info = JSON.parse(fs.readFileSync(path.join(appDir, 'appinfo.json'), 'utf8'));
const id = info.id, ver = info.version;

/* ---- tar (ustar) ---- */
const oct = (n, len) => n.toString(8).padStart(len - 1, '0') + '\0';
function header(name, size, mode, type) {
  if (Buffer.byteLength(name) > 100) throw new Error('caminho longo demais para ustar: ' + name);
  const h = Buffer.alloc(512);
  h.write(name, 0, 'utf8'); h.write(oct(mode, 8), 100); h.write(oct(0, 8), 108); h.write(oct(0, 8), 116);
  h.write(oct(size, 12), 124); h.write(oct(Math.floor(Date.now() / 1000), 12), 136);
  h.write('        ', 148); h.write(type, 156); h.write('ustar\0', 257); h.write('00', 263);
  let sum = 0; for (const b of h) sum += b;
  h.write(oct(sum, 7).slice(0, 6) + '\0 ', 148);
  return h;
}
function makeTar(entries) {           // entries: {name, dir?, data?, mode}
  const parts = [];
  for (const e of entries) {
    if (e.dir) { parts.push(header(e.name, 0, 0o755, '5')); continue; }
    parts.push(header(e.name, e.data.length, 0o644, '0'), e.data, Buffer.alloc((512 - e.data.length % 512) % 512));
  }
  parts.push(Buffer.alloc(1024));
  return zlib.gzipSync(Buffer.concat(parts));
}

/* ---- conteúdo ---- */
const base = `./usr/palm/applications/${id}`;
const files = [];
(function walk(dir, rel) {
  for (const n of fs.readdirSync(dir).sort()) {
    const p = path.join(dir, n), r = rel ? rel + '/' + n : n;
    if (fs.statSync(p).isDirectory()) { files.push({name: `${base}/${r}`, dir: true}); walk(p, r); }
    else files.push({name: `${base}/${r}`, data: fs.readFileSync(p)});
  }
})(appDir, '');
const total = files.reduce((a, f) => a + (f.data ? f.data.length : 0), 0);
const pkgInfo = Buffer.from(JSON.stringify({id, version: ver, app: id}, null, 2) + '\n');
const data = makeTar([
  {name: './usr', dir: true}, {name: './usr/palm', dir: true}, {name: './usr/palm/packages', dir: true},
  {name: `./usr/palm/packages/${id}`, dir: true}, {name: `./usr/palm/packages/${id}/packageinfo.json`, data: pkgInfo},
  {name: './usr/palm/applications', dir: true}, {name: base, dir: true}, ...files]);
const control = Buffer.from(['Package: ' + id, 'Version: ' + ver, 'Section: misc', 'Priority: optional', 'Architecture: all',
  'Installed-Size: ' + total, 'Maintainer: N/A <nobody@example.com>', 'Description: This is a webOS application.',
  'webOS-Package-Format-Version: 2', 'webOS-Packager-Version: x.y.x', ''].join('\n'));
const ctl = makeTar([{name: './control', data: control}]);

/* ---- ar ---- */
const arHdr = (name, size) => Buffer.from(name.padEnd(16) + '0'.padEnd(12) + '0'.padEnd(6) + '0'.padEnd(6) + '644'.padEnd(8) + String(size).padEnd(10) + '`\n');
const arMember = (name, buf) => Buffer.concat([arHdr(name, buf.length), buf, buf.length % 2 ? Buffer.from('\n') : Buffer.alloc(0)]);
const ipk = Buffer.concat([Buffer.from('!<arch>\n'), arMember('debian-binary/', Buffer.from('2.0\n')), arMember('control.tar.gz/', ctl), arMember('data.tar.gz/', data)]);

fs.mkdirSync(path.join(root, 'dist'), {recursive: true});
const out = path.join(root, 'dist', `${id.replaceAll('.', '_')}_${ver.replaceAll('.', '_')}_all.ipk`);
fs.writeFileSync(out, ipk);
console.log('IPK gerado:', path.relative(root, out), (ipk.length / 1048576).toFixed(1) + ' MB  (id ' + id + ', versão ' + ver + ')');
