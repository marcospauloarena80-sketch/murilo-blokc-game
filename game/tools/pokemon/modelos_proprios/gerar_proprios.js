#!/usr/bin/env node
'use strict';
// Gera os modelos próprios de Pokémon (W10, plano §10.1): cada espécie sem modelo Cobblemon tem um
// arquivo <slug>.js nesta pasta (cubos com pivôs/ossos, pintura por face, animações mínimas) e este
// script monta a textura, constrói no Blockbench web (tools/personagens/lib/blockbench.js, sem alterar)
// e grava, no mesmo layout do W3:
//   assets/models/pokemon/<principal|g<N>>/<NNNN_slug>/<slug>.glb (+ _registro.json + .glb.import)
//   assets/models/pokemon/fontes_proprios/<slug>.bbmodel + <slug>_atlas.png  (editáveis; pasta com .gdignore)
//   data/pokemon/modelos.json → modelos[slug] com "origem": "proprio" (mescla: não apaga nada do Cobblemon)
//
//   node tools/pokemon/modelos_proprios/gerar_proprios.js gulpin swalot   (sem nomes = todas as espécies da pasta)
//        [--so-indice]  só regrava as entradas do índice a partir dos registros existentes
//        [--sem-blockbench]  só monta a textura/JSON (checagem rápida da especificação)
// Blockbench: no máximo 2 instâncias na máquina — o script pega uma vaga (trava em $TMPDIR) antes de abrir.
const fs = require('fs');
const os = require('os');
const path = require('path');
const { finalizar, caixa, alturaJogo } = require('./lib/proprio');

const RAIZ = path.resolve(__dirname, '..', '..', '..');
const DIR_MODELOS = path.join(RAIZ, 'assets', 'models', 'pokemon');
const DIR_FONTES = path.join(DIR_MODELOS, 'fontes_proprios');
const ARQ_INDICE = path.join(RAIZ, 'data', 'pokemon', 'modelos.json');
const { construir } = require(path.join(RAIZ, 'tools', 'personagens', 'lib', 'blockbench'));

const args = process.argv.slice(2);
const SO_INDICE = args.includes('--so-indice');
const SEM_BB = args.includes('--sem-blockbench');
let slugs = args.filter(a => !a.startsWith('--'));
if (!slugs.length) slugs = fs.readdirSync(__dirname).filter(f => f.endsWith('.js') && f !== 'gerar_proprios.js' && f !== 'renderizar_pranchas.js').map(f => f.replace(/\.js$/, ''));

const lerJson = (a) => JSON.parse(fs.readFileSync(a, 'utf8'));
function catalogo() {
  const cat = {};
  const d = path.join(RAIZ, 'data', 'pokemon');
  for (const n of fs.readdirSync(d).filter(f => /^especies_g\d+\.json$/.test(f)).sort()) Object.assign(cat, lerJson(path.join(d, n)));
  return cat;
}
// Mesma regra do converter_modelos.js (especiesPrincipal): selvagens atuais, equipes Normal/Pedra, iniciais.
function especiesPrincipal(cat) {
  const s = new Set(Object.entries(cat).filter(([, v]) => v.selvagem === true).map(([k]) => k));
  const gin = lerJson(path.join(RAIZ, 'data', 'campanha', 'ginasios.json'));
  for (const tipo of ['normal', 'rock']) {
    const g = gin[tipo] || {};
    for (const e of g.equipe || []) s.add(e);
    for (const t of g.intermediarios || []) for (const [e] of t.equipe || []) s.add(e);
  }
  const mig = fs.readFileSync(path.join(RAIZ, 'core', 'pokemon', 'migracao_cubelin.gd'), 'utf8');
  const bloco = (mig.match(/const ESPECIES[^{]*\{([^}]*)\}/) || [])[1] || '';
  for (const m of bloco.matchAll(/:\s*"([a-z0-9_]+)"/g)) s.add(m[1]);
  for (const e of ['bulbasaur', 'charmander', 'squirtle', 'pikachu']) s.add(e);
  return s;
}

// ---------- vaga de Blockbench (máx. 2 na máquina) ----------
const VAGAS = [0, 1].map(i => path.join(os.tmpdir(), 'murilo_blockbench_vaga_' + i));
function vivo(pid) { try { process.kill(pid, 0); return true; } catch (e) { return e.code === 'EPERM'; } }
// Trava por frente (opcional, MURILO_BB_FRENTE=<nome>): processos da mesma frente usam 1 Blockbench por vez.
async function pegarVagaFrente() {
  const f = process.env.MURILO_BB_FRENTE;
  if (!f) return null;
  const v = path.join(os.tmpdir(), 'murilo_blockbench_frente_' + f);
  for (;;) {
    try { fs.mkdirSync(v); fs.writeFileSync(path.join(v, 'pid'), String(process.pid)); return v; } catch (e) {
      let pid = 0; try { pid = +fs.readFileSync(path.join(v, 'pid'), 'utf8'); } catch (_) { /* sendo criada */ }
      if (pid && !vivo(pid)) fs.rmSync(v, { recursive: true, force: true });
    }
    await new Promise(r => setTimeout(r, 1500));
  }
}
async function pegarVaga() {
  for (;;) {
    for (const v of VAGAS) {
      try { fs.mkdirSync(v); fs.writeFileSync(path.join(v, 'pid'), String(process.pid)); return v; } catch (e) {
        let pid = 0; try { pid = +fs.readFileSync(path.join(v, 'pid'), 'utf8'); } catch (_) { /* sendo criada */ }
        if (pid && !vivo(pid)) fs.rmSync(v, { recursive: true, force: true });
      }
    }
    await new Promise(r => setTimeout(r, 2000));
  }
}

// ---------- sidecar .import (igual ao do converter_modelos.js) ----------
function sidecar(arqGlb) {
  const res = 'res://' + path.relative(RAIZ, arqGlb).split(path.sep).join('/');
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

const LACO = ['ground_idle', 'ground_walk', 'air_fly'];
function entradaIndice(reg) {
  const nomes = reg.animacoes.map(a => a.nome);
  const tem = (n) => (nomes.includes(n) ? n : '');
  return {
    glb: reg.glb, pacote: reg.pacote, geracao: reg.geracao, numero: reg.numero,
    base_scale: reg.base_scale, altura_m: reg.altura_m, chao_y: reg.chao_y, largura_m: reg.largura_m,
    hitbox: { width: reg.largura_m, height: reg.altura_m, fixed: false },
    animacoes: { idle: tem('ground_idle'), walk: tem('ground_walk'), run: tem('ground_walk'), battle_idle: tem('ground_idle'),
      ataque_fisico: '', ataque_especial: '', dano: tem('recoil'), desmaio: tem('faint'), feliz: tem('cry'), grito: tem('cry'),
      dormir: '', voo: tem('air_fly'), nado: '' },
    loops: reg.animacoes.filter(a => a.loop).map(a => a.nome), poses_fixas: [],
    origem: 'proprio', altura_oficial_m: reg.altura_oficial_m, fonte: 'tools/pokemon/modelos_proprios/' + reg.especie + '.js',
  };
}

// Mescla no índice do W3: só troca as chaves geradas aqui; nunca sobrescreve uma entrada do Cobblemon.
// Trava simples (mkdir) para vários geradores em paralelo não perderem entradas uns dos outros.
async function mesclarIndice(registros) {
  const trava = path.join(os.tmpdir(), 'murilo_indice_proprios');
  for (let i = 0; ; i++) { try { fs.mkdirSync(trava); break; } catch (e) { if (i > 150) fs.rmSync(trava, { recursive: true, force: true }); await new Promise(r => setTimeout(r, 200)); } }
  try { _mesclar(registros); } finally { fs.rmSync(trava, { recursive: true, force: true }); }
}
function _mesclar(registros) {
  const ind = lerJson(ARQ_INDICE);
  for (const reg of registros) {
    const atual = ind.modelos[reg.especie];
    if (atual && atual.origem !== 'proprio') { console.error(`ignorado ${reg.especie}: já tem modelo Cobblemon`); continue; }
    ind.modelos[reg.especie] = entradaIndice(reg);
  }
  const ord = {};
  for (const k of Object.keys(ind.modelos).sort((a, b) => (ind.modelos[a].numero - ind.modelos[b].numero) || a.localeCompare(b))) ord[k] = ind.modelos[k];
  ind.modelos = ord;
  ind.proprios = 'entradas com "origem": "proprio" = produção própria (tools/pokemon/modelos_proprios), mescladas por gerar_proprios.js';
  fs.writeFileSync(ARQ_INDICE, JSON.stringify(ind, null, 1));
}

async function gerar(slug, cat, principal) {
  const t0 = Date.now();
  const esp = cat[slug];
  if (!esp) throw new Error('espécie fora do catálogo: ' + slug);
  delete require.cache[require.resolve('./' + slug)];
  const m = require('./' + slug).montar();
  const cx = caixa(m);
  const { json, atlasPng } = finalizar(m);
  const pasta = String(esp.num).padStart(4, '0') + '_' + slug;
  const pacote = principal.has(slug) ? 'principal' : 'g' + esp.geracao;
  const dir = path.join(DIR_MODELOS, pacote, pasta);
  const altUn = cx.max[1] - Math.min(0, cx.min[1]);
  const alvo = alturaJogo(esp.altura);
  const bs = +(alvo * 16 / altUn).toFixed(4);
  const r3 = (x) => +x.toFixed(3);
  fs.mkdirSync(DIR_FONTES, { recursive: true });
  if (!fs.existsSync(path.join(DIR_FONTES, '.gdignore'))) fs.writeFileSync(path.join(DIR_FONTES, '.gdignore'), '');
  fs.writeFileSync(path.join(DIR_FONTES, slug + '_atlas.png'), atlasPng);
  const reg = {
    nome: slug, especie: slug, numero: +esp.num, geracao: esp.geracao, pacote, origem: 'proprio', data: new Date().toISOString(),
    glb: 'res://' + path.relative(RAIZ, path.join(dir, slug + '.glb')).split(path.sep).join('/'),
    altura_oficial_m: esp.altura, base_scale: bs, altura_m: r3(altUn / 16 * bs), chao_y: r3(cx.min[1] / 16),
    largura_m: r3((cx.max[0] - cx.min[0]) / 16 * bs), caixa_unidades: { min: cx.min.map(r3), max: cx.max.map(r3) },
    cubos: json.cubos.length, grupos: json.grupos.length, atlas: `${json.textura_largura}x${json.textura_altura}`,
    animacoes: json.animacoes.map(a => ({ nome: a.nome, duracao: a.duracao, loop: LACO.includes(a.nome) })),
  };
  if (SEM_BB) { console.log(JSON.stringify({ slug, cubos: reg.cubos, base_scale: bs, altura_m: reg.altura_m, caixa: reg.caixa_unidades })); return null; }
  const vagaFrente = await pegarVagaFrente();
  const vaga = await pegarVaga();
  let r;
  try { r = await construir(json, DIR_FONTES, { captura: false }); } finally {
    fs.rmSync(vaga, { recursive: true, force: true });
    if (vagaFrente) fs.rmSync(vagaFrente, { recursive: true, force: true });
  }
  fs.mkdirSync(dir, { recursive: true });
  const arqGlb = path.join(dir, slug + '.glb');
  fs.renameSync(path.join(DIR_FONTES, slug + '.glb'), arqGlb);
  reg.tamanho_glb = fs.statSync(arqGlb).size;
  reg.tempo_s = +((Date.now() - t0) / 1000).toFixed(1);
  reg.blockbench = r;
  fs.writeFileSync(path.join(dir, slug + '_registro.json'), JSON.stringify(reg, null, 1));
  fs.writeFileSync(arqGlb + '.import', sidecar(arqGlb));
  console.log(`ok ${slug} ${reg.tempo_s}s ${(reg.tamanho_glb / 1024).toFixed(1)}KB cubos=${reg.cubos} bs=${bs} altura=${reg.altura_m}m ${r.erros.length ? 'erros=' + r.erros.length : ''}`);
  return reg;
}

(async () => {
  const cat = catalogo();
  const principal = especiesPrincipal(cat);
  const regs = [];
  if (SO_INDICE) {
    for (const s of slugs) {
      const esp = cat[s]; const pacote = principal.has(s) ? 'principal' : 'g' + esp.geracao;
      const a = path.join(DIR_MODELOS, pacote, String(esp.num).padStart(4, '0') + '_' + s, s + '_registro.json');
      if (fs.existsSync(a)) regs.push(lerJson(a)); else console.error('sem registro: ' + s);
    }
  } else {
    for (const s of slugs) {
      try { const r = await gerar(s, cat, principal); if (r) regs.push(r); } catch (e) { console.error('FALHA ' + s + ': ' + (e.stack || e)); process.exitCode = 1; }
    }
  }
  if (regs.length) { await mesclarIndice(regs); console.log('indice: ' + regs.length + ' entradas próprias -> ' + path.relative(RAIZ, ARQ_INDICE)); }
})();
