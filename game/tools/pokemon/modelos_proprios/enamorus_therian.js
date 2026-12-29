'use strict';
// Enamorus (#905), Forma Totem — quadrúpede tipo tartaruga: corpo rosa coberto por uma "carapaça" de nuvem
// cinza-branca fofa; pescoço rosa longo e esticado para a frente com cabeça de focinho comprido (ponta
// branca), olho amarelo, pintas magenta no alto da cabeça e a antena branca em laço de coração; cauda-
// serpente rosa-malva enrolada sobre a nuvem com corações magenta, erguendo a cabeça de cobra; quatro patas
// rosa curtas, abertas e rasteiras, com pés magenta de garras. Ajudantes (coração, nuvem, laço) de enamorus.js.
// Referência: arte oficial da forma (só olhada).
const P = require('./lib/proprio');
const E = require('./enamorus');
const { cubo, grupo, elipsoide } = P;
const { tubo, ROSA, ROSA_CL, MAGENTA, BRANCO, AMARELO } = E;

// Tubo de rotação correta (lib/a4_formas) para as patas abertas e a cobra enrolada.
const A4 = require('./lib/a4_formas');
const MALVA = '#b8708e';
const MALVA_ESC = '#8a4a68';
const D = -2.4; // corpo mais baixo e rasteiro (tartaruga), patas curtas abertas para os lados

function montar() {
  const m = P.criar('enamorus_therian', { semente: 9051 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8 + D, 0], 'raiz');
  grupo(m, 'cabeca', [0, 16 + D, -12], 'corpo');
  grupo(m, 'cauda', [0, 14 + D, 4], 'corpo');
  const pernas = [['pd_dir', 4.6, -5.0], ['pd_esq', -4.6, -5.0], ['pt_dir', 4.6, 5.0], ['pt_esq', -4.6, 5.0]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 5, z], 'raiz');

  // Corpo rosa e carapaça de nuvem em volta.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 8.6 + D, 0], raios: [5.2, 3.6, 7.4], passo: 0.9, cor: ROSA, cor_topo: ROSA_CL });
  E.nuvem(m, 'corpo', [[0, 10.4, 0, 6.6], [5.4, 9.4, -2.6, 3.6], [-5.4, 9.4, -2.6, 3.6], [5.6, 9.2, 3.0, 3.6], [-5.6, 9.2, 3.0, 3.6], [0, 9.6, 7.0, 3.8], [0, 9.8, -6.6, 3.4], [3.0, 12.4, 2.0, 3.6], [-3.0, 12.4, -2.0, 3.6]].map(([x, y, z, r]) => [x, y + D, z, r]));

  // Patas curtas e grossas, abertas para os lados (rasteiras), pés magenta grandes com garras.
  for (const [g, x, z] of pernas) {
    const sx = Math.sign(x), sz = Math.sign(z);
    A4.tubo(m, { nome: g + '_perna', grupo: g, esp: 1, cor: ROSA, pts: [[x, 6.0, z, 3.2], [x + sx * 2.4, 3.6, z + sz * 0.6, 2.8], [x + sx * 3.2, 1.6, z + sz * 0.8, 2.4]] });
    const px = x + sx * 3.2, pz = z + sz * 0.8;
    cubo(m, { nome: g + '_pe', grupo: g, de: [px - 2.2, 0, pz - 2.6], ate: [px + 2.2, 1.8, pz + 1.8], cor: MAGENTA });
    for (let k = 0; k < 3; k++) cubo(m, { nome: `${g}_garra${k}`, grupo: g, de: [px - 1.9 + k * 1.4, 0, pz - 4.0], ate: [px - 1.0 + k * 1.4, 1.0, pz - 2.6], cor: '#f4d0dc', ruido: 0 });
  }

  // Pescoço longo esticado para a frente e para cima; cabeça de focinho comprido.
  tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1, cor: ROSA, pts: [[0, 9.6 + D, -6.0, 3.6], [0, 12.6 + D, -9.6, 3.0], [0, 15.4 + D, -12.0, 2.6]] });
  elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 17.0 + D, -13.0], raios: [2.2, 2.0, 2.6], passo: 0.6, cor: ROSA, cor_topo: ROSA_CL,
    mundo: (x, y, z) => (y > 18.2 + D && Math.abs(x) < 1.6 && ((Math.round(z * 1.2) % 2) === 0) ? MAGENTA : null) });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.2, 15.6 + D, -19.0], ate: [1.2, 17.6 + D, -14.0], cor: ROSA, rot: [-6, 0, 0], origem: [0, 16.6 + D, -14], escala: 3,
    faces: { north: { pintar: (p) => p.preencher(BRANCO) }, up: { pintar: (p) => p.ret(0, 0, p.w, 2, BRANCO) } } });
  for (const s of [1, -1]) cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [s * 1.9 - 0.3, 17.2 + D, -14.6], ate: [s * 1.9 + 0.3, 18.4 + D, -12.8], cor: AMARELO, ruido: 0,
    faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { p.preencher(AMARELO); p.ret(0, 0, p.w, 1, '#4a2a30'); p.px(Math.round(p.w / 2), Math.round(p.h / 2), '#3a2a20'); } } } });
  E.laco(m, 'cabeca', 0, 18.6 + D, -11.4, 1.0);

  // Cauda-serpente rosa-malva com corações magenta: enrolada em espiral deitada sobre a nuvem, depois
  // sobe em "S" e ergue uma cabeça de cobra arredondada olhando para a frente.
  const coracaoSeg = (i) => (i % 2 ? undefined : E.pintCauda);
  const yb = 12.8 + D + 0.6;
  const pts = [];
  for (let i = 0; i <= 22; i++) { const t = i / 22, a = t * Math.PI * 3.2, r = 5.0 - t * 2.4; pts.push([Math.sin(a) * r, yb + t * 1.4, 2.0 - Math.cos(a) * r, 2.2]); }
  const u = pts[pts.length - 1];
  pts.push([u[0] * 0.6, yb + 3.2, u[2] - 0.6, 2.0], [0, yb + 5.6, 0.6, 1.9], [0, yb + 7.4, -1.0, 1.8]);
  pts.forEach((q, i) => { if (i) A4.tubo(m, { nome: 'cauda_' + i, grupo: 'cauda', esp: 1, escala: 3, cor: i < 6 ? MALVA_ESC : MALVA, faces: coracaoSeg(i), pts: [pts[i - 1], q] }); });
  const cab = elipsoide(m, { nome: 'cobra_cabeca', grupo: 'cauda', centro: [0, yb + 8.6, -2.0], raios: [2.2, 1.8, 2.8], passo: 0.5, cor: MALVA_ESC, cor_topo: MALVA });
  for (const sx of [1, -1]) {
    const x = sx * 1.1, y = yb + 9.0, z = P.frente(cab, x, y);
    cubo(m, { nome: 'cobra_olho_' + (sx > 0 ? 'a' : 'b'), grupo: 'cauda', de: [x - 0.6, y - 0.5, z - 0.3], ate: [x + 0.6, y + 0.5, z + 0.3], cor: MAGENTA, escala: 6, ruido: 0,
      faces: { north: { pintar: (p) => { p.preencher(MAGENTA); p.ret(Math.floor(p.w / 2) - 1, 1, 2, p.h - 2, '#2a1a24'); } } } });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['pd_dir', 1], ['pt_esq', 1], ['pd_esq', -1], ['pt_dir', -1]], andar: 'pernas', passo: 18,
  });
  return m;
}
module.exports = { montar };
