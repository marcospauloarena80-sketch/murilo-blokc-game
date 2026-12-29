'use strict';
// Oranguru (#765) — orangotango sábio, agachado: tronco branco largo, capuz branco em volta de um rosto
// cinza (máscara escura nos olhos amarelos semicerrados com sombra azul-clara, focinho cinza saliente),
// estrela laranja de quatro pontas na testa; capa/juba roxa que nasce atrás da cabeça, cobre os ombros e
// cai em mechas onduladas com listras laranja e azul-claras; braço direito cruzado no peito, mão cinza
// segurando o leque de folhas verdes (amarrado com roxo) que sobe atrás do ombro esquerdo; braço esquerdo
// apoiado no chão com mão cinza de dedos compridos; pés cinza curtos. Punhos e pernas com tufos de pelo.
// Referências: arte oficial #765 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente } = P;

const BRANCO = '#f1f0f4';
const BRANCO_SOMBRA = '#d6d4de';
const CINZA = '#9c9ca6';
const CINZA_CLARO = '#b8b8c0';
const CINZA_ESC = '#6c6c76';
const MASCARA = '#2e2e36';
const ROXO = '#7b3a9e';
const ROXO_ESC = '#5a2878';
const ROXO_CLARO = '#9550b8';
const LARANJA = '#f2a63a';
const AZUL = '#a6c8f2';
const AMARELO = '#f6c63c';
const VERDE = '#3f9a3a';
const VERDE_ESC = '#2a7428';
const VERDE_CLARO = '#6cbc52';

function decal(m, e, o) {
  const [x0, x1] = o.x, [y0, y1] = o.y;
  const z = o.z != null ? o.z : Math.min(frente(e, x0, (y0 + y1) / 2), frente(e, x1, (y0 + y1) / 2), frente(e, (x0 + x1) / 2, y0), frente(e, (x0 + x1) / 2, y1), frente(e, (x0 + x1) / 2, (y0 + y1) / 2));
  return cubo(m, { nome: o.nome, grupo: o.grupo, de: [x0, y0, z - (o.saliencia || 0.35)], ate: [x1, y1, z + (o.fundo || 1.2)], cor: o.cor, semBorda: true, ruido: 0, escala: o.escala || 4,
    faces: { north: { pintar: o.pintar } } });
}
// Listra ondulada vertical (cor c) numa face p, centrada em fx (fração da largura).
function onda(p, fx, c, amp = 0.18, fase = 0) {
  for (let y = 0; y < p.h; y++) {
    const x = Math.round(p.w * (fx + amp * Math.sin(y / p.h * Math.PI * 2.2 + fase)));
    p.px(x, y, c); p.px(x + 1, y, c);
  }
}
// Borda de baixo em zigue-zague (pelo) numa face.
function franja(p, c, passo = 4, alt = 3) {
  for (let x = 0; x < p.w; x++) { const h = alt - Math.abs((x % passo) - passo / 2) * (alt / (passo / 2)); p.ret(x, p.h - Math.round(h) - 1, 1, Math.round(h) + 1, c); }
}

function montar() {
  const m = P.criar('oranguru', { semente: 765 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 4, 0], 'raiz');
  grupo(m, 'cabeca', [0, 21, -1], 'corpo');
  grupo(m, 'braco_dir', [9, 21, -1], 'corpo');
  grupo(m, 'braco_esq', [-9.5, 21, 0], 'corpo');
  grupo(m, 'perna_dir', [5, 5, -1], 'corpo');
  grupo(m, 'perna_esq', [-5, 5, -1], 'corpo');

  // Tronco branco largo e corcunda (mais sombreado embaixo).
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 13, 1.5], raios: [10.6, 10, 8.6], chao: 2.6, passo: 1.1, cor: BRANCO_SOMBRA, cor_topo: BRANCO });

  // Capa roxa: massa atrás da cabeça (mais larga que o capuz) e mantos nos ombros.
  elipsoide(m, { nome: 'capa_nuca', grupo: 'cabeca', centro: [0, 24, 2.2], raios: [9.2, 7.6, 6.2], passo: 1.2, cor: ROXO_ESC, cor_topo: ROXO });
  for (const s of [1, -1]) elipsoide(m, { nome: s > 0 ? 'manto_dir' : 'manto_esq', grupo: 'corpo', centro: [s * 10.4, 19, 0.6], raios: [5.6, 4.6, 7.4], passo: 1.1, cor: ROXO_ESC, cor_topo: ROXO_CLARO });

  // Mechas da capa caindo dos ombros, onduladas, com listras laranja e azul.
  const mechas = [[13.0, -4.6, 9.0, 0.30], [15.0, -1.2, 8.4, 0.45], [14.2, 2.6, 9.4, 0.2], [11.6, 5.6, 10.6, 0.1], [9.6, -6.0, 12.0, 0.15]];
  for (const s of [1, -1]) mechas.forEach(([x, z, y0, inc], i) => {
    const pint = (p) => { onda(p, 0.35, LARANJA, 0.14, i); if (i % 2 === 0) onda(p, 0.7, AZUL, 0.1, i + 1); };
    cubo(m, { nome: `mecha_${s > 0 ? 'dir' : 'esq'}_${i}`, grupo: 'corpo', de: [s * x - 1.9, y0, z - 1.7], ate: [s * x + 1.9, 21, z + 1.7], cor: ROXO,
      rot: [i % 2 ? 6 : -6, 0, -s * (8 + inc * 40)], origem: [s * x, 21, z], escala: 3, faces: { north: { pintar: pint }, south: { pintar: pint }, east: { pintar: pint }, west: { pintar: pint } } });
    // ponta ondulada virada para fora
    cubo(m, { nome: `mecha_ponta_${s > 0 ? 'dir' : 'esq'}_${i}`, grupo: 'corpo', de: [s * x - 1.5, y0 - 3.4, z - 1.4], ate: [s * x + 1.5, y0 + 0.4, z + 1.4], cor: ROXO_ESC,
      rot: [0, 0, -s * (8 + inc * 40) - s * 34], origem: [s * x, y0, z] });
  });

  // Cabeça: capuz branco redondo.
  const cab = elipsoide(m, { nome: 'capuz', grupo: 'cabeca', centro: [0, 24.6, -2.6], raios: [6.8, 7.2, 6.4], passo: 1.0, cor: BRANCO });
  // Rosto cinza com máscara escura e olhos semicerrados amarelos de sombra azul.
  decal(m, cab, { nome: 'rosto', grupo: 'cabeca', x: [-5.9, 5.9], y: [17.4, 28.0], cor: CINZA, fundo: 4, z: frente(cab, 0, 24.6) - 0.2, saliencia: 0.3, pintar: (p) => {
    p.preencher(BRANCO);
    P.elipse(p, p.w / 2, p.h * 0.52, p.w / 2, p.h * 0.52, CINZA);
    P.elipse(p, p.w / 2, p.h * 0.44, p.w * 0.47, p.h * 0.22, MASCARA);
    p.ret(Math.round(p.w * 0.44), Math.round(p.h * 0.22), Math.round(p.w * 0.12), Math.round(p.h * 0.3), CINZA); // dorso do nariz
    for (const fx of [0.27, 0.73]) {
      const cx = p.w * fx, cy = p.h * 0.4;
      P.elipse(p, cx, cy, p.w * 0.17, p.h * 0.11, AZUL);
      P.elipse(p, cx, cy + 1, p.w * 0.13, p.h * 0.08, AMARELO);
      P.elipse(p, cx, cy + 1.5, p.w * 0.045, p.h * 0.05, MASCARA);
      p.ret(Math.round(cx - p.w * 0.15), Math.round(cy - p.h * 0.11), Math.round(p.w * 0.3), Math.round(p.h * 0.08), CINZA); // pálpebra pesada
      p.ret(Math.round(cx - p.w * 0.13), Math.round(cy - p.h * 0.03), Math.round(p.w * 0.26), 1, MASCARA);
    }
  } });
  // Focinho saliente cinza-claro com narinas e boca.
  const fz = frente(cab, 0, 24.6) - 0.4;
  const contorno = (p) => p.moldura(MASCARA);
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-3.6, 17.6, fz - 2.4], ate: [3.6, 22.6, fz + 0.4], cor: CINZA_CLARO, escala: 4, faces: { east: { pintar: contorno }, west: { pintar: contorno }, down: { pintar: contorno }, north: { pintar: (p) => {
    p.moldura(MASCARA); p.linhaV(1, 0, p.h - 1, MASCARA); p.linhaV(p.w - 2, 0, p.h - 1, MASCARA); p.linhaH(0, p.w - 1, p.h - 2, MASCARA);
    p.ret(Math.round(p.w * 0.3), 2, 2, 2, MASCARA); p.ret(Math.round(p.w * 0.7) - 2, 2, 2, 2, MASCARA);
    p.ret(Math.round(p.w * 0.18), Math.round(p.h * 0.66), Math.round(p.w * 0.64), 1, CINZA_ESC);
  } }, up: { pintar: (p) => p.ret(0, 0, p.w, p.h, CINZA) } } });
  cubo(m, { nome: 'nariz', grupo: 'cabeca', de: [-1.1, 22.4, fz - 1.4], ate: [1.1, 25.0, fz + 0.4], cor: CINZA });
  // Estrela laranja de quatro pontas na testa.
  decal(m, cab, { nome: 'estrela', grupo: 'cabeca', x: [-2.2, 2.2], y: [27.4, 31.0], cor: BRANCO, saliencia: 0.2, pintar: (p) => {
    P.losango(p, p.w / 2, p.h / 2, p.w * 0.5, p.h * 0.16, LARANJA); P.losango(p, p.w / 2, p.h / 2, p.w * 0.16, p.h * 0.5, LARANJA);
    P.losango(p, p.w / 2, p.h / 2, p.w * 0.2, p.h * 0.2, AMARELO);
  } });

  // Braço direito cruzado no peito, mão cinza apontando para cima, leque de folhas no punho.
  const bd = 'braco_dir';
  cubo(m, { nome: 'braco_dir_sup', grupo: bd, de: [6.6, 13.6, -9.0], ate: [11.6, 21.6, -2.0], cor: BRANCO, rot: [-10, 0, 8], origem: [9, 21, -1] });
  cubo(m, { nome: 'antebraco_dir', grupo: bd, de: [-3.4, 13.8, -12.2], ate: [10.0, 18.4, -7.8], cor: BRANCO, rot: [0, 0, -12], origem: [9, 16, -10],
    faces: { down: { pintar: (p) => franja(p, BRANCO_SOMBRA) }, north: { pintar: (p) => franja(p, BRANCO_SOMBRA, 5, 2) } } });
  for (let k = 0; k < 3; k++) cubo(m, { nome: 'tufo_dir_' + k, grupo: bd, de: [-1.6 + k * 2.8, 12.2, -12.6], ate: [0.4 + k * 2.8, 14.8, -10.8], cor: BRANCO, rot: [0, 0, 45], origem: [-0.6 + k * 2.8, 13.5, -11.7] });
  cubo(m, { nome: 'mao_dir', grupo: bd, de: [-7.4, 17.6, -12.4], ate: [-3.0, 22.0, -8.6], cor: CINZA, rot: [0, 0, -12], origem: [-3, 18, -10] });
  cubo(m, { nome: 'dedo_dir', grupo: bd, de: [-6.8, 21.6, -12.0], ate: [-5.4, 25.2, -10.6], cor: CINZA, rot: [0, 0, 22], origem: [-6, 21.8, -11] });
  // dedos dobrados em volta do cabo (nós dos dedos à frente)
  for (let k = 0; k < 3; k++) cubo(m, { nome: 'dedo_dir_' + k, grupo: bd, de: [-7.9, 17.4 + k * 1.45, -13.2], ate: [-5.6, 18.7 + k * 1.45, -10.4], cor: k % 2 ? CINZA : CINZA_CLARO, rot: [0, 0, -12], origem: [-3, 18, -10],
    faces: { north: { pintar: (p) => p.linhaH(0, p.w - 1, p.h - 1, CINZA_ESC) } } });
  cubo(m, { nome: 'polegar_dir', grupo: bd, de: [-3.6, 20.8, -12.0], ate: [-2.2, 23.0, -10.6], cor: CINZA_CLARO, rot: [0, 0, -20], origem: [-3, 21, -11] });
  // Leque: cabo e amarração roxa listrada, folhas em leque subindo para trás do ombro esquerdo (−X).
  cubo(m, { nome: 'leque_cabo', grupo: bd, de: [-6.4, 17.0, -9.8], ate: [-4.8, 23.0, -8.2], cor: '#7a5a32', rot: [0, 0, 38], origem: [-5.6, 20, -9] });
  cubo(m, { nome: 'leque_laco', grupo: bd, de: [-9.4, 21.0, -10.0], ate: [-6.0, 25.0, -6.6], cor: ROXO, escala: 3, rot: [0, 0, 38], origem: [-7.7, 23, -8.3],
    faces: { north: { pintar: (p) => { onda(p, 0.3, LARANJA, 0.12); onda(p, 0.7, AZUL, 0.12, 2); } } } });
  const folha = (p) => {
    for (let y = 0; y < p.h; y += 3) { p.px(0, y, VERDE_ESC); p.px(p.w - 1, y + 1, VERDE_ESC); }
    p.ret(Math.floor(p.w / 2), 0, 1, p.h, VERDE_CLARO);
  };
  [[4, 15.5], [22, 16.5], [40, 17], [58, 16], [76, 14.5], [94, 12]].forEach(([ang, comp], i) => {
    const z0 = -6.6 + i * 0.25, inc = { rot: [-14, 0, ang], origem: [-8.8, 24, -6.2] };
    [[0, 0.55, 2.6], [0.55, 0.85, 1.8], [0.85, 1, 0.9]].forEach(([a, b, w], k) => cubo(m, { nome: `folha_${i}_${k}`, grupo: bd, de: [-8.8 - w, 24 + comp * a, z0], ate: [-8.8 + w, 24 + comp * b, z0 + 0.8],
      cor: i % 2 ? VERDE : VERDE_CLARO, escala: 3, ...inc, faces: { north: { pintar: folha }, south: { pintar: folha } } }));
    // dentes laterais (folha recortada)
    for (const sx of [1, -1]) cubo(m, { nome: `folha_${i}_dente_${sx > 0 ? 'a' : 'b'}`, grupo: bd, de: [-8.8 + sx * 2.4 - 0.6, 24 + comp * 0.35, z0 + 0.1], ate: [-8.8 + sx * 2.4 + 0.6, 24 + comp * 0.35 + 2.4, z0 + 0.7],
      cor: VERDE_ESC, ...inc });
  });
  // Braço esquerdo descendo até o chão, mão cinza de dedos compridos, tufos no punho.
  const be = 'braco_esq';
  cubo(m, { nome: 'braco_esq', grupo: be, de: [-14.2, 6.0, -6.2], ate: [-8.4, 21.6, 0.4], cor: BRANCO, rot: [-8, 0, -6], origem: [-9.5, 21, 0],
    faces: { north: { pintar: (p) => franja(p, BRANCO_SOMBRA, 5, 3) } } });
  for (let k = 0; k < 3; k++) cubo(m, { nome: 'tufo_esq_' + k, grupo: be, de: [-15.2 + k * 2.4, 4.6, -8.4], ate: [-13.4 + k * 2.4, 7.0, -6.6], cor: BRANCO, rot: [0, 0, 45], origem: [-14.3 + k * 2.4, 5.8, -7.5] });
  cubo(m, { nome: 'mao_esq', grupo: be, de: [-16.0, 0.6, -10.4], ate: [-9.0, 6.4, -4.6], cor: CINZA, escala: 3, faces: { north: { pintar: (p) => { for (let k = 1; k < 4; k++) p.ret(Math.round(p.w * k / 4), Math.round(p.h * 0.35), 1, p.h, CINZA_ESC); } } } });
  for (let k = 0; k < 4; k++) cubo(m, { nome: 'dedo_esq_' + k, grupo: be, de: [-15.8 + k * 1.75, 0, -12.6], ate: [-14.4 + k * 1.75, 1.6, -9.8], cor: CINZA });

  // Pernas curtas brancas e pés cinza (dedos fechados) à frente.
  const perna = { nome: 'perna_dir', grupo: 'perna_dir', de: [2.4, 1.6, -7.0], ate: [8.8, 7.0, 0.6], cor: BRANCO, faces: { north: { pintar: (p) => franja(p, BRANCO_SOMBRA, 4, 2) } } };
  const pe = { nome: 'pe_dir', grupo: 'perna_dir', de: [2.2, 0, -11.0], ate: [8.6, 3.2, -1.0], cor: CINZA, escala: 3, faces: { north: { pintar: (p) => { for (let k = 1; k < 4; k++) p.ret(Math.round(p.w * k / 4), 0, 1, p.h, CINZA_ESC); } }, up: { pintar: (p) => { for (let k = 1; k < 4; k++) p.ret(Math.round(p.w * k / 4), 0, 1, Math.round(p.h * 0.4), CINZA_ESC); } } } };
  for (const c of [perna, pe]) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'perna_esq')); }

  // Desmaio: o gerador ergue a raiz pela ponta mais distante em −X (leque/mão); baixa o corpo até o
  // flanco encostar no chão.
  const desce = Math.max(0, -P.caixa(m).min[0] * 0.9 - 11.0);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]]),
    // leque gira para cima do corpo deitado (o alto do braço direito vai para +X, que no tombo aponta para o céu)
    P.rot('braco_dir', [[0, 0, 0, 0], [0.8, 0, 0, -75], [1.2, 0, 0, -75]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca',
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_esq', -1]], extras: { faint: desmaio }, andar: 'pernas', passo: 18,
  });
  return m;
}
module.exports = { montar };
