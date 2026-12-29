'use strict';
// Urshifu Estilo Golpe Fluido Gigantamax (#892, forma Gmax) — lutador colossal numa pose de kata de
// uma perna só: tronco enorme branco-rosado em pera, de ombros largos; pelo AZUL-MARINHO que escorre como
// nuvem/água — manto pelo lado direito e pelas costas, gavinhas compridas pontudas descendo até o chão,
// tentáculos-onda separados e curvos saindo das costas que envolvem a perna erguida e os braços, e uma cauda de
// pelo que se enrola por baixo do pé erguido; perna direita de apoio branca com tufos azuis e garras
// amarelas; perna esquerda erguida com o joelho à frente, canela branca riscada por 3 listras azuis e pé
// de garras amarelas; braço esquerdo erguido de lado com punho branco e garras amarelas ao alto; braço
// direito com o punho diante do peito; cabeça pequena afundada nos ombros, capuz azul espetado, focinho
// castanho-dourado, e duas nuvenzinhas vermelhas de energia Gigantamax coladas dos lados da cabeça.
// Referência: arte oficial e render HOME da forma (só olhados). Paleta a partir de urshifu_rapid_strike.js.
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const BRANCO = '#f8f6f8';
const ROSADO = '#f1d9e4';
const SOMBRA = '#d9d3e2';
const AZUL = '#2c3fc0';
const AZUL_CL = '#4a63e0';
const AZUL_ESC = '#1a2278';
const AMARELO = '#ecd84a';
const AMARELO_ESC = '#b8a226';
const FOCINHO = '#c48c48';
const PRETO = '#1a1a22';
const VERMELHO = '#e8405e';

// Garras amarelas (pontas) a partir de uma linha de bases.
function garras(m, nome, g, bases, dir, n = 4, r0 = 0.9) {
  return bases.slice(0, n).map((b, i) => F.ponta(m, { nome: `${nome}_${i}`, grupo: g, a: b, b: [b[0] + dir[0], b[1] + dir[1], b[2] + dir[2]], r0, r1: 0.3, n: 1, cor: AMARELO, ruido: 0 }));
}

function montar() {
  const m = P.criar('urshifu_rapid_strike_gmax', { semente: 8922 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 16, 0.5], 'raiz');
  grupo(m, 'cabeca', [1, 32.5, -1], 'corpo');
  grupo(m, 'braco_dir', [7.5, 29.5, 0.5], 'corpo');
  grupo(m, 'braco_esq', [-7.5, 29.5, 0.5], 'corpo');
  grupo(m, 'perna_dir', [3.8, 15, 0.5], 'raiz');
  grupo(m, 'perna_esq', [-3.8, 15, 0.5], 'raiz');
  grupo(m, 'cauda', [-4, 13.5, 2], 'perna_esq');

  // Tronco colossal em pera, branco com ombros rosados.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 23.6, 0.6], raios: [6.4, 8.8, 5.2], passo: 1.0, cor: BRANCO, cor_topo: ROSADO, escala: 2 });
  elipsoide(m, { nome: 'ombros', grupo: 'corpo', centro: [0, 29.8, 0.8], raios: [7.0, 3.2, 4.8], passo: 1.0, cor: ROSADO });
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 16.4, 0.6], raios: [6.4, 3.4, 5.2], passo: 1.0, cor: SOMBRA, cor_topo: BRANCO });
  // Pelo azul pelas costas e pelo lado direito; risco azul em V no peito.
  elipsoide(m, { nome: 'manto_costas', grupo: 'corpo', centro: [0, 25.0, 4.0], raios: [6.0, 8.4, 2.8], passo: 1.0, cor: AZUL_ESC, cor_topo: AZUL });
  elipsoide(m, { nome: 'pelo_peito', grupo: 'corpo', centro: [2.6, 23.4, -3.4], raios: [3.2, 8.0, 3.0], passo: 1.0, cor: AZUL_ESC, cor_topo: AZUL });
  elipsoide(m, { nome: 'manto_lado', grupo: 'corpo', centro: [5.4, 23.0, 0.4], raios: [2.4, 8.0, 4.4], passo: 1.0, cor: AZUL_ESC, cor_topo: AZUL });
  // (riscos do peito: pontas finas encostadas na frente do tronco)
  const frenteT = (x, y) => 0.6 - 5.2 * Math.sqrt(Math.max(0, 1 - (x / 6.4) ** 2 - ((y - 23.6) / 8.8) ** 2)) - 0.1;
  [[-1.4, 30.0, -0.2, 22.4, 1.8], [1.4, 30.0, 0.2, 22.4, 1.8], [-3.6, 27.6, -2.2, 21.8, 1.1], [3.6, 27.6, 2.2, 21.8, 1.1], [0, 22.0, 0, 17.6, 1.4]].forEach(([x0, y0, x1, y1, r], i) =>
    F.ponta(m, { nome: 'peito_risco_' + i, grupo: 'corpo', a: [x0, y0, frenteT(x0, y0)], b: [x1, y1, frenteT(x1, y1)], r0: r, r1: 0.3, n: 2, esp: 0.5, cor: AZUL_ESC }));

  // Aura de água em PLACAS largas (não varetas): juba larga ondulada que escorre da nuca pelas costas e
  // pelo lado direito dele até o chão, e o leque em forma de onda (crista recortada em pontas) do lado
  // esquerdo dele, atrás da perna erguida. Pintura: miolo escuro, faixas claras, pontas mais claras.
  const tri = (v) => { const f = ((v % 1) + 1) % 1; return 1 - Math.abs(2 * f - 1); };
  // leque-onda: setor de raio recortado em pontas, centro no quadril esquerdo
  const onda = (v) => { const f = ((v % 1) + 1) % 1; return Math.sqrt(Math.max(0, 1 - (2 * f - 1) ** 2)); };
  const lequeR = (th) => 8.4 + 2.4 * onda(th / 0.5);
  const lequeDentro = (x, y) => { const r = Math.hypot(x, y), th = Math.atan2(y, x); return th > -0.55 && th < 1.95 && r > 1.5 && r < lequeR(th); };
  const lequeCor = (x, y) => { const r = Math.hypot(x, y), th = Math.atan2(y, x), R = lequeR(th); return r > R - 1.6 ? AZUL_CL : (r < 5 ? AZUL_ESC : (Math.abs(r - 6.2 - 1.2 * Math.sin(th * 5)) < 0.6 ? AZUL_CL : AZUL)); };
  F.placa(m, { nome: 'leque', grupo: 'corpo', s: -1, base: [-6.0, 18.0, 3.6], rot: [0, -28, 0], dentro: lequeDentro, ext: [0, 15, -9, 15], h: 0.6, passo: 0.3, esp: 2.2, cor: AZUL, escala: 3,
    cores: (x, y) => lequeCor(x, y) });
  F.placa(m, { nome: 'leque_fundo', grupo: 'corpo', s: -1, base: [-6.0, 18.0, 5.6], rot: [0, -40, 0], dentro: (x, y) => lequeDentro(x * 1.1, y * 1.1) && x > 3, ext: [0, 14, -8, 14], h: 0.6, passo: 0.3, esp: 1.6, cor: AZUL_ESC, escala: 3 });
  // juba do lado direito: faixa larga que ondula (incha e afina) do ombro até o chão, borda recortada
  const jubaW = (y) => 3.0 + 4.2 * (0.5 + 0.5 * Math.sin((y - 4) * 0.36)) + 1.3 * tri(y / 1.7);
  const jubaDentro = (x, y) => y > 0.6 && y < 36 && x > -1 && x < jubaW(y) * Math.min(1, (36 - y) / 6 + 0.35);
  F.placa(m, { nome: 'juba_lado', grupo: 'corpo', s: 1, base: [8.6, 0, 1.0], rot: [0, -14, 0], dentro: jubaDentro, ext: [-1, 10, 0, 36], h: 0.7, passo: 0.3, esp: 2.0, cor: AZUL, escala: 3,
    cores: (x, y) => (x > jubaW(y) - 1.4 ? AZUL_CL : (tri(y / 5) > 0.75 ? AZUL_ESC : AZUL)) });
  // manto das costas: largo, ondulado, com a barra recortada em pontas pouco acima do chão
  const mantoDentro = (x, y) => { const w = 3.6 + (34 - y) * 0.15 + 1.4 * Math.sin(y * 0.45) + 1.0 * tri(y / 2.2); return Math.abs(x - 1) < w && y < 34 && y > 3.0 + 3.4 * tri((x + 9) / 3.0); };
  F.placa(m, { nome: 'manto_onda', grupo: 'corpo', s: 1, base: [0, 0, 7.4], dentro: mantoDentro, ext: [-9, 11, 2, 34], h: 0.7, passo: 0.3, esp: 2.0, cor: AZUL_ESC, escala: 3,
    cores: (x, y) => (y < 3.0 + 3.4 * tri((x + 9) / 3.0) + 1.4 ? AZUL_CL : (((y + 1.6 * Math.sin(x * 0.7)) % 4.5 + 4.5) % 4.5 < 0.9 ? AZUL_CL : (((y + 1.6 * Math.sin(x * 0.7)) % 4.5 + 4.5) % 4.5 < 2.0 ? AZUL : AZUL_ESC))) });
  // Correntes de água: faixas largas e chatas que espiralam em volta do corpo (sobem de trás para a frente),
  // ondulando e afinando nas pontas. Cada trecho é um cubo achatado tangente à espiral.
  const corrente = (nome, g, c, r0, r1, a0, a1, y0, y1, h0, n) => {
    for (let i = 0; i < n; i++) {
      const t = (i + 0.5) / n, a = a0 + (a1 - a0) * t, r = r0 + (r1 - r0) * t;
      const x = c[0] + Math.sin(a) * r, z = c[1] - Math.cos(a) * r, y = y0 + (y1 - y0) * t + 1.0 * Math.sin(t * Math.PI * 3);
      const L = Math.abs(a1 - a0) * r / n + 0.5, h = h0 * Math.sin(Math.PI * Math.min(1, t * 1.25 + 0.08)) + 0.6;
      cubo(m, { nome: `${nome}_${i}`, grupo: g, de: [x - L / 2, y - h / 2, z - 0.5], ate: [x + L / 2, y + h / 2, z + 0.5], cor: i % 3 === 1 ? AZUL_CL : AZUL,
        rot: [0, -a * 180 / Math.PI, 0], origem: [x, y, z], semBorda: true, escala: 3,
        faces: { north: { pintar: (p) => p.ret(0, 0, p.w, 1, AZUL_CL) }, south: { pintar: (p) => p.ret(0, 0, p.w, 1, AZUL_CL) } } });
    }
  };
  corrente('corrente_a', 'corpo', [0, 0.6], 8.6, 9.6, Math.PI * 0.9, Math.PI * 2.2, 13.0, 27.0, 3.2, 18);
  corrente('corrente_b', 'corpo', [0, 0.6], 9.2, 10.4, Math.PI * 0.1, Math.PI * -1.1, 18.0, 31.0, 2.6, 16);

  // Perna direita de apoio: coxa grossa, canela branca com tufos azuis, pé de garras amarelas.
  elipsoide(m, { nome: 'coxa_dir', grupo: 'perna_dir', centro: [4.2, 12.4, 0.6], raios: [4.0, 4.6, 4.2], passo: 1.0, cor: SOMBRA, cor_topo: BRANCO });
  cubo(m, { nome: 'canela_dir', grupo: 'perna_dir', de: [2.0, 1.8, -1.6], ate: [6.6, 9.6, 2.8], cor: BRANCO, escala: 2 });
  F.ponta(m, { nome: 'tufo_canela_dir', grupo: 'perna_dir', a: [6.4, 8.0, 0.4], b: [8.6, 3.4, 0.8], r0: 2.4, r1: 0.3, n: 2, esp: 0.5, cor: AZUL });
  F.ponta(m, { nome: 'tufo_canela_dir2', grupo: 'perna_dir', a: [2.4, 6.0, -1.6], b: [2.8, 2.6, -2.6], r0: 1.4, r1: 0.3, n: 1, esp: 0.5, cor: AZUL_ESC });
  cubo(m, { nome: 'pe_dir', grupo: 'perna_dir', de: [1.6, 0, -3.8], ate: [7.0, 2.0, 2.8], cor: BRANCO });
  garras(m, 'garra_pe_dir', 'perna_dir', [[2.4, 1.0, -3.6], [3.9, 1.0, -3.6], [5.4, 1.0, -3.6], [6.6, 1.0, -3.2]], [0, -0.2, -2.4], 4, 1.2);

  // Perna esquerda erguida bem alto (joelho na altura do peito), canela listrada pendendo, pé de garras.
  F.tubo(m, { nome: 'coxa_esq', grupo: 'perna_esq', esp: 1, escala: 2, cor: BRANCO, pts: [[-4.2, 15.0, 0.4, 5.8], [-4.8, 21.0, -3.4, 5.2], [-5.0, 26.0, -6.6, 4.6]] });
  elipsoide(m, { nome: 'joelho_esq', grupo: 'perna_esq', centro: [-5.0, 26.4, -7.6], raios: [2.8, 2.6, 2.8], camadas: 4, cor: BRANCO, cor_topo: ROSADO });
  cubo(m, { nome: 'canela_esq', grupo: 'perna_esq', de: [-7.2, 17.2, -10.0], ate: [-2.8, 26.4, -5.8], cor: BRANCO, escala: 3,
    faces: { north: { pintar: (p) => { for (let k = 0; k < 3; k++) { const x0 = Math.round(p.w * (0.2 + k * 0.28)); P.linha(p, x0, Math.round(p.h * 0.05), x0 - 2, Math.round(p.h * 0.8), AZUL); P.linha(p, x0 + 1, Math.round(p.h * 0.05), x0 - 1, Math.round(p.h * 0.8), AZUL); } } },
      west: { pintar: (p) => { for (let k = 0; k < 2; k++) { const x0 = Math.round(p.w * (0.3 + k * 0.35)); P.linha(p, x0, Math.round(p.h * 0.1), x0 - 1, Math.round(p.h * 0.75), AZUL); } } } } });
  cubo(m, { nome: 'tornozelo_esq', grupo: 'perna_esq', de: [-7.6, 15.6, -10.4], ate: [-2.4, 17.4, -5.4], cor: AZUL_ESC });
  cubo(m, { nome: 'pe_esq', grupo: 'perna_esq', de: [-7.4, 13.4, -11.6], ate: [-2.6, 15.6, -6.0], cor: BRANCO });
  garras(m, 'garra_pe_esq', 'perna_esq', [[-6.8, 14.0, -11.2], [-5.6, 14.0, -11.4], [-4.4, 14.0, -11.4], [-3.2, 14.0, -11.2]], [0, -2.4, -1.0], 4, 1.2);
  // Cauda de pelo que se enrola por baixo do pé erguido.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 0.5, escala: 2, cor: (i) => (i % 2 ? AZUL : AZUL_ESC),
    pts: [[-4.0, 13.6, 2.0, 3.2], [-7.6, 10.6, 0.4, 3.0], [-9.8, 10.0, -3.4, 2.4], [-10.0, 11.4, -7.4, 1.8], [-8.4, 12.6, -10.4, 1.0], [-6.0, 13.0, -11.6, 0.4]] });

  // Braço esquerdo erguido de lado: ombro, braço horizontal, antebraço para cima, punho com garras.
  elipsoide(m, { nome: 'ombro_esq', grupo: 'braco_esq', centro: [-8.0, 29.6, 0.6], raios: [3.6, 3.8, 3.8], passo: 1.0, cor: ROSADO, cor_topo: BRANCO });
  F.tubo(m, { nome: 'braco_esq', grupo: 'braco_esq', esp: 1, escala: 2, cor: BRANCO, pts: [[-9.0, 30.0, 0.4, 5.0], [-13.6, 31.6, 0.0, 4.6]] });
  F.tubo(m, { nome: 'antebraco_esq', grupo: 'braco_esq', esp: 1, escala: 2, cor: BRANCO, pts: [[-14.0, 30.0, 0.0, 4.4], [-14.2, 35.4, -0.6, 4.0]] });
  cubo(m, { nome: 'pulso_esq', grupo: 'braco_esq', de: [-16.4, 34.0, -2.8], ate: [-12.0, 35.6, 1.6], cor: AZUL_ESC });
  elipsoide(m, { nome: 'punho_esq', grupo: 'braco_esq', centro: [-14.2, 37.2, -0.6], raios: [2.2, 2.0, 2.2], camadas: 4, cor: BRANCO, cor_topo: ROSADO });
  garras(m, 'garra_mao_esq', 'braco_esq', [[-12.6, 37.8, -1.8], [-12.4, 37.8, -0.6], [-12.6, 37.8, 0.6], [-13.0, 38.6, -0.6]], [2.4, 0.9, 0], 4, 1.3);

  // Braço direito: ombro, braço descendo, antebraço trazendo o punho diante do peito.
  elipsoide(m, { nome: 'ombro_dir', grupo: 'braco_dir', centro: [8.0, 29.4, 0.6], raios: [3.6, 3.8, 3.8], passo: 1.0, cor: ROSADO, cor_topo: BRANCO });
  F.tubo(m, { nome: 'braco_dir', grupo: 'braco_dir', esp: 1, escala: 2, cor: BRANCO, pts: [[8.8, 29.0, 0.4, 4.8], [9.4, 23.4, -2.6, 4.4]] });
  F.tubo(m, { nome: 'antebraco_dir', grupo: 'braco_dir', esp: 1, escala: 2, cor: BRANCO, pts: [[9.4, 23.4, -2.6, 4.2], [6.2, 24.6, -8.6, 3.6]] });
  cubo(m, { nome: 'pulso_dir', grupo: 'braco_dir', de: [3.8, 23.2, -9.6], ate: [8.0, 26.2, -8.2], cor: AZUL_ESC });
  elipsoide(m, { nome: 'punho_dir', grupo: 'braco_dir', centro: [5.8, 24.8, -10.8], raios: [2.2, 2.0, 1.8], camadas: 4, cor: BRANCO, cor_topo: ROSADO });
  garras(m, 'garra_mao_dir', 'braco_dir', [[4.4, 23.8, -12.0], [5.4, 23.6, -12.2], [6.4, 23.6, -12.2], [7.4, 23.8, -12.0]], [0, -2.8, -0.9], 4, 1.3);

  // Cabeça afundada nos ombros: capuz azul-escuro que cobre topo, nuca e lados, máscara azul-escura sobre
  // os olhos (fendas claras), focinho castanho-dourado saliente e chifres do capuz altos.
  const cab = elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [1.0, 34.6, -1.6], raios: [4.0, 3.6, 3.8], passo: 0.7, cor: AZUL_ESC, cor_topo: AZUL });
  const zf = P.frente(cab, 1.0, 34.0);
  elipsoide(m, { nome: 'capuz', grupo: 'cabeca', centro: [1.0, 35.8, -0.6], raios: [4.8, 3.4, 4.6], passo: 0.7, cor: AZUL_ESC, cor_topo: AZUL, chao: 33.0 });
  cubo(m, { nome: 'capuz_aba', grupo: 'cabeca', de: [-3.4, 36.0, zf - 0.8], ate: [5.4, 37.6, zf + 1.2], cor: AZUL_ESC });
  for (const s of [1, -1]) cubo(m, { nome: 'capuz_face_' + (s > 0 ? 'd' : 'e'), grupo: 'cabeca', de: [1.0 + s * 3.8 - 1.0, 31.2, zf + 0.2], ate: [1.0 + s * 3.8 + 1.0, 36.4, zf + 2.6], cor: AZUL_ESC });
  cubo(m, { nome: 'mascara', grupo: 'cabeca', de: [-2.4, 33.4, zf - 0.6], ate: [4.4, 36.0, zf + 0.6], cor: '#141a50', escala: 4, ruido: 0,
    faces: { north: { pintar: (p) => { for (const fx of [0.25, 0.75]) { const x = Math.round(p.w * fx), y = Math.round(p.h * 0.4); p.ret(x - 3, y, 6, 2, '#ff3a4a'); p.ret(x + (fx < 0.5 ? 1 : -3), y - 1, 2, 1, '#ff3a4a'); p.px(x, y, '#ffe0e0'); } } } } });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-0.6, 31.6, zf - 3.0], ate: [2.6, 33.8, zf - 0.2], cor: FOCINHO, rot: [-14, 0, 0], origem: [1.0, 33.0, zf - 0.4],
    faces: { north: { pintar: (p) => p.ret(0, Math.round(p.h * 0.62), p.w, 1, '#7a4a20') } } });
  F.ponta(m, { nome: 'focinho_bico', grupo: 'cabeca', a: [1.0, 33.2, zf - 2.8], b: [1.0, 33.6, zf - 4.4], r0: 2.2, r1: 0.6, n: 1, cor: FOCINHO });
  [[-1.4, 0.4, 41.6], [0.4, 0.8, 40.4], [3.4, 0.4, 42.0], [1.8, 1.2, 39.6], [-2.6, 0.0, 38.4], [4.6, 0.0, 38.6]].forEach(([x, k, yt], i) =>
    F.ponta(m, { nome: 'capuz_esp_' + i, grupo: 'cabeca', a: [x, 36.6, -0.6 + k], b: [x * 1.2 - 0.2, yt, 1.0 + k], r0: 2.0, r1: 0.3, n: 2, esp: 0.6, cor: (j) => (j < 1 ? AZUL_ESC : AZUL) }));
  // Juba da nuca: faixa larga e achatada descendo pelas costas até o manto.
  F.tubo(m, { nome: 'juba_nuca', grupo: 'cabeca', esp: 0.45, escala: 2, cor: (i) => (i % 2 ? AZUL : AZUL_ESC),
    pts: [[1.0, 36.0, 1.2, 6.4], [0.8, 33.0, 4.4, 7.4], [0.6, 29.0, 6.6, 8.0]] });
  // Nuvenzinhas vermelhas Gigantamax coladas aos lados da cabeça (espiral de cubinhos).
  for (const s of [1, -1]) {
    const c0 = [1.0 + s * 3.4, 36.2, -1.2];
    for (let i = 0; i < 6; i++) {
      const a = i * 65 * Math.PI / 180, r = 0.4 + i * 0.22, t = 0.55;
      const c = [c0[0] + s * Math.cos(a) * r, c0[1] + Math.sin(a) * r + i * 0.15, c0[2]];
      cubo(m, { nome: `gmax_${s > 0 ? 'dir' : 'esq'}_${i}`, grupo: 'cabeca', de: [c[0] - t, c[1] - t, c[2] - t], ate: [c[0] + t, c[1] + t, c[2] + t], cor: i % 2 ? VERMELHO : P.mult(VERMELHO, 0.85), ruido: 0 });
    }
  }

  // Braços um pouco mais junto ao tronco (figura menos atarracada).
  for (const c of m.cubos) if (/^braco_(dir|esq)$/.test(c.grupo)) { const d = c.grupo === 'braco_dir' ? -1.2 : 1.2; for (const v of [c.from, c.to, c.origem]) if (v) v[0] += d; }
  for (const g of m.grupos) if (/^braco_(dir|esq)$/.test(g.nome)) g.origem[0] += g.nome === 'braco_dir' ? -1.2 : 1.2;

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['perna_dir', 0.4], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'pernas', passo: 16,
  });
  return m;
}
module.exports = { montar };
