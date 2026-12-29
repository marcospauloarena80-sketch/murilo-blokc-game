'use strict';
// Mandibuzz (#630) — abutre alto e ereto: cabeça e pescoço pelados rosa, com dobra de pele mais escura na
// base do pescoço, bico grande cinza em gancho, olho vermelho de pálpebra caída com delineado preto
// comprido; "rabo de cavalo" de penas marrom-escuras atrás da cabeça preso por um osso creme e um
// coquinho no alto; corpo marrom-escuro com peitilho bege felpudo em pontas; as asas grandes dobradas
// sobre os ombros como um manto (cobertura marrom e remiges cinza descendo para trás); saia de ossos
// creme em pontas na cintura; cauda marrom atrás; pernas rosadas compridas e garras cinza. Paleta
// coerente com Vullaby. Referências: arte oficial #630 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente } = P;

const ROSA = '#de8c9a';
const ROSA_CLARO = '#eaa3b0';
const ROSA_ESC = '#c4707f';
const ROSA_DOBRA = '#cf7686';
const MARROM = '#5c4c46';
const MARROM_ESC = '#4a3c37';
const MARROM_CLARO = '#6e5d55';
const BEGE = '#d8c193';
const BEGE_CLARO = '#e6d3a8';
const BEGE_ESC = '#bba377';
const CINZA_PENA = '#a8a09a';
const CINZA_PENA_ESC = '#8c847e';
const OSSO = '#efe2ba';
const OSSO_ESC = '#d9c99c';
const BICO = '#b3b0b1';
const BICO_CLARO = '#cbc8c9';
const BICO_ESC = '#8e8b8c';
const GARRA = '#a3a1a1';
const IRIS = '#d23a3a';
const TRACO = '#2a2024';

function decal(m, e, o) {
  const [x0, x1] = o.x, [y0, y1] = o.y;
  const z = Math.min(frente(e, x0, (y0 + y1) / 2), frente(e, x1, (y0 + y1) / 2), frente(e, (x0 + x1) / 2, y0), frente(e, (x0 + x1) / 2, y1));
  return cubo(m, { nome: o.nome, grupo: o.grupo, de: [x0, y0, z - (o.saliencia || 0.35)], ate: [x1, y1, z + (o.fundo || 1.2)], cor: o.cor, semBorda: true, ruido: 0, escala: o.escala || 4,
    rot: o.rot, origem: o.rot ? [(x0 + x1) / 2, (y0 + y1) / 2, z] : undefined, faces: { north: { pintar: o.pintar } } });
}
// Ponta em triângulo apontando para baixo: três degraus estreitando, girada em volta do eixo y (ang).
function ponta(m, nome, g, x, yTopo, z, comp, w, esp, ang, cor) {
  [[0, 0.45, 1], [0.45, 0.78, 0.62], [0.78, 1, 0.28]].forEach(([t0, t1, k], j) =>
    cubo(m, { nome: `${nome}_${j}`, grupo: g, de: [x - w * k, yTopo - comp * t1, z - esp / 2], ate: [x + w * k, yTopo - comp * t0, z + esp / 2], cor, semBorda: j > 0,
      rot: [0, -ang, 0], origem: [x, yTopo, z] }));
}

function montar() {
  const m = P.criar('mandibuzz', { semente: 630 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 9, 0], 'raiz');
  grupo(m, 'pescoco', [0, 24, -0.6], 'corpo');
  grupo(m, 'cabeca', [0, 29.5, -1.4], 'pescoco');
  grupo(m, 'cabelo', [0, 33, 1.6], 'cabeca');
  grupo(m, 'asa_dir', [6.0, 26, 0.6], 'corpo');
  grupo(m, 'asa_esq', [-6.0, 26, 0.6], 'corpo');
  grupo(m, 'asa_dir_d', [6.0, 26, 0.6], 'asa_dir');
  grupo(m, 'asa_esq_d', [-6.0, 26, 0.6], 'asa_esq');
  grupo(m, 'cauda', [0, 10, 4.5], 'corpo');
  grupo(m, 'perna_dir', [3.0, 9, 0.2], 'corpo');
  grupo(m, 'perna_esq', [-3.0, 9, 0.2], 'corpo');

  // Corpo marrom-escuro, ovo alto.
  const corpo = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 18.0, 0.8], raios: [6.4, 8.6, 5.8], chao: 8.6, passo: 1.1, cor: MARROM_ESC, cor_topo: MARROM });
  // Peitilho bege felpudo na frente, com pontas para baixo.
  const peito = elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 20.4, -0.8], raios: [5.6, 6.4, 4.9], passo: 1.0, cor: BEGE_ESC, cor_topo: BEGE_CLARO });
  for (let i = 0; i < 7; i++) {
    const ang = -60 + i * 20, r = ang * Math.PI / 180;
    const x = Math.sin(r) * 5.0, z = -0.8 - Math.cos(r) * 4.3;
    ponta(m, 'peito_ponta_' + i, 'corpo', x, 16.0, z, 3.0 + (i % 2) * 1.2 + (i === 3 ? 0.8 : 0), 1.5, 1.0, ang, i % 2 ? BEGE : BEGE_CLARO);
  }
  // Tufos de pena no peitilho (traços mais escuros em V).
  decal(m, peito, { nome: 'peito_tufos', grupo: 'corpo', x: [-3.4, 3.4], y: [17.0, 23.0], cor: BEGE, saliencia: 0.2, pintar: (p) => {
    for (const [cx, cy] of [[0.3, 0.3], [0.7, 0.3], [0.5, 0.55], [0.25, 0.75], [0.75, 0.75]]) {
      P.linha(p, (cx - 0.12) * p.w, (cy - 0.1) * p.h, cx * p.w, (cy + 0.08) * p.h, BEGE_ESC);
      P.linha(p, cx * p.w, (cy + 0.08) * p.h, (cx + 0.12) * p.w, (cy - 0.1) * p.h, BEGE_ESC);
    }
  } });

  // Saia de ossos: cinta creme na cintura e pontas penduradas em volta (mais curtas atrás).
  elipsoide(m, { nome: 'cinta', grupo: 'corpo', centro: [0, 12.6, 0.6], raios: [6.9, 1.2, 6.3], camadas: 2, cor: OSSO_ESC, cor_topo: OSSO, redondo: true });
  for (let i = 0; i < 16; i++) {
    const ang = -180 + i * 22.5 + 11.25, r = ang * Math.PI / 180;
    const x = Math.sin(r) * 6.6, z = 0.6 - Math.cos(r) * 6.0;
    const comp = 3.6 + (i % 2) * 1.6 + Math.max(0, Math.cos(r)) * 0.8;
    ponta(m, 'saia_' + i, 'corpo', x, 12.4, z, comp, 1.5, 0.9, ang, i % 2 ? OSSO : OSSO_ESC);
  }

  // Pescoço pelado rosa, com a dobra de pele mais escura e cheia na base, na frente.
  elipsoide(m, { nome: 'pescoco', grupo: 'pescoco', centro: [0, 26.8, -1.4], raios: [2.9, 3.0, 2.9], passo: 1.0, cor: ROSA, cor_topo: ROSA_CLARO });
  elipsoide(m, { nome: 'dobra', grupo: 'pescoco', centro: [0, 25.2, -2.2], raios: [4.4, 2.6, 3.6], camadas: 3, cor: ROSA_ESC, cor_topo: ROSA_DOBRA });

  // Cabeça rosa alongada para a frente, coquinho no alto.
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 31.6, -1.6], raios: [4.9, 3.5, 4.6], passo: 0.8, cor: ROSA_ESC, cor_topo: ROSA_CLARO });
  elipsoide(m, { nome: 'coque', grupo: 'cabeca', centro: [0, 34.9, 0.4], raios: [1.7, 1.1, 1.7], camadas: 2, cor: ROSA_CLARO });
  // Bico grande cinza em gancho.
  const zb = frente(cab, 0, 31.0);
  const bc = (n, de, ate, cor, extra) => cubo(m, { nome: n, grupo: 'cabeca', de, ate, cor, faces: { up: { cor: BICO_CLARO } }, ...(extra || {}) });
  bc('bico_base', [-1.9, 29.0, zb - 1.0], [1.9, 32.6, zb + 1.0], BICO);          // cera, encostada na cara
  bc('bico', [-1.6, 29.2, zb - 3.4], [1.6, 32.8, zb - 1.0], BICO);               // ponte alta e comprida
  bc('bico_frente', [-1.3, 28.6, zb - 5.0], [1.3, 32.4, zb - 3.4], BICO);
  bc('bico_curva', [-1.0, 27.4, zb - 6.0], [1.0, 31.6, zb - 4.8], BICO, { rot: [-18, 0, 0], origem: [0, 31.6, zb - 4.8] }); // gancho descendo
  bc('bico_ponta', [-0.6, 26.4, zb - 5.6], [0.6, 28.0, zb - 4.6], BICO_ESC);
  cubo(m, { nome: 'bico_baixo', grupo: 'cabeca', de: [-1.2, 28.2, zb - 3.4], ate: [1.2, 29.2, zb + 0.4], cor: BICO_ESC });
  cubo(m, { nome: 'narina', grupo: 'cabeca', de: [-1.65, 31.0, zb - 2.6], ate: [1.65, 31.6, zb - 2.0], cor: BICO_ESC, semBorda: true });
  // Olhos: vermelhos de pálpebra caída, delineado preto com rabo para fora e para cima.
  const olhoP = (lado) => (p) => {
    // x do pintor cresce para −X (face norte vista de fora): em +X o canto de fora fica à esquerda.
    const fora = lado > 0 ? 0 : p.w - 1, dentro = p.w - 1 - fora;
    P.elipse(p, p.w / 2, p.h * 0.62, p.w * 0.36, p.h * 0.3, '#f4f1ee');
    P.elipse(p, p.w / 2, p.h * 0.66, p.w * 0.24, p.h * 0.26, IRIS);
    P.elipse(p, p.w / 2, p.h * 0.7, p.w * 0.1, p.h * 0.13, '#5a1418');
    p.ret(Math.round(p.w / 2 + 1), Math.round(p.h * 0.56), 1, 1, '#ffffff');
    // pálpebra caída (rosa) cobrindo a metade de cima, e delineado grosso
    for (let x = 0; x < p.w; x++) {
      const t = Math.abs(x - fora) / p.w; const yl = Math.round(p.h * (0.5 - 0.08 * t));
      for (let y = 0; y < yl; y++) p.px(x, y, ROSA);
      for (let k = -1; k <= 2; k++) p.px(x, yl + k, TRACO);
    }
    P.linha(p, fora, p.h * 0.42, fora + (lado > 0 ? 1 : -1) * p.w * 0.1, p.h * 0.12, TRACO);
    P.linha(p, fora + (lado > 0 ? 1 : -1), p.h * 0.42, fora + (lado > 0 ? 1 : -1) * p.w * 0.12, p.h * 0.14, TRACO);
    P.linha(p, dentro, p.h * 0.55, dentro + (lado > 0 ? -1 : 1) * p.w * 0.1, p.h * 0.85, TRACO);
  };
  decal(m, cab, { nome: 'olho_dir', grupo: 'cabeca', x: [1.6, 4.4], y: [30.8, 33.6], cor: ROSA, escala: 6, pintar: olhoP(1), rot: [0, -28, 0] });
  decal(m, cab, { nome: 'olho_esq', grupo: 'cabeca', x: [-4.4, -1.6], y: [30.8, 33.6], cor: ROSA, escala: 6, pintar: olhoP(-1), rot: [0, 28, 0] });

  // Rabo de cavalo: penas marrom-escuras saindo de trás da cabeça para trás e para cima, preso por um osso.
  [[-6, 9.0, 2.6, 0, MARROM], [-30, 8.0, 2.4, 0.4, MARROM_ESC], [18, 7.0, 2.2, -0.4, MARROM]].forEach(([az, comp, w, dx, cor], i) => {
    const o = { rot: [58 - i * 8, az, 0], origem: [0, 33, 1.6] };
    cubo(m, { nome: `cabelo_${i}_a`, grupo: 'cabelo', de: [dx - w / 2, 32.4, 1.0], ate: [dx + w / 2, 33 + comp * 0.6, 2.2], cor, ...o });
    cubo(m, { nome: `cabelo_${i}_b`, grupo: 'cabelo', de: [dx - w * 0.3, 33 + comp * 0.6, 1.1], ate: [dx + w * 0.3, 33 + comp, 2.1], cor, ...o });
  });
  // Osso em haltere atravessado no rabo de cavalo, atrás da cabeça (bem visível de frente e de lado).
  const oc = [0, 36.4, 4.2];
  const giroO = { rot: [0, 0, -16], origem: oc };
  cubo(m, { nome: 'osso_haste', grupo: 'cabelo', de: [oc[0] - 2.2, oc[1] - 0.45, oc[2] - 0.45], ate: [oc[0] + 2.2, oc[1] + 0.45, oc[2] + 0.45], cor: OSSO, ...giroO });
  // Duas bolotas arredondadas em cada ponta (cruz de três caixas = bola em voxel).
  for (const s of [1, -1]) for (const dy of [-0.75, 0.75]) {
    const c = [oc[0] + s * 2.5, oc[1] + dy, oc[2]], n = `osso_bola_${s > 0 ? 'd' : 'e'}${dy > 0 ? 'c' : 'b'}`;
    [[0.9, 0.6, 0.6], [0.6, 0.9, 0.6], [0.6, 0.6, 0.9]].forEach(([rx, ry, rz], j) =>
      cubo(m, { nome: `${n}_${j}`, grupo: 'cabelo', de: [c[0] - rx, c[1] - ry, c[2] - rz], ate: [c[0] + rx, c[1] + ry, c[2] + rz], cor: j ? OSSO : OSSO_ESC, semBorda: true, ...giroO }));
  }

  // Asas dobradas como capa: ombro arredondado e penas de cobertura em arco envolvendo o flanco (da frente
  // até as costas), a borda de baixo recortada; as remiges cinza continuam a mesma borda, descendo para trás.
  const pecasAsa = [];
  for (const sx of [1, -1]) elipsoide(m, { nome: sx > 0 ? 'asa_dir_ombro' : 'asa_esq_ombro', grupo: sx > 0 ? 'asa_dir_d' : 'asa_esq_d', centro: [6.6 * sx, 22.6, 1.6], raios: [4.0, 5.4, 5.6],
    passo: 1.0, cor: MARROM, cor_topo: MARROM_CLARO });
  const ARCO = [70, 88, 106, 124, 142, 160];
  ARCO.forEach((a, k) => {
    const r = a * Math.PI / 180;
    const x = Math.sin(r) * 7.0, z = 0.6 - Math.cos(r) * 6.6;
    const yb = 11.6 - (k % 2) * 1.2 - Math.sin(r) * 0.8;              // borda de baixo em pontas
    const o = { rot: [0, -a, 0], origem: [x, 20, z] };
    const x2 = Math.sin(r) * 7.7, z2 = 0.6 - Math.cos(r) * 7.1;            // faixa do meio, mais saliente (bojo da asa)
    pecasAsa.push({ nome: 'asa_dir_capa_meio_' + k, grupo: 'asa_dir_d', de: [x2 - 1.8, 15.6, z2 - 0.75], ate: [x2 + 1.8, 22.0, z2 + 0.75], cor: k % 2 ? MARROM : MARROM_CLARO, rot: [0, -a, 0], origem: [x2, 20, z2] });
    pecasAsa.push({ nome: 'asa_dir_capa_' + k, grupo: 'asa_dir_d', de: [x - 1.7, yb, z - 0.75], ate: [x + 1.7, 16.0, z + 0.75], cor: k % 2 ? MARROM_ESC : MARROM, ...o });
    pecasAsa.push({ nome: 'asa_dir_capa_ponta_' + k, grupo: 'asa_dir_d', de: [x - 0.8, yb - 1.4, z - 0.7], ate: [x + 0.8, yb, z + 0.7], cor: MARROM_ESC, semBorda: true, ...o });
    if (a >= 58) {                                                     // remiges cinza saindo da borda (lado e costas)
      const c = 8.4 - Math.abs(a - 108) * 0.03;
      const og = { rot: [-14 + (a - 118) * 0.1, -a, 0], origem: [x + Math.sin(r) * 0.3, yb + 0.6, z - Math.cos(r) * 0.3] };
      pecasAsa.push({ nome: 'asa_dir_remige_' + k, grupo: 'asa_dir_d', de: [x - 1.5, yb + 0.6 - c, z - 0.5], ate: [x + 1.5, yb + 0.6, z + 0.5], cor: k % 2 ? CINZA_PENA_ESC : CINZA_PENA, ...og,
        faces: { north: { pintar: (p) => p.ret(Math.floor(p.w / 2), 0, 1, p.h, CINZA_PENA_ESC) }, south: { pintar: (p) => p.ret(Math.floor(p.w / 2), 0, 1, p.h, CINZA_PENA_ESC) } } });
      pecasAsa.push({ nome: 'asa_dir_remige_ponta_' + k, grupo: 'asa_dir_d', de: [x - 0.7, yb + 0.6 - c - 1.3, z - 0.45], ate: [x + 0.7, yb + 0.6 - c, z + 0.45], cor: CINZA_PENA, semBorda: true, ...og });
    }
  });
  for (const c of pecasAsa) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), c.grupo.replace('_dir', '_esq'))); }

  // Cauda: penas marrons atrás, descendo.
  [[-2.2, 7.0, -10], [0, 8.4, 0], [2.2, 7.0, 10]].forEach(([x, c, az], i) =>
    cubo(m, { nome: 'cauda_' + i, grupo: 'cauda', de: [x - 1.4, 10 - c, 4.0], ate: [x + 1.4, 11, 5.4], cor: i === 1 ? MARROM : MARROM_ESC, rot: [-30, az, 0], origem: [0, 10, 4.5] }));

  // Pernas rosadas compridas (escamadas) e pés com garras cinza.
  const escama = (p) => { for (let y = 2; y < p.h; y += 3) p.ret(0, y, p.w, 1, ROSA_ESC); };
  const pecasPerna = [
    { nome: 'coxa_dir', grupo: 'perna_dir', de: [1.9, 6.6, -1.2], ate: [4.1, 10.0, 1.4], cor: MARROM_ESC },
    { nome: 'canela_dir', grupo: 'perna_dir', de: [1.9, 0.9, -1.1], ate: [4.1, 7.2, 0.9], cor: ROSA, escala: 3, faces: { north: { pintar: escama }, east: { pintar: escama }, west: { pintar: escama }, south: { pintar: escama } } },
    { nome: 'pe_dir', grupo: 'perna_dir', de: [1.8, 0, -1.8], ate: [4.2, 1.2, 1.0], cor: ROSA_ESC },
    { nome: 'dedo_tras_dir', grupo: 'perna_dir', de: [2.5, 0, 0.8], ate: [3.5, 0.9, 2.6], cor: ROSA_ESC },
    { nome: 'garra_tras_dir', grupo: 'perna_dir', de: [2.6, 0, 2.6], ate: [3.4, 0.8, 3.6], cor: GARRA },
  ];
  [-26, 0, 26].forEach((a, k) => {
    const o = [3.0, 0, -1.4];
    pecasPerna.push({ nome: 'dedo_dir_' + k, grupo: 'perna_dir', de: [2.45, 0, -4.4], ate: [3.55, 1.0, -1.4], cor: ROSA, rot: [0, a, 0], origem: o });
    pecasPerna.push({ nome: 'garra_dir_' + k, grupo: 'perna_dir', de: [2.55, -0.0, -5.8], ate: [3.45, 1.1, -4.4], cor: GARRA, rot: [0, a, 0], origem: o, faces: { north: { cor: '#8a8888' } } });
  });
  for (const c of pecasPerna) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'perna_esq')); }

  // Desmaio: tomba para −X; a asa de baixo recolhe para cima e o corpo baixa até o flanco tocar o chão.
  const ergue = Math.max(0, -P.caixa(m).min[0]) * 0.9;
  const desce = Math.max(0, ergue - 7.6);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]])];
  // Voo: as asas (filho _d) abrem para os lados e o osso do gerador (asa_dir/asa_esq) faz a batida.
  const voo = [P.rot('asa_dir_d', [[0, 0, 0, 62], [0.6, 0, 0, 62]]), P.rot('asa_esq_d', [[0, 0, 0, -62], [0.6, 0, 0, -62]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['cabelo'],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]],
    andar: 'pernas', passo: 20, voa: true, extras: { faint: desmaio, air_fly: voo },
  });
  return m;
}
module.exports = { montar };
