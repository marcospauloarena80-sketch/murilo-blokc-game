#!/usr/bin/env node
'use strict';
// Converte modelos Bedrock do Cobblemon (.geo.json + textura + .animation.json) em GLB (esqueleto +
// animações assadas + textura nearest embutida) pela web app do Blockbench num Chromium sem janela.
//
//   node tools/pokemon/converter_modelos.js [--lista bulbasaur,pikachu,rotom_wash] [--fonte <assets/cobblemon>]
//        [--saida <pasta>] [--paralelo 2] [--refazer] [--sem-import]
//
// --lista aceita slug de espécie (bulbasaur → bulbasaur.geo.json ou bulbasaur_male.geo.json) ou nome de
// geo (rotom_wash, pikachu_cap_female). Sem --lista converte todos os .geo.json da fonte.
// Saída: <saida>/<num>_<slug>/<nome>.glb, <nome>_registro.json e <nome>.glb.import (sidecar com loops).
// Retomável: pula quem já tem .glb + registro (use --refazer para forçar). Máx. 2 Blockbench ao mesmo tempo.
//
// Modo catálogo (lote W3): --catalogo lê game/data/pokemon/especies_g*.json + resolvers/posers/species do
// Cobblemon e converte o geo padrão de cada espécie implementada + o geo próprio das formas (regional, mega,
// gmax, aparelho…), com nome de saída = slug do catálogo. Layout D3: <saida>/g<N>/<num>_<slug>/<slug>.glb ou
// <saida>/principal/<num>_<slug>/<slug>.glb (espécies do começo do jogo). Filtra as animações para as que o
// jogo usa (--animacoes todas desliga o filtro). Ao fim (ou só com --so-indice) grava data/pokemon/modelos.json.
//   node tools/pokemon/converter_modelos.js --catalogo [--plano] [--so-indice] [--limite N]
const fs = require('fs');
const path = require('path');

const args = process.argv.slice(2);
const opt = (k, d) => { const i = args.indexOf(k); return i >= 0 ? args[i + 1] : d; };
const RAIZ_JOGO = path.resolve(__dirname, '..', '..');
const FONTE = path.resolve(opt('--fonte', process.env.COBBLEMON_ASSETS ||
  (process.env.COBBLEMON_SRC || 'cobblemon_src') + '/common/src/main/resources/assets/cobblemon'));
const SAIDA = path.resolve(opt('--saida', path.join(RAIZ_JOGO, 'assets', 'models', 'pokemon')));
const PARALELO = Math.max(1, Math.min(2, parseInt(opt('--paralelo', '2'), 10) || 2));
const REFAZER = args.includes('--refazer');
const SEM_IMPORT = args.includes('--sem-import');
const LISTA = (opt('--lista', '') || '').split(',').map(s => s.trim()).filter(Boolean);
const URL_BB = process.env.BLOCKBENCH_URL || 'https://web.blockbench.net/';
const DIR_GEO = path.join(FONTE, 'bedrock', 'pokemon', 'models');
const DIR_TEX = path.join(FONTE, 'textures', 'pokemon');
const DIR_ANI = path.join(FONTE, 'bedrock', 'pokemon', 'animations');
const DIR_RES = path.join(FONTE, 'bedrock', 'pokemon', 'resolvers');
const DIR_POS = path.join(FONTE, 'bedrock', 'pokemon', 'posers');
const DIR_SPECIES = path.resolve(FONTE, '..', '..', 'data', 'cobblemon', 'species');
const CATALOGO = args.includes('--catalogo');
const SO_PLANO = args.includes('--plano');
const SO_INDICE = args.includes('--so-indice');
const LIMITE = parseInt(opt('--limite', '0'), 10) || 0;
const TODAS_ANIMACOES = opt('--animacoes', 'jogo') === 'todas';
// Animações que o jogo usa (CorpoPokemon). recoil = "dano" no índice.
const ANIMS_JOGO = ['ground_idle', 'ground_walk', 'ground_run', 'battle_idle', 'physical', 'special', 'faint', 'cry',
  'sleep', 'happy', 'pose', 'air_idle', 'air_fly', 'water_idle', 'water_swim', 'recoil',
  // nomes antigos de espécies sem poser JSON (poser em Kotlin): cubone, tangela…
  'idle', 'walk', 'run', 'fly', 'swim', 'hover', 'float'];
// Estas tocam em laço no jogo, mesmo que a fonte não marque loop.
const ANIMS_LACO = ['idle', 'walk', 'run', 'fly', 'hover', 'swim', 'float', 'ground_idle', 'ground_walk', 'ground_run', 'battle_idle', 'air_idle', 'air_fly', 'water_idle', 'water_swim', 'pose', 'sleep'];
const DIR_DADOS = path.join(RAIZ_JOGO, 'data', 'pokemon');
const ARQ_INDICE = path.join(DIR_DADOS, 'modelos.json');

function playwright() {
  const candidatos = [process.env.PLAYWRIGHT_MODULO, require('path').join(require('os').homedir(), '.npm/_npx/6bcb61ec6d5aea22/node_modules/playwright'), 'playwright'].filter(Boolean);
  let ultimo = null;
  for (const p of candidatos) { try { return require(p); } catch (e) { ultimo = e; } }
  throw new Error('playwright não encontrado: ' + ultimo);
}

const lista = (d) => (fs.existsSync(d) ? fs.readdirSync(d) : []);
function pngsRecursivo(d) {
  const r = [];
  for (const n of lista(d)) { const p = path.join(d, n); if (fs.statSync(p).isDirectory()) r.push(...pngsRecursivo(p)); else if (n.endsWith('.png')) r.push(p); }
  return r;
}
const semGenero = (n) => n.replace(/_(male|female)$/, '');

// Monta a unidade de conversão (um .geo.json) com textura e arquivo de animação.
function unidade(pastaEspecie, geoArq, nomeSaida) {
  const [num, ...resto] = pastaEspecie.split('_');
  const slug = resto.join('_');
  const base = geoArq.replace(/\.geo\.json$/, '');
  const nome = nomeSaida || (base === slug + '_male' ? slug : base);
  const pngs = pngsRecursivo(path.join(DIR_TEX, pastaEspecie));
  const ruim = /_(shiny|alpha|emissive)/;
  const achar = (n) => pngs.find(p => path.basename(p) === n + '.png');
  const textura = achar(semGenero(base)) || achar(base) ||
    pngs.find(p => path.basename(p).startsWith(semGenero(base) + '_') && !ruim.test(path.basename(p))) || achar(slug) ||
    pngs.find(p => !ruim.test(path.basename(p)));
  // Camada emissiva (brilho no Cobblemon): só registrada; os pixels dela repetem os da base.
  const emissiva = textura && pngs.find(p => p === textura.replace(/\.png$/, '_emissive.png'));
  const anis = lista(path.join(DIR_ANI, pastaEspecie));
  const aniArq = [semGenero(base), base, slug].map(n => n + '.animation.json').find(n => anis.includes(n));
  return { num, slug, pasta: pastaEspecie, nome, geo: path.join(DIR_GEO, pastaEspecie, geoArq),
    textura, emissiva, animacao: aniArq ? path.join(DIR_ANI, pastaEspecie, aniArq) : null };
}

function resolverUnidades() {
  const pastas = lista(DIR_GEO).filter(p => /^\d+_/.test(p) && fs.statSync(path.join(DIR_GEO, p)).isDirectory());
  const geos = pastas.flatMap(p => lista(path.join(DIR_GEO, p)).filter(f => f.endsWith('.geo.json')).map(f => [p, f]));
  if (!LISTA.length) return geos.map(([p, f]) => unidade(p, f));
  return LISTA.map(item => {
    const direto = geos.find(([, f]) => f === item + '.geo.json');
    if (direto) return unidade(direto[0], direto[1], item);
    const pasta = pastas.find(p => p.replace(/^\d+_/, '') === item);
    if (!pasta) throw new Error('espécie/geo não encontrado na fonte: ' + item);
    const fs_ = geos.filter(([p]) => p === pasta).map(([, f]) => f).sort();
    const escolhido = [item + '.geo.json', item + '_male.geo.json'].find(f => fs_.includes(f)) || fs_[0];
    return unidade(pasta, escolhido, item);
  });
}


// ---------- Modo catálogo (lote W3) ----------
const lerJson = (p) => JSON.parse(fs.readFileSync(p, 'utf8'));
const idRecurso = (s) => String(s || '').replace(/^cobblemon:/, '');
const pastaNum = (num) => lista(DIR_GEO).find(p => p.startsWith(String(num).padStart(4, '0') + '_'));

// Espécies que vão no pck principal: selvagens atuais (selvagem: true), equipes dos ginásios Normal e Pedra
// (líder + intermediários) e os iniciais (alvos da migração Cubelin → Pokémon + os três clássicos).
function especiesPrincipal(catalogo) {
  const s = new Set(Object.entries(catalogo).filter(([, v]) => v.selvagem === true).map(([k]) => k));
  const gin = lerJson(path.join(RAIZ_JOGO, 'data', 'campanha', 'ginasios.json'));
  for (const tipo of ['normal', 'rock']) {
    const g = gin[tipo] || {};
    for (const e of g.equipe || []) s.add(e);
    for (const t of g.intermediarios || []) for (const [e] of t.equipe || []) s.add(e);
  }
  const mig = fs.readFileSync(path.join(RAIZ_JOGO, 'core', 'pokemon', 'migracao_cubelin.gd'), 'utf8');
  const bloco = (mig.match(/const ESPECIES[^{]*\{([^}]*)\}/) || [])[1] || '';
  for (const m of bloco.matchAll(/:\s*"([a-z0-9_]+)"/g)) s.add(m[1]);
  for (const e of ['bulbasaur', 'charmander', 'squirtle', 'pikachu']) s.add(e);
  return s;
}

function lerCatalogo() {
  const cat = {};
  for (const n of lista(DIR_DADOS).filter(f => /^especies_g\d+\.json$/.test(f)).sort()) Object.assign(cat, lerJson(path.join(DIR_DADOS, n)));
  return cat;
}

const _species = {};
function speciesJson(nome) {
  if (!Object.keys(_species).length) {
    for (const g of lista(DIR_SPECIES)) for (const f of lista(path.join(DIR_SPECIES, g))) if (f.endsWith('.json')) _species[f.replace(/\.json$/, '')] = path.join(DIR_SPECIES, g, f);
  }
  const p = _species[nome] || _species[nome.replace(/[^a-z0-9]/g, '')];
  return p ? lerJson(p) : null;
}

function variacoes(pasta) {
  const r = [];
  for (const f of lista(path.join(DIR_RES, pasta)).filter(f => f.endsWith('.json')).sort()) {
    const j = lerJson(path.join(DIR_RES, pasta, f));
    for (const v of j.variations || []) r.push(Object.assign({ _arquivo: f, _ordem: j.order || 0 }, v));
  }
  return r;
}

// Caminho de um .geo.json do resolver ("cobblemon:raichu_male.geo").
function acharGeo(pasta, modelo) {
  const nome = idRecurso(modelo).replace(/\.geo$/, '') + '.geo.json';
  const p = path.join(DIR_GEO, pasta, nome);
  if (fs.existsSync(p)) return p;
  for (const outra of lista(DIR_GEO)) { const q = path.join(DIR_GEO, outra, nome); if (fs.existsSync(q)) return q; }
  return null;
}
function acharTextura(tex) {
  if (!tex) return null;
  const t = typeof tex === 'string' ? tex : (tex.frames || [])[0];
  if (!t) return null;
  const p = path.join(FONTE, idRecurso(t));
  return fs.existsSync(p) ? p : null;
}
// Grupo de animação usado pelo poser ("raichu_alolan" em q.bedrock('raichu_alolan', ...)).
function grupoAnimacao(pasta, poser, geo) {
  const nome = idRecurso(poser);
  const p = nome && path.join(DIR_POS, pasta, nome + '.json');
  if (p && fs.existsSync(p)) {
    const cont = {};
    for (const m of fs.readFileSync(p, 'utf8').matchAll(/bedrock[a-z_]*\(\s*'([a-z0-9_]+)'/g)) if (m[1] !== 'dummy') cont[m[1]] = (cont[m[1]] || 0) + 1;
    const melhor = Object.entries(cont).sort((a, b) => b[1] - a[1])[0];
    if (melhor) return melhor[0];
  }
  return semGenero(path.basename(geo).replace(/\.geo\.json$/, ''));
}
// Animações que o poser usa em cada tipo de pose (algumas espécies chamam o repouso de "idle", não
// "ground_idle"): lógico -> nome no grupo. Só a 1ª q.bedrock(...) de cada pose.
const POSE_LOGICA = { STAND: 'idle', WALK: 'walk', FLY: 'voo', HOVER: 'voo_parado', SWIM: 'nado', FLOAT: 'boiar', SLEEP: 'dormir' };
function posesDoPoser(pasta, poser, grupo) {
  const r = {};
  const p = poser && path.join(DIR_POS, pasta, idRecurso(poser) + '.json');
  if (!p || !fs.existsSync(p)) return r;
  let j; try { j = lerJson(p); } catch (e) { return r; }
  for (const pose of Object.values(j.poses || {})) {
    const m = JSON.stringify(pose.animations || []).match(new RegExp("bedrock\\('" + grupo + "',\\s*'([a-z0-9_]+)'"));
    if (!m) continue;
    for (const t of pose.poseTypes || []) {
      const l = t === 'STAND' && pose.isBattle ? 'battle_idle' : POSE_LOGICA[t];
      if (l && !r[l]) r[l] = m[1];
    }
  }
  return r;
}

// Junta as animações "animation.<grupo>.*" de todos os arquivos da pasta e filtra pelas do jogo.
function animacoesDoGrupo(pasta, grupo, extras = []) {
  const anims = {}; const arquivos = [];
  for (const f of lista(path.join(DIR_ANI, pasta)).filter(f => f.endsWith('.json'))) {
    let j; try { j = lerJson(path.join(DIR_ANI, pasta, f)); } catch (e) { continue; }
    let usou = false;
    for (const [k, v] of Object.entries(j.animations || {})) {
      const m = k.match(/^animation\.([^.]+)\.(.+)$/);
      if (!m || m[1] !== grupo) continue;
      if (!TODAS_ANIMACOES && !ANIMS_JOGO.includes(m[2]) && !extras.includes(m[2])) continue;
      anims[k] = v; usou = true;
    }
    if (usou) arquivos.push(path.join(DIR_ANI, pasta, f));
  }
  return { format_version: '1.8.0', animations: anims, _arquivos: arquivos };
}

function destino(slug, num, geracao, principal) {
  const pasta = String(num).padStart(4, '0') + '_' + slug;
  return principal ? path.join('principal', pasta) : path.join('g' + geracao, pasta);
}

// Plano: uma unidade por espécie implementada (geo padrão) + uma por forma com geo próprio.
function planoCatalogo() {
  const cat = lerCatalogo();
  const principal = especiesPrincipal(cat);
  const unidades = []; const mapeamento = []; const semModelo = [];
  const basePorNum = {};
  const slugs = Object.keys(cat).sort((a, b) => (cat[a].num - cat[b].num) || (cat[a].forma ? 1 : 0) - (cat[b].forma ? 1 : 0));
  for (const slug of slugs) {
    const e = cat[slug];
    const cid = e.cobblemon_id || '';
    const [idEsp, ...aspectos] = idRecurso(cid).split(' ');
    const pasta = pastaNum(e.num);
    if (!pasta || !lista(path.join(DIR_RES, pasta)).length) { semModelo.push({ slug, motivo: 'sem pasta/resolver no Cobblemon' }); continue; }
    const vars = variacoes(pasta).filter(v => v.model);
    const base = vars.find(v => (v.aspects || []).length === 0);
    if (!base) { semModelo.push({ slug, motivo: 'resolver sem variação base' }); continue; }
    const sj = speciesJson(idEsp) || {};
    let escolhida = base; let forma = null;
    if (aspectos.length) {
      const alvo = new Set(aspectos);
      const limpa = (v) => (v.aspects || []).filter(a => a !== 'shiny' && (a !== 'female' || alvo.has('female')));
      escolhida = vars.find(v => { const a = limpa(v); return a.length === alvo.size && a.every(x => alvo.has(x)); }) ||
        vars.find(v => { const a = limpa(v); return a.length && aspectos.every(x => a.includes(x)) && !(v.aspects || []).includes('shiny'); });
      forma = (sj.forms || []).find(f => (f.aspects || []).some(a => aspectos.includes(a))) || null;
      if (!escolhida || idRecurso(escolhida.model) === idRecurso(base.model)) {
        const b = basePorNum[e.num];
        mapeamento.push({ slug, aspectos, geo: null, usa: b ? b.slug : null, motivo: escolhida ? 'mesmo geo da base' : 'aspecto sem variação no resolver' });
        if (b) b.formas_sem_geo.push(slug);
        continue;
      }
    } else if (!e.cobblemon_implementado && !sj.implemented) {
      semModelo.push({ slug, motivo: 'não implementada no Cobblemon' }); continue;
    }
    const geo = acharGeo(pasta, escolhida.model);
    if (!geo) { semModelo.push({ slug, motivo: 'geo não encontrado: ' + escolhida.model }); continue; }
    const textura = acharTextura(escolhida.texture || base.texture);
    const grupo = grupoAnimacao(pasta, escolhida.poser || base.poser, geo);
    const poses_poser = posesDoPoser(pasta, escolhida.poser || base.poser, grupo);
    const ehPrincipal = principal.has(slug);
    const baseScale = (forma && forma.baseScale) || sj.baseScale || 1;
    const hitbox = (forma && forma.hitbox) || sj.hitbox || null;
    const u = { num: String(e.num).padStart(4, '0'), slug, pasta, nome: slug, geo, textura,
      emissiva: textura && fs.existsSync(textura.replace(/\.png$/, '_emissive.png')) ? textura.replace(/\.png$/, '_emissive.png') : null,
      grupo, animacao: null, geracao: e.geracao, principal: ehPrincipal,
      dir_saida: destino(slug, e.num, e.geracao, ehPrincipal), base_scale: baseScale, hitbox, aspectos,
      cobblemon_id: cid, formas_sem_geo: [], poses_poser };
    if (aspectos.length) mapeamento.push({ slug, aspectos, geo: path.basename(geo), usa: slug, motivo: 'geo próprio' });
    else basePorNum[e.num] = u;
    unidades.push(u);
  }
  return { unidades, mapeamento, semModelo, principal: [...principal].sort() };
}

// ---------- GLB: leitura e análise ----------
function lerGlb(arq) {
  const b = fs.readFileSync(arq);
  const len = b.readUInt32LE(12);
  const j = JSON.parse(b.slice(20, 20 + len).toString('utf8'));
  const binIni = 20 + len + 8;
  return { j, bin: b.slice(binIni), tamanho: b.length };
}
function acessor(g, idx) {
  const a = g.j.accessors[idx]; const bv = g.j.bufferViews[a.bufferView];
  const comp = { SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4 }[a.type];
  const off = (bv.byteOffset || 0) + (a.byteOffset || 0);
  const out = new Float32Array(a.count * comp);
  for (let i = 0; i < a.count * comp; i++) out[i] = g.bin.readFloatLE(off + i * 4);
  return { dados: out, comp, count: a.count };
}
// Para cada animação: duração, nº de trilhas e quais ossos realmente variam no tempo.
function analisarGlb(arq) {
  const g = lerGlb(arq);
  const j = g.j;
  const animacoes = (j.animations || []).map(an => {
    let dur = 0; const variam = new Set(); let trilhas = 0;
    for (const ch of an.channels) {
      const s = an.samplers[ch.sampler];
      const t = acessor(g, s.input); const v = acessor(g, s.output);
      dur = Math.max(dur, t.dados[t.count - 1] || 0); trilhas++;
      let varia = false;
      for (let i = 1; i < v.count && !varia; i++) for (let c = 0; c < v.comp; c++) if (Math.abs(v.dados[i * v.comp + c] - v.dados[c]) > 1e-4) { varia = true; break; }
      if (varia) variam.add((j.nodes[ch.target.node] || {}).name + ':' + ch.target.path);
    }
    return { nome: an.name, duracao: +dur.toFixed(3), trilhas, trilhas_que_variam: variam.size, variam: [...variam] };
  });
  return {
    tamanho: g.tamanho, nos: (j.nodes || []).length, malhas: (j.meshes || []).length,
    ossos: (j.skins || []).reduce((a, s) => a + s.joints.length, 0), skins: (j.skins || []).length,
    imagens: (j.images || []).length, samplers: j.samplers || [],
    vertices: (j.meshes || []).flatMap(m => m.primitives.map(p => j.accessors[p.attributes.POSITION].count)).reduce((a, b) => a + b, 0),
    animacoes,
  };
}


// ---------- Altura na pose de repouso (ground_idle em t=0), não a AABB do bind pose ----------
function lerAcessor(g, idx) {
  const a = g.j.accessors[idx]; const bv = g.j.bufferViews[a.bufferView];
  const comp = { SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4, MAT4: 16 }[a.type];
  const tam = { 5126: 4, 5125: 4, 5123: 2, 5122: 2, 5121: 1, 5120: 1 }[a.componentType];
  const passo = bv.byteStride || comp * tam;
  const ini = (bv.byteOffset || 0) + (a.byteOffset || 0);
  const out = new Float32Array(a.count * comp);
  for (let i = 0; i < a.count; i++) for (let c = 0; c < comp; c++) {
    const o = ini + i * passo + c * tam;
    out[i * comp + c] = a.componentType === 5126 ? g.bin.readFloatLE(o) : a.componentType === 5125 ? g.bin.readUInt32LE(o)
      : a.componentType === 5123 ? g.bin.readUInt16LE(o) : a.componentType === 5121 ? g.bin.readUInt8(o) : a.componentType === 5122 ? g.bin.readInt16LE(o) : g.bin.readInt8(o);
  }
  return { dados: out, comp, count: a.count };
}
const mat = {
  id: () => [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1],
  mul(a, b) { const r = new Array(16).fill(0); for (let c = 0; c < 4; c++) for (let l = 0; l < 4; l++) { let s = 0; for (let k = 0; k < 4; k++) s += a[k * 4 + l] * b[c * 4 + k]; r[c * 4 + l] = s; } return r; },
  trs(t, q, s) {
    const [x, y, z, w] = q;
    return [(1 - 2 * (y * y + z * z)) * s[0], 2 * (x * y + z * w) * s[0], 2 * (x * z - y * w) * s[0], 0,
      2 * (x * y - z * w) * s[1], (1 - 2 * (x * x + z * z)) * s[1], 2 * (y * z + x * w) * s[1], 0,
      2 * (x * z + y * w) * s[2], 2 * (y * z - x * w) * s[2], (1 - 2 * (x * x + y * y)) * s[2], 0, t[0], t[1], t[2], 1];
  },
  ponto(m, v) { return [0, 1, 2].map(i => m[i] * v[0] + m[4 + i] * v[1] + m[8 + i] * v[2] + m[12 + i]); },
};
// Devolve {min_y, max_y, largura, profundidade} em metros (sem baseScale) com a animação `pose` em t=0.
function caixaNaPose(arq, pose) {
  const g = lerGlb(arq); const j = g.j;
  const trs = j.nodes.map(n => ({ t: n.translation || [0, 0, 0], r: n.rotation || [0, 0, 0, 1], s: n.scale || [1, 1, 1], m: n.matrix }));
  const an = (j.animations || []).find(a => a.name === pose);
  if (an) for (const ch of an.channels) {
    const s = an.samplers[ch.sampler]; const v = lerAcessor(g, s.output);
    const k = { translation: 't', rotation: 'r', scale: 's' }[ch.target.path];
    if (k && trs[ch.target.node]) trs[ch.target.node][k] = Array.from(v.dados.slice(0, v.comp));
  }
  const mundo = new Array(j.nodes.length);
  const visitar = (i, pai) => { const n = trs[i]; mundo[i] = mat.mul(pai, n.m || mat.trs(n.t, n.r, n.s)); for (const c of j.nodes[i].children || []) visitar(c, mundo[i]); };
  for (const r of (j.scenes[j.scene || 0] || j.scenes[0]).nodes) visitar(r, mat.id());
  const caixa = { min: [Infinity, Infinity, Infinity], max: [-Infinity, -Infinity, -Infinity] };
  j.nodes.forEach((n, i) => {
    if (n.mesh === undefined || !mundo[i]) return;
    const skin = n.skin !== undefined ? j.skins[n.skin] : null;
    let juntas = null;
    if (skin) {
      const ibm = lerAcessor(g, skin.inverseBindMatrices);
      juntas = skin.joints.map((jn, k) => mat.mul(mundo[jn] || mat.id(), Array.from(ibm.dados.slice(k * 16, k * 16 + 16))));
    }
    for (const p of j.meshes[n.mesh].primitives) {
      const pos = lerAcessor(g, p.attributes.POSITION);
      const jo = skin && p.attributes.JOINTS_0 !== undefined ? lerAcessor(g, p.attributes.JOINTS_0) : null;
      const pe = skin && p.attributes.WEIGHTS_0 !== undefined ? lerAcessor(g, p.attributes.WEIGHTS_0) : null;
      for (let v = 0; v < pos.count; v++) {
        const pt = [pos.dados[v * 3], pos.dados[v * 3 + 1], pos.dados[v * 3 + 2]];
        let w = [0, 0, 0];
        if (jo && pe) {
          for (let c = 0; c < 4; c++) { const peso = pe.dados[v * 4 + c]; if (peso <= 0) continue; const q = mat.ponto(juntas[jo.dados[v * 4 + c]], pt); for (let e = 0; e < 3; e++) w[e] += q[e] * peso; }
        } else w = mat.ponto(mundo[i], pt);
        for (let e = 0; e < 3; e++) { caixa.min[e] = Math.min(caixa.min[e], w[e]); caixa.max[e] = Math.max(caixa.max[e], w[e]); }
      }
    }
  });
  if (!isFinite(caixa.min[1])) return null;
  const r3 = (x) => +x.toFixed(3);
  return { min_y: r3(caixa.min[1]), max_y: r3(caixa.max[1]), largura: r3(caixa.max[0] - caixa.min[0]), profundidade: r3(caixa.max[2] - caixa.min[2]) };
}

// Nome lógico → primeira animação existente no GLB.
const LOGICAS = {
  idle: ['ground_idle', 'pose', 'battle_idle', 'air_idle', 'water_idle', 'idle', 'hover', 'float'],
  walk: ['ground_walk', 'walk', 'air_fly', 'water_swim', 'fly', 'swim', 'ground_idle', 'idle'],
  run: ['ground_run', 'run', 'ground_walk', 'walk', 'air_fly', 'water_swim'],
  battle_idle: ['battle_idle', 'ground_idle', 'pose', 'air_idle', 'water_idle', 'idle'],
  ataque_fisico: ['physical'], ataque_especial: ['special', 'physical'], dano: ['recoil'], desmaio: ['faint'],
  feliz: ['happy', 'cry'], grito: ['cry'], dormir: ['sleep'], voo: ['air_fly', 'fly', 'air_idle', 'hover'], nado: ['water_swim', 'swim', 'water_idle', 'float'],
};

function gerarIndice(unidades) {
  const indice = {};
  const r3 = (x) => +(+x).toFixed(3);
  for (const u of unidades) {
    const arqReg = path.join(SAIDA, u.dir_saida, u.nome + '_registro.json');
    const arqGlb = path.join(SAIDA, u.dir_saida, u.nome + '.glb');
    if (!fs.existsSync(arqReg) || !fs.existsSync(arqGlb)) continue;
    const reg = lerJson(arqReg);
    const nomes = (reg.animacoes || []).map(a => a.nome);
    const animacoes = {};
    const pp = u.poses_poser || {};
    const extra = { idle: [pp.idle], walk: [pp.walk], run: [pp.walk], battle_idle: [pp.battle_idle, pp.idle], dormir: [pp.dormir], voo: [pp.voo, pp.voo_parado], nado: [pp.nado, pp.boiar] };
    for (const [logico, cands] of Object.entries(LOGICAS)) animacoes[logico] = cands.concat(extra[logico] || []).find(c => c && nomes.includes(c)) || '';
    // walk: se a espécie anda com a animação do poser (ex.: "walk"), ela vem antes do fallback para o repouso.
    if (pp.walk && nomes.includes(pp.walk) && !nomes.includes('ground_walk')) animacoes.walk = animacoes.run = nomes.includes('ground_run') ? animacoes.walk : pp.walk;
    const poseNome = animacoes.idle || null;
    let caixa = reg.caixa_pose;
    if (!caixa) { try { caixa = caixaNaPose(arqGlb, poseNome); } catch (e) { caixa = null; } }
    const bs = u.base_scale || 1;
    const res = 'res://' + path.relative(RAIZ_JOGO, arqGlb).split(path.sep).join('/');
    const entrada = {
      glb: res, pacote: u.principal ? 'principal' : 'g' + u.geracao, geracao: u.geracao, numero: +u.num,
      base_scale: r3(bs), altura_m: caixa ? r3((caixa.max_y - Math.min(0, caixa.min_y)) * bs) : null,
      chao_y: caixa ? r3(caixa.min_y) : 0, largura_m: caixa ? r3(caixa.largura * bs) : null,
      hitbox: u.hitbox || null, animacoes,
      loops: (reg.animacoes || []).filter(a => a.loop).map(a => a.nome),
      poses_fixas: (reg.animacoes || []).filter(a => a.duracao <= 0.01).map(a => a.nome),
    };
    indice[u.slug] = entrada;
    for (const f of u.formas_sem_geo || []) indice[f] = Object.assign({}, entrada, { forma_sem_geo: true, usa: u.slug });
  }
  // Mantém as entradas de produção própria (tools/pokemon/modelos_proprios/gerar_proprios.js) que o Cobblemon não cobre.
  if (fs.existsSync(ARQ_INDICE)) for (const [k, v] of Object.entries(lerJson(ARQ_INDICE).modelos || {})) if (v.origem === 'proprio' && !indice[k]) indice[k] = v;
  const ordenado = {};
  for (const k of Object.keys(indice).sort((a, b) => (indice[a].numero - indice[b].numero) || a.localeCompare(b))) ordenado[k] = indice[k];
  fs.writeFileSync(ARQ_INDICE, JSON.stringify({ versao: 1, fonte: 'Cobblemon 99e7233 (CC BY-NC 3.0)', gerado: new Date().toISOString(),
    escala: '16 px = 1 bloco = 1 m; altura_m = pose de repouso × base_scale', modelos: ordenado }, null, 1));
  return Object.keys(ordenado).length;
}

// Canais da fonte que dependem de Molang (string) — por animação: lista "osso:canal".
function canaisMolang(aniJson) {
  const r = {};
  for (const [nome, a] of Object.entries(aniJson.animations || {})) {
    const lista_ = [];
    for (const [osso, canais] of Object.entries(a.bones || {})) {
      for (const [canal, v] of Object.entries(canais)) {
        const temStr = JSON.stringify(v).match(/"[^"]*[a-z_][a-z_.]*\(|"[^"]*(q|query|v|variable|math)\./i);
        if (temStr) lista_.push(osso.toLowerCase() + ':' + canal);
      }
    }
    r[nome.replace(/^animation\.[^.]+\./, '')] = lista_;
  }
  return r;
}

// Animações em loop sem animation_length (só Molang com q.anim_time): o Blockbench exporta 0 s.
// Estima o período como MMC dos períodos de cada termo seno/cosseno (graus): 360 / coeficiente de q.anim_time.
function periodoMolang(anim) {
  const txt = JSON.stringify(anim.bones || {});
  const re = /((?:[\d.]+\s*\*\s*)*)-?q(?:uery)?\.anim_time((?:\s*\*\s*[\d.]+)*)/gi;
  const periodos = []; let m;
  while ((m = re.exec(txt))) {
    const nums = (m[1] + '*' + m[2]).split('*').map(x => parseFloat(x)).filter(x => x > 0);
    const coef = nums.reduce((a, b) => a * b, 1);
    if (coef > 1) periodos.push(360 / coef);
  }
  if (!periodos.length) return { periodo: 1, aproximado: false, pose: true }; // pose fixa (ou Molang sem q.anim_time): 1 s
  const Q = 1000; // MMC em milésimos de segundo
  const mdc = (a, b) => (b ? mdc(b, a % b) : a);
  let l = Math.round(periodos[0] * Q);
  for (const p of periodos.slice(1)) { const q = Math.max(1, Math.round(p * Q)); l = l / mdc(l, q) * q; if (l > 8 * Q) return { periodo: 4, aproximado: true }; }
  return { periodo: l / Q, aproximado: false };
}
function duracoesFaltando(aniJson) {
  const r = {};
  for (const [nome, a] of Object.entries(aniJson.animations || {})) {
    if (a.animation_length) continue;
    const p = periodoMolang(a);
    if (p) r[nome.replace(/^animation\.[^.]+\./, '')] = p;
  }
  return r;
}

// ---------- Sidecar .import do Godot ----------
function sidecar(arqGlb) {
  const res = 'res://' + path.relative(RAIZ_JOGO, arqGlb).split(path.sep).join('/');
  // Loops: não usar _subresources (o Godot expande 256 slices por animação no .import); quem marca é
  // lib/pos_import.gd, lendo <nome>_registro.json.
  return `[remap]

importer="scene"
importer_version=1
type="PackedScene"

[deps]

source_file="${res}"

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=false
meshes/create_shadow_meshes=false
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=24
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path="res://tools/pokemon/lib/pos_import.gd"
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=3
gltf/texture_map_mode=1
`;
}

// ---------- Blockbench ----------
async function abrirBlockbench(nav) {
  const pg = await nav.newPage({ viewport: { width: 1200, height: 800 } });
  pg.erros = [];
  pg.on('pageerror', e => pg.erros.push(String(e).slice(0, 300)));
  await pg.goto(URL_BB, { waitUntil: 'load', timeout: 120000 });
  await pg.waitForFunction(() => typeof window.newProject === 'function' && window.Codecs && Codecs.gltf, null, { timeout: 90000 });
  await pg.waitForTimeout(1500);
  return pg;
}

// Texto do .animation.json da unidade: no modo catálogo, só o grupo do poser e só as animações do jogo.
function aniTexto(u) {
  if (u._ani !== undefined) return u._ani;
  if (u.grupo) {
    const j = animacoesDoGrupo(u.pasta, u.grupo, Object.values(u.poses_poser || {}));
    u.arquivos_animacao = j._arquivos; delete j._arquivos;
    u._ani = Object.keys(j.animations).length ? JSON.stringify(j) : null;
  } else {
    let t = u.animacao ? fs.readFileSync(u.animacao, 'utf8') : null;
    if (t && !TODAS_ANIMACOES && CATALOGO) { const j = JSON.parse(t); for (const k of Object.keys(j.animations || {})) if (!ANIMS_JOGO.includes(k.replace(/^animation\.[^.]+\./, ''))) delete j.animations[k]; t = JSON.stringify(j); }
    u._ani = t;
  }
  return u._ani;
}

async function converterNoBlockbench(pg, u) {
  const entrada = {
    nome: u.nome,
    geo: JSON.parse(fs.readFileSync(u.geo, 'utf8')),
    png: u.textura ? fs.readFileSync(u.textura).toString('base64') : null,
    textura_nome: u.textura ? path.basename(u.textura) : null,
    ani: aniTexto(u),
    ani_caminho: u.grupo ? u.grupo + '.animation.json' : (u.animacao ? path.basename(u.animacao) : null),
    duracoes: aniTexto(u) ? duracoesFaltando(JSON.parse(aniTexto(u))) : {},
  };
  return pg.evaluate(async (m) => {
    const log = [];
    newProject(Formats.bedrock);
    Codecs.bedrock.parse(m.geo, m.nome + '.geo.json');
    Project.name = m.nome;
    if (m.png) {
      const url = 'data:image/png;base64,' + m.png;
      const tex = new Texture({ name: m.textura_nome }).fromDataURL(url).add(false);
      await new Promise(r => setTimeout(r, 300));
      for (const c of Cube.all) c.applyTexture(tex, true);
      const mat = Project.materials && Project.materials[tex.uuid]; if (mat) mat.name = m.nome;
    }
    Canvas.updateAll && Canvas.updateAll();
    if (m.ani) {
      AnimationCodec.codecs.bedrock.loadFile({ path: m.ani_caminho, content: m.ani }, null);
      for (const a of Animator.animations) {
        a.name = a.name.replace(/^animation\.[^.]+\./, '');
        const d = m.duracoes[a.name];
        if (d && !(a.length > 0)) { a.setLength ? a.setLength(d.periodo) : (a.length = d.periodo); log.push('duracao estimada ' + a.name + '=' + d.periodo + (d.aproximado ? ' (aprox)' : '') + (d.pose ? ' (pose)' : '')); }
      }
    }
    const loops = {};
    for (const a of Animator.animations) loops[a.name] = a.loop === 'loop';
    log.push('cubos=' + Cube.all.length + ' grupos=' + Group.all.length + ' texturas=' + Texture.all.length + ' animacoes=' + Animator.animations.length);
    const glb = await Codecs.gltf.compile({ encoding: 'binary', embed_textures: true, armature: true, merge_armature: true, animations: true, scale: 16 });
    const bytes = new Uint8Array(glb);
    let bin = ''; for (let i = 0; i < bytes.length; i += 8192) bin += String.fromCharCode.apply(null, bytes.subarray(i, i + 8192));
    try { await Project.close(true); } catch (e) { log.push('close: ' + e); }
    return { log, loops, glb_b64: btoa(bin) };
  }, entrada);
}

async function main() {
  let unidades; let todasDoPlano = null;
  if (CATALOGO) {
    const plano = planoCatalogo();
    unidades = todasDoPlano = plano.unidades;
    if (LISTA.length) unidades = unidades.filter(u => LISTA.includes(u.slug));
    const dirPlano = path.join(RAIZ_JOGO, '..', 'docs', 'qa', 'pokemon_universo', 'modelos'); fs.mkdirSync(dirPlano, { recursive: true });
    fs.writeFileSync(path.join(dirPlano, 'plano_catalogo.json'), JSON.stringify({ gerado: new Date().toISOString(), principal: plano.principal,
      unidades: plano.unidades.map(u => ({ slug: u.slug, geo: path.basename(u.geo), textura: u.textura && path.relative(FONTE, u.textura), grupo: u.grupo, saida: u.dir_saida, base_scale: u.base_scale, formas_sem_geo: u.formas_sem_geo })),
      formas: plano.mapeamento, sem_modelo: plano.semModelo }, null, 1));
    const porG = {}; for (const u of plano.unidades) { const k = u.principal ? 'principal' : 'g' + u.geracao; porG[k] = (porG[k] || 0) + 1; }
    console.log(`plano: unidades=${plano.unidades.length} formas_com_geo=${plano.mapeamento.filter(m => m.geo).length} formas_sem_geo=${plano.mapeamento.filter(m => !m.geo).length} sem_modelo=${plano.semModelo.length}`, JSON.stringify(porG));
    if (SO_PLANO) return;
    if (SO_INDICE) { console.log('indice: ' + gerarIndice(todasDoPlano) + ' entradas -> ' + ARQ_INDICE); return; }
  } else unidades = resolverUnidades();
  const dirDe = (u) => path.join(SAIDA, u.dir_saida || u.pasta);
  let pendentes = unidades.filter(u => {
    const d = dirDe(u);
    return REFAZER || !(fs.existsSync(path.join(d, u.nome + '.glb')) && fs.existsSync(path.join(d, u.nome + '_registro.json')));
  });
  if (args.includes('--poser-fora-do-filtro')) pendentes = unidades.filter(u => Object.values(u.poses_poser || {}).some(n => !ANIMS_JOGO.includes(n)));
  if (LIMITE) pendentes = pendentes.slice(0, LIMITE);
  console.log(`unidades=${unidades.length} pendentes=${pendentes.length} paralelo=${PARALELO} fonte=${FONTE}`);
  if (!pendentes.length) { if (CATALOGO) console.log('indice: ' + gerarIndice(todasDoPlano) + ' entradas'); return; }
  const pw = playwright();
  const nav = await pw.chromium.launch({ headless: true, args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const falhas = [];
  let prox = 0;
  async function trabalhador(id) {
    let pg = null; let usos = 0;
    while (prox < pendentes.length) {
      const u = pendentes[prox++];
      const t0 = Date.now();
      try {
        if (!pg || usos >= 40) { if (pg) await pg.close(); pg = await abrirBlockbench(nav); usos = 0; }
        usos++;
        pg.erros.length = 0;
        const r = await converterNoBlockbench(pg, u);
        const dir = dirDe(u);
        fs.mkdirSync(dir, { recursive: true });
        const arqGlb = path.join(dir, u.nome + '.glb');
        fs.writeFileSync(arqGlb, Buffer.from(r.glb_b64, 'base64'));
        const glb = analisarGlb(arqGlb);
        const molang = aniTexto(u) ? canaisMolang(JSON.parse(aniTexto(u))) : {};
        const animacoes = glb.animacoes.map(a => {
          const fontes = molang[a.nome] || [];
          const vivos = fontes.filter(c => { const [osso, canal] = c.split(':'); const p = { rotation: 'rotation', position: 'translation', scale: 'scale' }[canal]; return a.variam.some(v => v.toLowerCase() === osso + ':' + p); });
          const est = (r.log.find(l => l.startsWith('duracao estimada ' + a.nome + '=')) || '').split('=')[1];
          return { nome: a.nome, duracao: a.duracao, duracao_estimada: est || null, loop: !!r.loops[a.nome] || (CATALOGO && ANIMS_LACO.includes(a.nome)), trilhas: a.trilhas, trilhas_que_variam: a.trilhas_que_variam,
            canais_molang: fontes.length, canais_molang_animados: vivos.length,
            molang: fontes.length === 0 ? 'sem molang' : (vivos.length === fontes.length ? 'animado' : vivos.length ? 'parcial' : 'estatico') };
        });
        const registro = {
          nome: u.nome, especie: u.slug, numero: +u.num, data: new Date().toISOString(),
          fonte: { geo: path.relative(FONTE, u.geo), textura: u.textura ? path.relative(FONTE, u.textura) : null, emissiva: u.emissiva ? path.relative(FONTE, u.emissiva) : null,
            animacao: u.animacao ? path.relative(FONTE, u.animacao) : (u.arquivos_animacao || []).map(a => path.relative(FONTE, a)), grupo_animacao: u.grupo || null, cobblemon_id: u.cobblemon_id || null },
          geracao: u.geracao || null, pacote: u.dir_saida ? (u.principal ? 'principal' : 'g' + u.geracao) : null, base_scale: u.base_scale || null, hitbox: u.hitbox || null,
          filtro_animacoes: CATALOGO && !TODAS_ANIMACOES,
          tempo_s: +((Date.now() - t0) / 1000).toFixed(2), tamanho_glb: glb.tamanho, ossos: glb.ossos, vertices: glb.vertices,
          imagens: glb.imagens, samplers: glb.samplers, n_animacoes: animacoes.length, animacoes,
          blockbench: { log: r.log, erros: [...pg.erros] },
        };
        registro.poses_poser = u.poses_poser || null;
        try { registro.caixa_pose = caixaNaPose(arqGlb, ['ground_idle', (u.poses_poser || {}).idle, 'pose', 'battle_idle', 'air_idle', 'water_idle'].find(n => animacoes.some(a => a.nome === n)) || null); } catch (e) { registro.caixa_pose = null; }
        fs.writeFileSync(path.join(dir, u.nome + '_registro.json'), JSON.stringify(registro, null, 1));
        if (!SEM_IMPORT) fs.writeFileSync(arqGlb + '.import', sidecar(arqGlb));
        console.log(`[${id}] ok ${u.pasta}/${u.nome} ${registro.tempo_s}s ${(glb.tamanho / 1024).toFixed(1)}KB ossos=${glb.ossos} anims=${animacoes.length}`);
      } catch (e) {
        falhas.push({ nome: u.nome, erro: String(e).slice(0, 400) });
        console.error(`[${id}] FALHA ${u.nome}: ${String(e).slice(0, 300)}`);
        try { if (pg) await pg.close(); } catch (_) { /* ignora */ }
        pg = null;
      }
    }
    if (pg) await pg.close();
  }
  try {
    await Promise.all(Array.from({ length: Math.min(PARALELO, pendentes.length) }, (_, i) => trabalhador(i + 1)));
  } finally { await nav.close(); }
  if (falhas.length) {
    const arq = path.join(SAIDA, '_falhas.json');
    const antigas = CATALOGO && fs.existsSync(arq) ? lerJson(arq).filter(f => !falhas.some(n => n.nome === f.nome) && !fs.existsSync(path.join(SAIDA, (unidades.find(u => u.nome === f.nome) || {}).dir_saida || '-', f.nome + '.glb'))) : [];
    fs.writeFileSync(arq, JSON.stringify(antigas.concat(falhas), null, 1)); console.error('falhas=' + falhas.length); process.exitCode = 1;
  }
  if (CATALOGO) console.log('indice: ' + gerarIndice(todasDoPlano) + ' entradas -> ' + ARQ_INDICE);
}

main().catch(e => { console.error('ERRO', e); process.exit(1); });
