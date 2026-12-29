'use strict';
// Frigibax (#996) — filhote de dragão de gelo: corpo-cabeça único em ovo cinza (mais claro no alto),
// focinho branco em bico redondo apontando para a frente, olhos de esclera amarela em meia-lua com
// sobrancelha zangada, boca aberta escura, barriga clara azulada com um cristal de gelo no peito,
// bracinhos curtos, pés atarracados, barbatana dorsal escura e dois bigodes amarelos compridos em fita
// saindo das bochechas. Família de Arctibax/Baxcalibur (barbatana dorsal, focinho de gelo).
// Referência: arte oficial #996 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { decal } = require('./lib/lote_a1');
const { cubo, grupo, elipsoide } = P;

const CINZA = '#8f96a4';
const CINZA_CL = '#b6bcc8';
const CINZA_ESC = '#6c7280';
const BARRIGA = '#c4d2de';
const BRANCO = '#f6f8fc';
const BARB = '#46566e';
const AMARELO = '#f4c81c';
const PRETO = '#1e2028';
const BOCA = '#3a4252';
const GELO = '#e4f4ff';

function montar() {
  const m = P.criar('frigibax', { semente: 996 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 2, 0], 'raiz');
  grupo(m, 'cabeca', [0, 4, 0], 'corpo');
  grupo(m, 'braco_dir', [5.0, 7.5, -2], 'corpo');
  grupo(m, 'braco_esq', [-5.0, 7.5, -2], 'corpo');
  grupo(m, 'perna_dir', [3.2, 3, 0], 'corpo');
  grupo(m, 'perna_esq', [-3.2, 3, 0], 'corpo');
  grupo(m, 'cauda', [0, 4, 4.6], 'corpo');

  // Ovo cinza (corpo e cabeça num só), mais claro no alto.
  const ovo = elipsoide(m, { nome: 'ovo', grupo: 'cabeca', centro: [0, 10.2, 0.2], raios: [5.8, 8.0, 5.4], chao: 2.6, passo: 0.9, cor: CINZA_ESC, cor_topo: CINZA_CL });
  // Barriga clara e cristal de gelo no peito.
  decal(m, ovo, { nome: 'barriga', grupo: 'cabeca', x: [-3.8, 3.8], y: [3.0, 7.0], cor: CINZA, saliencia: 0.3, pintar: (p) => P.elipse(p, p.w / 2, p.h * 0.6, p.w / 2, p.h * 0.6, BARRIGA) });
  decal(m, ovo, { nome: 'cristal', grupo: 'cabeca', x: [-0.9, 0.9], y: [6.2, 8.0], cor: GELO, saliencia: 0.6, escala: 6, pintar: (p) => { p.preencher(GELO); p.moldura('#8aa4b8'); p.ret(1, 1, 2, 2, '#ffffff'); } });
  // Boca aberta escura sob o focinho.
  decal(m, ovo, { nome: 'boca', grupo: 'cabeca', x: [-2.2, 2.2], y: [7.6, 10.4], cor: CINZA, saliencia: 0.4, pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, PRETO); P.elipse(p, p.w / 2, p.h * 0.62, p.w * 0.34, p.h * 0.3, BOCA); } });
  // Olhos: esclera amarela em meia-lua, pupila escura, sobrancelha zangada.
  for (const s of [1, -1]) decal(m, ovo, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', x: s > 0 ? [1.4, 4.8] : [-4.8, -1.4], y: [11.0, 14.0], cor: CINZA, saliencia: 0.3, escala: 6, pintar: (p) => {
    P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.48, p.h * 0.44, PRETO);
    P.elipse(p, p.w / 2, p.h * 0.6, p.w * 0.4, p.h * 0.34, AMARELO);
    P.elipse(p, p.w * (s > 0 ? 0.58 : 0.42), p.h * 0.52, p.w * 0.24, p.h * 0.3, PRETO);
    // sobrancelha inclinada (mais baixa do lado do nariz)
    for (let x = 0; x < p.w; x++) { const t = s > 0 ? 1 - x / p.w : x / p.w; const y = Math.round(p.h * (0.05 + 0.3 * t)); p.ret(x, 0, 1, y + 1, CINZA_CL); p.px(x, y + 1, PRETO); }
  } });
  // Focinho branco em bico redondo, apontando para a frente.
  const zf = P.frente(ovo, 0, 11);
  elipsoide(m, { nome: 'focinho', grupo: 'cabeca', centro: [0, 10.8, zf - 1.6], raios: [2.9, 2.3, 3.0], passo: 0.8, cor: '#dfe4ec', cor_topo: BRANCO });
  cubo(m, { nome: 'narina', grupo: 'cabeca', de: [-0.5, 10.4, zf - 4.75], ate: [0.5, 11.4, zf - 4.3], cor: PRETO });
  // Risco do focinho subindo na testa.
  decal(m, ovo, { nome: 'testa', grupo: 'cabeca', x: [-1.2, 1.2], y: [12.4, 16.6], cor: CINZA_CL, saliencia: 0.2, pintar: (p) => { p.linhaV(1, 0, p.h - 1, CINZA_ESC); p.linhaV(p.w - 2, 0, p.h - 1, CINZA_ESC); } });

  // Bigodes amarelos em fita, das bochechas para fora (um sobe, outro desce; pontos sempre de baixo
  // para cima, para o giro dos segmentos não espelhar).
  F.tubo(m, { nome: 'bigode_dir', grupo: 'cabeca', esp: 0.5, sobra: 0.5, pts: [[4.2, 8.8, -2.2, 1.1], [6.0, 9.0, -2.2, 1.0], [7.8, 9.6, -2.2, 1.0], [9.4, 10.6, -2.2, 0.9], [10.6, 12.0, -2.2, 0.9], [11.4, 13.6, -2.2, 0.8]], cor: AMARELO });
  F.tubo(m, { nome: 'bigode_esq', grupo: 'cabeca', esp: 0.5, sobra: 0.5, pts: [[-11.0, 3.8, -2.2, 0.8], [-10.2, 5.0, -2.2, 0.9], [-9.0, 6.2, -2.2, 0.9], [-7.6, 7.2, -2.2, 1.0], [-6.0, 8.0, -2.2, 1.0], [-4.2, 8.4, -2.2, 1.1]], cor: AMARELO });

  // Barbatana dorsal escura (triângulo inclinado para trás) no alto das costas.
  F.tubo(m, { nome: 'barbatana', grupo: 'cabeca', esp: 4.4, pts: [[0, 12.6, 4.4, 1.2], [0, 15.0, 5.6, 1.0], [0, 16.8, 7.2, 0.6]], cor: BARB });

  // Bracinhos curtos, punho fechado.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', n = s > 0 ? 'dir' : 'esq';
    F.tubo(m, { nome: 'braco_' + n, grupo: g, esp: 1, pts: [[s * 4.6, 7.8, -1.6, 1.8], [s * 6.0, 6.6, -3.0, 1.6]], cor: CINZA });
    cubo(m, { nome: 'mao_' + n, grupo: g, de: [s * 6.0 - 1.1, 5.2, -4.2], ate: [s * 6.0 + 1.1, 7.0, -2.4], cor: CINZA_CL });
  }
  // Pés atarracados com dedos.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq', n = s > 0 ? 'dir' : 'esq';
    cubo(m, { nome: 'perna_' + n, grupo: g, de: [s * 3.2 - 1.6, 1.0, -1.2], ate: [s * 3.2 + 1.6, 4.0, 1.8], cor: CINZA_ESC });
    cubo(m, { nome: 'pe_' + n, grupo: g, de: [s * 3.4 - 2.0, 0, -3.2], ate: [s * 3.4 + 2.0, 1.4, 1.6], cor: CINZA_ESC,
      faces: { north: { pintar: (p) => { p.linhaV(Math.round(p.w / 3), 0, p.h - 1, '#4a505c'); p.linhaV(Math.round(p.w * 2 / 3), 0, p.h - 1, '#4a505c'); } } } });
  }
  // Cauda curta e pontuda.
  F.ponta(m, { nome: 'cauda', grupo: 'cauda', a: [0, 4.4, 4.0], b: [0, 2.4, 8.4], r0: 2.6, r1: 0.6, n: 2, cor: CINZA_ESC });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'pernas', passo: 26,
  });
  return m;
}
module.exports = { montar };
