'use strict';
// Pawmot (#923) — lutador de pé, corpo em pera laranja que escurece para baixo, cabeça fundida no tronco
// com uma juba de mechas espetadas varridas para a esquerda, orelhas compridas de miolo verde-azulado
// (a direita em pé, a esquerda aberta para fora), gola de pelo em franja no pescoço; olhinhos castanhos,
// bocão aberto e rosado num focinho creme, bochechas amarelas grandes; braços abertos para os lados com
// antebraços creme em luva (borda em zigue-zague) e punhos com almofada amarela e pelos espetados;
// perninhas curtas de pé marrom e cauda creme em pena, erguida atrás à esquerda. Paleta coerente com
// Pawmi/Pawmo. Referências: arte oficial #923 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente } = P;

const LARANJA = '#f29a24';
const LARANJA_ESC = '#c97a22';
const LARANJA_CLARO = '#f8b13c';
const CREME = '#f8e6b6';
const CREME_ESC = '#e2c98e';
const AMARELO = '#f4d23c';
const VERDE = '#1d8a76';
const MARROM = '#9a6236';
const OLHO = '#2e1a12';
const IRIS = '#6b3a22';
const TRACO = '#3a2216';
const BOCA = '#7a2c3a';
const LINGUA = '#e07a8a';

function decal(m, e, o) {
  const [x0, x1] = o.x, [y0, y1] = o.y;
  const z = Math.min(frente(e, x0, (y0 + y1) / 2), frente(e, x1, (y0 + y1) / 2), frente(e, (x0 + x1) / 2, y0), frente(e, (x0 + x1) / 2, y1));
  return cubo(m, { nome: o.nome, grupo: o.grupo, de: [x0, y0, z - (o.saliencia || 0.35)], ate: [x1, y1, z + (o.fundo || 1.2)], cor: o.cor, semBorda: true, ruido: 0, escala: o.escala || 4,
    faces: { north: { pintar: o.pintar } } });
}

function montar() {
  const m = P.criar('pawmot', { semente: 923 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 4, 0], 'raiz');
  grupo(m, 'cabeca', [0, 20, 0], 'corpo');
  grupo(m, 'orelha_dir', [4.6, 30, 0], 'cabeca');
  grupo(m, 'orelha_esq', [-5, 29.5, 0], 'cabeca');
  grupo(m, 'braco_dir', [7.6, 18, 0], 'corpo');
  grupo(m, 'braco_esq', [-7.6, 18, 0], 'corpo');
  grupo(m, 'perna_dir', [3.8, 3.5, 0.5], 'corpo');
  grupo(m, 'perna_esq', [-3.8, 3.5, 0.5], 'corpo');
  grupo(m, 'cauda', [-3, 9, 8.2], 'corpo');

  // Tronco em pera, mais escuro embaixo; cabeça redonda fundida por cima.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 11.5, 0.4], raios: [9.4, 9.6, 8.0], chao: 2.4, passo: 1.1, cor: LARANJA_ESC, cor_topo: LARANJA_CLARO });
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 25, -0.4], raios: [7.6, 6.8, 6.6], passo: 1.0, cor: LARANJA, cor_topo: LARANJA_CLARO });

  // Gola de pelo: anel um pouco mais largo e franja de pontas caindo na frente e nos lados.
  elipsoide(m, { nome: 'gola', grupo: 'corpo', centro: [0, 19.6, -0.2], raios: [8.6, 1.4, 7.6], camadas: 2, cor: LARANJA });
  // Franja da gola: losangos (cubos girados 45°) pendurados na frente e nos lados.
  for (let i = 0; i < 11; i++) {
    const ang = -100 + i * 20, r = ang * Math.PI / 180;
    const x = Math.sin(r) * 8.0, z = -Math.cos(r) * 7.3;
    cubo(m, { nome: 'gola_ponta_' + i, grupo: 'corpo', de: [x - 1.6, 16.2, z - 0.8], ate: [x + 1.6, 19.8, z + 0.8], cor: i % 2 ? LARANJA : LARANJA_CLARO,
      faces: { north: { pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, LARANJA_ESC); p.ret(0, 0, 1, p.h, LARANJA_ESC); } } },
      rot: [0, -ang, 45], origem: [x, 18.0, z] });
  }

  // Rosto.
  const olhoP = (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, OLHO); P.elipse(p, p.w / 2, p.h * 0.6, p.w * 0.32, p.h * 0.3, IRIS); p.ret(Math.round(p.w * 0.5), Math.round(p.h * 0.18), 2, 2, '#ffffff'); };
  decal(m, cab, { nome: 'olho_dir', grupo: 'cabeca', x: [2.0, 4.4], y: [25.2, 28.0], cor: LARANJA, pintar: olhoP });
  decal(m, cab, { nome: 'olho_esq', grupo: 'cabeca', x: [-4.4, -2.0], y: [25.2, 28.0], cor: LARANJA, pintar: olhoP });
  decal(m, cab, { nome: 'focinho', grupo: 'cabeca', x: [-3.4, 3.4], y: [20.0, 25.4], cor: LARANJA, saliencia: 0.6, pintar: (p) => {
    P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, CREME);
    p.ret(p.w / 2 - 1, Math.round(p.h * 0.14), 2, 1, TRACO);
    P.elipse(p, p.w / 2, p.h * 0.56, p.w * 0.3, p.h * 0.28, BOCA); P.elipse(p, p.w / 2, p.h * 0.68, p.w * 0.2, p.h * 0.14, LINGUA);
    p.ret(Math.round(p.w * 0.2), Math.round(p.h * 0.3), Math.round(p.w * 0.6), 1, BOCA);
  } });
  for (const s of [1, -1]) decal(m, cab, { nome: s > 0 ? 'bochecha_dir' : 'bochecha_esq', grupo: 'cabeca', x: s > 0 ? [4.4, 8.0] : [-8.0, -4.4], y: [20.6, 25.4], cor: LARANJA, saliencia: 0.4,
    pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, AMARELO) });

  // Orelhas: a direita em pé, a esquerda aberta para fora; miolo verde.
  const orelha = (n, g, cx, y0, rot, origem) => {
    const inc = { rot, origem };
    [[0, 3, 2.2], [3, 8, 3.0], [8, 10.6, 2.5], [10.6, 12, 1.4]].forEach(([a, b, w], i) =>
      cubo(m, { nome: `orelha_${n}_${i}`, grupo: g, de: [cx - w, y0 + a, -1.4], ate: [cx + w, y0 + b, 1.2], cor: LARANJA, ...inc }));
    cubo(m, { nome: `orelha_${n}_miolo`, grupo: g, de: [cx - 2.4, y0 + 3.6, -1.65], ate: [cx + 2.4, y0 + 10.6, -1.3], cor: LARANJA, semBorda: true, ruido: 0, escala: 4, ...inc,
      faces: { north: { pintar: (p) => { P.elipse(p, p.w * 0.5, p.h * 0.46, p.w * 0.38, p.h * 0.44, VERDE); P.elipse(p, p.w * 0.5, p.h * 0.84, p.w * 0.24, p.h * 0.3, LARANJA); } } } });
  };
  orelha('dir', 'orelha_dir', 4.6, 29, [0, 0, -14], [4.6, 30, 0]);
  orelha('esq', 'orelha_esq', -5, 28.5, [0, -10, 48], [-5, 29.5, 0]);

  // Juba: mechas espetadas no alto da cabeça, varridas para a esquerda (−X), e franja na testa.
  const mechas = [
    [0.5, 30.2, -3.2, 6.2, 1.3, 2.2, 36], [-2.4, 30.4, -1.4, 6.8, 1.4, 2.2, 52], [2.6, 30.0, 0.6, 5.8, 1.3, 2.0, 24], [-4.6, 29.4, 1.6, 6.2, 1.3, 2.0, 62],
    [0.4, 30.0, 2.6, 5.4, 1.2, 2.0, 40], [-6.2, 27.8, -1.8, 5.4, 1.2, 1.8, 74], [3.8, 29.4, -2.2, 4.6, 1.1, 1.8, 8], [-1.0, 30.2, -4.4, 5.0, 1.1, 1.6, 28],
    [1.8, 30.2, 2.0, 5.0, 1.1, 1.8, 14], [-3.6, 29.8, -3.6, 5.6, 1.2, 1.8, 58],
  ];
  mechas.forEach(([x, y, z, c, w, d, r], i) => cubo(m, { nome: 'mecha_' + i, grupo: 'cabeca', de: [x - w, y - 1.6, z - d / 2], ate: [x + w, y + c, z + d / 2], cor: i % 2 ? LARANJA_CLARO : LARANJA,
    rot: [i % 2 ? -8 : 6, 0, r], origem: [x, y - 1, z] }));
  [[-2.4, 29.6, 20], [1.0, 30.0, -10], [-5.0, 28.6, 40]].forEach(([x, y, r], i) => cubo(m, { nome: 'franja_' + i, grupo: 'cabeca', de: [x - 1.0, y - 3.6, -6.4], ate: [x + 1.0, y, -4.8], cor: LARANJA_CLARO,
    rot: [-12, 0, r], origem: [x, y, -5.6] }));

  // Braços abertos para os lados: braço laranja, antebraço-luva creme, punho com almofada amarela e pelos.
  const inc = { rot: [0, 38, -16], origem: [7.6, 18, 0] };
  const pecas = [
    { nome: 'braco_dir', grupo: 'braco_dir', de: [7, 15.2, -2.6], ate: [13.4, 20.4, 2.6], cor: LARANJA, ...inc },
    { nome: 'luva_dir', grupo: 'braco_dir', de: [12.8, 13.4, -4.2], ate: [21.6, 22.2, 4.2], cor: CREME, ...inc,
      faces: { north: { pintar: (p) => { for (let y = 0; y < p.h; y++) p.ret(0, y, 1 + (y % 4 < 2 ? 2 : 0), 1, LARANJA); } }, south: { pintar: (p) => { for (let y = 0; y < p.h; y++) p.ret(p.w - 1 - (y % 4 < 2 ? 2 : 0), y, 3, 1, LARANJA); } },
        up: { pintar: (p) => { for (let y = 0; y < p.h; y++) p.ret(0, y, 1 + (y % 4 < 2 ? 2 : 0), 1, LARANJA); } } } },
    { nome: 'punho_dir', grupo: 'braco_dir', de: [21.6, 14.0, -3.6], ate: [22.6, 21.6, 3.6], cor: CREME, escala: 4, ...inc,
      faces: { east: { pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w * 0.3, p.h * 0.3, AMARELO) } } },
  ];
  for (let k = 0; k < 8; k++) {
    const a = k * Math.PI / 4, y = 17.8 + Math.sin(a) * 4.0, z = Math.cos(a) * 4.0;
    pecas.push({ nome: 'pelo_dir_' + k, grupo: 'braco_dir', de: [21.6, y - 0.6, z - 0.6], ate: [23.8, y + 0.6, z + 0.6], cor: CREME_ESC, semBorda: true, ...inc });
  }
  for (const c of pecas) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'braco_esq')); }

  // Perninhas curtas com pé marrom.
  const perna = { nome: 'perna_dir', grupo: 'perna_dir', de: [1.8, 1.2, -1.8], ate: [5.8, 4.6, 2.6], cor: LARANJA_ESC };
  const pe = { nome: 'pe_dir', grupo: 'perna_dir', de: [1.6, 0, -3], ate: [6.0, 1.4, 2.6], cor: MARROM };
  for (const c of [perna, pe]) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'perna_esq')); }

  // Cauda creme em pena (duas pontas), erguida atrás à esquerda, base acinzentada.
  const incC = { rot: [28, 0, 32], origem: [-3, 9, 8.2] };
  cubo(m, { nome: 'cauda_base', grupo: 'cauda', de: [-4.8, 7.4, 6.6], ate: [-1.2, 11.4, 9.6], cor: '#b49a74', ...incC });
  [[11.4, 14.4, 2.6, 0], [14.4, 19.4, 3.6, 0], [19.4, 22.4, 2.6, -0.8], [22.4, 23.8, 1.4, -1.4]].forEach(([y0, y1, w, dx], i) =>
    cubo(m, { nome: 'cauda_' + i, grupo: 'cauda', de: [-3 + dx - w, y0, 7.6], ate: [-3 + dx + w, y1, 9.0], cor: CREME, ...incC }));
  cubo(m, { nome: 'cauda_ponta2', grupo: 'cauda', de: [-0.6, 15.6, 7.7], ate: [2.0, 20.4, 8.9], cor: CREME, rot: [28, 0, 8], origem: [-3, 9, 8.2] });

  // Desmaio: o gerador ergue a raiz pela ponta mais distante em −X (braço/cauda); baixa o corpo até o
  // flanco encostar no chão e recolhe o que ficaria enterrado.
  const desce = Math.max(0, -P.caixa(m).min[0] * 0.9 - 9.0);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]]), P.rot('braco_dir', [[0, 0, 0, 0], [0.8, 0, 0, -80], [1.2, 0, 0, -80]]), P.rot('braco_esq', [[0, 0, 0, 0], [0.8, 0, 0, -80], [1.2, 0, 0, -80]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['orelha_dir'],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], extras: { faint: desmaio }, andar: 'pernas', passo: 24,
  });
  return m;
}
module.exports = { montar };
