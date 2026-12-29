'use strict';
// Kyurem (#646) — dragão cinza de gelo, de quatro apoios: corpo horizontal cinza-ardósia com placas mais
// escuras, pernas traseiras fortes e dianteiras menores com garras claras; pescoço longo para a frente;
// cabeça angulosa com crista de gelo azul-pálida e a marca amarela no olho; asas de gelo em blocos que
// sobem para trás e terminam num bloco com dois espetos de gelo e "luzes" amarelas; cauda grossa com
// espinhos. Referência: arte oficial #646 (só olhada).
// montar({ negro: true }) = Kyurem Negro (#646-black, ver kyurem_black.js): postura ereta, armadura negra
// sobre o corpo cinza, asas de Zekrom e a cauda-gerador de Zekrom terminando em ponta.
const P = require('./lib/proprio');
const F = require('./lib/formas');
const Z = require('./zekrom');
const { cubo, grupo, elipsoide } = P;

const CINZA = '#6e737c';
const CINZA_ESC = '#4d5159';
const CINZA_CLARO = '#9a9fa8';
const GELO = '#bfe0ea';
const GELO_ESC = '#8fbccb';
const GELO_BRILHO = '#e8f6fb';
const AMARELO = '#f2d23a';
const GARRA = '#b9bcc2';
const NEGRO = '#2f3237';
const NEGRO_ESC = '#1f2125';


// Asa de gelo do Kyurem: braço anguloso e grosso que sobe do ombro, dobra no "cotovelo" e abre para fora e
// para trás até um bloco de gelo com dois espetos e as luzes amarelas; placas de gelo angulosas penduradas
// por baixo (a membrana partida) e lascas pontudas por cima.
function asaGelo(m, g, s, e) {
  // e = quanto o peito sobe (postura curvada); a asa nasce no ombro.
  F.tuboC(m, { nome: 'asa_' + g, grupo: g, pts: [[s * 3.6, 13.2 + e, 0.0, 3.6], [s * 7.4, 19.2 + e, 3.0, 4.6], [s * 10.6, 22.6 + e, 5.8, 4.4], [s * 12.2, 24.4 + e, 7.2, 3.4]], cor: GELO, esp: 0.65,
    pintar: (p) => p.linhaV(Math.round(p.w / 2), 0, p.h - 1, GELO_ESC) });
  // placas penduradas (finas em X, largas no plano da asa), afinando em ponta para baixo e para trás
  [[[s * 5.8, 16.6 + e, 1.4], [s * 6.4, 9.6 + e, 5.4], 3.4], [[s * 8.6, 20.6 + e, 3.8], [s * 9.4, 12.6 + e, 9.0], 3.8], [[s * 11.0, 22.8 + e, 6.2], [s * 11.8, 15.6 + e, 11.6], 3.2]].forEach(([a, b, w], i) =>
    F.pontaC(m, { nome: `asa_placa_${g}_${i}`, grupo: g, a, b, r0: 1.6, r1: 0.15, n: 3, cor: i % 2 ? GELO_ESC : GELO, esp: w / 1.6 }));
  // lascas por cima
  F.pontaC(m, { nome: 'asa_lasca_a_' + g, grupo: g, a: [s * 7.2, 19.8 + e, 3.0], b: [s * 6.4, 23.6 + e, 6.6], r0: 1.0, r1: 0.15, n: 2, cor: GELO_BRILHO, esp: 2.2 });
  F.pontaC(m, { nome: 'asa_lasca_b_' + g, grupo: g, a: [s * 4.8, 16.2 + e, 1.2], b: [s * 4.2, 19.6 + e, 4.4], r0: 0.9, r1: 0.15, n: 2, cor: GELO, esp: 1.8 });
  // bloco da ponta, anguloso, com luzes amarelas e dois espetos de gelo para a frente
  const t = [s * 12.6, 25.8 + e, 7.6];
  cubo(m, { nome: 'asa_ponta_' + g, grupo: g, de: [t[0] - 2.4, t[1] - 3.0, t[2] - 2.0], ate: [t[0] + 2.4, t[1] + 3.0, t[2] + 2.0], cor: GELO, rot: [-20, s * -18, s * -12], origem: t,
    faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h * 0.3, 1.5, 1.5, AMARELO); P.elipse(p, p.w / 2, p.h * 0.72, 1.5, 1.5, AMARELO); } },
      [s > 0 ? 'east' : 'west']: { pintar: (p) => p.linhaV(Math.round(p.w / 2), 0, p.h - 1, GELO_ESC) } } });
  F.pontaC(m, { nome: 'asa_ponta_topo_' + g, grupo: g, a: [t[0], t[1] + 2.2, t[2] + 0.6], b: [t[0] + s * 1.0, t[1] + 4.2, t[2] + 3.0], r0: 1.6, r1: 0.2, n: 2, cor: GELO_ESC, esp: 1.4 });
  // duas luzes amarelas salientes na frente do bloco, cada uma com um espeto de gelo comprido saindo
  // para a frente e para fora (como na arte)
  for (const [dy, i] of [[1.5, 0], [-1.5, 1]]) {
    const c = [t[0] + s * 0.4, t[1] + dy, t[2] - 2.4];
    cubo(m, { nome: `asa_luz_${g}_${i}`, grupo: g, de: [c[0] - 0.9, c[1] - 0.9, c[2] - 0.5], ate: [c[0] + 0.9, c[1] + 0.9, c[2] + 0.6], cor: AMARELO, ruido: 0,
      faces: { north: { pintar: (p) => p.ret(Math.floor(p.w / 2) - 1, Math.floor(p.h / 2) - 1, 2, 2, '#fff6c0') } } });
    F.pontaC(m, { nome: `asa_espeto_${g}_${i}`, grupo: g, a: [c[0], c[1], c[2] - 0.2], b: [c[0] + s * 3.2, c[1] + 0.8, c[2] - 6.4], r0: 1.4, r1: 0.12, n: 3, cor: GELO_BRILHO });
  }
}

// Versão antiga (Kyurem Negro via montar({ negro: true }), não usada pelo kyurem_black.js atual).
function asaGeloNegro(m, g, s, ergue) {
  F.tubo(m, { nome: 'asa_' + g, grupo: g, pts: [[s * 3.6, 13.6 + ergue, 0.2, 3.6], [s * 6.2, 17.6 + ergue, 3.4, 4.6], [s * 8.4, 21.4 + ergue, 6.6, 4.4]], cor: GELO, esp: 0.7,
    pintar: (p) => p.linhaV(Math.round(p.w / 2), 0, p.h - 1, GELO_ESC) });
  F.ponta(m, { nome: 'asa_espinho_' + g, grupo: g, a: [s * 5.6, 17.4 + ergue, 2.6], b: [s * 8.6, 18.6 + ergue, -0.6], r0: 1.2, r1: 0.2, n: 2, cor: GELO_ESC });
  cubo(m, { nome: 'asa_ponta_' + g, grupo: g, de: [s * 8.6 - 2.2, 20.4 + ergue, 5.0], ate: [s * 8.6 + 2.2, 25.6 + ergue, 8.8], cor: GELO, rot: [-30, 0, 0], origem: [s * 8.6, 22 + ergue, 6.6],
    faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h * 0.3, 1.5, 1.5, AMARELO); P.elipse(p, p.w / 2, p.h * 0.7, 1.5, 1.5, AMARELO); } } } });
  for (const [dy, i] of [[24.6, 0], [22.4, 1]]) F.ponta(m, { nome: `asa_espeto_${g}_${i}`, grupo: g, a: [s * 8.6, dy + ergue, 5.6], b: [s * 8.9, dy + 0.4 + ergue, 1.0], r0: 1.2, r1: 0.15, n: 2, cor: GELO_BRILHO });
}

// Cabeça antiga (ramo { negro: true }).
function cabecaNegro(m, cab, hy, hz) {
  cubo(m, { nome: 'cranio', grupo: cab, de: [-2.7, hy - 1.8, hz - 1.6], ate: [2.7, hy + 2.2, hz + 2.8], cor: CINZA });
  cubo(m, { nome: 'mandibula', grupo: cab, de: [-1.6, hy - 2.4, hz - 4.6], ate: [1.6, hy - 0.8, hz - 1.0], cor: CINZA_CLARO,
    faces: { north: { pintar: (p) => { for (let x = 0; x < p.w; x += 2) p.px(x, 0, '#f2f2f2'); } } } });
  cubo(m, { nome: 'focinho', grupo: cab, de: [-1.8, hy - 0.8, hz - 4.4], ate: [1.8, hy + 0.8, hz - 1.0], cor: GELO, faces: { north: { cor: GELO_ESC } } });
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    cubo(m, { nome: 'marca_' + l, grupo: cab, de: [s * 2.7 - (s > 0 ? 0 : 0.25), hy + 0.2, hz - 2.4], ate: [s * 2.7 + (s > 0 ? 0.25 : 0), hy + 1.3, hz + 1.6], cor: AMARELO, ruido: 0, escala: 4,
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { p.ret(Math.round(p.w * 0.3), Math.round(p.h * 0.5), 2, 2, '#1e1e22'); } } } });
    // Crista de gelo: placas pontudas para cima e para trás.
    F.ponta(m, { nome: 'crista_' + l, grupo: cab, a: [s * 2.0, hy + 1.6, hz - 1.4], b: [s * 3.6, hy + 8.0, hz + 3.0], r0: 1.1, r1: 0.35, n: 2, cor: GELO, esp: 4.6 });
    F.ponta(m, { nome: 'crista_b_' + l, grupo: cab, a: [s * 2.4, hy + 0.8, hz + 1.6], b: [s * 4.4, hy + 4.6, hz + 6.4], r0: 1.0, r1: 0.3, n: 2, cor: GELO_ESC, esp: 4.0 });
  }
  cubo(m, { nome: 'testa_gelo', grupo: cab, de: [-2.4, hy + 1.6, hz - 2.2], ate: [2.4, hy + 2.6, hz + 2.4], cor: GELO });
  F.ponta(m, { nome: 'crista_meio', grupo: cab, a: [0, hy + 1.8, hz - 3.0], b: [0, hy + 6.0, hz - 0.4], r0: 1.0, r1: 0.3, n: 2, cor: GELO_BRILHO, esp: 4.0 });

}

// Desmaio assentado: avalia a pose final do 'faint' (rotações dos grupos; X e Y de animação invertidos como
// no Blockbench) e põe a raiz na altura em que o ponto mais baixo do modelo encosta no chão (nem enterra,
// nem fica apoiado no ar).
function assentarDesmaio(m) {
  const an = m.animacoes.find(a => a.nome === 'faint');
  const fim = (c) => c.chaves[c.chaves.length - 1].slice(1);
  const R = {}, T = {};
  for (const c of an.canais) {
    if (c.canal === 'rotation') R[c.grupo] = fim(c);
    else if (c.canal === 'position' && c.grupo !== 'raiz') T[c.grupo] = fim(c);
  }
  const G = {};
  for (const g of m.grupos) G[g.nome] = g;
  const gira = (p, r) => {
    const [rx, ry, rz] = r.map(g => g * Math.PI / 180);
    p = [p[0], p[1] * Math.cos(rx) - p[2] * Math.sin(rx), p[1] * Math.sin(rx) + p[2] * Math.cos(rx)];
    p = [p[0] * Math.cos(ry) + p[2] * Math.sin(ry), p[1], -p[0] * Math.sin(ry) + p[2] * Math.cos(ry)];
    return [p[0] * Math.cos(rz) - p[1] * Math.sin(rz), p[0] * Math.sin(rz) + p[1] * Math.cos(rz), p[2]];
  };
  let minY = Infinity;
  for (const c of m.cubos) {
    const o = c.origem || c.from;
    for (let i = 0; i < 8; i++) {
      let q = gira([(i & 1 ? c.to[0] : c.from[0]) - o[0], (i & 2 ? c.to[1] : c.from[1]) - o[1], (i & 4 ? c.to[2] : c.from[2]) - o[2]], c.rotacao || [0, 0, 0]).map((v, e) => v + o[e]);
      for (let g = G[c.grupo]; g; g = g.pai ? G[g.pai] : null) {
        const r = R[g.nome], t = T[g.nome], go = g.origem;
        if (r) q = gira(q.map((v, e) => v - go[e]), [-r[0], -r[1], r[2]]).map((v, e) => v + go[e]);
        if (t) q = [q[0] - t[0], q[1] + t[1], q[2] + t[2]];
      }
      minY = Math.min(minY, q[1]);
    }
  }
  const raiz = an.canais.find(c => c.canal === 'position' && c.grupo === 'raiz');
  const y0 = raiz ? raiz.chaves[0][2] : 0;
  an.canais = an.canais.filter(c => c !== raiz);
  an.canais.push(P.pos('raiz', [[0, 0, y0, 0], [0.8, 0, -minY, 0], [1.2, 0, -minY, 0]]));
  return -minY;
}

function montar(o = {}) {
  const ng = !!o.negro;
  const m = P.criar(ng ? 'kyurem_black' : 'kyurem', { semente: ng ? 6462 : 646 });
  const ARM = ng ? NEGRO : CINZA_ESC; // placas/armadura
  // Postura: o normal é horizontal; o Negro ergue o peito e a cabeça.
  const ergue = ng ? 6 : 5; // o normal também é curvado: anda nas pernas de trás, peito alto, braços curtos
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 9, 0], 'raiz');
  grupo(m, 'cabeca', [0, 13 + ergue * 2, -13 + ergue], 'corpo');
  grupo(m, 'perna_dt', [4.2, 9, 3.5], 'corpo');
  grupo(m, 'perna_et', [-4.2, 9, 3.5], 'corpo');
  grupo(m, 'perna_df', [3.6, 9 + ergue, -5.5], 'corpo');
  grupo(m, 'perna_ef', [-3.6, 9 + ergue, -5.5], 'corpo');
  grupo(m, 'asa_dir', [3.5, 14 + ergue, 0], 'corpo');
  grupo(m, 'asa_esq', [-3.5, 14 + ergue, 0], 'corpo');
  grupo(m, 'cauda', [0, 10, 7], 'corpo');

  // Pernas traseiras fortes (digitígradas) e dianteiras menores; garras claras.
  const zt = ng ? 3.5 : 2.2;
  for (const [g, s, z, tras] of [['perna_dt', 1, zt, true], ['perna_et', -1, zt, true], ['perna_df', 1, -5.5, false], ['perna_ef', -1, -5.5, false]]) {
    if (!ng && !tras) {
      // Braços curtos e fortes pendendo à frente do peito, garras claras (não apoiam no chão).
      const x = s * 4.0;
      F.tuboC(m, { nome: 'braco_' + g, grupo: g, pts: [[x, 14.6, -5.0, 2.2], [s * 4.6, 11.6, -7.4, 1.9], [s * 4.4, 9.4, -8.6, 1.7]], cor: CINZA, esp: 1 });
      cubo(m, { nome: 'mao_' + g, grupo: g, de: [s * 4.4 - 1.2, 7.8, -9.6], ate: [s * 4.4 + 1.2, 9.6, -7.8], cor: CINZA_ESC });
      for (let i = -1; i <= 1; i++) F.pontaC(m, { nome: `garra_${g}_${i + 1}`, grupo: g, a: [s * 4.4 + i * 0.8, 8.2, -9.2], b: [s * 4.4 + i * 1.0, 6.4, -9.8], r0: 0.7, r1: 0.15, n: 1, cor: GARRA });
      continue;
    }
    const x = s * (tras ? 4.4 : 3.8);
    const k = tras ? 1 : 0.8;
    const topo = tras ? 10 : 9.5 + ergue;
    if (tras) elipsoide(m, { nome: 'coxa_' + g, grupo: g, centro: [x, 8.2, z + 0.4], raios: [2.4, 3.4, 3.0], passo: 0.9, cor: ARM, cor_topo: ng ? '#45484f' : CINZA });
    F.tubo(m, { nome: 'perna_' + g, grupo: g, pts: [[x, topo - (tras ? 3 : 0), z + (tras ? 1.4 : 0), 2.4 * k], [x, 4.0, z + (tras ? 1.6 : -0.6), 2.0 * k], [x, 1.6, z - 0.4, 1.8 * k]],
      cor: !tras && ng && s > 0 ? GELO : (ng ? NEGRO : CINZA), esp: 1 });
    cubo(m, { nome: 'pe_' + g, grupo: g, de: [x - 1.6 * k, 0, z - 2.6], ate: [x + 1.6 * k, 1.8, z + 1.0], cor: ng ? CINZA_CLARO : CINZA_ESC });
    for (let i = -1; i <= 1; i++) F.ponta(m, { nome: `garra_${g}_${i + 1}`, grupo: g, a: [x + i * 1.1 * k, 0.9, z - 2.4], b: [x + i * 1.3 * k, 0.3, z - 4.0], r0: 0.8, r1: 0.2, n: 1, cor: GARRA });
  }

  // Tronco horizontal (ou inclinado no Negro) com placas.
  const placas = (x, y, z, face) => (face !== 'down' && Math.abs(Math.sin(z * 0.75)) < 0.18 ? (ng ? NEGRO_ESC : CINZA_ESC) : null);
  if (ng) elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 10.6, 0.8], raios: [5.0, 3.8, 7.0], passo: 0.9, cor: ng ? CINZA_CLARO : CINZA_ESC, cor_topo: ng ? NEGRO : CINZA, mundo: placas });
  else {
    // tronco curvado: quadril baixo atrás, costas subindo até o peito alto
    elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 11.0, 2.6], raios: [4.8, 4.0, 4.8], passo: 0.9, cor: CINZA_ESC, cor_topo: CINZA, mundo: placas });
    elipsoide(m, { nome: 'tronco_meio', grupo: 'corpo', centro: [0, 13.4, -1.4], raios: [4.6, 4.2, 4.0], passo: 0.9, cor: CINZA_ESC, cor_topo: CINZA, mundo: placas });
  }
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 11 + ergue, -5.2 + ergue * 0.3], raios: [4.4, 3.8 + ergue * 0.4, 3.6], passo: 0.9, cor: ng ? CINZA_CLARO : CINZA, cor_topo: ng ? NEGRO : CINZA_CLARO });
  // Gelo nos ombros.
  for (const s of [1, -1]) F.ponta(m, { nome: 'gelo_ombro_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', a: [s * 4.0, 12.6 + ergue, -4.0], b: [s * 5.6, 16.4 + ergue, -1.0], r0: 2.0, r1: 0.3, n: 2, cor: GELO });
  // Espinhos dorsais.
  if (ng) for (let i = 0; i < 3; i++) F.ponta(m, { nome: 'espinho_dorso_' + i, grupo: 'corpo', a: [0, 13.6 - i * 0.3, -1 + i * 3.2], b: [0, 16.4 - i * 0.6, 0.6 + i * 3.2], r0: 1.6, r1: 0.25, n: 2, cor: ng ? NEGRO : CINZA_ESC });
  else for (let i = 0; i < 3; i++) F.pontaC(m, { nome: 'espinho_dorso_' + i, grupo: 'corpo', a: [0, 16.8 - i * 1.4, -1.0 + i * 2.6], b: [0, 19.6 - i * 1.6, 1.0 + i * 2.6], r0: 1.6, r1: 0.25, n: 2, cor: CINZA_ESC });

  // Pescoço e cabeça.
  const ny = 13 + ergue * 2, nz = -13 + ergue;
  F.tubo(m, { nome: 'pescoco', grupo: 'corpo', pts: [[0, 11.6 + ergue, -6.2 + ergue * 0.3, 3.4], [0, (11.6 + ny) / 2 + 0.6 + ergue * 0.3, (-6.2 + nz) / 2, 3.0], [0, ny, nz, 2.8]], cor: ng ? NEGRO : CINZA, esp: 1 });
  const cab = 'cabeca';
  const hy = ny + 0.6, hz = nz - 2.6;
  if (ng) {
    cabecaNegro(m, cab, hy, hz);
  } else {
    // Cabeça angulosa e comprida: crânio cinza, maxilar claro com dentes, focinho/maxila de gelo e um
    // capacete de gelo que se abre na crista marcante (placas largas para trás e um chifre na testa).
    cubo(m, { nome: 'cranio', grupo: cab, de: [-3.2, hy - 2.2, hz - 1.8], ate: [3.2, hy + 2.0, hz + 3.2], cor: CINZA });
    // grande mandíbula: maxilar inferior largo e comprido, com dentes, e placas de gelo descendo pelas bochechas
    cubo(m, { nome: 'mandibula', grupo: cab, de: [-2.6, hy - 3.8, hz - 7.0], ate: [2.6, hy - 1.0, hz - 0.4], cor: CINZA_CLARO,
      faces: { north: { pintar: (p) => { for (let x = 0; x < p.w; x += 2) p.px(x, 0, '#f2f2f2'); } }, east: { pintar: (p) => { for (let x = 0; x < p.w; x += 2) p.px(x, 0, '#f2f2f2'); } }, west: { pintar: (p) => { for (let x = 0; x < p.w; x += 2) p.px(x, 0, '#f2f2f2'); } } } });
    cubo(m, { nome: 'boca', grupo: cab, de: [-2.4, hy - 1.2, hz - 6.8], ate: [2.4, hy - 0.9, hz - 0.8], cor: '#3a2e30', ruido: 0 });
    cubo(m, { nome: 'focinho', grupo: cab, de: [-2.8, hy - 0.9, hz - 7.4], ate: [2.8, hy + 1.4, hz - 0.6], cor: GELO, faces: { north: { cor: GELO_ESC } } });
    F.tuboC(m, { nome: 'focinho_aresta', grupo: cab, pts: [[0, hy + 1.4, hz - 7.2, 1.8], [0, hy + 2.8, hz - 1.6, 2.2]], cor: GELO_BRILHO, esp: 1 });
    for (const s of [1, -1]) F.pontaC(m, { nome: 'bochecha_gelo_' + (s > 0 ? 'dir' : 'esq'), grupo: cab, a: [s * 2.8, hy - 1.0, hz - 3.6], b: [s * 3.4, hy - 5.4, hz - 1.4], r0: 1.0, r1: 0.15, n: 2, cor: GELO, esp: 2.6 });
    cubo(m, { nome: 'capacete', grupo: cab, de: [-3.3, hy + 0.5, hz - 3.0], ate: [3.3, hy + 2.9, hz + 3.6], cor: GELO,
      faces: { east: { pintar: (p) => p.linhaH(0, p.w - 1, p.h - 1, GELO_ESC) }, west: { pintar: (p) => p.linhaH(0, p.w - 1, p.h - 1, GELO_ESC) } } });
    for (const s of [1, -1]) {
      const l = s > 0 ? 'dir' : 'esq';
      cubo(m, { nome: 'marca_' + l, grupo: cab, de: [s * 3.3 - (s > 0 ? 0 : 0.25), hy - 0.4, hz - 3.6], ate: [s * 3.3 + (s > 0 ? 0.25 : 0), hy + 0.5, hz + 1.8], cor: AMARELO, ruido: 0, escala: 4,
        faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { p.ret(Math.round(p.w * 0.3), Math.round(p.h * 0.4), 2, 2, '#1e1e22'); } } } });
      // Crista de gelo: duas placas largas e angulosas por lado, varridas para cima e para trás.
      F.pontaC(m, { nome: 'crista_' + l, grupo: cab, a: [s * 2.6, hy + 2.4, hz - 1.2], b: [s * 4.2, hy + 8.6, hz + 6.6], r0: 1.1, r1: 0.25, n: 3, cor: GELO, esp: 3.4 });
      F.pontaC(m, { nome: 'crista_b_' + l, grupo: cab, a: [s * 2.8, hy + 1.2, hz + 2.0], b: [s * 5.0, hy + 3.4, hz + 9.0], r0: 1.0, r1: 0.2, n: 2, cor: GELO_ESC, esp: 2.6 });
      F.pontaC(m, { nome: 'crista_c_' + l, grupo: cab, a: [s * 3.0, hy - 0.4, hz + 2.4], b: [s * 4.4, hy - 1.6, hz + 7.2], r0: 0.9, r1: 0.2, n: 2, cor: GELO, esp: 2.0 });
    }
    F.pontaC(m, { nome: 'crista_meio', grupo: cab, a: [0, hy + 2.6, hz - 2.4], b: [0, hy + 8.0, hz + 0.4], r0: 1.2, r1: 0.25, n: 3, cor: GELO_BRILHO, esp: 2.6 });
  }

  // Asas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    if (ng && s < 0) { Z.asa(m, g, s, [s * 3.5, 14 + ergue, 1.0], NEGRO, '#4b5057', 0.9); continue; }
    if (ng) { asaGeloNegro(m, g, s, ergue); continue; }
    asaGelo(m, g, s, ergue);
  }

  // Cauda.
  if (ng) {
    F.tubo(m, { nome: 'cauda_base', grupo: 'cauda', pts: [[0, 10.4, 6.6, 3.6], [0, 9.6, 9.0, 3.2]], cor: NEGRO, esp: 1 });
    Z.gerador(m, 'cauda', [0, 9.6, 12.4], 4.0, 2.4, { cor: NEGRO, corClara: '#55595f', brilho: '#8fd4ff' });
    F.ponta(m, { nome: 'cauda_ponta', grupo: 'cauda', a: [0, 9.6, 15.4], b: [0, 8.6, 22.0], r0: 2.4, r1: 0.3, n: 3, cor: NEGRO });
  } else {
    F.tubo(m, { nome: 'cauda', grupo: 'cauda', pts: [[0, 10.6, 6.6, 3.8], [0, 9.6, 10.6, 3.4], [0, 8.2, 14.6, 2.8], [0, 6.8, 18.6, 2.0], [0, 5.6, 22.4, 1.2]], cor: CINZA, esp: 1,
      pintar: (p) => p.linhaH(0, p.w - 1, 0, CINZA_ESC) });
    F.pontaC(m, { nome: 'cauda_ponta', grupo: 'cauda', a: [0, 5.8, 21.6], b: [0, 5.0, 25.6], r0: 1.2, r1: 0.2, n: 2, cor: CINZA_ESC });
    for (let i = 0; i < 4; i++) F.ponta(m, { nome: 'cauda_gelo_' + i, grupo: 'cauda', a: [0, 11.4 - i * 1.3, 8 + i * 3.6], b: [0, 14.4 - i * 1.7, 10 + i * 3.8], r0: 1.4, r1: 0.2, n: 2, cor: i ? GELO_ESC : GELO });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 20, voa: true,
    pernas: [['perna_df', 1], ['perna_et', 1], ['perna_ef', -1], ['perna_dt', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]],
  });
  if (!ng) {
    // Desmaio: deitado de lado; a asa de baixo dobra por cima do corpo e a de cima tomba para o lado,
    // e a raiz fica na altura exata em que o corpo encosta no chão.
    const fnt = m.animacoes.find(a => a.nome === 'faint');
    fnt.canais = fnt.canais.filter(c => !(c.canal === 'rotation' && c.grupo.startsWith('asa_')));
    fnt.canais.push(P.rot('asa_esq', [[0, 0, 0, 0], [0.8, 0, 0, -60], [1.2, 0, 0, -60]]), P.rot('asa_dir', [[0, 0, 0, 0], [0.8, 0, 0, 35], [1.2, 0, 0, 35]]));
    assentarDesmaio(m);
  }
  return m;
}
module.exports = { montar };
