'use strict';
// Terapagos (#1024) Forma Terastal — geometria própria (paleta derivada de terapagos.js, sem editá-lo).
// Tartaruga achatada quase toda coberta por um CASCO-DOMO de cristal enorme: facetas poligonais anil/roxo
// translúcidas separadas por nervuras verde-menta claras, cada faceta com o símbolo de um tipo em cor viva
// (raio amarelo, folha verde, chama rosa, anel, gota…), uma gema branca facetada no topo; franja de pelo
// cristalino verde-menta → amarelo-claro em espinhos em volta da borda do casco e da cabeça; três grandes
// plumas em chama que sobem para trás; cabecinha anil pequena embutida na juba de pelo, na frente, olho enorme ciano de brilho em
// estrela com contorno rosa e marca de cristal em zigue-zague na testa; patinhas anil curtas com garras
// em zigue-zague claras. Referência: arte oficial e render HOME (refs/terapagos_terastal*.png, só olhadas).
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const A4 = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const ANIL = '#33318c';
const ANIL_ESC = '#22206a';
const FACETA = '#4a48b8';
const FACETA_CL = '#6c6ad8';
const NERVURA = '#c8f4dc';
const CIANO = '#8ae8ff';
const MENTA = '#7ce8c8';
const MENTA_CL = '#b8f6dc';
const AMARELO_CL = '#eef6b4';
const AZUL_PLUMA = '#4aaaf2';
const AZUL_PLUMA_CL = '#94d6fa';
const JUBA = '#a8dcff';
const JUBA_CL = '#dcf2ff';
const PONTA_CL = '#f2f8d2';
const AZUL_OLHO = '#56c8f0';
const ROSA = '#e85a8c';
const BRANCO = '#ffffff';
const ESCURO = { '#3c3aa8': '#2a2878', '#5250c4': '#3a3890', '#6a5ad0': '#4a3e98', '#b8c8f8': '#8090c8' };
const SIMBOLOS = ['#f6e04a', '#7ad04a', '#f26a8a', '#f0a040', '#b07ae8', '#5ad0f0', '#e8e8f0', '#f08ac0', '#8ae0a0', '#6a9af0'];

// Sementes das facetas (direções unitárias no domo): topo, anel do meio (6), anel de baixo (10).
const SEM = [[0, 1, 0]];
for (let i = 0; i < 6; i++) { const a = (i * 60 + 30) * Math.PI / 180; SEM.push([Math.sin(a) * 0.72, 0.69, -Math.cos(a) * 0.72]); }
for (let i = 0; i < 10; i++) { const a = i * 36 * Math.PI / 180; SEM.push([Math.sin(a) * 0.97, 0.22, -Math.cos(a) * 0.97]); }

function montar() {
  const m = P.criar('terapagos_terastal', { semente: 1025 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 4, 0], 'raiz');
  grupo(m, 'cabeca', [0, 3.6, -8.6], 'corpo');
  grupo(m, 'cauda', [0, 9, 7], 'corpo');
  for (const [n, x, z] of [['pata_de_dir', 5.4, -4.6], ['pata_de_esq', -5.4, -4.6], ['pata_tr_dir', 5.4, 6.0], ['pata_tr_esq', -5.4, 6.0]]) grupo(m, n, [x, 2.4, z], 'corpo');

  // Corpo anil achatado embaixo do casco.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 2.6, 1], raios: [7.2, 1.4, 9.0], passo: 0.7, cor: ANIL_ESC, cor_topo: ANIL });

  // Casco-domo de cristal: facetas (Voronoi nas direções) com nervuras claras e símbolos de tipo.
  const CC = [0, 3.4, 1], R = [9.6, 8.8, 11.2];
  elipsoide(m, { nome: 'casco', grupo: 'corpo', centro: CC, raios: R, chao: 3.4, passo: 0.36, cor: FACETA, escala: 2,
    mundo: (x, y, z, face) => {
      const c = facetaCor(x, y, z);
      void face; return c;
    } });
  function facetaCor(x, y, z) {
    {
      const v = [(x - CC[0]) / R[0], (y - CC[1]) / R[1], (z - CC[2]) / R[2]];
      const n = Math.hypot(...v) || 1;
      const d = SEM.map((s) => Math.acos(Math.max(-1, Math.min(1, (s[0] * v[0] + s[1] * v[1] + s[2] * v[2]) / (n * Math.hypot(...s))))));
      let i1 = 0; for (let i = 1; i < d.length; i++) if (d[i] < d[i1]) i1 = i;
      let i2 = i1 ? 0 : 1; for (let i = 0; i < d.length; i++) if (i !== i1 && d[i] < d[i2]) i2 = i;
      if (d[i2] - d[i1] < 0.045) return '#d0f6ff';
      if (d[i2] - d[i1] < 0.08) return CIANO;
      if (i1 > 0 && d[i1] < 0.26) return SIMBOLOS[i1 % SIMBOLOS.length];
      const claro = d[i1] < 0.3 ? 0.35 : (d[i1] < 0.45 ? 0.18 : 0);
      const base = i1 === 0 ? '#6a6ae0' : ['#5656c4', '#6462d6', '#7460cc'][i1 % 3];
      return claro ? P.mistura(base, '#c8d0ff', claro) : base;
    }
  }
  // borda menta do casco e gema branca facetada no topo
  for (let k = 0; k < 12; k++) {
    const a = k * 30 * Math.PI / 180, x = Math.sin(a) * 9.6, z = 1 - Math.cos(a) * 11.2;
    cubo(m, { nome: 'casco_borda_' + k, grupo: 'corpo', de: [x - 2.8, 3.0, z - 0.7], ate: [x + 2.8, 4.0, z + 0.7], cor: CIANO, rot: [0, -k * 30, 0], origem: [x, 3.5, z] });
  }
  // gema branca facetada no topo (anel de cristal translúcido)
  cubo(m, { nome: 'gema', grupo: 'corpo', de: [-2.4, 11.6, -1.4], ate: [2.4, 12.6, 3.4], cor: '#eaf6ff', rot: [0, 45, 0], origem: [0, 12.1, 1], faces: { up: { pintar: (p) => { p.preencher('#eaf6ff'); P.losango(p, p.w / 2, p.h / 2, p.w * 0.32, p.h * 0.32, '#9fd8f4'); } } } });
  cubo(m, { nome: 'gema_topo', grupo: 'corpo', de: [-1.2, 12.5, -0.2], ate: [1.2, 13.1, 2.2], cor: '#ffffff', rot: [0, 45, 0], origem: [0, 12.6, 1] });

  // Franja de pelo cristalino em espinhos em volta da borda (menos na frente, onde sai a cabeça).
  for (let k = 0; k < 18; k++) {
    const ang = k * 20;
    if (ang > 340 || ang < 20) continue;
    const a = ang * Math.PI / 180, sx = Math.sin(a), sz = -Math.cos(a);
    const L = k % 3 === 0 ? 1.25 : (k % 3 === 1 ? 0.85 : 1.0);
    const b = [sx * 9.0, 3.6, 1 + sz * 10.8], f = [sx * (9.0 + 4.2 * L), 2.4 + (k % 2) * 1.4, 1 + sz * (10.8 + 4.4 * L)];
    A.ponta(m, { nome: 'franja_' + k, grupo: 'corpo', a: b, b: f, curva: [0, 1.4 * L, 0], r0: 3.6, r1: 0.5, n: 3, esp: 0.7, cor: (i) => [JUBA, JUBA_CL, k % 2 ? PONTA_CL : JUBA_CL][Math.min(i, 2)] });
  }

  // Três plumas em CHAMA: lâminas largas e finas num plano vertical, saindo da traseira do casco para trás e
  // para cima, com bordas onduladas e a ponta partida em três línguas que se curvam para cima
  // (verde-água na base → menta-claro → amarelo-claro nas pontas).
  // Chama = união de três línguas curvas (linha central que sobe e ondula, largura que afina até a ponta).
  const LINGUAS = [[0.6, 13.5, 2.6, 0], [2.8, 10.5, 1.9, 1.7], [-0.8, 8.5, 1.5, 3.1]];
  const chama = (u, v) => {
    if (u < 0) return false;
    for (const [c, L, W, fase] of LINGUAS) {
      if (u > L) continue;
      const t = u / L, vc = c + 0.22 * u + 0.028 * u * u + 0.8 * Math.sin(u * 0.75 + fase) * t;
      if (Math.abs(v - vc) < W * (1 - t * t) * (u < 1.5 ? 1.2 : 1) + 0.2) return true;
    }
    return false;
  };
  const corChama = (x) => (x < 4.5 ? AZUL_PLUMA : (x < 9 ? AZUL_PLUMA_CL : PONTA_CL));
  [[-3.0, -90 - 52, 0.9, 7.2], [0, -90, 1.15, 8.6], [3.0, -90 + 52, 0.9, 7.2]].forEach(([x0, ry, f, y0], i) => {
    A4.placa(m, { nome: 'pluma_' + i, grupo: 'cauda', base: [x0, y0, 7.6], rot: [0, ry, 0], s: 1, esp: 2.0, h: 0.5, passo: 0.18,
      ext: [0, 14 * f, -3.5, 10 * f], cor: MENTA, escala: 2, dentro: (u, v) => chama(u / f, v / f), cores: (x) => corChama(x / f) });
  });

  // Cabeça anil na frente com o olhão ciano e marca de cristal em zigue-zague.
  const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 3.9, -10.4], raios: [3.0, 2.7, 2.6], passo: 0.6, cor: ANIL_ESC, cor_topo: ANIL, escala: 4 });
  const zf = P.frente(cab, 0, 4.0);
  for (const s of [1, -1]) cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [s * 1.3 - 1.25, 2.7, P.frente(cab, s * 1.3, 4.1) - 0.3], ate: [s * 1.3 + 1.25, 5.5, P.frente(cab, s * 1.3, 4.1) + 0.9], cor: ANIL, escala: 8, semBorda: true, ruido: 0,
    rot: [0, -s * 24, 0], origem: [s * 1.3, 4.1, P.frente(cab, s * 1.3, 4.1)], faces: { north: { pintar: (p) => {
      P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, BRANCO);
      P.elipse(p, p.w / 2, p.h / 2, p.w * 0.44, p.h * 0.44, '#14143a');
      P.elipse(p, p.w / 2, p.h / 2, p.w * 0.38, p.h * 0.38, '#14143a');
      P.elipse(p, p.w / 2, p.h * 0.53, p.w * 0.33, p.h * 0.33, AZUL_OLHO);
      P.elipse(p, p.w / 2, p.h * 0.62, p.w * 0.2, p.h * 0.14, '#a8ecff');
      P.losango(p, p.w / 2, p.h * 0.52, p.w * 0.07, p.w * 0.22, BRANCO); P.losango(p, p.w / 2, p.h * 0.52, p.w * 0.22, p.w * 0.07, BRANCO);
    } } } });
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-0.6, 2.4, zf + 0.2], ate: [0.6, 2.9, zf + 1.0], cor: ROSA });
  A.tubo(m, { nome: 'raio_testa', grupo: 'cabeca', esp: 0.6, cor: MENTA_CL, pts: [[-1.0, 5.6, -11.2, 0.8], [-0.2, 6.3, -11.0, 0.7], [0.2, 5.7, -10.6, 0.7], [1.0, 6.4, -10.2, 0.6]] });
  // juba de pelo cristalino em volta do rosto: línguas de chama planas e onduladas, de tamanhos variados,
  // abrindo para os lados/baixo e curvando para trás (menta → amarelo-claro na ponta).
  for (let k = 0; k < 11; k++) {
    const ang = -125 + k * 25, L = [6.8, 8.6, 5.8, 8.0, 6.4][k % 5] * (Math.abs(ang) > 95 ? 0.8 : 1), W = 1.7;
    const lingua = (x, y) => { if (x < 1.6 || x > L) return false; const t = (x - 1.6) / (L - 1.6); const c = 0.7 * Math.sin(x * 1.5 + k) * t; return Math.abs(y - c) < W * (1 - t) + 0.15; };
    A4.placa(m, { nome: 'juba_' + k, grupo: 'cabeca', base: [0, 3.8, -10.0], rot: [-32, 28 * Math.sin(ang * Math.PI / 180), 90 - ang], s: 1, esp: 1.0, h: 0.35, passo: 0.25,
      ext: [1.4, L, -2.2, 2.2], cor: MENTA, escala: 2, dentro: lingua, cores: (x) => (x < L * 0.5 ? JUBA : (x < L * 0.8 ? JUBA_CL : PONTA_CL)) });
  }

  // Patinhas anil curtas com garras em zigue-zague claras.
  const pata = (g, x, z) => {
    cubo(m, { nome: g + '_perna', grupo: g, de: [x - 1.4, 0, z - 1.4], ate: [x + 1.4, 2.8, z + 1.4], cor: ANIL_ESC, escala: 5,
      faces: Object.fromEntries(['north', 'east', 'west', 'south'].map((f) => [f, { pintar: (p) => {
        for (let u = 0; u < p.w; u++) p.ret(u, Math.round(p.h * 0.55 + ((u % 4) < 2 ? 0 : 2)), 1, 1, MENTA_CL);
      } }])) });
  };
  pata('pata_de_dir', 5.4, -4.6); pata('pata_de_esq', -5.4, -4.6); pata('pata_tr_dir', 5.4, 6.0); pata('pata_tr_esq', -5.4, 6.0);

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 20,
    pernas: [['pata_de_dir', 1], ['pata_de_esq', -1], ['pata_tr_dir', -1], ['pata_tr_esq', 1]],
  });
  // Dano próprio: o padrão inclina 14° em volta da barriga e a franja da frente/de trás afunda no chão.
  // Aqui recua deslizando, sobe um pouco e inclina só 4°; a cabeça recolhe.
  m.animacoes = m.animacoes.filter((a) => a.nome !== 'recoil');
  P.animacao(m, 'recoil', 0.5, false, [
    P.pos('raiz', [[0, 0, 0, 0], [0.1, 0, 0.9, 1.6], [0.5, 0, 0, 0]]),
    P.rot('corpo', [[0, 0, 0, 0], [0.1, 4, 0, 0], [0.5, 0, 0, 0]]),
    P.rot('cabeca', [[0, 0, 0, 0], [0.1, 10, 0, 0], [0.5, 0, 0, 0]]),
    P.pos('cabeca', [[0, 0, 0, 0], [0.1, 0, 0, 0.8], [0.5, 0, 0, 0]]),
  ]);
  // Desmaio próprio: o padrão tomba de lado e deixa o domo em pé sobre a borda. Aqui o casco continua
  // apoiado, inclina ~12° para a frente (sobe a raiz o que a franja da frente desceria) e a cabeça baixa até
  // encostar no chão; a cauda cai um pouco.
  m.animacoes = m.animacoes.filter((a) => a.nome !== 'faint');
  P.animacao(m, 'faint', 1.2, false, [
    P.rot('corpo', [[0, 0, 0, 0], [0.25, 4, 0, 0], [0.8, -12, 0, 0], [1.2, -12, 0, 0]]),
    P.pos('raiz', [[0, 0, 0, 0], [0.8, 0, 1.4, 0], [1.2, 0, 1.4, 0]]),
    P.rot('cabeca', [[0, 0, 0, 0], [0.8, -14, 0, 0], [1.2, -14, 0, 0]]),
    P.pos('cabeca', [[0, 0, 0, 0], [0.8, 0, -0.7, 0], [1.2, 0, -0.7, 0]]),
    P.rot('cauda', [[0, 0, 0, 0], [0.8, -10, 0, 0], [1.2, -10, 0, 0]]),
  ]);
  return m;
}
module.exports = { montar };
