'use strict';
// Zeraora (#807) — felino do trovão, bípede e esguio: tronco e cabeça cinza-chumbo quase pretos; juba
// amarela e espetada que contorna o rosto e desce pelas bochechas, com faixas azul-ciano (raio) do olho
// até a orelha; orelhas grandes amarelas em lâmina varrendo para trás com miolo/ponta ciano; olhos azuis afiados; gola de pelo amarelo no peito com um raio
// ciano em V. Antebraços enormes amarelos (luvas de pelo) com zigue-zague preto e almofadas azuis nas
// palmas; coxas amarelas com raio preto, canelas e pés pretos com garras brancas; cauda amarela longa que
// se abre em ponta serrilhada. Referência: arte oficial #807 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
// F.tubo gira para o lado errado os segmentos que DESCEM (dy < 0) com deslocamento em x (o giro X de 180°
// inverte o sinal do giro Z). Um segmento invertido (b→a) é a mesma peça, então cada segmento é montado
// sempre de baixo para cima.
const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : (Array.isArray(o.cor) ? o.cor[Math.min(i, o.cor.length - 1)] : o.cor);
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});
const ponta = (m, o) => {
  const n = o.n || 3, cv = o.curva || [0, 0, 0], pts = [];
  for (let i = 0; i <= n; i++) { const t = i / n; pts.push([0, 1, 2].map(e => o.a[e] + (o.b[e] - o.a[e]) * t + cv[e] * t * t).concat([o.r0 + (o.r1 - o.r0) * t])); }
  return tubo(m, { ...o, pts, esp: o.esp != null ? o.esp : 1 });
};
const { cubo, grupo, espelhar, elipsoide } = P;

const AMARELO = '#ffe14a';
const AMARELO_CLARO = '#fff08a';
const AMARELO_ESC = '#e2b92c';
const PRETO = '#42424e';
const PRETO_ESC = '#24242c';
const CIANO = '#4cc8f0';
const CIANO_ESC = '#2b8fc4';
const AZUL_OLHO = '#5fb6f2';
const BRANCO = '#f2f2f2';
const BOCA = '#c0503a';

// Zigue-zague (raio) horizontal numa face: de fx0 a fx1, em torno de fy, amplitude amp (frações).
function raio(p, c, fy = 0.5, amp = 0.18, dentes = 3, esp = 2) {
  const n = dentes * 2;
  for (let x = 0; x < p.w; x++) {
    const t = x / Math.max(1, p.w - 1) * n;
    const fr = t % 2, y = fy + amp * (fr < 1 ? fr * 2 - 1 : 1 - (fr - 1) * 2) * 0.5;
    p.ret(x, Math.round(y * p.h) - Math.floor(esp / 2), 1, esp, c);
  }
}
// Borda de baixo em franja de pelo (dentes de serra).
function franja(p, c, passo = 4, alt = 3) {
  for (let x = 0; x < p.w; x++) { const h = alt - Math.abs((x % passo) - passo / 2) * (alt / (passo / 2)); p.ret(x, p.h - Math.round(h) - 1, 1, Math.round(h) + 1, c); }
}

function montar() {
  const m = P.criar('zeraora', { semente: 807 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 15, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27.5, -0.5], 'corpo');
  grupo(m, 'braco_dir', [5.2, 25, 0], 'corpo');
  grupo(m, 'braco_esq', [-5.2, 25, 0], 'corpo');
  grupo(m, 'perna_dir', [2.6, 15, 0], 'raiz');
  grupo(m, 'perna_esq', [-2.6, 15, 0], 'raiz');
  grupo(m, 'cauda', [0, 15.5, 2.6], 'corpo');

  // ---------- Tronco ----------
  // Tronco arredondado (sem caixa): cintura fina preta, peito preto com raio ciano em V; juba/gola de pelo
  // amarelo FOFA nos ombros e na nuca, com tufos pontudos caindo para baixo e para fora.
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 15.9, 0.1], raios: [3.5, 1.9, 2.4], passo: 0.7, cor: PRETO });
  elipsoide(m, { nome: 'cintura', grupo: 'corpo', centro: [0, 19.2, 0], raios: [2.6, 2.4, 1.9], passo: 0.7, cor: PRETO });
  const peito = elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 22.9, -0.1], raios: [3.4, 2.7, 2.4], passo: 0.7, cor: PRETO });
  const zp = P.frente(peito, 0, 22.6);
  cubo(m, { nome: 'peito_raio', grupo: 'corpo', de: [-2.2, 20.6, zp - 0.15], ate: [2.2, 24.8, zp + 0.5], cor: PRETO, escala: 6, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    const cx = p.w / 2;
    for (let y = 0; y < p.h; y++) {
      const d = Math.round((p.h - y) * 0.42);
      const zig = (Math.floor(y / 3) % 2) ? 1 : -1;
      p.ret(Math.round(cx - d + zig) - 1, y, 3, 1, CIANO);
      p.ret(Math.round(cx + d + zig) - 2, y, 3, 1, CIANO);
    }
  } } } });
  // juba/gola: dois tufos laterais sobre os ombros e um atrás da nuca
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    elipsoide(m, { nome: 'juba_ombro_' + l, grupo: 'corpo', centro: [s * 3.4, 24.8, 0.3], raios: [2.4, 2.4, 2.9], passo: 0.6, cor: AMARELO, cor_topo: AMARELO_CLARO });
    // tufos pontudos caindo do ombro para baixo/fora e pela frente do peito
    for (let k = 0; k < 3; k++) F.pontaC(m, { nome: `tufo_${l}${k}`, grupo: 'corpo', a: [s * (2.0 + k * 1.3), 23.4, -1.8 + k * 0.9], b: [s * (2.4 + k * 1.9), 20.4 - k * 0.2, -2.4 + k * 1.0], r0: 1.7, r1: 0.3, cor: k === 0 ? AMARELO_CLARO : AMARELO, n: 2 });
    F.pontaC(m, { nome: `tufo_ombro_${l}`, grupo: 'corpo', a: [s * 4.6, 25.6, 0.4], b: [s * 7.0, 26.2, 1.2], r0: 1.8, r1: 0.3, cor: AMARELO, n: 2 });
  }
  elipsoide(m, { nome: 'juba_nuca', grupo: 'corpo', centro: [0, 25.4, 1.9], raios: [3.6, 2.4, 1.9], passo: 0.6, cor: AMARELO_ESC, cor_topo: AMARELO });
  for (let k = -1; k <= 1; k++) F.pontaC(m, { nome: `tufo_costas_${k + 1}`, grupo: 'corpo', a: [k * 1.8, 24.0, 2.8], b: [k * 2.4, 20.8, 4.0], r0: 1.8, r1: 0.3, cor: AMARELO, n: 2 });

  // ---------- Cabeça ----------
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 31.2, -0.6], raios: [3.6, 3.4, 3.4], passo: 0.8, cor: PRETO, escala: 3 });
  // Rosto (decalque à frente): olhos azuis afiados, faixas ciano até as têmporas, boca aberta.
  const zf = P.frente(cab, 0, 31.2);
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-3.4, 28.4, zf - 0.3], ate: [3.4, 33.4, zf + 1.4], cor: PRETO, escala: 6, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    for (const fx of [0.27, 0.73]) {
      const cx = p.w * fx, cy = p.h * 0.36, s = fx < 0.5 ? -1 : 1;
      // faixa ciano em raio saindo do canto externo do olho para trás/cima
      for (let i = 0; i < p.w * 0.28; i++) p.ret(Math.round(cx + s * (p.w * 0.06 + i)), Math.round(cy - i * 0.35 - (i % 4 < 2 ? 0 : 1)), 1, 2, CIANO);
      P.elipse(p, cx, cy, p.w * 0.12, p.h * 0.09, BRANCO);
      P.elipse(p, cx + s * -p.w * 0.02, cy, p.w * 0.07, p.h * 0.085, AZUL_OLHO);
      P.elipse(p, cx + s * -p.w * 0.02, cy, p.w * 0.025, p.h * 0.06, PRETO_ESC);
      // sobrancelha franzida
      P.linha(p, Math.round(cx - p.w * 0.12), Math.round(cy - p.h * (s < 0 ? 0.16 : 0.08)), Math.round(cx + p.w * 0.12), Math.round(cy - p.h * (s < 0 ? 0.08 : 0.16)), PRETO_ESC);
    }
  } } } });
  // Focinho com boca aberta (rosa-alaranjada) e presas.
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.7, 28.0, zf - 1.8], ate: [1.7, 30.4, zf + 0.4], cor: PRETO, escala: 5, faces: { north: { pintar: (p) => {
    p.ret(Math.round(p.w * 0.4), 0, Math.round(p.w * 0.2), Math.round(p.h * 0.22), PRETO_ESC); // nariz
    P.elipse(p, p.w / 2, p.h * 0.66, p.w * 0.36, p.h * 0.28, BOCA);
    p.ret(Math.round(p.w * 0.2), Math.round(p.h * 0.42), 2, 2, BRANCO); p.ret(Math.round(p.w * 0.8) - 2, Math.round(p.h * 0.42), 2, 2, BRANCO);
  } } } });
  // Pelo amarelo cobrindo o alto/trás da cabeça (a testa fica preta).
  elipsoide(m, { nome: 'juba_cab', grupo: 'cabeca', centro: [0, 32.0, 1.6], raios: [3.7, 3.0, 2.8], passo: 0.6, cor: AMARELO, cor_topo: AMARELO_CLARO });
  // mechas espetadas da nuca, apontando para trás
  [[-1.6, 32.4], [1.6, 32.4], [0, 30.0]].forEach(([x, y], i) => ponta(m, { nome: 'nuca_espeto_' + i, grupo: 'cabeca', a: [x, y, 3.4], b: [x * 1.4, y - 1.4, 6.6], r0: 2.0, r1: 0.4, cor: AMARELO, n: 2 }));
  for (const s of [1, -1]) {
    const lado = s > 0 ? 'dir' : 'esq';
    // mechas das bochechas: largas, apontando para fora/baixo, faixa ciano no meio
    const mecha = (p) => { p.preencher(AMARELO); p.ret(0, Math.round(p.h * 0.4), p.w, Math.max(1, Math.round(p.h * 0.22)), CIANO); };
    cubo(m, { nome: `bochecha_${lado}`, grupo: 'cabeca', de: [s * 3.0 - 1.2, 28.6, -2.8], ate: [s * 3.0 + 1.2, 31.4, 1.6], cor: AMARELO, rot: [0, s * 10, s * -40], origem: [s * 3.0, 30, -0.6],
      faces: { north: { pintar: mecha }, south: { pintar: mecha }, up: { pintar: mecha }, east: { pintar: mecha }, west: { pintar: mecha } } });
    ponta(m, { nome: `bochecha_ponta_${lado}`, grupo: 'cabeca', a: [s * 4.0, 29.4, -0.8], b: [s * 6.8, 27.4, -0.4], r0: 1.6, r1: 0.4, cor: CIANO, n: 2 });
    // ORELHAS grandes: lâminas amarelas largas, pontudas, varrendo para cima e para trás, com miolo e ponta
    // azul-ciano (como na arte); orelhinha preta na base, na frente.
    F.tuboC(m, { nome: `orelha_${lado}`, grupo: 'cabeca', pts: [[s * 2.6, 33.2, -0.2, 3.0], [s * 4.0, 36.6, 1.6, 2.6], [s * 5.0, 38.8, 4.0, 1.6], [s * 5.4, 39.6, 6.4, 0.4]], cor: [AMARELO, AMARELO, CIANO], esp: 0.6 });
    F.tuboC(m, { nome: `orelha_miolo_${lado}`, grupo: 'cabeca', pts: [[s * 2.7, 33.8, -0.9, 1.4], [s * 3.9, 36.6, 0.7, 1.2], [s * 4.8, 38.4, 3.1, 0.6]], cor: CIANO, esp: 0.6 });
    ponta(m, { nome: `orelha_preta_${lado}`, grupo: 'cabeca', a: [s * 2.0, 33.6, -1.6], b: [s * 2.6, 36.0, -1.2], r0: 1.5, r1: 0.3, cor: PRETO, n: 2, esp: 0.6 });
    // mecha ciano em raio atrás da orelha (como na arte)
    tubo(m, { nome: `raio_cab_${lado}`, grupo: 'cabeca', pts: [[s * 3.4, 31.6, -1.2, 1.0], [s * 4.6, 33.2, -0.6, 0.9], [s * 4.0, 34.0, 0.0, 0.8], [s * 5.4, 35.8, 0.6, 0.5]], cor: CIANO, esp: 0.7 });
  }

  // ---------- Braços ----------
  // Braço fino preto do ombro ao cotovelo; antebraço enorme amarelo (luva de pelo) com zigue-zague
  // preto e mão com almofadas azuis; garras brancas.
  const ladoBraco = (s) => {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', l = s > 0 ? 'dir' : 'esq';
    cubo(m, { nome: `braco_sup_${l}`, grupo: g, de: [s * 5.2 - 1.1, 19.6, -1.1], ate: [s * 5.2 + 1.1, 25.0, 1.1], cor: PRETO, rot: [35, 0, s * 8], origem: [s * 5.2, 25, 0] });
    const luva = (p) => { p.preencher(AMARELO); raio(p, PRETO_ESC, 0.45, 0.35, 2, 2); franja(p, AMARELO_ESC, 4, 2); };
    cubo(m, { nome: `antebraco_${l}`, grupo: g, de: [s * 6.0 - 2.1, 15.6, -7.4], ate: [s * 6.0 + 2.1, 22.4, -2.8], cor: AMARELO, escala: 3, rot: [-30, 0, 0], origem: [s * 6, 21, -3.5],
      faces: { north: { pintar: luva }, south: { pintar: luva }, east: { pintar: luva }, west: { pintar: luva } } });
    // pelo do cotovelo, espetado para trás e para cima
    ponta(m, { nome: `cotovelo_${l}`, grupo: g, a: [s * 6.4, 20.6, -3.2], b: [s * 7.4, 23.0, 0.6], r0: 2.4, r1: 0.4, cor: AMARELO, n: 2 });
    // tufos na boca da luva (punho)
    for (let k = 0; k < 3; k++) cubo(m, { nome: `tufo_punho_${l}${k}`, grupo: g, de: [s * (4.6 + k * 1.4) - 0.7, 14.2, -8.2], ate: [s * (4.6 + k * 1.4) + 0.7, 16.0, -6.8], cor: AMARELO_CLARO, rot: [0, 0, 45], origem: [s * (4.6 + k * 1.4), 15.1, -7.5] });
    // mão (bloco amarelo) com almofadas azuis na palma e nos dedos
    cubo(m, { nome: `mao_${l}`, grupo: g, de: [s * 6.0 - 1.9, 12.2, -9.6], ate: [s * 6.0 + 1.9, 15.6, -5.8], cor: AMARELO, escala: 4,
      faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h * 0.62, p.w * 0.28, p.h * 0.3, CIANO); for (const fx of [0.2, 0.5, 0.8]) P.elipse(p, p.w * fx, p.h * 0.14, p.w * 0.1, p.h * 0.12, CIANO_ESC); } },
        [s > 0 ? 'west' : 'east']: { pintar: (p) => P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.3, p.h * 0.3, CIANO) } } });
    for (let k = 0; k < 3; k++) cubo(m, { nome: `garra_mao_${l}${k}`, grupo: g, de: [s * (4.8 + k * 1.2) - 0.3, 11.4, -10.2], ate: [s * (4.8 + k * 1.2) + 0.3, 12.6, -9.2], cor: BRANCO, ruido: 0 });
  };
  ladoBraco(1); ladoBraco(-1);

  // ---------- Pernas ----------
  // Coxa amarela grossa com raio preto; canela e pé pretos (digitígrado), garras brancas.
  const coxa = (p) => { p.preencher(AMARELO); raio(p, PRETO_ESC, 0.5, 0.4, 1, 2); franja(p, AMARELO_ESC, 3, 2); };
  const pernaD = [
    { nome: 'coxa_dir', grupo: 'perna_dir', de: [0.8, 8.8, -2.2], ate: [4.6, 15.2, 2.3], cor: AMARELO, escala: 3, faces: { north: { pintar: coxa }, east: { pintar: coxa }, south: { pintar: coxa }, west: { pintar: coxa } } },
    { nome: 'canela_dir', grupo: 'perna_dir', de: [1.5, 2.6, -0.4], ate: [3.9, 9.2, 1.8], cor: PRETO, rot: [-12, 0, 0], origem: [2.7, 8.6, 0.6] },
    { nome: 'tornozelo_dir', grupo: 'perna_dir', de: [1.4, 0.4, 0.2], ate: [4.0, 3.4, 2.6], cor: PRETO },
    { nome: 'pe_dir', grupo: 'perna_dir', de: [1.0, 0, -3.8], ate: [4.4, 1.6, 1.0], cor: PRETO, escala: 3, faces: { north: { pintar: (p) => { for (let k = 1; k < 3; k++) p.ret(Math.round(p.w * k / 3), 0, 1, p.h, PRETO_ESC); } } } },
  ];
  // tufo de pelo amarelo saindo da coxa por trás (como na arte)
  pernaD.push({ nome: 'tufo_coxa_dir', grupo: 'perna_dir', de: [1.6, 8.2, 1.6], ate: [4.4, 10.4, 3.6], cor: AMARELO, rot: [-35, 0, 0], origem: [3, 9.5, 2.5] });
  for (let k = 0; k < 3; k++) pernaD.push({ nome: `garra_pe_dir_${k}`, grupo: 'perna_dir', de: [1.4 + k * 1.1, 0, -4.8], ate: [1.9 + k * 1.1, 0.8, -3.6], cor: BRANCO, ruido: 0 });
  for (const c of pernaD) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'perna_esq')); }

  // ---------- Cauda ----------
  // Longa, amarela, sai da base das costas, sobe em arco e termina em ponta serrilhada.
  const pts = [[0, 15.6, 2.8, 2.0], [0, 15.0, 6.4, 2.4], [0.4, 16.2, 10.0, 2.8], [0.8, 18.6, 13.0, 3.0], [1.0, 21.6, 15.0, 2.6], [1.2, 24.4, 16.0, 1.6], [1.2, 26.6, 16.2, 0.5]];
  tubo(m, { nome: 'cauda', grupo: 'cauda', pts, cor: (i) => (i < 2 ? AMARELO : AMARELO_CLARO), esp: 0.9 });
  // espinhos da borda serrilhada (lado de fora do arco)
  [[0.5, 17.0, 11.4], [0.9, 19.8, 14.0], [1.1, 22.8, 15.8]].forEach(([x, y, z], i) => ponta(m, { nome: 'cauda_dente_' + i, grupo: 'cauda', a: [x, y, z], b: [x, y - 1.0, z + 3.0], r0: 1.6, r1: 0.3, cor: AMARELO_ESC, n: 2 }));

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'pernas', passo: 26,
  });
  return m;
}
module.exports = { montar };
