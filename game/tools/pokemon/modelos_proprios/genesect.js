'use strict';
// Genesect (#649) — inseto-máquina roxo de pé, inclinado para a frente: cabeça própria comprida em cunha
// com focinho alongado apontando para a frente, com os grandes olhos vermelho-alaranjados (duas lentes ovais claras
// dentro) nas laterais e a fileira de dentinhos na borda da boca; faixa preta atrás da cabeça; no dorso o
// canhão lilás-claro que sobe das costas e se projeta por cima da cabeça, boca do canhão escura, com o
// cartucho laranja em cima/atrás; tronco fino em gomos (cintura estreita, peito redondo, curvado em S) com placa clara no ventre; braços
// finos em foice (antebraço-lâmina chato) terminando em garra branca; pernas de ave (coxa, canela inclinada, base aberta) com garras brancas na frente e atrás.
// Referência: arte oficial (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const ROXO = '#8b5cb8';
const ROXO_CL = '#a982d4';
const ROXO_ESC = '#60408a';
const LILAS = '#d6c8ec';
const LILAS_ESC = '#a898c4';
const BRANCO = '#f1ecf8';
const PRETO = '#25222c';
const VERMELHO = '#f0684e';
const LENTE = '#ffc8b8';
const LARANJA = '#eaa232';
const CINZA = '#8c8696';

function montar() {
  const m = P.criar('genesect', { semente: 649 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0.5], 'raiz');
  grupo(m, 'cabeca', [0, 21, 0], 'corpo');
  grupo(m, 'canhao', [0, 22, 2.6], 'corpo');
  grupo(m, 'braco_dir', [3.4, 19.4, 0], 'corpo');
  grupo(m, 'braco_esq', [-3.4, 19.4, 0], 'corpo');
  grupo(m, 'perna_dir', [2.4, 12, 0.6], 'corpo');
  grupo(m, 'perna_esq', [-2.4, 12, 0.6], 'corpo');

  // Tronco em gomos (cintura fina), peito mais largo; placa clara no ventre.
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 12.4, 0.8], raios: [2.5, 1.8, 2.2], camadas: 4, cor: ROXO_ESC, cor_topo: ROXO });
  cubo(m, { nome: 'placa_ventre', grupo: 'corpo', de: [-1.4, 10.4, -1.8], ate: [1.4, 13.6, -1.2], cor: LILAS, escala: 4, faces: { north: { pintar: (p) => { for (let y = 0; y < p.h; y++) { const w = Math.round(p.w * (1 - y / p.h) / 2); p.ret(0, y, p.w / 2 - w, 1, ROXO); p.ret(p.w / 2 + w, y, p.w, 1, ROXO); } } } } });
  [[14.4, 1.6], [15.7, 1.9], [17.0, 2.4]].forEach(([y, r], i) => elipsoide(m, { nome: 'gomo_' + i, grupo: 'corpo', centro: [0, y, 0.6 - i * 0.6], raios: [r, 0.75, r * 0.95], camadas: 2, cor: i % 2 ? ROXO : ROXO_CL, cor_topo: ROXO_CL }));
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 19.0, -1.6], raios: [4.2, 2.9, 3.4], passo: 0.6, cor: ROXO, cor_topo: ROXO_CL });
  for (const s of [1, -1]) elipsoide(m, { nome: s > 0 ? 'ombro_dir' : 'ombro_esq', grupo: 'corpo', centro: [3.8 * s, 19.8, -1.0], raios: [1.2, 1.2, 1.3], camadas: 4, cor: ROXO_CL, cor_topo: LILAS_ESC });

  // Faixa preta atrás da cabeça (gola).
  elipsoide(m, { nome: 'gola', grupo: 'cabeca', centro: [0, 21.6, 1.2], raios: [2.6, 1.3, 2.0], camadas: 2, cor: PRETO });
  // Cabeça em cunha: comprida, achatada, apontando para a frente.
  const cab = F.tubo(m, { nome: 'cab', grupo: 'cabeca', esp: 1.25, cor: (i) => [ROXO, ROXO_CL, ROXO_CL, ROXO][i], pts: [[0, 21.8, 0.8, 6.0], [0, 21.6, -3.0, 6.0], [0, 21.0, -6.6, 4.6], [0, 20.4, -9.6, 3.0], [0, 20.0, -11.6, 1.8]] });
  void cab;
  // Ressaltos no alto da cabeça (crista).
  F.tubo(m, { nome: 'crista', grupo: 'cabeca', esp: 0.8, cor: ROXO_CL, pts: [[0, 23.2, 0.2, 2.4], [0, 23.2, -3.8, 2.2], [0, 22.4, -7.6, 1.2]] });
  // Olhos vermelhos nas laterais (placa inclinada) com duas lentes claras.
  for (const s of [1, -1]) {
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [2.6 * s - 0.4, 19.4, -8.0], ate: [2.6 * s + 0.4, 23.4, -1.8], cor: VERMELHO, ruido: 0, semBorda: true, escala: 6,
      rot: [0, 30 * s, 0], origem: [2.6 * s, 21.4, -4.6], faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, VERMELHO); P.elipse(p, p.w * 0.36, p.h * 0.5, p.w * 0.13, p.h * 0.3, LENTE); P.elipse(p, p.w * 0.62, p.h * 0.5, p.w * 0.13, p.h * 0.3, LENTE);
        P.elipse(p, p.w * 0.36, p.h * 0.5, p.w * 0.06, p.h * 0.16, VERMELHO); P.elipse(p, p.w * 0.62, p.h * 0.5, p.w * 0.06, p.h * 0.16, VERMELHO);
      } } } });
    // fileira de dentes na borda da boca (lateral baixa da cunha)
    cubo(m, { nome: s > 0 ? 'dentes_dir' : 'dentes_esq', grupo: 'cabeca', de: [1.5 * s - 0.25, 19.6, -11.0], ate: [1.5 * s + 0.25, 20.3, -5.0], cor: PRETO, ruido: 0, semBorda: true, escala: 6,
      rot: [0, 10 * s, 0], origem: [1.5 * s, 19.9, -8.0], faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { for (let x = 0; x < p.w; x += 3) p.ret(x, 0, 2, p.h - 1, BRANCO); } } } });
  }
  cubo(m, { nome: 'nariz', grupo: 'cabeca', de: [-0.8, 19.6, -12.0], ate: [0.8, 20.6, -11.0], cor: VERMELHO });

  // Canhão: sobe das costas e se projeta para a frente por cima da cabeça; boca escura; cartucho laranja.
  // (coordenadas já finais: o canhão não entra na curvatura abaixo.) Encaixe grosso que sai das costas,
  // sobe e entra por baixo do canhão; o canhão é largo quase como a cabeça, deitado logo acima dela, com a
  // boca escura acima dos olhos e o cartucho laranja em cima, atrás.
  F.tubo(m, { nome: 'canhao_base', grupo: 'canhao', esp: 1.0, cor: (i) => [ROXO, ROXO_CL, ROXO][i], pts: [[0, 18.6, 2.0, 3.0], [0, 21.2, 3.2, 3.0], [0, 23.4, 2.6, 2.8], [0, 25.8, 1.4, 2.6]] });
  const boca = (p) => { p.preencher(LILAS); P.elipse(p, p.w / 2, p.h * 0.52, p.w * 0.32, p.h * 0.3, PRETO); p.ret(0, p.h - 1, p.w, 1, LILAS_ESC); };
  const zb = -7.4, zt = 3.4, y0 = 25.2, y1 = 27.8;
  cubo(m, { nome: 'canhao_tubo', grupo: 'canhao', de: [-1.6, y0, zb + 0.6], ate: [1.6, y1, zt], cor: LILAS, escala: 2, faces: { north: { pintar: boca }, down: { cor: LILAS_ESC } } });
  cubo(m, { nome: 'canhao_aro', grupo: 'canhao', de: [-1.85, y0 - 0.25, zb], ate: [1.85, y1 + 0.25, zb + 0.7], cor: LILAS, escala: 6, semBorda: true, faces: { north: { pintar: boca } } });
  cubo(m, { nome: 'canhao_lados', grupo: 'canhao', de: [-1.85, y0 + 0.5, zb + 0.8], ate: [1.85, y1 - 0.6, zt - 1.2], cor: LILAS_ESC });
  cubo(m, { nome: 'canhao_quina', grupo: 'canhao', de: [-1.1, y0 - 0.4, zb + 1.0], ate: [1.1, y0 + 0.1, zt - 0.4], cor: LILAS_ESC });
  cubo(m, { nome: 'canhao_topo', grupo: 'canhao', de: [-1.1, y1, zb + 0.9], ate: [1.1, y1 + 0.4, zt - 0.6], cor: ROXO_CL });
  // traseira arredondada e faixa preta onde o canhão encaixa
  cubo(m, { nome: 'canhao_traseira', grupo: 'canhao', de: [-1.3, y0 + 0.4, zt], ate: [1.3, y1 - 0.4, zt + 0.7], cor: LILAS_ESC });
  cubo(m, { nome: 'canhao_faixa', grupo: 'canhao', de: [-1.75, y0 - 0.1, -0.4], ate: [1.75, y1 + 0.1, 0.4], cor: PRETO });
  cubo(m, { nome: 'cartucho', grupo: 'canhao', de: [-1.5, y1 + 0.2, 0.6], ate: [1.5, y1 + 1.6, 3.2], cor: LARANJA, escala: 4 });
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'cartucho_tampa_dir' : 'cartucho_tampa_esq', grupo: 'canhao', de: [s > 0 ? 1.5 : -1.9, y1 + 0.4, 0.9], ate: [s > 0 ? 1.9 : -1.5, y1 + 1.4, 2.9], cor: CINZA });

  // Braços finos em foice: braço curto saindo do ombro para fora, cotovelo aberto e o antebraço é uma lâmina
  // chata (estreita vista de frente, larga de perfil) curvando para dentro até a garra branca.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    A.segs(m, { correto: true, nome: g, grupo: g, esp: 1.0, cor: ROXO, pts: [[3.6 * s, 19.6, -1.0, 0.8], [6.2 * s, 17.4, -2.4, 0.7]] });
    elipsoide(m, { nome: g + '_cotovelo', grupo: g, centro: [6.2 * s, 17.4, -2.4], raios: [0.65, 0.65, 0.65], camadas: 2, cor: ROXO_CL });
    A.segs(m, { correto: true, nome: g + '_foice', grupo: g, esp: 2.6, cor: (i) => [ROXO, ROXO_CL, ROXO_CL, ROXO][i], pts: [[6.2 * s, 17.4, -2.4, 1.2], [7.4 * s, 15.2, -4.4, 1.9], [7.8 * s, 12.6, -6.0, 1.7], [7.2 * s, 10.4, -7.0, 1.1], [6.2 * s, 9.4, -7.4, 0.4]] });
    F.ponta(m, { correto: true, nome: g + '_garra', grupo: g, a: [6.6 * s, 9.6, -7.0], b: [5.2 * s, 8.4, -7.6], r0: 0.7, r1: 0.15, cor: BRANCO, n: 2 });
    F.ponta(m, { correto: true, nome: g + '_lamina', grupo: g, a: [6.4 * s, 17.4, -2.2], b: [7.2 * s, 19.8, -0.2], r0: 0.5, r1: 0.12, cor: ROXO_CL, n: 2 });
  }

  // Pernas de ave: coxa para a frente, canela inclinada para trás, pé com garras brancas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    A.segs(m, { correto: true, nome: g, grupo: g, esp: 0.9, cor: (i) => [ROXO, ROXO_CL, ROXO][i], pts: [[2.2 * s, 12.2, 0.6, 2.6], [4.4 * s, 7.6, -3.0, 2.0], [4.3 * s, 3.4, 1.6, 1.6], [4.3 * s, 1.0, 0.6, 1.2]] });
    elipsoide(m, { nome: g + '_joelho', grupo: g, centro: [4.4 * s, 7.6, -3.0], raios: [0.9, 0.9, 1.0], camadas: 2, cor: ROXO_CL });
    // coxa: placa de armadura chata e inclinada (larga de perfil, fina de frente), não um bloco
    F.tubo(m, { correto: true, nome: g + '_coxa', grupo: g, esp: 2.2, cor: (i) => [ROXO_CL, ROXO][i], pts: [[2.8 * s, 12.0, 0.2, 1.0], [3.7 * s, 10.0, -1.3, 1.3], [4.3 * s, 8.0, -2.6, 0.7]] });
    cubo(m, { nome: g + '_pe', grupo: g, de: [4.3 * s - 0.7, 0, -1.2], ate: [4.3 * s + 0.7, 1.0, 1.4], cor: ROXO });
    F.ponta(m, { correto: true, nome: g + '_garra_f', grupo: g, a: [4.4 * s, 0.6, -1.2], b: [4.6 * s, 0.3, -3.4], r0: 1.0, r1: 0.2, cor: BRANCO, n: 2 });
    F.ponta(m, { correto: true, nome: g + '_garra_t', grupo: g, a: [4.4 * s, 0.6, 1.4], b: [4.4 * s, 0.3, 3.0], r0: 0.8, r1: 0.2, cor: BRANCO, n: 2 });
  }

  // Postura curvada para a frente como na arte: desloca o alto do corpo (peito, ombros, cabeça, canhão,
  // braços) para a frente e um pouco para baixo, proporcional à altura.
  const curva = (y) => Math.max(0, (y - 13) / 10);
  for (const c of m.cubos) {
    if (/^(canhao|cartucho)/.test(c.nome)) continue; // canhão já em coordenadas finais
    if (!/^(peito|ombro|gomo|gola|cab|crista|olho|dentes|nariz|braco)/.test(c.nome)) continue;
    const yc = (c.from[1] + c.to[1]) / 2, k = curva(yc), dz = -3.2 * k * k - 0.6 * k, dy = -0.8 * k;
    c.from = [c.from[0], c.from[1] + dy, c.from[2] + dz]; c.to = [c.to[0], c.to[1] + dy, c.to[2] + dz];
    if (c.origem) c.origem = [c.origem[0], c.origem[1] + dy, c.origem[2] + dz];
  }
  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 22,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]] });
  return m;
}
module.exports = { montar };
