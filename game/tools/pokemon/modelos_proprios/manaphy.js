'use strict';
// Manaphy (#490) — pequenino azul-água: cabeção redondo (mais largo em cima) sobre um corpinho curto;
// uma antena única e comprida saindo do alto da cabeça e caindo para trás num arco, com bolinha na ponta;
// olhos grandes de aro amarelo e íris azul; acima de cada olho três pintas amarelas ligadas por traços;
// boquinha aberta de língua rosa; braços achatados em nadadeira, abertos para os lados; joia vermelha
// oval no peito e pinta amarela embaixo; perninhas curtas. Referência: arte oficial #490 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide, frente } = P;

const AZUL = '#5ec2e2';
const AZUL_CL = '#8cdaf2';
const AZUL_ESC = '#46a8cc';
const AMARELO = '#f6d36a';
const OLHO_AZUL = '#2f6fb4';
const PRETO = '#141822';
const VERMELHO = '#d8323c';
const VERMELHO_CL = '#f27a6e';
const LINGUA = '#ef8a92';
const BOCA = '#7a2430';
const TRACO = '#2c5f78';

function decal(m, e, o) {
  const [x0, x1] = o.x, [y0, y1] = o.y;
  const z = Math.min(frente(e, x0, (y0 + y1) / 2), frente(e, x1, (y0 + y1) / 2), frente(e, (x0 + x1) / 2, y0), frente(e, (x0 + x1) / 2, y1));
  return cubo(m, { nome: o.nome, grupo: o.grupo, de: [x0, y0, z - (o.saliencia || 0.3)], ate: [x1, y1, z + (o.fundo || 1.2)], cor: o.cor, semBorda: true, ruido: 0, escala: o.escala || 6,
    faces: { north: { pintar: o.pintar } } });
}

function montar() {
  const m = P.criar('manaphy', { semente: 490 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 2, 0], 'raiz');
  grupo(m, 'cabeca', [0, 9, 0], 'corpo');
  grupo(m, 'antena', [0.4, 19.4, 0.6], 'cabeca');
  grupo(m, 'braco_dir', [2.6, 7.4, 0], 'corpo');
  grupo(m, 'braco_esq', [-2.6, 7.4, 0], 'corpo');
  grupo(m, 'perna_dir', [1.4, 2.2, 0], 'corpo');
  grupo(m, 'perna_esq', [-1.4, 2.2, 0], 'corpo');

  // Corpinho em pera.
  elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 5.4, 0.2], raios: [3.0, 3.8, 2.7], chao: 1.4, passo: 0.8, cor: AZUL_ESC, cor_topo: AZUL, escala: 3 });
  // Cabeção redondo, mais largo em cima.
  const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 14.0, 0], raios: [6.6, 5.6, 6.0], passo: 0.7, cor: AZUL, cor_topo: AZUL_CL, escala: 3 });

  // Olhos grandes: aro amarelo, íris azul, pupila preta, brilho.
  const olho = (p) => {
    P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, TRACO);
    P.elipse(p, p.w / 2, p.h / 2, p.w * 0.44, p.h * 0.45, AMARELO);
    P.elipse(p, p.w / 2, p.h * 0.53, p.w * 0.3, p.h * 0.34, PRETO);
    P.elipse(p, p.w / 2, p.h * 0.58, p.w * 0.22, p.h * 0.24, OLHO_AZUL);
    P.elipse(p, p.w / 2, p.h * 0.6, p.w * 0.12, p.h * 0.14, PRETO);
    P.elipse(p, p.w * 0.4, p.h * 0.36, p.w * 0.09, p.h * 0.08, '#ffffff');
  };
  decal(m, cab, { nome: 'olho_dir', grupo: 'cabeca', x: [1.2, 4.2], y: [11.6, 15.6], cor: AZUL, pintar: olho });
  decal(m, cab, { nome: 'olho_esq', grupo: 'cabeca', x: [-4.2, -1.2], y: [11.6, 15.6], cor: AZUL, pintar: olho });
  decal(m, cab, { nome: 'boca', grupo: 'cabeca', x: [-1.1, 1.1], y: [9.4, 11.0], cor: AZUL, pintar: (p) => {
    P.elipse(p, p.w / 2, p.h * 0.4, p.w * 0.46, p.h * 0.42, BOCA);
    p.ret(0, 0, p.w, Math.round(p.h * 0.18), AZUL);
    P.elipse(p, p.w / 2, p.h * 0.62, p.w * 0.3, p.h * 0.2, LINGUA);
  } });

  // Três pintas amarelas acima de cada olho, ligadas ao olho por traços escuros.
  const testa = P.mistura(AZUL, AZUL_CL, 0.8);
  for (const s of [1, -1]) decal(m, cab, { nome: s > 0 ? 'pintas_dir' : 'pintas_esq', grupo: 'cabeca', x: s > 0 ? [0.6, 4.8] : [-4.8, -0.6], y: [15.4, 19.6], cor: testa, saliencia: 0.25, escala: 8,
    pintar: (p) => {
      const X = (x) => (s > 0 ? (4.8 - x) / 4.2 : (-0.6 - x) / 4.2) * p.w, Y = (y) => (19.6 - y) / 4.2 * p.h;
      const pts = [[2.7 * s, 18.6], [1.2 * s, 17.0], [4.2 * s, 16.8]];
      P.linha(p, X(pts[0][0]), Y(pts[0][1]), X(pts[1][0]), Y(pts[1][1]), TRACO);
      P.linha(p, X(pts[0][0]), Y(pts[0][1]), X(pts[2][0]), Y(pts[2][1]), TRACO);
      P.linha(p, X(2.7 * s), Y(18.6), X(2.7 * s), Y(15.4), TRACO);
      for (const [x, y] of pts) { P.elipse(p, X(x), Y(y), p.w * 0.17, p.h * 0.17, TRACO); P.elipse(p, X(x), Y(y), p.w * 0.13, p.h * 0.13, AMARELO); }
    } });

  // Antena comprida em arco para trás, com bolinha na ponta.
  F.tubo(m, { nome: 'antena', grupo: 'antena', esp: 1, pts: [[0.4, 19.0, 0.6, 1.7], [1.5, 22.4, 2.4, 1.3], [4.0, 24.4, 5.6, 1.1], [7.6, 24.6, 9.2, 1.0], [10.6, 22.8, 12.2, 0.9], [12.2, 20.4, 14.0, 0.9]], cor: AZUL });
  elipsoide(m, { nome: 'bolinha', grupo: 'antena', centro: [12.5, 19.6, 14.3], raios: [1.3, 1.3, 1.3], camadas: 3, cor: AZUL, cor_topo: AZUL_CL });
  cubo(m, { nome: 'anel_bolinha', grupo: 'antena', de: [11.7, 20.5, 13.5], ate: [13.3, 21.1, 15.1], cor: AZUL_ESC });

  // Joia vermelha no peito e pinta amarela embaixo.
  const corpoE = { centro: [0, 5.4, 0.2], raios: [3.0, 3.8, 2.7] };
  const zPeito = (y) => corpoE.centro[2] - corpoE.raios[2] * Math.sqrt(Math.max(0, 1 - ((y - corpoE.centro[1]) / corpoE.raios[1]) ** 2)) * 0.86;
  cubo(m, { nome: 'joia', grupo: 'corpo', de: [-0.8, 5.6, zPeito(6.6) - 0.5], ate: [0.8, 7.8, zPeito(6.6) + 0.6], cor: VERMELHO, escala: 6, semBorda: true,
    faces: { north: { pintar: (p) => { p.preencher(AZUL); P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, BOCA); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.4, p.h * 0.44, VERMELHO); P.elipse(p, p.w * 0.42, p.h * 0.36, p.w * 0.14, p.h * 0.14, VERMELHO_CL); } } } });
  cubo(m, { nome: 'pinta_barriga', grupo: 'corpo', de: [-0.5, 3.4, zPeito(4.0) - 0.4], ate: [0.5, 4.6, zPeito(4.0) + 0.6], cor: AMARELO, escala: 6, semBorda: true,
    faces: { north: { pintar: (p) => { p.preencher(AZUL); P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, AMARELO); } } } });

  // Braços em nadadeira achatada, abertos e um pouco caídos.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g, grupo: g, esp: 1, pts: [[2.4 * s, 7.4, 0, 2.0], [5.0 * s, 6.4, -0.2, 1.6]], cor: AZUL });
    elipsoide(m, { nome: g + '_pa', grupo: g, centro: [8.2 * s, 5.6, -0.3], raios: [3.8, 0.75, 2.8], camadas: 2, cor: AZUL, cor_topo: AZUL_CL });
  }
  // Perninhas curtas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    elipsoide(m, { nome: g, grupo: g, centro: [1.5 * s, 1.4, -0.2], raios: [1.3, 1.4, 1.5], chao: 0, camadas: 3, cor: AZUL_ESC, cor_topo: AZUL });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', antenas: ['antena'], andar: 'pulo',
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
  });
  return m;
}
module.exports = { montar };
