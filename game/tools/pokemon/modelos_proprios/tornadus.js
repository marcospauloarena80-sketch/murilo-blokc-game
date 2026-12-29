'use strict';
// Tornadus, Forma Encarnada (#641) — gênio do vento montado numa nuvem: tronco verde musculoso em "V"
// (ombros largos, cintura fina saindo de uma nuvem cinza-clara que escorre num rastro), braços cruzados
// diante do peito, pintas roxas espalhadas pelo corpo e braços; cabeça verde com sobrancelhas e bigode
// brancos em "X", olhos laranja, boca aberta de presas; dois chifrinhos roxos; cabeleira de nuvem branca
// encaracolada atrás da cabeça; cauda roxa grossa em arco grande pela direita, do ombro até a nuvem,
// terminando em caracol, com espirais laranja-claras. Referência: arte oficial #641 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const VERDE = '#5c9e42';
const VERDE_CL = '#79b95a';
const VERDE_ESC = '#457c32';
const ROXO = '#7a54a8';
const ROXO_CL = '#9a74c4';
const LARANJA_CL = '#f4bc80';
const BRANCO = '#f4f4f8';
const NUVEM = '#cfd1da';
const NUVEM_CL = '#e6e8ee';
const NUVEM_ESC = '#9fa2ae';
const OLHO = '#f08a2a';
const PRETO = '#1c1820';

const PINTAS = [[4.8, 21.4, -3.2, 1.3], [-5.4, 20.6, -3.0, 1.2], [2.0, 19.6, -4.6, 0.9], [-2.4, 13.4, -3.4, 0.8], [6.8, 22.2, 1.0, 1.2], [-7.0, 22.0, 0.6, 1.2],
  [7.4, 17.2, -2.4, 1.0], [-7.6, 16.6, -2.0, 1.0], [3.6, 12.2, 2.6, 0.9], [-2.0, 18.2, 4.0, 1.2], [3.0, 21.0, 3.6, 1.1], [0.6, 16.6, -5.6, 0.7]];
const pinta = (x, y, z) => {
  for (const [cx, cy, cz, r] of PINTAS) if (Math.hypot(x - cx, (y - cy) * 0.8, z - cz) < r) return ROXO;
  return null;
};

function montar() {
  const m = P.criar('tornadus', { semente: 641 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 10, 0], 'raiz');
  grupo(m, 'cabeca', [0, 23, -0.4], 'corpo');
  grupo(m, 'braco_dir', [7.0, 21, 0], 'corpo');
  grupo(m, 'braco_esq', [-7.0, 21, 0], 'corpo');
  grupo(m, 'cauda', [2, 18, 3.5], 'corpo');

  // Nuvem: bolos cinza-claros e um rastro que afina até o chão.
  [[0, 7.2, 0.4, 5.6, 3.4, 5.0], [4.2, 6.4, -1.0, 3.6, 2.8, 3.6], [-4.4, 6.6, 0.6, 3.8, 2.8, 3.6], [1.0, 6.8, 4.0, 4.0, 3.0, 3.4], [-1.8, 6.2, -3.8, 3.6, 2.6, 2.8],
    [-1.6, 3.2, 1.2, 3.0, 1.8, 2.8], [-2.8, 1.2, 1.8, 1.8, 1.2, 1.8]].forEach(([x, y, z, rx, ry, rz], i) =>
    elipsoide(m, { nome: 'nuvem_' + i, grupo: 'corpo', centro: [x, y, z], raios: [rx, ry, rz], passo: 0.9, chao: 0, cor: NUVEM_ESC, cor_topo: NUVEM_CL, escala: 2 }));

  // Tronco em "V": cintura fina saindo da nuvem, peito e ombros largos.
  elipsoide(m, { nome: 'cintura', grupo: 'corpo', centro: [0, 12.2, 0.4], raios: [4.0, 3.6, 3.2], passo: 0.9, cor: VERDE_ESC, cor_topo: VERDE, escala: 2, mundo: pinta });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 18.4, 0.2], raios: [6.4, 5.0, 4.4], passo: 0.9, cor: VERDE, cor_topo: VERDE_CL, escala: 2, mundo: pinta });
  for (const s of [1, -1]) elipsoide(m, { nome: s > 0 ? 'ombro_dir' : 'ombro_esq', grupo: 'corpo', centro: [6.6 * s, 21.4, 0.2], raios: [3.0, 2.6, 3.0], passo: 0.9, cor: VERDE, cor_topo: VERDE_CL, escala: 2, mundo: pinta });

  // Braços cruzados diante do peito.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    const yAnte = s > 0 ? 16.8 : 15.0, zAnte = s > 0 ? -6.0 : -5.2;
    const sup = F.tubo(m, { nome: g + '_sup', grupo: g, esp: 1, pts: [[7.2 * s, 21.0, 0.4, 3.6], [7.6 * s, 17.4, -1.6, 3.2], [6.6 * s, yAnte, zAnte + 1.6, 3.0]], cor: VERDE });
    const ante = F.tubo(m, { nome: g + '_ante', grupo: g, esp: 1, pts: [[6.6 * s, yAnte, zAnte + 1.4, 3.0], [1.0 * s, yAnte + 0.3, zAnte, 3.2], [-4.4 * s, yAnte + 0.8, zAnte + 0.6, 2.8]], cor: VERDE });
    elipsoide(m, { nome: g + '_mao', grupo: g, centro: [-5.2 * s, yAnte + 0.8, zAnte + 1.4], raios: [1.5, 1.5, 1.5], camadas: 3, cor: VERDE, cor_topo: VERDE_CL });
    F.pintarCubos(m, sup.concat(ante), pinta);
  }

  // Cabeça: sobrancelhas e bigode brancos em "X", olhos laranja, boca de presas.
  elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 25.6, -0.6], raios: [3.4, 3.4, 3.2], passo: 0.8, cor: VERDE, cor_topo: VERDE_CL, escala: 2 });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-3.0, 23.0, -4.2], ate: [3.0, 28.0, -2.6], cor: VERDE, escala: 6, semBorda: true,
    faces: { north: { pintar: (p) => {
      p.preencher(VERDE);
      const W = p.w, H = p.h;
      // "X" branco: sobrancelhas subindo para fora e bigode descendo para fora.
      for (let i = 0; i < W * 0.5; i++) {
        const t = i / (W * 0.5);
        const yS = Math.round(H * 0.42 - t * H * 0.36), yB = Math.round(H * 0.56 + t * H * 0.36), g = Math.max(2, Math.round(3.4 - t * 1.6));
        for (const x of [Math.round(W / 2 + i), Math.round(W / 2 - 1 - i)]) { p.ret(x, yS - g + 1, 1, g, BRANCO); p.ret(x, yB, 1, g, BRANCO); }
      }
      // olhos laranja sobre o branco, boca escura com presas.
      for (const s of [0.3, 0.7]) { P.elipse(p, W * s, H * 0.4, W * 0.08, H * 0.07, PRETO); P.elipse(p, W * s, H * 0.4, W * 0.06, H * 0.05, OLHO); }
      P.elipse(p, W / 2, H * 0.66, W * 0.17, H * 0.12, PRETO);
      for (const dx of [-0.1, 0.1]) p.ret(Math.round(W * (0.5 + dx)) - 1, Math.round(H * 0.56), 2, 3, BRANCO);
    } } } });
  // Chifrinhos roxos.
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'chifre_dir' : 'chifre_esq', grupo: 'cabeca', a: [2.4 * s, 27.4, -1.6], b: [4.6 * s, 30.6, -2.2], r0: 1.4, r1: 0.3, n: 2, cor: ROXO });
  // Cabeleira de nuvem branca atrás da cabeça.
  [[0, 28.6, 1.2, 2.8], [2.6, 27.4, 1.8, 2.2], [-2.6, 27.6, 1.8, 2.2], [0.8, 30.4, 2.4, 1.9], [-1.4, 30.0, 2.8, 1.8], [0, 26.4, 3.0, 2.2], [3.4, 29.6, 1.0, 1.4]].forEach(([x, y, z, r], i) =>
    elipsoide(m, { nome: 'cabelo_' + i, grupo: 'cabeca', centro: [x, y, z], raios: [r, r, r], camadas: 3, cor: '#eeeef4', cor_topo: '#ffffff' }));

  // Cauda roxa em arco grande pela direita, do ombro até a nuvem, terminando em caracol.
  const pts = [];
  for (let i = 0; i <= 12; i++) {
    const a = (-40 + i * 19) * Math.PI / 180; // 0 = em cima, 90 = lado de fora (+X), 180 = embaixo
    const r = 10.5 - (i > 9 ? (i - 9) * 1.6 : 0);
    pts.push([4.0 + Math.sin(a) * r * 0.95, 15.0 + Math.cos(a) * r, 3.4 - Math.sin(a) * 2.4, 3.0 - i * 0.07]);
  }
  // caracol final
  const fim = pts[pts.length - 1];
  for (let i = 1; i <= 5; i++) { const a = (180 + 19 * 12 - 40 + i * 50) * Math.PI / 180, r = 3.4 - i * 0.45; pts.push([fim[0] - 1.5 + Math.sin(a) * r, fim[1] + 2.0 + Math.cos(a) * r, fim[2], 2.1 - i * 0.18]); }
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 0.9, pts, cor: (i) => (i % 2 ? ROXO : ROXO_CL) });
  // Espirais laranja: anéis claros em três trechos do arco.
  for (const k of [3, 6, 9]) {
    const [x, y, z] = pts[k];
    const nx = x - 4.0, ny = y - 15.0, n = Math.hypot(nx, ny) || 1;
    cubo(m, { nome: 'espiral_' + k, grupo: 'cauda', de: [x + nx / n * 1.4 - 1.3, y + ny / n * 1.4 - 1.3, z - 1.2], ate: [x + nx / n * 1.4 + 1.3, y + ny / n * 1.4 + 1.3, z + 1.2], cor: LARANJA_CL, escala: 4,
      faces: { north: { pintar: (p) => { p.preencher(LARANJA_CL); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.3, p.h * 0.3, '#d8945a'); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.14, p.h * 0.14, LARANJA_CL); } } } });
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'flutuar' });
  return m;
}
module.exports = { montar };
