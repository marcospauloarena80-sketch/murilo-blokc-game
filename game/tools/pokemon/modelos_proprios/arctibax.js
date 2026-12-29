'use strict';
// Arctibax (#997) — dragãozinho de gelo agachado, azul-acinzentado, corpo inclinado para a frente e
// cauda comprida: cabeça com máscara de gelo (viseira clara sobre o olho amarelo grande e uma mandíbula
// de gelo em gancho apontando para baixo), peito com placa cinza, braços curtos com duas garras
// laranja compridas e curvas, coxas fortes e pés com unhas claras; nas costas uma barbatana escura de
// onde saem lâminas de gelo claras (uma alta e reta, outras inclinadas). Família de Frigibax/Baxcalibur.
// Referência: arte oficial #997 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { decal } = require('./lib/lote_a1');
const { cubo, grupo, elipsoide } = P;

const AZUL = '#6684a2';
const AZUL_CL = '#88a6c2';
const AZUL_ESC = '#46597a';
const BARB = '#34405a';
const GELO = '#d6f0ff';
const GELO_MED = '#a6d6f2';
const GELO_ESC = '#86a8c0';
const CINZA = '#a2a9b2';
const LARANJA = '#f0901e';
const LARANJA_ESC = '#b8600e';
const AMARELO = '#f6c41a';
const PRETO = '#1e2028';
const UNHA = '#d6e2ea';

function montar() {
  const m = P.criar('arctibax', { semente: 997 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 6, 2], 'raiz');
  grupo(m, 'cabeca', [0, 18, -6], 'corpo');
  grupo(m, 'braco_dir', [3.6, 13, -6], 'corpo');
  grupo(m, 'braco_esq', [-3.6, 13, -6], 'corpo');
  grupo(m, 'perna_dir', [4.4, 9, 3], 'corpo');
  grupo(m, 'perna_esq', [-4.4, 9, 3], 'corpo');
  grupo(m, 'cauda', [0, 10, 9], 'corpo');
  grupo(m, 'barbatana', [0, 15, 2], 'corpo');

  // Tronco inclinado: quadril atrás, peito mais alto à frente, pescoço curto.
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 10.6, 4.0], raios: [5.6, 5.4, 6.4], passo: 1.0, cor: AZUL_ESC, cor_topo: AZUL });
  const peito = elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 13.4, -2.6], raios: [4.8, 5.4, 5.2], passo: 1.0, cor: AZUL, cor_topo: AZUL_CL });
  elipsoide(m, { nome: 'pescoco', grupo: 'corpo', centro: [0, 17.0, -5.2], raios: [3.6, 3.6, 3.6], passo: 1.0, cor: AZUL, cor_topo: AZUL_CL });
  decal(m, peito, { nome: 'placa_peito', grupo: 'corpo', x: [-3.2, 3.2], y: [9.4, 13.6], cor: AZUL, saliencia: 0.5, pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, CINZA); p.linhaH(1, p.w - 2, Math.round(p.h * 0.55), '#8a929c'); } });

  // Cabeça: crânio azul, viseira de gelo por cima do olho, mandíbula de gelo em gancho.
  elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 20.4, -7.6], raios: [3.8, 3.4, 4.4], passo: 0.9, cor: AZUL, cor_topo: AZUL_CL });
  const olhoLado = (fx) => (p) => { P.elipse(p, p.w * fx, p.h * 0.5, p.w * 0.34, p.h * 0.44, PRETO); P.elipse(p, p.w * fx, p.h * 0.5, p.w * 0.28, p.h * 0.36, AMARELO); P.elipse(p, p.w * (fx + (fx > 0.5 ? 0.05 : -0.05)), p.h * 0.52, p.w * 0.11, p.h * 0.2, PRETO); p.px(Math.round(p.w * fx), Math.round(p.h * 0.32), '#ffffff'); };
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: s > 0 ? [3.1, 19.0, -11.0] : [-3.9, 19.0, -11.0], ate: s > 0 ? [3.9, 21.8, -7.2] : [-3.1, 21.8, -7.2], cor: AZUL_CL, escala: 6, semBorda: true,
    faces: { east: { pintar: olhoLado(0.6) }, west: { pintar: olhoLado(0.4) }, north: { pintar: (p) => { p.preencher(PRETO); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.4, p.h * 0.36, AMARELO); } } } });
  // Viseira: placa clara sobre a testa, que avança em bico curto.
  cubo(m, { nome: 'viseira', grupo: 'cabeca', de: [-3.8, 21.6, -12.4], ate: [3.8, 23.4, -5.6], cor: GELO, escala: 4, rot: [8, 0, 0], origem: [0, 22, -8],
    faces: { north: { pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, GELO_ESC); } }, up: { pintar: (p) => { P.linha(p, Math.round(p.w * 0.5), 0, Math.round(p.w * 0.5), p.h - 1, GELO_MED); } } } });
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'viseira_ponta_dir' : 'viseira_ponta_esq', grupo: 'cabeca', de: [s * 3.4 - 0.9, 21.4, -9.0], ate: [s * 3.4 + 0.9, 23.2, -5.4], cor: GELO_MED, rot: [0, 0, s * -20], origem: [s * 3.4, 22, -7] });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-2.6, 18.8, -12.0], ate: [2.6, 21.6, -9.6], cor: AZUL_CL });
  // Mandíbula de gelo: bloco largo sob o focinho, com gancho apontando para baixo/frente.
  cubo(m, { nome: 'mandibula', grupo: 'cabeca', de: [-3.0, 16.4, -12.8], ate: [3.0, 19.0, -7.0], cor: GELO, escala: 4,
    faces: { north: { pintar: (p) => { p.ret(0, 0, p.w, 1, PRETO); p.ret(Math.round(p.w / 2) - 1, 1, 2, p.h - 1, GELO_MED); } }, east: { pintar: (p) => p.ret(0, 0, p.w, 1, PRETO) }, west: { pintar: (p) => p.ret(0, 0, p.w, 1, PRETO) } } });
  F.ponta(m, { nome: 'gancho', grupo: 'cabeca', a: [0, 17.4, -12.0], b: [0, 14.4, -13.4], r0: 3.6, r1: 1.0, n: 2, esp: 0.7, cor: GELO_MED, curva: [0, 0, 0.8] });

  // Braços curtos com duas garras laranja compridas e curvas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', n = s > 0 ? 'dir' : 'esq';
    F.tubo(m, { nome: 'braco_' + n, grupo: g, esp: 1, pts: [[s * 3.4, 13.4, -5.0, 2.6], [s * 4.8, 10.6, -7.6, 2.2], [s * 5.0, 8.4, -8.6, 1.8]], cor: AZUL });
    for (const [dx, k] of [[-0.6, 0], [0.6, 1]]) F.ponta(m, { nome: `garra_${n}_${k}`, grupo: g, a: [s * 5.0 + dx, 8.4, -8.8], b: [s * 5.0 + dx * 1.6, 2.4, -10.4 + k * 0.6], r0: 1.0, r1: 0.35, n: 3, cor: (i) => (i < 1 ? LARANJA_ESC : LARANJA), curva: [0, 1.0, 2.2] });
  }

  // Pernas traseiras: coxa forte, canela, pé com unhas claras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq', n = s > 0 ? 'dir' : 'esq';
    elipsoide(m, { nome: 'coxa_' + n, grupo: g, centro: [s * 4.6, 8.4, 2.4], raios: [2.8, 4.0, 4.0], passo: 1.0, cor: AZUL, cor_topo: AZUL_CL });
    cubo(m, { nome: 'canela_' + n, grupo: g, de: [s * 4.8 - 1.4, 1.0, 2.6], ate: [s * 4.8 + 1.4, 6.0, 5.2], cor: AZUL_ESC, rot: [-14, 0, 0], origem: [s * 4.8, 3.5, 4] });
    cubo(m, { nome: 'pe_' + n, grupo: g, de: [s * 4.8 - 1.8, 0, -0.6], ate: [s * 4.8 + 1.8, 1.4, 4.6], cor: AZUL_ESC });
    for (let k = 0; k < 3; k++) F.ponta(m, { nome: `unha_${n}_${k}`, grupo: g, a: [s * 4.8 + (k - 1) * 1.2, 0.8, -0.4], b: [s * 4.8 + (k - 1) * 1.5, 0.4, -2.0], r0: 0.8, r1: 0.3, n: 1, cor: UNHA });
  }

  // Cauda comprida, afinando para trás.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 0.95, pts: [[0, 10.4, 8.6, 5.2], [0, 9.6, 13.0, 4.0], [0, 8.8, 17.4, 2.8], [0, 8.2, 21.6, 1.6], [0, 8.0, 25.0, 0.6]], cor: (i) => (i < 2 ? AZUL : AZUL_CL) });

  // Barbatana dorsal escura com lâminas de gelo (uma alta e reta, outras inclinadas).
  F.tubo(m, { nome: 'barb', grupo: 'barbatana', esp: 6.6, pts: [[0, 14.6, -2.0, 1.0], [0, 19.6, 0.4, 1.0], [0, 20.6, 4.6, 0.9], [0, 15.4, 9.0, 0.7]], cor: BARB });
  F.tubo(m, { nome: 'gelo_alto', grupo: 'barbatana', esp: 4, pts: [[0, 15.4, 0.8, 1.6], [0, 20.0, 0.3, 1.4], [0, 24.6, -0.2, 0.9], [0, 28.6, -0.6, 0.2]], cor: (i) => (i < 1 ? GELO_MED : GELO) });
  F.tubo(m, { nome: 'gelo_tras', grupo: 'barbatana', esp: 3.6, pts: [[0, 15.8, 4.4, 1.5], [0, 18.8, 6.6, 1.2], [0, 21.4, 8.6, 0.8], [0, 23.4, 10.0, 0.2]], cor: (i) => (i < 1 ? GELO_MED : GELO) });
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'gelo_lado_dir' : 'gelo_lado_esq', grupo: 'barbatana', a: [s * 0.8, 16.0, -1.4], b: [s * 2.6, 22.6, -4.4], r0: 2.2, r1: 0.4, n: 2, esp: 0.8, cor: GELO_MED });

  // Desmaio: braços para dentro (garras não varam o chão).
  const desmaio = [P.rot('braco_esq', [[0, 0, 0, 0], [0.8, -30, 0, -30], [1.2, -30, 0, -30]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['barbatana'],
    pernas: [['perna_dir', 1], ['perna_esq', -1], ['braco_dir', -0.6], ['braco_esq', 0.6]], andar: 'pernas', passo: 22, extras: { faint: desmaio },
  });
  return m;
}
module.exports = { montar };
