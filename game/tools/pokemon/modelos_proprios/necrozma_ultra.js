'use strict';
// Ultra Necrozma (#800, forma Ultra) — dragão de luz flutuante: corpo amarelo-claro brilhante que afina
// numa ponta embaixo (sem pernas nem cauda), placas de cristal douradas grandes no peito e no ventre,
// braços pendentes que terminam em prismas dourados enormes com garras; cabeça pontuda com crista em
// leque de espinhos de luz; dois pares de asas de luz amarelo-pálido abertas, lâminas de cristal lisas
// com nervura dourada no bordo e garra em gancho na ponta. Referência: arte oficial (necrozma-ultra, só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const F4 = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;
const { cristal } = require('./necrozma');

const LUZ = '#fff6c4';
const LUZ_CLARA = '#fffadc';
const MEMBRANA = '#fbefb0';
const OURO = '#d6b840';
const OURO_ESC = '#a68a24';

function cristalOuro(m, c) {
  const pint = (p) => { for (let y = 0; y < p.h; y++) p.ret(0, y, p.w, 1, P.mistura(LUZ_CLARA, OURO, Math.min(1, y / Math.max(1, p.h * 0.7)))); p.moldura(OURO_ESC); };
  return cubo(m, { ...c, cor: OURO, semBorda: true, faces: { north: { pintar: pint }, south: { pintar: pint }, east: { pintar: pint }, west: { pintar: pint }, up: { pintar: (p) => p.moldura(OURO_ESC) } } });
}

function montar() {
  const m = P.criar('necrozma_ultra', { semente: 801 });
  void cristal;
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 16, 0], 'raiz');
  grupo(m, 'cabeca', [0, 34, -1], 'corpo');
  grupo(m, 'asa_dir', [3.5, 30, 1], 'corpo');
  grupo(m, 'asa_esq', [-3.5, 30, 1], 'corpo');
  grupo(m, 'braco_dir', [4.6, 30, -0.4], 'corpo');
  grupo(m, 'braco_esq', [-4.6, 30, -0.4], 'corpo');

  // Corpo de luz e placas douradas.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 24, 0], raios: [4.4, 8, 3.4], passo: 1, cor: LUZ, cor_topo: LUZ_CLARA });
  // placas de cristal douradas grandes no peito (largas nos ombros, em V até o ventre)
  for (const s of [1, -1]) cristalOuro(m, { nome: s > 0 ? 'peito_dir' : 'peito_esq', grupo: 'corpo', de: [s > 0 ? 0.2 : -4.6, 25, -4.4], ate: [s > 0 ? 4.6 : -0.2, 32, -1.6], rot: [-6, s * 16, -s * 10], origem: [0, 28.5, -3] });
  cristalOuro(m, { nome: 'peito', grupo: 'corpo', de: [-2.6, 24, -4.6], ate: [2.6, 30, -2.0], rot: [0, 45, 0], origem: [0, 27, -3.3] });
  cristalOuro(m, { nome: 'ventre', grupo: 'corpo', de: [-2.0, 18, -4.2], ate: [2.0, 25, -1.8], rot: [0, 45, 0], origem: [0, 21.5, -3.0] });
  F4.ponta(m, { nome: 'ventre_ponta', grupo: 'corpo', a: [0, 19.5, -3.4], b: [0, 15.0, -3.8], r0: 3.0, r1: 0.4, n: 2, esp: 0.8, cor: OURO });
  for (const s of [1, -1]) cristalOuro(m, { nome: s > 0 ? 'ombro_dir' : 'ombro_esq', grupo: 'corpo', de: [s * 4.6 - 2.0, 28.5, -2.8], ate: [s * 4.6 + 2.0, 34, 1.0], rot: [0, 0, -s * 20], origem: [s * 4, 31, -0.8] });

  // Cabeça pontuda com crista de espinhos de luz.
  cubo(m, { nome: 'pescoco', grupo: 'cabeca', de: [-1.2, 31, -2], ate: [1.2, 35, 0.4], cor: LUZ });
  elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 36.6, -1.2], raios: [2.5, 2.4, 2.6], camadas: 5, cor: LUZ_CLARA });
  F.ponta(m, { nome: 'focinho', grupo: 'cabeca', a: [0, 36.6, -2.6], b: [0, 34.0, -9.6], r0: 5.6, r1: 0.3, n: 3, esp: 0.8, cor: LUZ });
  cubo(m, { nome: 'olhos', grupo: 'cabeca', de: [-2.6, 37.0, -5.6], ate: [2.6, 38.8, -4.0], cor: LUZ_CLARA, escala: 8, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    P.elipse(p, p.w * 0.22, p.h * 0.5, p.w * 0.12, p.h * 0.35, '#e04040'); P.elipse(p, p.w * 0.78, p.h * 0.5, p.w * 0.12, p.h * 0.35, '#e04040');
    p.ret(Math.round(p.w * 0.45), Math.round(p.h * 0.2), Math.round(p.w * 0.1), Math.round(p.h * 0.6), '#4878e0');
  } } } });
  // crista em leque de espinhos de luz no alto da cabeça
  [[0, 5.0], [-34, 12.0], [34, 12.0]].forEach(([ang, L], k) => { const a = ang * Math.PI / 180;
    F4.ponta(m, { nome: 'crista_' + k, grupo: 'cabeca', a: [Math.sin(a) * 1.6, 38.6, -1.2], b: [Math.sin(a) * L, 38.6 + Math.cos(a) * L, 0.2], r0: 2.4, r1: 0.2, n: 3, esp: 0.6, cor: (i) => (i ? LUZ : OURO) }); });
  for (const s of [1, -1]) {
    F.ponta(m, { nome: s > 0 ? 'chifre_dir' : 'chifre_esq', grupo: 'cabeca', a: [s * 1.4, 37.6, -1.2], b: [s * 9, 41.5, 0.4], r0: 1.4, r1: 0.2, n: 3, curva: [0, 1, 0], cor: LUZ });
    F.ponta(m, { nome: s > 0 ? 'bigode_dir' : 'bigode_esq', grupo: 'cabeca', a: [s * 1.6, 35.8, -2.6], b: [s * 6.4, 34.6, -3.0], r0: 0.8, r1: 0.15, n: 2, cor: LUZ_CLARA });
  }

  // Asas de luz: dois pares varrendo para trás; cada uma = nervura dourada grossa do ombro à ponta,
  // com garra em gancho, e uma lâmina de cristal lisa e grossa com três pontas grandes embaixo.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    [[30.5, 24, 40, 12, 1.0], [26.5, 20, 22, 9, 1.6]].forEach(([y0, comp, yPonta, alt, z0], par) => {
      const ponto = (u) => [s * (3.5 + u * comp), y0 + (yPonta - y0) * u, z0 + u * comp * 0.3];
      const pts = [];
      for (let i = 0; i <= 4; i++) { const u = i / 4; pts.push([...ponto(u), 1.6 - u * 0.9]); }
      F4.tubo(m, { nome: `${g}_nervura_${par}`, grupo: g, pts, esp: 1, cor: (i) => (i % 2 ? OURO : OURO_ESC) });
      // membrana contínua entre a nervura e as pontas, na
      // inclinação da varredura para trás
      const dy = yPonta - y0, pol = [];
      for (let i = 0; i <= 4; i++) pol.push([i / 4 * comp, dy * i / 4 + 0.3]);
      // lâmina de cristal lisa: bordo de baixo com três pontas grandes afiadas (sem serrilhado)
      const tips = [0.3, 0.62, 0.9].map((u) => { const L = alt * (1.25 - u * 0.5), ang = (-90 + u * 55) * Math.PI / 180; return [u * comp + L * Math.cos(ang), dy * u + L * Math.sin(ang)]; });
      const borda = [];
      tips.forEach((t, k) => { borda.push(t); if (k < tips.length - 1) { const n2 = tips[k + 1]; borda.push([(t[0] + n2[0]) / 2 - 0.5, (t[1] + n2[1]) / 2 + alt * 0.45]); } });
      pol.push(...borda.reverse(), [0, -alt * 0.5]);
      const dentro = (x, y) => { let c = false; for (let i = 0, j = pol.length - 1; i < pol.length; j = i++) { const [xi, yi] = pol[i], [xj, yj] = pol[j]; if ((yi > y) !== (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) c = !c; } return c; };
      const xs = pol.map(q => q[0]), ys = pol.map(q => q[1]);
      F4.placa(m, { nome: `${g}_membrana_${par}`, grupo: g, base: [s * 3.5, y0, z0 + 0.6], rot: [0, -16.7, 0], s, dentro, ext: [Math.min(...xs), Math.max(...xs), Math.min(...ys), Math.max(...ys)],
        h: 0.6, esp: 1.4, passo: 0.3, escala: 2, cor: MEMBRANA, cores: (lx, ly) => (ly > dy * lx / comp - 1.2 ? LUZ_CLARA : null) });
      const q = ponto(1);
      F4.tubo(m, { nome: `${g}_gancho_${par}`, grupo: g, pts: [[q[0], q[1], q[2], 0.8], [q[0] - s * 0.4, q[1] + 2.6, q[2], 0.7], [q[0] - s * 2.2, q[1] + 3.2, q[2], 0.4]], esp: 1, cor: OURO });
    });
  }

  // Corpo flutuante: abaixo da cintura afina numa ponta de luz (sem pernas nem cauda).
  F4.ponta(m, { nome: 'ventre_baixo', grupo: 'corpo', a: [0, 17.5, -0.2], b: [0, 8.0, 0.6], r0: 6.0, r1: 0.4, n: 3, esp: 0.6, cor: (i) => (i === 2 ? MEMBRANA : LUZ) });
  // Braços pendentes dos ombros, terminando nas mãos de prisma dourado enorme com garras (acima do chão).
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F4.tubo(m, { nome: g, grupo: g, pts: [[s * 4.6, 30, -0.4, 2.4], [s * 7.2, 23.5, -0.6, 2.2], [s * 8.0, 19.5, -0.4, 2.0]], esp: 1, cor: LUZ });
    cristalOuro(m, { nome: g + '_prisma', grupo: g, de: [s * 8.4 - 3.0, 7.0, -3.0], ate: [s * 8.4 + 3.0, 20.0, 2.6], rot: [0, 30 * s, 0], origem: [s * 8.4, 13.5, 0] });
    cristalOuro(m, { nome: g + '_prisma2', grupo: g, de: [s * 10.4 - 1.3, 11, -2.0], ate: [s * 10.4 + 1.3, 21.5, 0.4], rot: [0, 0, -s * 10], origem: [s * 10.4, 16, -0.8] });
    F4.ponta(m, { nome: g + '_prisma_ponta', grupo: g, a: [s * 8.4, 8.0, -0.2], b: [s * 8.4, 0.6, -0.6], r0: 5.4, r1: 0.4, n: 3, esp: 0.9, cor: OURO });
    F4.ponta(m, { nome: g + '_prisma_topo', grupo: g, a: [s * 8.2, 19.0, -0.2], b: [s * 7.6, 24.0, -0.6], r0: 4.6, r1: 0.4, n: 2, esp: 0.9, cor: OURO });
    for (let k = 0; k < 4; k++) F4.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: [s * (6.4 + k * 1.4), 7.6, -1.0 + (k % 2) * 0.8], b: [s * (5.6 + k * 1.9), 2.8, -2.8 + (k % 2) * 1.4], r0: 1.2, r1: 0.2, n: 2, esp: 1, curva: [0, 0, -0.8], cor: OURO });
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]], andar: 'flutuar', voa: true });
  // Desmaio próprio: cai de bruços (asas por cima, deitadas para trás) em vez de tombar de lado e ficar
  // com o corpo erguido no ar apoiado numa asa.
  m.animacoes = m.animacoes.filter(x => x.nome !== 'faint');
  const zmin = P.caixa(m).min[2];
  P.animacao(m, 'faint', 1.2, false, [
    P.rot('raiz', [[0, 0, 0, 0], [0.25, 8, 0, 0], [0.8, -86, 0, 0], [1.2, -84, 0, 0]]),
    P.pos('raiz', [[0, 0, 0, 0], [0.25, 0, 0, 0], [0.8, 0, -zmin, 0], [1.2, 0, -zmin * 0.98, 0]]),
    P.rot('cabeca', [[0, 0, 0, 0], [0.8, 20, 0, 0], [1.2, 20, 0, 0]]),
  ]);
  return m;
}
module.exports = { montar };
