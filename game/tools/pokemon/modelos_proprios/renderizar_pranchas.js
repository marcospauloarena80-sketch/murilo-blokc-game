#!/usr/bin/env node
'use strict';
// Pranchas de revisão dos modelos próprios (W10): para cada espécie, a arte oficial (só referência, não
// vai para o jogo) ao lado de renders do GLB gerado — frente, 3/4, lado, costas e "a 10 m" (tamanho em
// pixels de uma tela 720p com FOV 50°, ampliado ×2 sem suavizar) — e uma tira com as animações.
// Render: three.js (unpkg) num Chromium sem janela (Playwright), textura nearest como no jogo.
//
//   node tools/pokemon/modelos_proprios/renderizar_pranchas.js gulpin swalot [--refs <pasta com <num>.png>]
// Saída: docs/qa/pokemon_universo/pranchas/modelos_proprios/<slug>.png e <slug>_animacoes.png
const fs = require('fs');
const path = require('path');

const RAIZ = path.resolve(__dirname, '..', '..', '..');
const args = process.argv.slice(2);
const opt = (k, d) => { const i = args.indexOf(k); return i >= 0 ? args[i + 1] : d; };
// --saida <pasta>: grava as pranchas noutra pasta (ex.: docs/qa/consolidacao2/pranchas) sem tocar nas antigas.
const SAIDA = path.resolve(opt('--saida', path.join(RAIZ, '..', 'docs', 'qa', 'pokemon_universo', 'pranchas', 'modelos_proprios')));
const REFS = path.resolve(opt('--refs', process.env.REFS_POKEMON || path.join(RAIZ, '..', 'docs', 'qa', 'pokemon_universo', 'referencias')));
const slugs = args.filter((a, i) => !a.startsWith('--') && !(i > 0 && ['--refs', '--saida'].includes(args[i - 1])));

function playwright() {
  for (const p of [process.env.PLAYWRIGHT_MODULO, require('path').join(require('os').homedir(), '.npm/_npx/6bcb61ec6d5aea22/node_modules/playwright'), 'playwright'].filter(Boolean)) {
    try { return require(p); } catch (e) { /* próximo */ }
  }
  throw new Error('playwright não encontrado');
}
const lerJson = (a) => JSON.parse(fs.readFileSync(a, 'utf8'));

const PAGINA = `<!doctype html><html><head><meta charset="utf-8">
<script type="importmap">{"imports":{"three":"https://unpkg.com/three@0.160.0/build/three.module.js","three/addons/":"https://unpkg.com/three@0.160.0/examples/jsm/"}}</script>
</head><body style="margin:0;background:#fff">
<script type="module">
import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
window.renderizar = async (e) => {
  const gltf = await new GLTFLoader().loadAsync(e.glb);
  const cena = new THREE.Scene();
  cena.add(new THREE.HemisphereLight(0xffffff, 0x8a8a7a, 1.6));
  const sol = new THREE.DirectionalLight(0xffffff, 1.4); sol.position.set(-3, 6, -5); cena.add(sol);
  const chao = new THREE.Mesh(new THREE.CircleGeometry(1, 48), new THREE.MeshLambertMaterial({ color: 0xb9c4ae }));
  chao.rotation.x = -Math.PI / 2; chao.position.y = -0.002; chao.scale.setScalar(Math.max(e.altura_m, e.largura_m) * 1.1); cena.add(chao);
  const raiz = gltf.scene; raiz.scale.setScalar(e.base_scale); raiz.position.y = -e.chao_y * e.base_scale; cena.add(raiz);
  raiz.traverse(o => { if (o.isMesh) { const ms = Array.isArray(o.material) ? o.material : [o.material]; for (const mt of ms) if (mt.map) { mt.map.magFilter = THREE.NearestFilter; mt.map.minFilter = THREE.NearestFilter; mt.map.needsUpdate = true; } } });
  const mixer = new THREE.AnimationMixer(raiz);
  const pose = (nome, t) => { mixer.stopAllAction(); const c = gltf.animations.find(a => a.name === nome); if (c) { const ac = mixer.clipAction(c); ac.play(); mixer.setTime(Math.min(t, c.duration - 1e-3)); } else mixer.setTime(0); raiz.updateMatrixWorld(true); };
  // Enquadramento pela caixa real da pose de repouso (inclui cauda/asas fora da largura do índice).
  pose('ground_idle', 0);
  const bx = new THREE.Box3().setFromObject(raiz, true), tam = bx.getSize(new THREE.Vector3());
  const H = Math.max(tam.y, 0.05), L = Math.max(tam.x, tam.z, H * 0.6);
  const alvo = bx.getCenter(new THREE.Vector3());
  const rend = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true, alpha: true });
  const foto = (w, h, ang, elev, dist, fov) => {
    rend.setSize(w, h);
    const cam = new THREE.PerspectiveCamera(fov || 30, w / h, 0.01, 500);
    const r = dist || Math.max(H, L) * 2.5 + 0.3;
    const a = ang * Math.PI / 180, el = elev * Math.PI / 180;
    cam.position.set(Math.sin(a) * Math.cos(el) * r, alvo.y + Math.sin(el) * r, -Math.cos(a) * Math.cos(el) * r);
    cam.lookAt(alvo); rend.setClearColor(0x000000, 0); rend.render(cena, cam);
    return rend.domElement.toDataURL('image/png');
  };
  pose('ground_idle', 0);
  const vistas = { frente: foto(360, 360, 0, 8), tres_quartos: foto(360, 360, -38, 14), lado: foto(360, 360, -90, 6), costas: foto(360, 360, 180, 12) };
  // "a 10 m": tela 720p, FOV vertical 50°; janela de 200 px de altura recortada dessa tela.
  const fovPeq = 2 * Math.atan(Math.tan(25 * Math.PI / 180) * 240 / 720) * 180 / Math.PI;
  // --longe-auto: modelos maiores que ~2,2 m não cabem inteiros a 10 m; afasta até caber (4,5× o maior lado) (distância real escrita no rótulo).
  const distLonge = e.longe_auto ? Math.max(10, +(Math.max(H, L) * 4.5).toFixed(1)) : 10;
  const longe = foto(240, 240, -38, 10, distLonge, fovPeq);
  const quadros = [];
  for (const [nome, t, rot] of e.quadros) { if (gltf.animations.some(a => a.name === nome)) { pose(nome, t); quadros.push({ nome: nome + ' ' + t + 's', img: foto(220, 220, rot, 12, Math.max(H, L) * 3 + 0.6) }); } }
  return { vistas, longe, distLonge, quadros, animacoes: gltf.animations.map(a => a.name + ' ' + a.duration.toFixed(2) + 's') };
};
const carregar = (src) => new Promise((ok, erro) => { const i = new Image(); i.crossOrigin = 'anonymous'; i.onload = () => ok(i); i.onerror = erro; i.src = src; });
window.compor = async (e) => {
  const c = document.createElement('canvas'); c.width = 1880; c.height = 470; const g = c.getContext('2d');
  g.fillStyle = '#f3f1ea'; g.fillRect(0, 0, c.width, c.height);
  g.fillStyle = '#222'; g.font = 'bold 22px sans-serif'; g.fillText(e.titulo, 16, 30);
  g.font = '15px sans-serif'; g.fillStyle = '#555'; g.fillText(e.sub, 16, 54);
  const rot = (t, x) => { g.fillStyle = '#333'; g.font = 'bold 15px sans-serif'; g.fillText(t, x, 452); };
  let x = 16;
  if (e.ref) { const i = await carregar(e.ref); g.fillStyle = '#fff'; g.fillRect(x, 70, 360, 360); g.drawImage(i, x, 70, 360, 360); rot('arte oficial (referência)', x); }
  else { g.strokeStyle = '#999'; g.strokeRect(x, 70, 360, 360); rot('arte oficial: sem arquivo', x); }
  x += 372;
  for (const [n, src] of e.vistas) { const i = await carregar(src); g.fillStyle = '#dfe6ea'; g.fillRect(x, 70, 360, 360); g.drawImage(i, x, 70); rot(n, x); x += 372; }
  return c.toDataURL('image/png');
};
window.comporLonge = async (prancha, longe, dist) => {
  const a = await carregar(prancha), b = await carregar(longe);
  const c = document.createElement('canvas'); c.width = a.width + 380; c.height = a.height; const g = c.getContext('2d');
  g.drawImage(a, 0, 0); g.fillStyle = '#f3f1ea'; g.fillRect(a.width, 0, 380, a.height);
  g.fillStyle = '#9fb7c8'; g.fillRect(a.width + 10, 70, 360, 360); g.imageSmoothingEnabled = false; g.drawImage(b, a.width + 10, 70, 360, 360);
  g.fillStyle = '#333'; g.font = 'bold 15px sans-serif'; g.fillText('a ' + String(dist || 10).replace('.', ',') + ' m (720p, ×1,5 sem suavizar)', a.width + 10, 452);
  return c.toDataURL('image/png');
};
window.tira = async (quadros, titulo) => {
  const c = document.createElement('canvas'); c.width = 16 + quadros.length * 232; c.height = 290; const g = c.getContext('2d');
  g.fillStyle = '#f3f1ea'; g.fillRect(0, 0, c.width, c.height); g.fillStyle = '#222'; g.font = 'bold 17px sans-serif'; g.fillText(titulo, 16, 26);
  let x = 16; for (const q of quadros) { const i = await carregar(q.img); g.fillStyle = '#dfe6ea'; g.fillRect(x, 40, 220, 220); g.drawImage(i, x, 40); g.fillStyle = '#333'; g.font = '14px sans-serif'; g.fillText(q.nome, x, 280); x += 232; }
  return c.toDataURL('image/png');
};
window.pronto = true;
</script></body></html>`;

(async () => {
  const indice = lerJson(path.join(RAIZ, 'data', 'pokemon', 'modelos.json')).modelos;
  const lista = slugs.length ? slugs : Object.keys(indice).filter(k => indice[k].origem === 'proprio');
  fs.mkdirSync(SAIDA, { recursive: true });
  const pw = playwright();
  const nav = await pw.chromium.launch({ headless: true, args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const pg = await nav.newPage({ viewport: { width: 1000, height: 700 } });
  const erros = []; pg.on('pageerror', e => erros.push(String(e)));
  await pg.route('http://arquivos.local/**', (r) => {
    const arq = decodeURIComponent(new URL(r.request().url()).pathname);
    if (!fs.existsSync(arq)) return r.fulfill({ status: 404, body: '' });
    return r.fulfill({ status: 200, body: fs.readFileSync(arq), headers: { 'content-type': arq.endsWith('.png') ? 'image/png' : 'application/octet-stream', 'access-control-allow-origin': '*' } });
  });
  await pg.route('http://pagina.local/', (r) => r.fulfill({ status: 200, body: PAGINA, headers: { 'content-type': 'text/html' } }));
  await pg.goto('http://pagina.local/');
  await pg.waitForFunction(() => window.pronto === true, null, { timeout: 60000 });
  const png = (d) => Buffer.from(d.split(',')[1], 'base64');
  for (const slug of lista) {
    const d = indice[slug];
    if (!d) { console.error('sem entrada: ' + slug); continue; }
    const glb = path.join(RAIZ, d.glb.replace('res://', ''));
    const ref = fs.existsSync(path.join(REFS, slug + '.png')) ? path.join(REFS, slug + '.png') : path.join(REFS, d.numero + '.png');
    const quadros = [['ground_idle', 1.2, -38], ['ground_walk', 0.25, -60], ['ground_walk', 0.5, -60], ['recoil', 0.1, -38], ['faint', 1.19, -38], ['cry', 0.35, -38], ['air_fly', 0.15, -38]];
    const r = await pg.evaluate((e) => window.renderizar(e), { glb: 'http://arquivos.local' + encodeURI(glb), base_scale: d.base_scale, chao_y: d.chao_y, altura_m: d.altura_m, largura_m: d.largura_m, quadros, longe_auto: args.includes('--longe-auto') });
    const titulo = `#${d.numero} ${slug} — modelo próprio (fiel à espécie)`;
    const sub = `altura oficial ${d.altura_oficial_m} m · altura no jogo ${d.altura_m} m · base_scale ${d.base_scale} · pacote ${d.pacote} · animações: ${r.animacoes.join(', ')}`;
    let prancha = await pg.evaluate((e) => window.compor(e), { titulo, sub, ref: fs.existsSync(ref) ? 'http://arquivos.local' + encodeURI(ref) : null, vistas: [['frente', r.vistas.frente], ['3/4 (lado esquerdo)', r.vistas.tres_quartos], ['lado', r.vistas.lado], ['costas', r.vistas.costas]] });
    prancha = await pg.evaluate(([a, b, c]) => window.comporLonge(a, b, c), [prancha, r.longe, r.distLonge]);
    fs.writeFileSync(path.join(SAIDA, slug + '.png'), png(prancha));
    const tira = await pg.evaluate(([q, t]) => window.tira(q, t), [r.quadros, `#${d.numero} ${slug} — animações`]);
    fs.writeFileSync(path.join(SAIDA, slug + '_animacoes.png'), png(tira));
    console.log('prancha ' + path.relative(path.resolve(RAIZ, '..'), path.join(SAIDA, slug + '.png')));
  }
  if (erros.length) console.error('erros da página:', erros.slice(0, 5));
  await nav.close();
})().catch(e => { console.error('ERRO', e); process.exit(1); });
