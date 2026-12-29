'use strict';
// Pawmo (#922) — já de pé, corpo-feijão dourado (cabeça e tronco numa peça só), postura de luta:
// braço direito erguido com a mão creme espetada, a mão esquerda creme (almofada amarela e pelos em
// estrela) apoiada na barriga creme; orelha direita em pé, a esquerda caída para o lado sob um tufo de
// cabelo, miolo verde-azulado; olhos castanhos bravos, boca aberta rosada, bochechas amarelas, focinho
// creme; perninhas curtas de pé marrom e cauda creme em leque atrás, à esquerda. Paleta coerente com
// Pawmi/Pawmot. Referências: arte oficial #922 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente } = P;

const OURO = '#f7b847';
const OURO_ESC = '#e6a035';
const OURO_CLARO = '#fbca64';
const CREME = '#f8e7ba';
const CREME_ESC = '#e3cb92';
const AMARELO = '#f4d23c';
const VERDE = '#1d8a76';
const MARROM = '#9a6236';
const OLHO = '#2e1a12';
const IRIS = '#6b3a22';
const TRACO = '#3a2216';
const ROSA = '#c8606a';

function decal(m, e, o) {
  const [x0, x1] = o.x, [y0, y1] = o.y;
  const z = Math.min(frente(e, x0, (y0 + y1) / 2), frente(e, x1, (y0 + y1) / 2), frente(e, (x0 + x1) / 2, y0), frente(e, (x0 + x1) / 2, y1));
  return cubo(m, { nome: o.nome, grupo: o.grupo, de: [x0, y0, z - (o.saliencia || 0.35)], ate: [x1, y1, z + (o.fundo || 1.2)], cor: o.cor, semBorda: true, ruido: 0, escala: o.escala || 4,
    faces: { north: { pintar: o.pintar } } });
}
// Olho bravo: elipse escura com íris, brilho, e a pálpebra cortando em diagonal por cima (lado de dentro mais baixo).
function olhoBravo(dentroEsq) {
  return (p) => {
    P.elipse(p, p.w / 2, p.h * 0.56, p.w / 2, p.h * 0.44, OLHO);
    P.elipse(p, p.w / 2, p.h * 0.64, p.w * 0.34, p.h * 0.28, IRIS);
    p.ret(Math.round(p.w * 0.5), Math.round(p.h * 0.38), 3, 3, '#ffffff');
    for (let x = 0; x < p.w; x++) {
      const t = dentroEsq ? 1 - x / (p.w - 1) : x / (p.w - 1);
      const lim = Math.round(p.h * (0.12 + 0.3 * t));
      p.ret(x, 0, 1, lim, OURO);
      p.px(x, lim, TRACO);
    }
  };
}

function montar() {
  const m = P.criar('pawmo', { semente: 922 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 5, 0], 'raiz');
  grupo(m, 'cabeca', [0, 15, 0], 'corpo');
  grupo(m, 'orelha_dir', [4.4, 26, 0], 'cabeca');
  grupo(m, 'orelha_esq', [-5, 25, 0], 'cabeca');
  grupo(m, 'braco_dir', [7, 15, 0], 'corpo');
  grupo(m, 'braco_esq', [-7, 14, 0], 'corpo');
  grupo(m, 'perna_dir', [3.6, 4.5, 0.5], 'corpo');
  grupo(m, 'perna_esq', [-3.6, 4.5, 0.5], 'corpo');
  grupo(m, 'cauda', [-5, 7.5, 6.5], 'corpo');

  // Corpo-feijão: tronco largo embaixo, cabeça um pouco menor por cima, fundidos.
  const tronco = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 10.5, 0.5], raios: [8.6, 7.6, 7.2], chao: 3, passo: 1.1, cor: OURO_ESC, cor_topo: OURO });
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 20, -0.4], raios: [8.2, 7.2, 7.0], passo: 1.1, cor: OURO, cor_topo: OURO_CLARO });

  // Barriga creme redonda.
  decal(m, tronco, { nome: 'barriga', grupo: 'corpo', x: [-5.2, 5.2], y: [4.4, 13.4], cor: OURO_ESC, escala: 3, pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, CREME) });

  // Rosto.
  decal(m, cab, { nome: 'olho_dir', grupo: 'cabeca', x: [1.6, 5.0], y: [19.6, 23.4], cor: OURO, pintar: olhoBravo(true) });
  decal(m, cab, { nome: 'olho_esq', grupo: 'cabeca', x: [-5.0, -1.6], y: [19.6, 23.4], cor: OURO, pintar: olhoBravo(false) });
  decal(m, cab, { nome: 'focinho', grupo: 'cabeca', x: [-2.8, 2.8], y: [15.6, 19.8], cor: OURO, saliencia: 0.6, pintar: (p) => {
    P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, CREME);
    p.ret(p.w / 2 - 1, Math.round(p.h * 0.2), 2, 1, TRACO);
    P.elipse(p, p.w / 2, p.h * 0.6, p.w * 0.17, p.h * 0.22, TRACO); P.elipse(p, p.w / 2, p.h * 0.64, p.w * 0.12, p.h * 0.15, ROSA);
  } });
  for (const s of [1, -1]) decal(m, cab, { nome: s > 0 ? 'bochecha_dir' : 'bochecha_esq', grupo: 'cabeca', x: s > 0 ? [5.0, 8.4] : [-8.4, -5.0], y: [15.8, 20.0], cor: OURO, saliencia: 0.4,
    pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, AMARELO) });

  // Orelhas (largas, ponta redonda, miolo verde): a direita em pé, a esquerda caída para o lado.
  const orelha = (n, g, cx, y0, rot, origem) => {
    const inc = { rot, origem };
    [[0, 2.5, 2.2], [2.5, 7.5, 3.0], [7.5, 10, 2.6], [10, 11.4, 1.6]].forEach(([a, b, w], i) =>
      cubo(m, { nome: `orelha_${n}_${i}`, grupo: g, de: [cx - w, y0 + a, -1.4], ate: [cx + w, y0 + b, 1.2], cor: OURO, ...inc }));
    cubo(m, { nome: `orelha_${n}_miolo`, grupo: g, de: [cx - 2.4, y0 + 3.4, -1.65], ate: [cx + 2.4, y0 + 10, -1.3], cor: OURO, semBorda: true, ruido: 0, escala: 4, ...inc,
      faces: { north: { pintar: (p) => { P.elipse(p, p.w * 0.5, p.h * 0.48, p.w * 0.38, p.h * 0.46, VERDE); P.elipse(p, p.w * 0.5, p.h * 0.82, p.w * 0.22, p.h * 0.3, OURO); } } } });
    cubo(m, { nome: `orelha_${n}_lobo`, grupo: g, de: [cx - 1.2, y0 + 0.4, -2.4], ate: [cx + 1.2, y0 + 4.2, -1.2], cor: OURO_CLARO, ...inc });
  };
  orelha('dir', 'orelha_dir', 4.4, 25, [0, 0, -10], [4.4, 26, 0]);
  orelha('esq', 'orelha_esq', -5, 24.5, [0, -10, 72], [-5, 25, 0]);

  // Tufo de cabelo grande caído sobre a base da orelha esquerda e pontinhas no alto.
  elipsoide(m, { nome: 'tufo', grupo: 'cabeca', centro: [-5.0, 25.6, -0.8], raios: [4.6, 3.0, 4.6], passo: 0.9, cor: OURO, cor_topo: OURO_CLARO });
  const tufo = [[-10.6, 23.0, -2.8, -3.6, 26.4, 2.8, [0, 0, 26]], [-12.4, 20.6, -2.2, -8.4, 24.0, 2.2, [0, 0, 44]], [-10.4, 18.8, -3.0, -7.4, 23.4, 1.6, [0, 0, 10]]];
  tufo.forEach(([x0, y0, z0, x1, y1, z1, r], i) => cubo(m, { nome: 'tufo_' + i, grupo: 'cabeca', de: [x0, y0, z0], ate: [x1, y1, z1], cor: OURO_CLARO, rot: r, origem: [(x0 + x1) / 2, y0, 0] }));
  [[0.8, 26.2, -12], [2.6, 26.4, -26]].forEach(([x, y, r], i) => cubo(m, { nome: 'pontinha_' + i, grupo: 'cabeca', de: [x - 0.7, y - 1, -1], ate: [x + 0.7, y + 2.4, 0.8], cor: OURO_CLARO, rot: [0, 0, r], origem: [x, y, 0] }));

  // Braço direito erguido: braço dourado e mão creme espetada no alto.
  // Afastado da orelha: braço sobe para fora até o cotovelo e o antebraço sobe reto, mão creme no alto.
  cubo(m, { nome: 'braco_dir', grupo: 'braco_dir', de: [7, 13, -2.6], ate: [14, 17.4, 1.8], cor: OURO, rot: [0, 0, 40], origem: [7, 15, 0] });
  const ante = { rot: [0, 0, -6], origem: [12.6, 19.6, 0] };
  cubo(m, { nome: 'antebraco_dir', grupo: 'braco_dir', de: [10.4, 18.0, -3.0], ate: [14.8, 25.2, 1.4], cor: OURO, ...ante });
  cubo(m, { nome: 'mao_dir', grupo: 'braco_dir', de: [9.8, 25.2, -3.6], ate: [15.4, 30.6, 2.0], cor: CREME, ...ante });
  [[11.0, 0], [12.6, 0], [14.2, 0]].forEach(([x], i) => cubo(m, { nome: 'mao_dir_pelo_' + i, grupo: 'braco_dir', de: [x - 0.5, 30.6, -1.6], ate: [x + 0.5, 31.8, 0], cor: CREME_ESC, semBorda: true, ...ante }));

  // Braço esquerdo: desce do ombro e apoia a mão creme na barriga.
  cubo(m, { nome: 'braco_esq', grupo: 'braco_esq', de: [-9.8, 8.6, -3.6], ate: [-5.6, 15.4, 0.6], cor: OURO });
  cubo(m, { nome: 'antebraco_esq', grupo: 'braco_esq', de: [-8.2, 7.4, -8.8], ate: [-3.6, 11.4, -3.0], cor: OURO });
  cubo(m, { nome: 'mao_esq', grupo: 'braco_esq', de: [-4.4, 6.8, -9.6], ate: [0.6, 12.0, -5.6], cor: CREME, escala: 4,
    faces: { north: { pintar: (p) => { P.elipse(p, p.w * 0.38, p.h * 0.5, p.w * 0.24, p.h * 0.24, AMARELO); } } } });
  [[1.1, 9.4, 0], [0.9, 11.4, 30], [0.9, 7.4, -30]].forEach(([x, y, r], i) => cubo(m, { nome: 'mao_esq_pelo_' + i, grupo: 'braco_esq', de: [x - 0.6, y - 0.35, -8.6], ate: [x + 0.8, y + 0.35, -6.6], cor: CREME_ESC, semBorda: true, rot: [0, 0, r], origem: [x - 0.6, y, -7.6] }));

  // Perninhas curtas com pé marrom.
  const perna = { nome: 'perna_dir', grupo: 'perna_dir', de: [2, 1.2, -1.4], ate: [5.4, 5.4, 2.4], cor: OURO_ESC };
  const pe = { nome: 'pe_dir', grupo: 'perna_dir', de: [1.8, 0, -2.6], ate: [5.6, 1.4, 2.4], cor: MARROM };
  for (const c of [perna, pe]) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'perna_esq')); }

  // Cauda creme em leque, saindo atrás para a esquerda (−X) e um pouco para cima, com base dourada.
  const incC = { rot: [0, 34, -30], origem: [-5, 7.5, 6.5] };
  cubo(m, { nome: 'cauda_base', grupo: 'cauda', de: [-7.4, 6.2, 5.6], ate: [-3.6, 9.2, 7.6], cor: OURO_ESC, ...incC });
  [[-7.4, -9.6, 2.0], [-9.6, -13.4, 3.0], [-13.4, -15.8, 2.4], [-15.8, -17.0, 1.2]].forEach(([x1, x0, h], i) =>
    cubo(m, { nome: 'cauda_' + i, grupo: 'cauda', de: [x0, 7.7 - h, 5.9], ate: [x1, 7.7 + h, 7.3], cor: CREME, ...incC,
      faces: { north: { pintar: (p) => { if (i === 1) for (let k = 1; k < 3; k++) p.ret(Math.round(p.w * k / 3), 0, 1, 2, CREME_ESC); } } } }));

  // Desmaio: o gerador ergue a raiz pela ponta mais distante em −X (braço/cauda); baixa o corpo até o
  // flanco encostar no chão e recolhe o que ficaria enterrado.
  const desce = Math.max(0, -P.caixa(m).min[0] * 0.9 - 8.3);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]]), P.rot('cauda', [[0, 0, 0, 0], [0.8, 0, 0, -70], [1.2, 0, 0, -70]]), P.rot('braco_esq', [[0, 0, 0, 0], [0.8, 0, 0, -40], [1.2, 0, 0, -40]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['orelha_dir'],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], extras: { faint: desmaio }, andar: 'pernas', passo: 26,
  });
  return m;
}
module.exports = { montar };
