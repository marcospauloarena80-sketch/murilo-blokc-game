'use strict';
// Deoxys (#386, Forma Defesa) — corpo laranja em cúpula com a placa ciano do rosto (olhos pretos, risco
// lilás), cristal roxo no peito; braços largos e chatos como cortinas que nascem nos ombros (ombreira
// ciano), arqueiam para fora e descem até o chão, laranja por fora e ciano por dentro; cintura fina,
// pernas grossas dobradas com gemas ovais ciano nos joelhos. Referência: arte oficial (Defesa).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const LARANJA = '#e8865a';
const LARANJA_ESC = '#c4643e';
const LARANJA_CLARO = '#f4a47a';
const CIANO = '#7cc8d8';
const CIANO_ESC = '#4e9cb0';
const PRETO = '#1c1c22';
const ROXO = '#6a5a8e';

function montar() {
  const m = P.criar('deoxys_defense', { semente: 3862 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 15, 0], 'raiz');
  grupo(m, 'cabeca', [0, 24, 0], 'corpo');
  grupo(m, 'braco_dir', [5, 25, 0], 'corpo');
  grupo(m, 'braco_esq', [-5, 25, 0], 'corpo');
  grupo(m, 'perna_dir', [2.4, 14.5, 0], 'corpo');
  grupo(m, 'perna_esq', [-2.4, 14.5, 0], 'corpo');

  // Tronco/cabeça em cúpula única.
  const cab = elipsoide(m, { nome: 'cupula', grupo: 'cabeca', centro: [0, 25, 0.4], raios: [4.4, 6.6, 3.8], passo: 0.9, cor: LARANJA, cor_topo: LARANJA_CLARO });
  // Placa ciano do rosto (gota alongada) com olhos.
  const zf = P.frente(cab, 0, 27.4);
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-1.9, 24.6, zf - 0.4], ate: [1.9, 30.6, zf + 1.6], cor: LARANJA, escala: 6, semBorda: true, faces: { north: { pintar: (p) => {
    P.elipse(p, p.w / 2, p.h * 0.5, p.w / 2, p.h / 2, PRETO);
    P.elipse(p, p.w / 2, p.h * 0.5, p.w * 0.44, p.h * 0.46, CIANO);
    p.ret(Math.round(p.w / 2) - 1, Math.round(p.h * 0.12), 2, Math.round(p.h * 0.76), ROXO);
    for (const fx of [0.25, 0.75]) P.elipse(p, p.w * fx, p.h * 0.55, p.w * 0.11, p.h * 0.06, PRETO);
  } } } });
  // Cristal roxo no peito, com aro escuro.
  const zp = P.frente(cab, 0, 21.0);
  cubo(m, { nome: 'cristal', grupo: 'cabeca', de: [-1.5, 19.6, zp - 0.9], ate: [1.5, 22.6, zp + 1.0], cor: ROXO, escala: 6, faces: { north: { pintar: (p) => {
    P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, '#3a3448'); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.36, p.h * 0.36, ROXO); P.elipse(p, p.w * 0.4, p.h * 0.38, p.w * 0.12, p.h * 0.12, '#c8bce8');
  } } } });

  // Cintura fina e quadril.
  elipsoide(m, { nome: 'cintura', grupo: 'corpo', centro: [0, 16.8, 0.6], raios: [2.2, 2.4, 2.0], camadas: 4, cor: LARANJA_ESC, cor_topo: LARANJA });
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 14.4, 0.6], raios: [3.6, 1.8, 2.6], camadas: 3, cor: LARANJA, cor_topo: LARANJA });

  // Braços-cortina: faixa larga e chata, laranja por fora e ciano por dentro.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    const ext = s > 0 ? 'east' : 'west', int = s > 0 ? 'west' : 'east';
    const pts = [[s * 3.8, 26.6, 0.4, 3.4], [s * 7.0, 26.0, 0.4, 3.4], [s * 9.0, 22.6, 0.4, 3.4], [s * 9.8, 15.0, 0.4, 3.4], [s * 10.2, 7.0, 0.4, 3.4], [s * 10.6, 0.4, 0.4, 3.4]];
    const faixa = (p) => { p.ret(Math.round(p.w * 0.3), 0, Math.round(p.w * 0.4), p.h, CIANO); };
    F.tubo(m, { nome: g, grupo: g, pts, esp: 1.4, cor: LARANJA, escala: 2,
      faces: { [int]: { pintar: (p) => { p.preencher(CIANO); p.ret(0, 0, 1, p.h, CIANO_ESC); p.ret(p.w - 1, 0, 1, p.h, CIANO_ESC); } }, north: { pintar: faixa }, south: { pintar: faixa }, [ext]: { pintar: (p) => p.ret(0, 0, p.w, p.h, LARANJA) } } });
    cubo(m, { nome: g + '_ombreira', grupo: g, de: [s * 5.4 - 1.6, 26.4, -1.4], ate: [s * 5.4 + 1.6, 28.0, 2.2], cor: CIANO, rot: [0, 0, s * -18], origem: [s * 5.4, 27, 0.4] });
  }

  // Pernas grossas dobradas (joelho para a frente/fora) com gema ciano.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    F.tubo(m, { nome: g + '_coxa', grupo: g, pts: [[s * 2.4, 14.2, 0.6, 3.2], [s * 3.8, 8.6, -2.4, 3.0]], esp: 1, cor: LARANJA });
    F.tubo(m, { nome: g + '_canela', grupo: g, pts: [[s * 3.8, 8.6, -2.4, 3.0], [s * 4.6, 3.0, 0.2, 2.6], [s * 4.8, 0, 0.4, 2.8]], esp: 1, cor: LARANJA_ESC });
    cubo(m, { nome: g + '_pe', grupo: g, de: [s * 4.8 - 1.6, 0, -1.8], ate: [s * 4.8 + 1.6, 1.2, 2.0], cor: LARANJA_ESC });
    cubo(m, { nome: g + '_gema', grupo: g, de: [s * 3.8 - 1.1, 7.4, -4.4], ate: [s * 3.8 + 1.1, 9.8, -3.4], cor: CIANO, escala: 6, semBorda: true,
      faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, CIANO_ESC); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.38, p.h * 0.4, CIANO); P.elipse(p, p.w * 0.4, p.h * 0.35, p.w * 0.12, p.h * 0.1, '#e8fbff'); } } } });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'pernas', passo: 16,
  });
  return m;
}
module.exports = { montar };
