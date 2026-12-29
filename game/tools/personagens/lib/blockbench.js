'use strict';
// Dirige a web app do Blockbench (5.2.2) num Chromium sem janela (Playwright) e constrói um
// modelo a partir de um JSON próprio ("modelo"): texturas (PNG base64), grupos (= ossos),
// cubos com UV por face e animações; devolve GLB (armature + animações) e .bbmodel.
const fs = require('fs');
const path = require('path');
function playwright() {
  // PLAYWRIGHT_MODULO aponta pra instalação com o Chromium baixado; depois o cache do npx; por fim o require normal.
  const candidatos = [process.env.PLAYWRIGHT_MODULO, require('path').join(require('os').homedir(), '.npm/_npx/6bcb61ec6d5aea22/node_modules/playwright'), 'playwright'].filter(Boolean);
  let ultimo = null;
  for (const p of candidatos) {
    try { return require(p); } catch (e) { ultimo = e; }
  }
  throw new Error('playwright não encontrado: ' + ultimo);
}
const URL_BB = process.env.BLOCKBENCH_URL || 'https://web.blockbench.net/';
// Limite de gerações simultâneas (NPCS-ACABAMENTO): com quatro Chromium ao mesmo tempo o
// page.goto/page.screenshot estourava o tempo. Cada geração ocupa uma vaga (diretório em
// os.tmpdir(), criado de forma atômica); sem vaga, espera. BLOCKBENCH_MAX (padrão 2) dá o total;
// vaga esquecida por um processo morto vence em 15 min.
const os = require('os');
const MAX_SIMULTANEAS = Math.max(1, parseInt(process.env.BLOCKBENCH_MAX || '2', 10));
const PASTA_VAGAS = path.join(os.tmpdir(), 'murilo_blockbench_vagas');
const VAGA_VENCIDA_MS = 15 * 60 * 1000;
const espera = (ms) => new Promise(r => setTimeout(r, ms));

async function ocuparVaga(log = () => {}) {
  fs.mkdirSync(PASTA_VAGAS, { recursive: true });
  for (let tentativa = 0; ; tentativa++) {
    for (let i = 0; i < MAX_SIMULTANEAS; i++) {
      const vaga = path.join(PASTA_VAGAS, 'vaga_' + i);
      try {
        const st = fs.statSync(vaga);
        if (Date.now() - st.mtimeMs > VAGA_VENCIDA_MS) fs.rmSync(vaga, { recursive: true, force: true });
      } catch (e) { /* livre */ }
      try { fs.mkdirSync(vaga); fs.writeFileSync(path.join(vaga, 'pid'), String(process.pid)); return vaga; } catch (e) { /* ocupada */ }
    }
    if (tentativa % 15 === 0) log('aguardando vaga do Blockbench (' + MAX_SIMULTANEAS + ' simultâneas)');
    await espera(2000);
  }
}
function liberarVaga(vaga) { try { fs.rmSync(vaga, { recursive: true, force: true }); } catch (e) { /* já saiu */ } }

// page.goto com novas tentativas: a web app às vezes demora a responder.
async function abrirComTentativas(pg, url, tentativas = 3) {
  let ultimo = null;
  for (let i = 0; i < tentativas; i++) {
    try { await pg.goto(url, { waitUntil: 'load', timeout: 120000 }); return; } catch (e) { ultimo = e; await espera(3000 * (i + 1)); }
  }
  throw ultimo;
}

async function construir(modelo, saida, opcoes = {}) {
  const vaga = await ocuparVaga(opcoes.log || ((t) => console.error(t)));
  try { return await construirNaVaga(modelo, saida, opcoes); } finally { liberarVaga(vaga); }
}

async function construirNaVaga(modelo, saida, opcoes = {}) {
  const pw = playwright();
  const nav = await pw.chromium.launch({ headless: true, args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const pg = await nav.newPage({ viewport: { width: 1400, height: 900 } });
  const erros = [];
  pg.on('pageerror', e => erros.push(String(e).slice(0, 400)));
  try {
    await abrirComTentativas(pg, URL_BB);
    await pg.waitForFunction(() => typeof window.newProject === 'function', null, { timeout: 90000 });
    await pg.waitForTimeout(1500);
    const res = await pg.evaluate(async (m) => {
      const log = [];
      newProject(Formats.free);
      Project.name = m.nome;
      Project.texture_width = m.textura_largura; Project.texture_height = m.textura_altura;
      const texturas = [];
      for (const t of m.texturas) {
        const tex = new Texture({ name: t.nome }).fromDataURL('data:image/png;base64,' + t.png_base64).add(false);
        texturas.push(tex);
      }
      await new Promise(r => setTimeout(r, 400));
      for (const t of Texture.all) { const mat = Project.materials && Project.materials[t.uuid]; if (mat) mat.name = t.name.replace(/\.png$/, ''); }
      const grupos = {};
      for (const g of m.grupos) {
        const grupo = new Group({ name: g.nome, origin: g.origem, rotation: g.rotacao || [0, 0, 0] }).init();
        if (g.pai) grupo.addTo(grupos[g.pai]);
        grupos[g.nome] = grupo;
      }
      for (const c of m.cubos) {
        const faces = {};
        for (const nome in c.faces) {
          const f = c.faces[nome];
          faces[nome] = f === null ? { texture: null } : { uv: f.uv, texture: texturas[f.textura].uuid, rotation: f.rotacao || 0 };
        }
        const cubo = new Cube({ name: c.nome, from: c.from, to: c.to, box_uv: false, rotation: c.rotacao || [0, 0, 0], origin: c.origem || c.from, inflate: c.inflar || 0, faces }).init();
        cubo.addTo(grupos[c.grupo]);
        for (const nome in c.faces) { if (c.faces[nome] === null) { cubo.faces[nome].texture = null; } }
      }
      Canvas.updateAll && Canvas.updateAll();
      for (const a of m.animacoes || []) {
        const anim = new Animation({ name: a.nome, length: a.duracao, loop: a.loop ? 'loop' : 'once', snapping: 24 }).add(false);
        for (const canal of a.canais) {
          const animador = anim.getBoneAnimator(grupos[canal.grupo]);
          for (const k of canal.chaves) {
            animador.addKeyframe({ channel: canal.canal, time: k[0], data_points: [{ x: String(k[1]), y: String(k[2]), z: String(k[3]) }], interpolation: canal.interpolacao || 'linear' });
          }
        }
      }
      log.push('cubos=' + Cube.all.length + ' grupos=' + Group.all.length + ' texturas=' + Texture.all.length + ' animacoes=' + Animator.animations.length);
      const glb = await Codecs.gltf.compile({ encoding: 'binary', embed_textures: true, armature: true, merge_armature: true, animations: true, scale: 16 });
      const bytes = new Uint8Array(glb);
      let bin = ''; for (let i = 0; i < bytes.length; i += 8192) bin += String.fromCharCode.apply(null, bytes.subarray(i, i + 8192));
      const bb = Codecs.project.compile({ compressed: false });
      return { log, glb_b64: btoa(bin), bbmodel: typeof bb === 'string' ? bb : JSON.stringify(bb), tamanho: bytes.length };
    }, modelo);
    fs.mkdirSync(saida, { recursive: true });
    fs.writeFileSync(path.join(saida, modelo.nome + '.glb'), Buffer.from(res.glb_b64, 'base64'));
    fs.writeFileSync(path.join(saida, modelo.nome + '.bbmodel'), res.bbmodel);
    if (opcoes.captura) {
      // a captura é só conferência: se estourar, GLB e .bbmodel já estão gravados
      try { await pg.waitForTimeout(500); await pg.screenshot({ path: path.join(saida, modelo.nome + '_blockbench.png'), timeout: 60000 }); } catch (e) { erros.push('captura: ' + String(e).slice(0, 200)); }
    }
    return { log: res.log, bytes: res.tamanho, erros };
  } finally {
    await nav.close();
  }
}

// Resumo do JSON de um GLB (sem dependências).
function resumirGlb(arquivo) {
  const b = fs.readFileSync(arquivo);
  const len = b.readUInt32LE(12);
  const j = JSON.parse(b.slice(20, 20 + len).toString('utf8'));
  const prims = (j.meshes || []).map(m => m.primitives.length);
  return {
    nos: (j.nodes || []).length, malhas: (j.meshes || []).length, primitivas: prims, materiais: (j.materials || []).length,
    texturas: (j.textures || []).length, imagens: (j.images || []).length, skins: (j.skins || []).length,
    ossos: (j.skins || []).map(s => s.joints.length), animacoes: (j.animations || []).map(a => a.name),
    samplers: j.samplers, vertices: (j.meshes || []).flatMap(m => m.primitives.map(p => j.accessors[p.attributes.POSITION].count)),
    indices: (j.meshes || []).flatMap(m => m.primitives.map(p => p.indices != null ? j.accessors[p.indices].count : 0)),
    tamanho: b.length,
  };
}
module.exports = { construir, resumirGlb, ocuparVaga, liberarVaga, MAX_SIMULTANEAS, PASTA_VAGAS };
