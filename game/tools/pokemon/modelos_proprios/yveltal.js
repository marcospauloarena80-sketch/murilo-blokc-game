'use strict';
// Yveltal (#717) — ave-dragão em forma de "Y": corpo cinza-negro, pescoço vermelho com faixas negras
// subindo até a cabeça negra de bico em gancho, crista de chifres negros para trás e um penacho cinza
// esfumaçado no alto; asas enormes vermelhas, abertas para cima e para fora, com nervuras negras e a ponta
// de cinco penas negras em garra; cauda de penas negras em leque para baixo; pernas curtas vermelhas
// com garras cinza. Voa. Referência: arte oficial #717 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const VERMELHO = '#e8483c';
const VERMELHO_CLARO = '#f27a6a';
const NEGRO = '#2c2a30';
const NEGRO_CLARO = '#46424e';
const CINZA = '#8a8792';
const GARRA = '#a6a3ab';
const AZUL = '#58c8f0';

function veias(p) {
  for (let i = 0; i < 2; i++) { const y = Math.round(p.h * (0.35 + i * 0.3)); for (let x = 0; x < p.w; x += 1) if ((x >> 2) % 3) p.px(x, y + Math.round(Math.sin(x * 0.5 + i * 2) * 1.5), '#5a1a1c'); }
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

function montar() {
  const m = P.criar('yveltal', { semente: 717 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27, -2], 'corpo');
  grupo(m, 'asa_dir', [2.6, 21, 0.8], 'corpo');
  grupo(m, 'asa_esq', [-2.6, 21, 0.8], 'corpo');
  grupo(m, 'cauda', [0, 12, 1.4], 'corpo');
  grupo(m, 'perna_dir', [1.6, 12, -0.6], 'corpo');
  grupo(m, 'perna_esq', [-1.6, 12, -0.6], 'corpo');

  // Tronco cinza-negro com peito vermelho em faixa (fundo, não é placa).
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 17, 1.0], raios: [3.4, 5.6, 3.6], passo: 0.9, cor: NEGRO, cor_topo: NEGRO_CLARO,
    mundo: (x, y, z, face) => (face === 'north' && Math.abs(x) < 1.4 && y > 12.6 ? VERMELHO : null) });
  // dorso: crista de penas negras descendo pelas costas (dá volume de lado)
  for (let i = 0; i < 3; i++) F.pontaC(m, { nome: 'dorso_pena_' + i, grupo: 'corpo', a: [0, 20.5 - i * 2.6, 3.4], b: [0, 18.4 - i * 2.8, 7.4 - i * 0.4], r0: 2.4 - i * 0.4, r1: 0.3, n: 2, cor: i % 2 ? NEGRO_CLARO : NEGRO, esp: 0.7 });
  // Pescoço vermelho com faixas negras, em S para a frente.
  F.tuboC(m, { nome: 'pescoco', grupo: 'corpo', pts: [[0, 20.6, 0.2, 2.8], [0, 23.2, -1.6, 2.4], [0, 25.6, -2.0, 2.2], [0, 27.6, -2.8, 2.0]], cor: (i) => (i === 1 ? NEGRO : VERMELHO), esp: 1 });

  // Cabeça negra, bico em gancho comprido, olho azul, chifres para trás e penacho cinza.
  const cab = 'cabeca';
  cubo(m, { nome: 'cranio', grupo: cab, de: [-1.7, 27.0, -4.8], ate: [1.7, 29.8, -0.8], cor: NEGRO,
    faces: { east: { pintar: (p) => { p.ret(1, Math.round(p.h * 0.4), 3, 1, AZUL); p.linhaH(0, p.w - 1, p.h - 1, VERMELHO); } },
      west: { pintar: (p) => { p.ret(p.w - 4, Math.round(p.h * 0.4), 3, 1, AZUL); p.linhaH(0, p.w - 1, p.h - 1, VERMELHO); } } } });
  F.pontaC(m, { nome: 'bico', grupo: cab, a: [0, 28.4, -4.4], b: [0, 26.0, -9.4], r0: 2.2, r1: 0.4, n: 4, cor: NEGRO, curva: [0, -1.6, 0.6] });
  F.pontaC(m, { nome: 'bico_gancho', grupo: cab, a: [0, 26.4, -9.0], b: [0, 24.8, -8.4], r0: 0.7, r1: 0.2, n: 1, cor: NEGRO_CLARO });
  cubo(m, { nome: 'garganta', grupo: cab, de: [-1.3, 26.0, -4.6], ate: [1.3, 27.2, -1.4], cor: VERMELHO });
  [[2.0, 31.6, 3.4, 0], [-2.0, 31.6, 3.4, 1], [1.0, 29.6, 5.2, 2], [-1.0, 29.6, 5.2, 3]].forEach(([x, y, z, i]) =>
    F.pontaC(m, { nome: 'chifre_' + i, grupo: cab, a: [x * 0.6, 29.0, -2.4], b: [x, y, z], r0: 1.2, r1: 0.2, n: 2, cor: NEGRO, curva: [0, 0.8, 0] }));
  F.pontaC(m, { nome: 'penacho', grupo: cab, a: [0, 29.4, -1.6], b: [0.6, 34.6, 2.4], r0: 2.4, r1: 0.6, n: 3, cor: CINZA, esp: 0.8, curva: [0, 0.6, 1.4] });

  // Asas vermelhas, abertas em Y e varridas para trás (curvam em arco, com espessura), nervuras negras,
  // borda de trás negra e cinco penas negras em garra na ponta.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    const pts = [[s * 2.4, 20.8, 0.8, 3.8], [s * 6.6, 23.6, 2.0, 5.0], [s * 10.8, 26.4, 3.8, 6.0], [s * 14.4, 28.6, 5.8, 6.2], [s * 16.2, 29.6, 7.2, 5.0]];
    F.tuboC(m, { nome: 'asa_' + g, grupo: g, pts, cor: (i) => (i ? VERMELHO : VERMELHO_CLARO), esp: 0.3, escala: 2, pintar: veias });
    // osso do braço da asa (borda da frente, grosso) e borda de trás negra
    F.tuboC(m, { nome: 'asa_osso_' + g, grupo: g, pts: [[s * 2.6, 22.0, 0.4, 1.6], [s * 6.8, 25.8, 1.4, 1.6], [s * 11.0, 29.0, 3.2, 1.4], [s * 14.8, 31.0, 5.2, 1.2]], cor: VERMELHO_CLARO, esp: 1.2 });
    F.tuboC(m, { nome: 'asa_borda_' + g, grupo: g, pts: [[s * 4.2, 19.4, 2.0, 1.1], [s * 9.6, 22.4, 3.8, 1.1], [s * 14.2, 25.6, 6.2, 1.0]], cor: NEGRO, esp: 1.0 });
    // penas-garra
    for (let k = 0; k < 5; k++) {
      const ang = (-34 + k * 22) * Math.PI / 180;
      const base = [s * 16.4, 27.0 + k * 1.1, 6.6 + k * 0.3];
      F.pontaC(m, { nome: `pena_${g}_${k}`, grupo: g, a: base, b: [base[0] + s * 6.4 * Math.cos(ang), base[1] + 6.4 * Math.sin(ang), base[2] + 1.6 - k * 0.6], r0: 2.0, r1: 0.4, n: 3, cor: k % 2 ? NEGRO_CLARO : NEGRO, esp: 0.5,
        curva: [0, -1.2, -1.2] });
    }
  }

  // Cauda: duas "asas" inferiores vermelhas (a base do Y), varridas para trás, com penas negras em garra.
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    F.tuboC(m, { nome: 'cauda_asa_' + l, grupo: 'cauda', pts: [[s * 0.8, 12.8, 1.8, 3.2], [s * 3.6, 9.6, 2.8, 4.0], [s * 6.4, 6.4, 4.0, 4.4], [s * 7.4, 5.4, 4.6, 3.6]], cor: VERMELHO, esp: 0.32, pintar: veias });
    F.tuboC(m, { nome: 'cauda_borda_' + l, grupo: 'cauda', pts: [[s * 1.6, 13.4, 2.6, 1.0], [s * 6.0, 8.6, 4.4, 1.0]], cor: NEGRO, esp: 1 });
    for (let k = 0; k < 4; k++) {
      const ang = (-150 + k * 22) * Math.PI / 180, base = [s * 7.0, 5.8 - k * 0.3, 4.4];
      F.pontaC(m, { nome: `cauda_pena_${l}_${k}`, grupo: 'cauda', a: base, b: [base[0] - s * 5.2 * Math.cos(ang), Math.max(0.6, base[1] + 5.2 * Math.sin(ang)), 5.2 - k * 0.5], r0: 1.8, r1: 0.4, n: 2,
        cor: k % 2 ? NEGRO_CLARO : NEGRO, esp: 0.5 });
    }
    // pena central da cauda para trás (dá profundidade de lado)
  }
  F.pontaC(m, { nome: 'cauda_meio', grupo: 'cauda', a: [0, 12.4, 3.0], b: [0, 6.6, 8.4], r0: 2.0, r1: 0.4, n: 3, cor: NEGRO, esp: 0.6, curva: [0, 0, 1.2] });

  // Pernas curtas vermelhas recolhidas com garras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    F.tubo(m, { nome: 'perna_' + g, grupo: g, pts: [[s * 1.6, 12.6, -0.6, 1.4], [s * 2.0, 10.4, -2.0, 1.1], [s * 2.0, 9.4, -2.8, 1.0]], cor: VERMELHO, esp: 1 });
    for (let k = -1; k <= 1; k++) F.ponta(m, { nome: `garra_${g}_${k + 1}`, grupo: g, a: [s * 2.0 + k * 0.6, 9.2, -3.0], b: [s * 2.0 + k * 0.9, 8.0, -3.6], r0: 0.5, r1: 0.12, n: 1, cor: GARRA });
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'flutuar', voa: true,
    asas: [['asa_dir', 1], ['asa_esq', -1]], pernas: [['perna_dir', 1], ['perna_esq', -1]] });
  // Desmaio: tomba de lado e as asas giram para trás até ficarem deitadas no plano do chão (a de baixo no
  // chão, a de cima por cima do corpo); a cauda faz o mesmo. A raiz fica na altura exata do contato.
  const fnt = m.animacoes.find(a => a.nome === 'faint');
  fnt.canais = fnt.canais.filter(c => !(c.canal === 'rotation' && (c.grupo.startsWith('asa_') || c.grupo === 'cauda')));
  fnt.canais.push(P.rot('asa_esq', [[0, 0, 0, 0], [0.8, 0, 90, 0], [1.2, 0, 90, 0]]), P.rot('asa_dir', [[0, 0, 0, 0], [0.8, 0, -80, 0], [1.2, 0, -80, 0]]),
    P.rot('cauda', [[0, 0, 0, 0], [0.8, 0, 90, 0], [1.2, 0, 90, 0]]));
  assentarDesmaio(m);
  return m;
}
module.exports = { montar };
