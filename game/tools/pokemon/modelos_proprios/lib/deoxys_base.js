'use strict';
// Base comum das formas de Deoxys (#386) — lote A3 da frente MODELOS-A (08/11/2026). Cada forma
// (deoxys, deoxys_attack, deoxys_speed e, de outra frente, deoxys_defense) monta o esqueleto, o tronco
// (cristal roxo no peito, cintura cinza estreita, quadril), a cabeça básica (rosto com a faixa azul
// vertical e o olho) e as pernas pontudas por aqui, e acrescenta a crista, os braços e os detalhes da
// forma. Nada é só cor: cada forma tem geometria própria na cabeça/braços/pernas.
//
//   const D = require('./lib/deoxys_base');
//   const m = D.criar('deoxys_x', semente);           // grupos: raiz, corpo, cabeca, braco_dir/esq, perna_dir/esq
//   D.tronco(m, { peitoCinza: bool });
//   const cab = D.cabeca(m);                           // devolve { centro, topo, frenteZ } para pendurar a crista
//   D.pernas(m, { cor, corLamina, aletas: bool });
//   D.tentaculo(m, nome, grupo, controles, larguras, cores, o)   // tubo suave por pontos de controle
//   D.animar(m, { bracoEsqDesmaio })                   // animações com desmaio sem peça enterrada/flutuando
const P = require('./proprio');
const F = require('./a3_formas');
const { cubo, grupo, elipsoide } = P;

const COR = {
  LARANJA: '#ff9c66', LARANJA_CL: '#ffb688', LARANJA_ESC: '#e07a4a',
  AZUL: '#4fb6c8', AZUL_CL: '#7fd6e2', AZUL_ESC: '#2e8a9c',
  CINZA: '#6a6862', CINZA_CL: '#8a8880', CINZA_ESC: '#4a4844',
  ROXO: '#6a3e8a', ROXO_CL: '#a07ac0', PRETO: '#1a1a20', BRANCO: '#f4f4f4',
};

function criar(nome, semente) {
  const m = P.criar(nome, { semente });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 15, 0], 'raiz');
  grupo(m, 'cabeca', [0, 25, 0], 'corpo');
  grupo(m, 'braco_dir', [3.2, 22.6, 0], 'corpo');
  grupo(m, 'braco_esq', [-3.2, 22.6, 0], 'corpo');
  grupo(m, 'perna_dir', [1.8, 15, 0], 'corpo');
  grupo(m, 'perna_esq', [-1.8, 15, 0], 'corpo');
  return m;
}

// Tronco: peito com o cristal roxo num aro cinza, cintura cinza estreita com anéis, quadril.
function tronco(m, o = {}) {
  const peitoCor = o.peitoCinza ? COR.CINZA : COR.LARANJA;
  const peito = elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 21.4, 0], raios: [3.4, 3.0, 2.2], passo: 0.7, cor: peitoCor, cor_topo: o.peitoCinza ? COR.CINZA_CL : COR.LARANJA_CL,
    mundo: o.peitoCinza ? (x, y) => (Math.abs(x) > 2.6 || y > 23.6 ? COR.LARANJA : null) : null });
  // ombros arredondados
  for (const s of [1, -1]) elipsoide(m, { nome: s > 0 ? 'ombro_dir' : 'ombro_esq', grupo: 'corpo', centro: [s * 3.0, 22.6, 0], raios: [1.3, 1.2, 1.3], camadas: 3, cor: COR.LARANJA, cor_topo: COR.LARANJA_CL });
  const zf = P.frente(peito, 0, 21.4);
  cubo(m, { nome: 'cristal', grupo: 'corpo', de: [-1.5, 20.0, zf - 0.5], ate: [1.5, 23.0, zf + 1.0], cor: COR.CINZA_CL, semBorda: true, ruido: 0, escala: 8,
    faces: { north: { pintar: (p) => {
      P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, COR.CINZA_ESC);
      P.elipse(p, p.w / 2, p.h / 2, p.w * 0.36, p.h * 0.36, COR.ROXO);
      P.elipse(p, p.w * 0.42, p.h * 0.4, p.w * 0.12, p.h * 0.12, COR.ROXO_CL);
    } } } });
  // pescoço fino
  cubo(m, { nome: 'pescoco', grupo: 'corpo', de: [-0.7, 23.6, -0.6], ate: [0.7, 25.6, 0.6], cor: o.peitoCinza ? COR.CINZA : COR.LARANJA_ESC });
  // cintura cinza com anéis
  for (let i = 0; i < 3; i++) {
    const w = 1.1 + (i === 1 ? -0.15 : 0.1);
    cubo(m, { nome: 'cintura_' + i, grupo: 'corpo', de: [-w, 16.2 + i * 0.8, -w * 0.9], ate: [w, 17.0 + i * 0.8, w * 0.9], cor: i % 2 ? COR.CINZA_ESC : COR.CINZA });
  }
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 15.2, 0], raios: [2.6, 1.4, 2.0], camadas: 3, cor: o.quadrilCor || COR.LARANJA, cor_topo: o.quadrilCor || COR.LARANJA_CL });
  return peito;
}

// Cabeça básica: bloco estreito arredondado, rosto com a faixa azul vertical e o olho escuro.
function cabeca(m, o = {}) {
  const C = 'cabeca';
  const cor = o.cor || COR.LARANJA;
  cubo(m, { nome: 'cab', grupo: C, de: [-1.9, 25.4, -1.6], ate: [1.9, 30.2, 1.6], cor, faces: { up: { cor: COR.LARANJA_CL } } });
  cubo(m, { nome: 'cab_topo', grupo: C, de: [-1.4, 30.2, -1.2], ate: [1.4, 31.2, 1.2], cor });
  cubo(m, { nome: 'queixo', grupo: C, de: [-1.2, 24.8, -1.3], ate: [1.2, 25.4, 1.0], cor: COR.LARANJA_ESC });
  cubo(m, { nome: 'rosto', grupo: C, de: [-1.9, 25.4, -1.9], ate: [1.9, 30.8, -1.55], cor, semBorda: true, ruido: 0, escala: 8,
    faces: { north: { pintar: (p) => {
      // faixa azul em losango alongado no meio do rosto, com o olho escuro à direita da faixa
      for (let y = 0; y < p.h; y++) {
        const t = y / (p.h - 1);
        const meia = p.w * (0.12 + 0.16 * Math.sin(Math.PI * Math.min(1, t * 1.15)));
        for (let x = 0; x < p.w; x++) if (Math.abs(x + 0.5 - p.w / 2) < meia) p.px(x, y, t < 0.08 ? COR.AZUL_CL : COR.AZUL);
      }
      for (const fx of [0.22, 0.78]) {
        P.elipse(p, p.w * fx, p.h * 0.58, p.w * 0.13, p.h * 0.09, COR.BRANCO);
        P.elipse(p, p.w * fx, p.h * 0.6, p.w * 0.08, p.h * 0.07, COR.PRETO);
      }
      P.linha(p, p.w * 0.08, p.h * 0.48, p.w * 0.34, p.h * 0.5, COR.LARANJA_ESC);
      P.linha(p, p.w * 0.92, p.h * 0.48, p.w * 0.66, p.h * 0.5, COR.LARANJA_ESC);
    } } } });
  return { topo: 31.2, frenteZ: -1.9 };
}

// Pernas compridas afinando até a ponta no chão; aleta pontuda subindo do lado de fora do quadril e
// fenda azul na canela. o.cor (laranja/cinza), o.aletaCor, o.lamina (lâmina azul na canela, forma Ataque).
function pernas(m, o = {}) {
  const cor = o.cor || COR.LARANJA;
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    F.tubo(m, { nome: g, grupo: g, esp: 0.85, pts: [[s * 1.6, 15.4, 0, 3.0], [s * 3.0, 11.0, 0.2, 2.8], [s * 4.4, 6.0, 0.4, 2.0], [s * 5.4, 2.2, 0.5, 1.0], [s * 5.8, 0.15, 0.5, 0.3]],
      cor: (i) => (i === 0 && o.coxa ? o.coxa : cor) });
    // aleta subindo ao lado do quadril
    F.ponta(m, { nome: g + '_aleta', grupo: g, a: [s * 2.4, 14.0, 0.1], b: [s * 3.6, 19.2, 0.1], r0: 2.0, r1: 0.3, n: 2, esp: 0.8, cor: o.aletaCor || cor });
    // fenda azul na canela (lado de fora, frente)
    cubo(m, { nome: g + '_fenda', grupo: g, de: [s * 3.9 - 0.45, 6.4, -1.1], ate: [s * 3.9 + 0.45, 10.4, -0.6], cor: COR.AZUL, rot: [0, 0, s * 17], origem: [s * 3.9, 8.4, -0.85] });
    if (o.lamina) F.tubo(m, { nome: g + '_lamina', grupo: g, esp: 0.45, pts: [[s * 3.8, 9.6, -0.4, 3.6], [s * 6.2, 7.0, -0.6, 2.6], [s * 8.8, 4.6, -0.8, 0.5]], cor: (i) => (i === 0 ? COR.AZUL : COR.AZUL_CL) });
  }
}

// Interpolação Catmull-Rom entre pontos de controle → lista de pontos [x, y, z].
function suave(ctrl, n) {
  const out = [];
  const c = [ctrl[0], ...ctrl, ctrl[ctrl.length - 1]];
  for (let i = 1; i < c.length - 2; i++) {
    for (let k = 0; k < n; k++) {
      const t = k / n, t2 = t * t, t3 = t2 * t;
      out.push([0, 1, 2].map(e => 0.5 * ((2 * c[i][e]) + (-c[i - 1][e] + c[i + 1][e]) * t + (2 * c[i - 1][e] - 5 * c[i][e] + 4 * c[i + 1][e] - c[i + 2][e]) * t2 + (-c[i - 1][e] + 3 * c[i][e] - 3 * c[i + 1][e] + c[i + 2][e]) * t3)));
    }
  }
  out.push(ctrl[ctrl.length - 1].slice(0, 3));
  return out;
}
// Tentáculo: tubo suave pelos controles; larguras [inicio, fim]; cores (string ou função i/n);
// o.torcao = { raio, voltas, fase } desloca o tubo em hélice em volta do caminho (braços trançados).
function tentaculo(m, nome, g, ctrl, larg, cor, o = {}) {
  let pts = suave(ctrl, o.n || 3);
  if (o.torcao) {
    const { raio, voltas, fase } = o.torcao;
    pts = pts.map((p, i) => {
      const a = pts[Math.max(0, i - 1)], b = pts[Math.min(pts.length - 1, i + 1)];
      let T = [b[0] - a[0], b[1] - a[1], b[2] - a[2]]; const lt = Math.hypot(...T) || 1; T = T.map(v => v / lt);
      let N = [T[1] * 1 - T[2] * 0, T[2] * 0 - T[0] * 1, 0]; const ln = Math.hypot(...N) || 1; N = N.map(v => v / ln);
      const B = [T[1] * N[2] - T[2] * N[1], T[2] * N[0] - T[0] * N[2], T[0] * N[1] - T[1] * N[0]];
      const th = fase + i / (pts.length - 1) * voltas * Math.PI * 2;
      const r = raio * Math.min(1, i / 2);
      return [0, 1, 2].map(e => p[e] + r * (Math.cos(th) * N[e] + Math.sin(th) * B[e]));
    });
  }
  const n = pts.length;
  const ptsW = pts.map((p, i) => [...p, larg[0] + (larg[1] - larg[0]) * i / (n - 1)]);
  return F.tubo(m, { nome, grupo: g, esp: 1, pts: ptsW, cor: typeof cor === 'function' ? (i) => cor(i, n - 1) : cor, sobra: o.sobra });
}

// Animações: os braços longos do lado esquerdo giram para o lado (horizontal) no desmaio e o corpo baixa
// até a perna/quadril encostar no chão (o gerador ergue a raiz pela ponta mais distante em −X).
function animar(m, o = {}) {
  const cx = P.caixa(m);
  const ergue = Math.max(0, -cx.min[0]) * 0.9;
  let minCorpo = 0;
  for (const c of m.cubos) if (!/^braco_esq/.test(c.grupo)) minCorpo = Math.min(minCorpo, c.from[0], c.to[0]);
  const desce = Math.max(0, ergue + minCorpo * 0.98);
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 16,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
    extras: { faint: [
      P.rot('braco_esq', [[0, 0, 0, 0], [0.8, 0, 0, o.bracoEsqDesmaio != null ? o.bracoEsqDesmaio : -140], [1.2, 0, 0, o.bracoEsqDesmaio != null ? o.bracoEsqDesmaio : -140]]),
      P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]]),
    ] },
  });
}

module.exports = { COR, criar, tronco, cabeca, pernas, suave, tentaculo, animar };
