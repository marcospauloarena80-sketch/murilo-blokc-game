'use strict';
// Solgaleo (#791) — leão solar quadrúpede: corpo branco-prateado musculoso, peito alto e cabeça erguida;
// juba enorme de mechas brancas pontudas irradiando em volta da cabeça e caindo sobre o peito, com
// marcas laranja-avermelhadas; no rosto, a "testa solar" lilás-azulada com os olhos azuis, cercada por
// uma estrela dourada de quatro raios (para cima, para os lados e descendo sob o queixo); focinho branco
// com a boca aberta vermelha; barriga e entre-pernas cinza-escuro; patas dianteiras brancas, traseiras
// cinza com a coxa branca; argola laranja acima de cada pé; pés pretos com riscas amarelas entre os
// dedos; cauda cinza fina subindo em S com a ponta em crescente preto de aro dourado.
// Referência: arte oficial #791 (só olhada). Mesma geração/estilo de lunala.js (par lendário).
//
// montar({ nome, cores, semRosto, extra(m) }) — cores sobrescreve a paleta; semRosto = sem testa/olhos
// e sem a estrela dourada (necrozma_dusk_mane.js põe o elmo do Necrozma no lugar). Padrão = Solgaleo.
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const PALETA = {
  branco: '#f2f2f4', branco_sombra: '#d4d8e0', cinza: '#566174', cinza_esc: '#262a46', juba: '#f6f6f8', juba_sombra: '#e8eaf2',
  laranja: '#e4643c', ouro: '#ecc63a', ouro_esc: '#b88a22', testa: '#8e94dc', olho: '#3c7ce8',
  boca: '#c2303a', pe: '#26262c', risca: '#e8c63a',
};

function perna(m, K, g, x, z, tras) {
  const w = tras ? 1.9 : 1.8;
  // coxa/ombro alongados: branco por cima; traseira com o fundo cinza, dianteira com o fundo branco-sombra
  elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [x, 13.0, z + (tras ? 0.6 : 0)], raios: [2.5, 4.8, tras ? 3.6 : 3.0], passo: 1.0, cor: tras ? K.cinza : K.branco_sombra, cor_topo: K.branco });
  cubo(m, { nome: g + '_canela', grupo: g, de: [x - w, 4.2, z - 1.4], ate: [x + w, 10.6, z + 1.4], cor: tras ? K.cinza : K.branco,
    faces: { north: { pintar: (p) => { if (!tras) p.ret(0, Math.floor(p.h * 0.6), p.w, Math.ceil(p.h * 0.4), K.branco_sombra); } },
      south: { pintar: (p) => { if (!tras) p.ret(0, 0, p.w, p.h, K.cinza); } } } });
  cubo(m, { nome: g + '_argola', grupo: g, de: [x - w - 0.3, 3.0, z - 1.7], ate: [x + w + 0.3, 4.4, z + 1.7], cor: K.laranja, escala: 3 });
  cubo(m, { nome: g + '_tornozelo', grupo: g, de: [x - w + 0.1, 1.8, z - 1.3], ate: [x + w - 0.1, 3.1, z + 1.3], cor: tras ? K.cinza : K.branco });
  // pé preto com riscas amarelas
  const riscas = (p) => { for (let k = 1; k < 3; k++) p.ret(Math.round(p.w * k / 3), 0, 1, p.h, K.risca); };
  cubo(m, { nome: g + '_pe', grupo: g, de: [x - w - 0.6, 0, z - 3.4], ate: [x + w + 0.6, 2.0, z + 1.5], cor: K.pe, escala: 3,
    faces: { north: { pintar: riscas }, up: { pintar: (p) => { for (let k = 1; k < 3; k++) p.ret(Math.round(p.w * k / 3), p.h - Math.round(p.h * 0.4), 1, Math.round(p.h * 0.4), K.risca); } } } });
}

function montar(o = {}) {
  const K = { ...PALETA, ...(o.cores || {}) };
  const m = P.criar(o.nome || 'solgaleo', { semente: 791 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 15, 0], 'raiz');
  grupo(m, 'cabeca', [0, 25, -10], 'corpo');
  grupo(m, 'cauda', [0, 18, 11], 'corpo');
  const pernas = [['perna_fd', 3.4, -6.6, false], ['perna_fe', -3.4, -6.6, false], ['perna_td', 3.3, 8.2, true], ['perna_te', -3.3, 8.2, true]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 15, z], 'corpo');

  // Tronco esguio de leão (cintura fina, peito fundo): branco por cima, ventre azul-escuro, ancas cinza.
  const barriga = (x, y, z) => (y < 17.0 ? K.cinza_esc : (z > 3 && y < 19.6 ? K.cinza : null));
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 18.6, 1.6], raios: [4.5, 4.6, 9.8], passo: 1.0, cor: K.branco, mundo: barriga });
  elipsoide(m, { nome: 'anca', grupo: 'corpo', centro: [0, 18.4, 7.6], raios: [4.6, 4.8, 4.0], passo: 1.0, cor: K.branco, mundo: barriga });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 19.6, -6.2], raios: [4.6, 5.8, 4.2], passo: 1.0, cor: K.branco, mundo: (x, y) => (y < 15.6 ? K.cinza_esc : null) });
  elipsoide(m, { nome: 'pescoco', grupo: 'corpo', centro: [0, 23.6, -8.6], raios: [3.2, 4.0, 3.2], passo: 1.0, cor: K.branco });

  // Juba: núcleo branco pequeno + leque de mechas brancas pontudas (finas, irradiando em volta da
  // cabeça e varrendo para trás), várias com faixa laranja-avermelhada.
  elipsoide(m, { nome: 'juba', grupo: 'corpo', centro: [0, 25.0, -6.6], raios: [6.8, 6.0, 5.0], passo: 1.0, cor: K.juba, cor_topo: K.juba });
  const anel = (pref, n, ang0, z0, z1, rIni, comp, larg) => {
    for (let k = 0; k < n; k++) {
      const ang = ang0 + k * 360 / n;
      if (ang % 360 > 235 && ang % 360 < 305) continue; // nada sob o queixo (o peito tem as mechas próprias)
      const a = ang * Math.PI / 180, cx = Math.cos(a), cy = Math.sin(a);
      const L = comp * (cy > 0.3 ? 1.25 : 1); // mechas de cima mais longas
      F.ponta(m, { nome: `${pref}_${k}`, grupo: 'corpo', a: [cx * rIni, 25.0 + cy * rIni, z0], b: [cx * (rIni + L * 0.62), 25.0 + cy * (rIni + L * 0.62), z1], r0: larg, r1: 0.4, n: 3, esp: 0.55,
        curva: [0, 1.6, 2.4], cor: (i) => (i === 2 && k % 2 === 0 ? K.laranja : K.juba) }); // chamas largas, curvadas para trás, ponta laranja
    }
  };
  anel('juba_frente', 9, 10, -8.4, 3.0, 5.2, 10.0, 7.4);
  anel('juba_tras', 6, 40, -5.0, 9.0, 4.0, 9.0, 7.6);
  // mechas do peito (caem para baixo e para a frente)
  for (let i = 0; i < 5; i++) {
    const x = -3.0 + i * 1.5;
    F.ponta(m, { nome: 'peito_mecha_' + i, grupo: 'corpo', a: [x, 21.0, -9.6], b: [x * 1.4, 13.6 + (i % 2) * 1.4, -10.8 + Math.abs(x) * 0.3], r0: 2.6, r1: 0.2, n: 2, esp: 0.7,
      cor: K.juba });
  }

  // ---------- Cabeça ----------
  const C = 'cabeca';
  const cab = elipsoide(m, { nome: 'cranio', grupo: C, centro: [0, 27.0, -13.4], raios: [4.9, 4.7, 4.6], passo: 0.8, cor: K.branco });
  // focinho branco com a boca aberta vermelha + mandíbula
  cubo(m, { nome: 'focinho', grupo: C, de: [-2.7, 23.6, -20.4], ate: [2.7, 26.8, -15.0], cor: K.branco, faces: { north: { pintar: (p) => {
    p.ret(Math.round(p.w * 0.3), 0, Math.round(p.w * 0.4), Math.max(1, Math.round(p.h * 0.25)), '#3a3a48');
    p.ret(1, Math.round(p.h * 0.6), p.w - 2, p.h - Math.round(p.h * 0.6), K.boca);
  } } } });
  cubo(m, { nome: 'boca', grupo: C, de: [-2.2, 22.2, -19.4], ate: [2.2, 23.8, -15.0], cor: K.boca });
  cubo(m, { nome: 'mandibula', grupo: C, de: [-2.3, 20.8, -19.0], ate: [2.3, 22.3, -14.6], cor: K.branco });
  if (!o.semRosto) {
    // testa solar lilás-azulada com os olhos azuis
    const zf = P.frente(cab, 0, 27.4);
    cubo(m, { nome: 'testa', grupo: C, de: [-3.5, 25.6, zf - 0.4], ate: [3.5, 30.8, zf + 1.0], cor: K.branco, escala: 7, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
      P.elipse(p, p.w / 2, p.h * 0.22, p.w * 0.2, p.h * 0.18, K.testa); // disco da testa
      for (const fx of [0.28, 0.72]) {
        P.elipse(p, p.w * fx, p.h * 0.62, p.w * 0.17, p.h * 0.17, K.testa);
        P.elipse(p, p.w * fx, p.h * 0.63, p.w * 0.11, p.h * 0.12, K.olho);
        P.elipse(p, p.w * fx, p.h * 0.64, p.w * 0.04, p.h * 0.05, '#14163a');
        p.px(Math.round(p.w * fx - 1), Math.round(p.h * 0.57), '#e8f2ff');
      }
    } } } });
    // estrela dourada de quatro raios grandes em volta do rosto (+ raios curtos nas diagonais)
    // os raios nascem na borda da testa (não por cima dela), para os olhos aparecerem
    const raio = (nome, b, r0) => {
      const d = [b[0], b[1] - 27.4], L = Math.hypot(d[0], d[1]);
      const a = [d[0] / L * 3.6, 27.8 + d[1] / L * 3.2, zf - 0.2];
      return F.ponta(m, { nome, grupo: C, a, b, r0, r1: 0.25, n: 2, esp: 0.45, cor: (i) => (i ? K.ouro : K.ouro_esc) });
    };
    // crista dourada em V na testa (dois raios largos abrindo para cima a partir do alto da testa)
    for (const sx of [1, -1]) F.ponta(m, { nome: sx > 0 ? 'crista_v_dir' : 'crista_v_esq', grupo: C, a: [sx * 0.6, 30.0, zf - 0.4], b: [sx * 6.4, 39.0, -13.0], r0: 3.4, r1: 0.3, n: 3, esp: 0.5, cor: (i) => (i ? K.ouro : K.ouro_esc) });
    cubo(m, { nome: 'crista_v_base', grupo: C, de: [-1.6, 29.6, zf - 0.6], ate: [1.6, 31.4, zf + 0.6], cor: K.ouro });
    raio('sol_dir', [11.0, 28.6, -14.0], 2.6);
    raio('sol_esq', [-11.0, 28.6, -14.0], 2.6);
    F.ponta(m, { nome: 'sol_baixo', grupo: C, a: [0, 21.0, -14.6], b: [0, 15.6, -12.6], r0: 2.2, r1: 0.25, n: 2, esp: 0.45, cor: K.ouro });
    for (const [dx, dy] of [[1, -1], [-1, -1]]) raio(`sol_diag_${dx}_${dy}`.replace(/-/g, 'm'), [dx * 6.6, 27.8 + dy * (dy > 0 ? 6.0 : 7.4), -15.6], 1.8);
  }

  // ---------- Cauda: cinza fina em S, ponta em crescente preto com aro dourado ----------
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', pts: [[0, 19.0, 10.8, 1.3], [0, 16.4, 14.6, 1.0], [0, 18.6, 18.4, 0.9], [0, 24.0, 19.6, 0.8], [0, 27.0, 19.0, 0.8]], cor: K.cinza });
  elipsoide(m, { nome: 'cauda_aro', grupo: 'cauda', centro: [0, 29.0, 18.6], raios: [0.8, 2.6, 1.8], camadas: 5, cor: K.ouro });
  elipsoide(m, { nome: 'cauda_ponta', grupo: 'cauda', centro: [0, 28.6, 18.8], raios: [1.1, 1.7, 1.1], camadas: 4, cor: K.pe });

  for (const [g, x, z, t] of pernas) perna(m, K, g, x, z, t);

  if (o.extra) o.extra(m);
  // Pernas um pouco mais curtas: baixa tudo o que não é perna (cubos e pivôs) em DY; arrays novos (as
  // pinturas por coordenada de mundo guardam as antigas).
  const DY = -1.4, PERNAS = new Set(pernas.map(q => q[0]));
  for (const c of m.cubos) if (!PERNAS.has(c.grupo)) {
    c.from = [c.from[0], c.from[1] + DY, c.from[2]]; c.to = [c.to[0], c.to[1] + DY, c.to[2]];
    if (c.origem) c.origem = [c.origem[0], c.origem[1] + DY, c.origem[2]];
  }
  for (const g of m.grupos) if (g.nome !== 'raiz' && !PERNAS.has(g.nome)) g.origem = [g.origem[0], g.origem[1] + DY, g.origem[2]];
  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 22,
    pernas: [['perna_fd', 1], ['perna_fe', -1], ['perna_td', -1], ['perna_te', 1]] });
  return m;
}
module.exports = { montar, PALETA };
