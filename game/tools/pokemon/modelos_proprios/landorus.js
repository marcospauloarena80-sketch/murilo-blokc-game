'use strict';
// Landorus (#645, forma Encarnada) — gênio da terra flutuando numa nuvem cinza-clara: tronco laranja
// musculoso e largo nos ombros, braços cruzados no peito, manchas rosadas arredondadas nos ombros,
// antebraços e peito; cabeça pequena laranja com o "turbante" branco em forma de tora atravessado no alto,
// espinhos vermelhos em coroa na testa, olhar bravo, boca aberta com presas e bigodão branco caindo para
// os lados; a cintura some dentro da nuvem; cauda marrom grossa e nodosa que sai das costas, sobe pelo
// lado direito acima da cabeça e cai em gancho, com manchas rosadas. Referência: arte oficial (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const LARANJA = '#f08a3e';
const LARANJA_CL = '#fba760';
const LARANJA_ESC = '#bf5c26';
const ROSA = '#d8606c';
const ROSA_ESC = '#b4475a';
const BRANCO = '#ffffff';
const BRANCO_SOMBRA = '#e8ebf2';
const NUVEM = '#cdd3de';
const NUVEM_CL = '#ffffff';
const MARROM = '#7c6859';
const MARROM_ESC = '#5e4e43';
const VERMELHO = '#c8343a';
const PRETO = '#221a1a';

function montar() {
  const m = P.criar('landorus', { semente: 645 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 10, 0], 'raiz');
  grupo(m, 'cabeca', [0, 23, -0.5], 'corpo');
  grupo(m, 'bracos', [0, 20, -1], 'corpo');
  grupo(m, 'cauda', [1.5, 13, 3.5], 'corpo');

  // Nuvem: cacho de bolotas cinza-claras, mais escuras embaixo.
  A.nuvem(m, { nome: 'nuvem', grupo: 'corpo', cor: NUVEM, cor_topo: NUVEM_CL, chao: 0.6, bolas: [
    [0, 6, 0.5, 7.4, 4.6, 6.4], [-5.6, 4.6, 1.2, 4.4, 3.8, 4.4], [5.2, 6.4, -0.6, 4.6, 4.2, 4.4], [2, 3.2, 3.4, 5.2, 2.8, 4.4],
    [-2.4, 9.2, -1.8, 4.4, 3.2, 4.2], [3.6, 9.6, 2.4, 4, 3, 3.6], [-4, 2.4, -2.6, 3.6, 2.2, 3.2]] });
  F.ponta(m, { nome: 'fiapo', grupo: 'corpo', a: [-3.4, 1.6, 2], b: [-6.4, 0.6, 5.2], r0: 1.6, r1: 0.5, cor: NUVEM });

  // Tronco: cintura entrando na nuvem e peito largo.
  const spots = [[5.8, 21.6, -1.6, 2.0], [-5.8, 21.6, -1.6, 2.0], [6.8, 19, 1.4, 1.6], [-6.8, 19, 1.4, 1.6], [2.6, 15.4, -3.6, 1.2], [-2.8, 14.2, -3.4, 1.0],
    [0, 13.0, -3.6, 0.9], [4.2, 22.4, 2.8, 1.4], [-4.2, 22.4, 2.8, 1.4]];
  const corpoBase = (x, y) => (y < 13 ? P.mistura(LARANJA_ESC, LARANJA, Math.max(0, (y - 10) / 3)) : null);
  const cint = elipsoide(m, { nome: 'cintura', grupo: 'corpo', centro: [0, 14.2, 0], raios: [4.4, 4.6, 3.6], passo: 0.9, cor: LARANJA, cor_topo: LARANJA_CL });
  const peito = elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 19.6, -0.2], raios: [8.2, 4.2, 4.8], passo: 0.9, cor: LARANJA, cor_topo: LARANJA_CL });
  F.pintarCubos(m, cint.cubos.concat(peito.cubos), A.manchas(spots, ROSA, corpoBase));

  // Braços cruzados: ombro → cotovelo junto ao corpo → antebraço atravessado no peito (o direito por cima).
  const braco = (s, zf) => {
    const g = 'bracos';
    const pts = [[7.0 * s, 21.2, -0.4, 4.0], [7.4 * s, 16.8, -2.8, 3.8], [-4.0 * s, 19.8, zf, 3.6]];
    const seg = A.segs(m, { nome: s > 0 ? 'braco_dir' : 'braco_esq', grupo: g, pts, esp: 1, cor: (i) => (i ? LARANJA_CL : LARANJA),
      pintar: (i) => (p, face) => { if (i === 1 && (face === 'north' || face === 'up')) { P.elipse(p, p.w * 0.6, p.h * 0.5, p.w * 0.16, p.h * 0.32, ROSA); P.elipse(p, p.w * 0.25, p.h * 0.45, p.w * 0.08, p.h * 0.14, ROSA); } } });
    void seg;
    elipsoide(m, { nome: s > 0 ? 'punho_dir' : 'punho_esq', grupo: g, centro: [-4.8 * s, 20.0, zf + 0.4], raios: [2.0, 2.0, 1.8], camadas: 3, cor: LARANJA, cor_topo: LARANJA_CL });
  };
  braco(1, -5.4); braco(-1, -4.6);
  // ombros redondos com mancha.
  for (const s of [1, -1]) {
    const om = elipsoide(m, { nome: s > 0 ? 'ombro_dir' : 'ombro_esq', grupo: 'corpo', centro: [7.2 * s, 21.6, -0.2], raios: [3.4, 3.0, 3.4], camadas: 4, cor: LARANJA, cor_topo: LARANJA_CL });
    F.pintarCubos(m, om.cubos, A.manchas([[8.4 * s, 22.6, -2.6, 2.0], [9.8 * s, 21, 0.8, 1.5], [6.0 * s, 24.0, 0.4, 1.3]], ROSA));
  }

  // Cabeça pequena, encaixada entre os ombros.
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 25.4, -1.2], raios: [3.6, 3.3, 3.2], passo: 0.8, cor: LARANJA, cor_topo: LARANJA_CL });
  A.decal(m, cab, { nome: 'olhos', grupo: 'cabeca', x: [-2.8, 2.8], y: [25.6, 27.6], cor: LARANJA, saliencia: 0.3, escala: 6, pintar: (p) => {
    for (const s of [-1, 1]) {
      const cx = p.w / 2 + s * p.w * 0.27;
      P.elipse(p, cx, p.h * 0.6, p.w * 0.15, p.h * 0.3, BRANCO);
      P.elipse(p, cx - s * p.w * 0.03, p.h * 0.62, p.w * 0.06, p.h * 0.2, PRETO);
      for (let k = 0; k < p.w * 0.36; k++) { const x = Math.round(cx - s * p.w * 0.18 + s * k); const y = Math.round(p.h * 0.12 + k * 0.32); p.ret(x, y, 1, 2, LARANJA_ESC); }
    }
  } });
  // Boca aberta com presas.
  A.decal(m, cab, { nome: 'boca', grupo: 'cabeca', x: [-1.6, 1.6], y: [22.6, 24.6], cor: LARANJA, saliencia: 0.5, escala: 6, pintar: (p) => {
    P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.42, p.h * 0.42, '#5a1e22');
    P.elipse(p, p.w / 2, p.h * 0.8, p.w * 0.22, p.h * 0.16, '#d0606a');
    p.ret(Math.round(p.w * 0.18), Math.round(p.h * 0.12), 2, 4, BRANCO); p.ret(Math.round(p.w * 0.72), Math.round(p.h * 0.12), 2, 4, BRANCO);
  } });
  // Bigodão branco: duas mechas grossas saindo do focinho e caindo para os lados.
  for (const s of [1, -1]) {
    A.segs(m, { nome: s > 0 ? 'bigode_dir' : 'bigode_esq', grupo: 'cabeca', esp: 0.8, cor: (i) => (i ? BRANCO : BRANCO_SOMBRA),
      pts: [[0.6 * s, 24.9, -4.6, 2.0], [3.2 * s, 24.9, -4.2, 2.8], [5.4 * s, 23.6, -3.2, 2.6], [6.4 * s, 21.6, -2.4, 1.6]] });
  }
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.1, 24.4, -4.9], ate: [1.1, 25.8, -3.6], cor: LARANJA_ESC });

  // Turbante branco em tora atravessado no alto da cabeça (prisma octogonal), pontas com anel cinza.
  const tora = (de, ate) => cubo(m, { nome: 'tora_' + de[1], grupo: 'cabeca', de, ate, cor: BRANCO, escala: 2,
    faces: { east: { cor: BRANCO_SOMBRA, pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w * 0.3, p.h * 0.3, BRANCO) }, west: { cor: BRANCO_SOMBRA, pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w * 0.3, p.h * 0.3, BRANCO) },
      down: { cor: BRANCO_SOMBRA } } });
  tora([-8.2, 27.4, -2.0], [8.2, 31.6, 2.2]);
  tora([-8.4, 28.0, -2.7], [8.4, 31.0, 2.9]);
  tora([-7.6, 26.8, -1.5], [7.6, 32.2, 1.7]);
  // Coroa de espinhos vermelhos na testa, à frente do turbante.
  [[-2.6, 27.4, -15], [-1.0, 27.9, -5], [1.0, 27.9, 5], [2.6, 27.4, 15]].forEach(([x, y, r], i) =>
    F.ponta(m, { nome: 'espinho_' + i, grupo: 'cabeca', a: [x, y, -3.6], b: [x + Math.sin(r * Math.PI / 180) * 1.6, y + 1.4, -5.2], r0: 1.0, r1: 0.3, cor: VERMELHO, n: 2 }));

  // Cauda marrom nodosa: sai das costas, sobe pelo lado direito acima da cabeça e cai em gancho.
  const pts = [[1.4, 13, 3.4, 4.0], [6.4, 14.2, 6.6, 5.0], [11.0, 18.6, 7.4, 5.6], [13.4, 25, 6.8, 5.8], [13.0, 31.4, 5.0, 5.6], [10.2, 35.8, 3.0, 5.0], [6.0, 37.0, 1.8, 4.4], [3.0, 34.4, 1.2, 3.6]];
  A.segs(m, { nome: 'cauda', grupo: 'cauda', pts, esp: 0.9, cor: (i) => (i % 2 ? MARROM : MARROM_ESC),
    pintar: (i) => (p, face) => {
      if (i === 2 && (face === 'east' || face === 'north')) P.elipse(p, p.w * 0.5, p.h * 0.45, p.w * 0.3, p.h * 0.18, ROSA);
      if (i === 4 && (face === 'east' || face === 'up' || face === 'north')) P.elipse(p, p.w * 0.4, p.h * 0.55, p.w * 0.28, p.h * 0.2, ROSA);
      if (i === 5 && (face === 'south' || face === 'east')) P.elipse(p, p.w * 0.6, p.h * 0.4, p.w * 0.24, p.h * 0.2, ROSA);
    } });
  // ponta da cauda: bolota com a extremidade rosada.
  elipsoide(m, { nome: 'cauda_ponta', grupo: 'cauda', centro: [2.6, 33.2, 1.2], raios: [2.2, 2.2, 2.2], camadas: 3, cor: ROSA_ESC, cor_topo: MARROM });
  // nós na cauda.
  [[13.6, 21.6, 9.8], [15.2, 28.6, 6.4], [8.4, 39.0, 2.8]].forEach(([x, y, z], i) => elipsoide(m, { nome: 'no_' + i, grupo: 'cauda', centro: [x, y, z], raios: [1.4, 1.4, 1.4], camadas: 3, cor: ROSA, cor_topo: ROSA }));

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'flutuar' });
  return m;
}
module.exports = { montar };
