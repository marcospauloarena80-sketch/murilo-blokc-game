// Consolidação 2, Bloco D — D-001 (linha de base) e D-003 (degraus) do spawn.
// Roteiro reproduzível no build de DEPURAÇÃO (sonda window.murilo*), Chrome
// headless isolado em 1280×673. Uso:
//   node bench_spawn.mjs <porta_cdp> <url> <saida.json> base [seg_por_cena]
//   node bench_spawn.mjs <porta_cdp> <url> <saida.json> degraus <n1,n2,...> [seg_por_degrau]
// "base": valores do jogo, cada cena enche do zero por seg_por_cena (padrão 240 s)
//   e depois mede o reaparecimento por 60 s após limpar as criaturas.
// "degraus": para cada N, muriloSpawnParametros({max_criaturas: N, max_animais: 0})
//   e muriloPreencher(N) enchem a cena com N selvagens já, e mede seg_por_degrau.
// Quadros: deltas de requestAnimationFrame (o laço do Godot na Web é o rAF), sem
// a remontagem de chunk que muriloMedir faz (ela suja o pior quadro).
import fs from 'node:fs';
import { execSync } from 'node:child_process';
const carga = () => execSync('uptime').toString().trim().replace(/.*load averages?: /, '');
import { conectar, novoJogo as novoJogoCdp } from './cdp_bench.mjs';

const [porta, url, saida, modo, arg1, arg2] = process.argv.slice(2);
const c = await conectar(porta);
const log = (...a) => console.log(new Date().toISOString().slice(11, 19), ...a);

const CENAS = [
  // Ponto de nascimento do jogador (campos_dourados, raio seguro do vilarejo).
  { nome: 'vilarejo', x: null, z: null },
  // Zona 1, anel floresta_cubica (chunk (5,4), ponto a 31,2 do centro, fora do raio seguro de 30).
  // D-004: o ponto antigo (88,88) cai no terreno do Ginásio Normal (5,85)+(119x182), onde não nasce nada.
  { nome: 'floresta', x: 95, z: 70 },
  // Zona 3 (primeira da jornada, z < -48): terreno aberto do tema da zona; usa pacotes.
  // O Muro das Colinas segura o jogador em z >= 44: muriloConcluirCampanha abre as divisas (save de teste).
  { nome: 'campo_aberto', x: 64, z: -110, abrir: true },
];

// D-004: SO_CENAS=floresta,campo_aberto roda só essas; CENA_XZ=floresta:100:64 troca o ponto.
if (process.env.CENA_XZ) {
  const [n, x, z] = process.env.CENA_XZ.split(':');
  Object.assign(CENAS.find(k => k.nome === n), { x: +x, z: +z });
}
if (process.env.SO_CENAS) {
  const so = process.env.SO_CENAS.split(',');
  for (let i = CENAS.length - 1; i >= 0; i--) if (!so.includes(CENAS[i].nome)) CENAS.splice(i, 1);
}

async function estado() {
  return c.sonda('muriloEstado', [], 'muriloUltimoEstado');
}

async function iniciarQuadros() {
  await c.js(`(() => { window.__q = []; window.__qa = performance.now(); if (window.__qOn) return; window.__qOn = true;
    const f = t => { window.__q.push(t - window.__qa); window.__qa = t; requestAnimationFrame(f); }; requestAnimationFrame(f); })()`);
}

async function lerQuadros() {
  const q = await c.js('(() => { const q = window.__q.slice(1); window.__q = []; return q; })()');
  return q || [];
}

function resumoQuadros(q) {
  if (!q.length) return {};
  const s = [...q].sort((a, b) => a - b);
  const soma = q.reduce((a, b) => a + b, 0);
  const media = soma / q.length;
  return {
    quadros: q.length,
    fps_medio: +(1000 / media).toFixed(1),
    quadro_medio_ms: +media.toFixed(2),
    p95_ms: +s[Math.floor(s.length * 0.95)].toFixed(1),
    p99_ms: +s[Math.floor(s.length * 0.99)].toFixed(1),
    pior_ms: +s[s.length - 1].toFixed(1),
    acima_33ms: q.filter(v => v > 33.3).length,
    acima_50ms: q.filter(v => v > 50).length,
  };
}

async function irPara(x, z, abrir = false) {
  if (abrir) await c.js('window.muriloConcluirCampanha()');
  // Paira BAIXO (y=36, pouco acima do terreno dessas cenas, 30-33) enquanto os
  // chunks carregam: o dano de queda conta do ponto onde o jogador saiu do chão,
  // e pairar em y=95 matava o jogador ao pousar (1º ensaio voltou ao vilarejo).
  // D-004: o teleporte recusa pontos fora da área carregada ("o jogo voltaria ao spawn"):
  // vai em passos de até 20 blocos, esperando os chunks do passo carregarem.
  for (let passo = 0; passo < 70; passo++) {
    const e0 = await estado();
    const dx = x - e0.pos[0], dz = z - e0.pos[2];
    const d = Math.hypot(dx, dz);
    if (d < 12) break;
    const k = Math.min(20, d) / d;
    await c.js(`window.muriloTeleportar(${e0.pos[0] + dx * k}, 36, ${e0.pos[2] + dz * k})`);
    await c.esperar(2.5);
  }
  await c.js(`window.__paira = setInterval(() => window.muriloTeleportar(${x}, 36, ${z}), 50)`);
  let y = -1;
  for (let tent = 0; tent < 90 && y < 0; tent++) {
    await c.esperar(1);
    y = await c.js(`(() => { for (let y = 90; y > 0; y--) { window.muriloBloco(${x}, y, ${z}); const b = window.muriloUltimoBloco; if (b > 0) return y; } return -1; })()`);
  }
  await c.js(`(clearInterval(window.__paira), window.muriloTeleportar(${x}, ${y + 1}, ${z}))`);
  await c.esperar(3);
  const e = await estado();
  const longe = Math.hypot(e.pos[0] - x, e.pos[2] - z);
  if (longe > 5) throw new Error(`não chegou em ${x},${z}: está em ${e.pos} (vida ${e.vida})`);
  return y;
}

function dist(a, b) {
  return Math.hypot(a[0] - b[0], a[2] - b[2]);
}

async function memoria() {
  const m = await c.sonda('muriloMedir', [], 'muriloUltimaMedida');
  const js = await c.js('performance.memory ? {usado_mb: +(performance.memory.usedJSHeapSize/1048576).toFixed(1), total_mb: +(performance.memory.totalJSHeapSize/1048576).toFixed(1)} : null');
  return { godot_static_mb: m.memoria_mb, video_mb: m.memoria_video_mb, nos: m.nos, objetos: m.objetos, desenhadas: m.chamadas_desenho, js_heap: js };
}

async function pacotes() {
  return c.js(`performance.getEntriesByType('resource').filter(e => /pokemon_g\\d+\\.pck|pacotes\\.json/.test(e.name)).map(e => ({ nome: e.name.split('/').pop(), ms: Math.round(e.duration), bytes: e.transferSize || e.encodedBodySize }))`);
}

// Acompanha a população por `seg` segundos (amostra a cada 2 s).
async function acompanhar(seg, rotulo) {
  const amostras = [];
  const nascimentos = [];
  let anterior = [];
  const t0 = Date.now();
  let primeiro = null;
  while ((Date.now() - t0) / 1000 < seg) {
    await c.esperar(2);
    const e = await estado();
    const t = (Date.now() - t0) / 1000;
    const atuais = e.criaturas || [];
    const usados = new Set();
    for (const cr of atuais) {
      const i = anterior.findIndex((p, k) => !usados.has(k) && p.especie === cr.especie && dist(p.pos, cr.pos) < 5);
      if (i >= 0) usados.add(i);
      else {
        nascimentos.push({ t: +t.toFixed(1), especie: cr.especie, distancia: +dist(cr.pos, e.pos).toFixed(1) });
        if (primeiro === null) primeiro = +t.toFixed(1);
      }
    }
    amostras.push({ t: +t.toFixed(1), n: atuais.length, timer: e.spawner_timer, estado: e.estado, noite: e.eh_noite });
    anterior = atuais;
  }
  const ns = amostras.map(a => a.n);
  const ts = nascimentos.map(n => n.t);
  const intervalos = ts.slice(1).map((t, i) => t - ts[i]);
  return {
    rotulo,
    seg,
    nascimentos: nascimentos.length,
    por_minuto: +(nascimentos.length / (seg / 60)).toFixed(2),
    intervalo_medio_s: intervalos.length ? +(intervalos.reduce((a, b) => a + b, 0) / intervalos.length).toFixed(1) : null,
    primeiro_s: primeiro,
    simultaneas_max: Math.max(0, ...ns),
    simultaneas_media: ns.length ? +(ns.reduce((a, b) => a + b, 0) / ns.length).toFixed(2) : 0,
    simultaneas_final: ns.at(-1),
    distancia_min: nascimentos.length ? Math.min(...nascimentos.map(n => n.distancia)) : null,
    distancia_media: nascimentos.length ? +(nascimentos.reduce((a, n) => a + n.distancia, 0) / nascimentos.length).toFixed(1) : null,
    distancia_max: nascimentos.length ? Math.max(...nascimentos.map(n => n.distancia)) : null,
    especies: [...new Set(nascimentos.map(n => n.especie))],
    detalhe_nascimentos: nascimentos,
    amostras,
  };
}

const resultado = { modo, url, inicio: new Date().toISOString(), viewport: '1280x673', cenas: [] };
const jogo = await novoJogoCdp(c, url);
resultado.carregamento = jogo;
log('jogando', JSON.stringify(jogo));
await c.sonda('muriloHora', [0.1], 'muriloUltimoEstado'); // meio do dia, igual em todas as cenas
await iniciarQuadros();

if (modo === 'base') {
  const seg = +(arg1 || 240);
  for (const cena of CENAS) {
    const r = { cena: cena.nome, carga_inicio: carga() };
    if (cena.x !== null) r.superficie_y = await irPara(cena.x, cena.z, cena.abrir);
    await c.js('window.muriloLimparCriaturas()');
    await c.sonda('muriloHora', [0.1], 'muriloUltimoEstado');
    await c.esperar(1);
    await lerQuadros();
    const pac0 = await pacotes();
    r.enchimento = await acompanhar(seg, 'enchimento');
    r.quadros = resumoQuadros(await lerQuadros());
    r.memoria = await memoria();
    await c.esperar(1);
    await lerQuadros();
    await c.js('window.muriloLimparCriaturas()');
    r.reaparecimento = await acompanhar(60, 'reaparecimento');
    r.quadros_reaparecimento = resumoQuadros(await lerQuadros());
    const pac1 = await pacotes();
    r.pacotes_baixados_na_cena = pac1.filter(p => !pac0.some(q => q.nome === p.nome));
    r.pacotes_total = pac1;
    r.carga_fim = carga();
    r.foto = `${saida.replace(/\.json$/, '')}_${cena.nome}.png`;
    await c.foto(r.foto);
    r.estado_final = (({ pos, eh_noite, estado, vida }) => ({ pos, eh_noite, estado, vida }))(await estado());
    log(cena.nome, JSON.stringify({ ...r.enchimento, detalhe_nascimentos: undefined, amostras: undefined }), JSON.stringify(r.quadros));
    resultado.cenas.push(r);
    fs.writeFileSync(saida, JSON.stringify(resultado, null, 1));
  }
} else if (modo === 'degraus') {
  const degraus = (arg1 || '8,10,12,14,16').split(',').map(Number);
  const seg = +(arg2 || 45);
  for (const cena of CENAS) {
    if (cena.x !== null) await irPara(cena.x, cena.z, cena.abrir);
    for (const n of degraus) {
      await c.sonda('muriloHora', [0.1], 'muriloUltimoEstado');
      await c.js('window.muriloLimparCriaturas()');
      await c.esperar(1);
      const p = await c.sonda('muriloSpawnParametros', [JSON.stringify({ max_criaturas: n, max_animais: 0 })], 'muriloUltimosParametros');
      const ench = await c.sonda('muriloPreencher', [n], 'muriloUltimoPreenchimento');
      await c.esperar(3);
      await lerQuadros();
      const mem0 = await memoria();
      await c.esperar(1);
      await lerQuadros();
      const t0 = Date.now();
      const contagens = [];
      while ((Date.now() - t0) / 1000 < seg) {
        await c.esperar(5);
        contagens.push((await c.sonda('muriloContarCriaturas', [], 'muriloUltimaContagem')).criaturas);
      }
      const q = resumoQuadros(await lerQuadros());
      const mem1 = await memoria();
      const ef = await estado();
      const r = { cena: cena.nome, degrau: n, carga: carga(), pos: ef.pos, vida: ef.vida, parametros: p, preenchimento: ench, contagens, quadros: q, memoria_antes: mem0, memoria_depois: mem1 };
      log(cena.nome, n, JSON.stringify(ench), JSON.stringify(q), mem0.godot_static_mb, '->', mem1.godot_static_mb);
      resultado.cenas.push(r);
      fs.writeFileSync(saida, JSON.stringify(resultado, null, 1));
    }
    await c.foto(`${saida.replace(/\.json$/, '')}_${cena.nome}.png`);
  }
  await c.sonda('muriloSpawnParametros', [JSON.stringify({ padrao: true })], 'muriloUltimosParametros');
}
resultado.pacotes_final = await pacotes();
resultado.fim = new Date().toISOString();
fs.writeFileSync(saida, JSON.stringify(resultado, null, 1));
log('fim', saida);
c.fechar();
