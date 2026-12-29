'use strict';
// Phione (#489) — pequeno mítico do mar, azul-claro e liso: cabeça grande redonda que estreita no alto
// e termina num lóbulo achatado (boia/boné largo e baixo), de onde sai uma antena longa
// e achatada que cai para trás e termina em ponta de dois lóbulos; dois círculos azul-escuros na testa
// ligados por traços aos olhos (olhos grandes pretos com aro azul); sorriso; corpo minúsculo sob a
// cabeça com a joia vermelha no peito e dois braços-nadadeira largos abertos para os lados e para baixo.
// Referência: arte oficial #489 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
// F.tubo gira para o lado errado os segmentos que DESCEM (dy < 0) com deslocamento em x (o giro X de 180°
// inverte o sinal do giro Z). Um segmento invertido (b→a) é a mesma peça, então cada segmento é montado
// sempre de baixo para cima.
const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : (Array.isArray(o.cor) ? o.cor[Math.min(i, o.cor.length - 1)] : o.cor);
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});
const ponta = (m, o) => {
  const n = o.n || 3, cv = o.curva || [0, 0, 0], pts = [];
  for (let i = 0; i <= n; i++) { const t = i / n; pts.push([0, 1, 2].map(e => o.a[e] + (o.b[e] - o.a[e]) * t + cv[e] * t * t).concat([o.r0 + (o.r1 - o.r0) * t])); }
  return tubo(m, { ...o, pts, esp: o.esp != null ? o.esp : 1 });
};
const { cubo, grupo, elipsoide } = P;

const AZUL = '#62b6d6';
const AZUL_ESC = '#3e8cb0';
const AZUL_CLARO = '#8cd2ea';
const AZUL_OLHO = '#2a84c8';
const PRETO = '#1e2028';
const VERMELHO = '#e04a44';

// Elipsoide de planta mais redonda (5 caixas por fatia em vez das 3 de P.elipsoide): a cabeça não vira
// "caixa de cantos chanfrados" quando vista de cima/de lado (ex.: no desmaio, tombada).
function esfera(m, e) {
  const [cx, cy, cz] = e.centro, [rx, ry, rz] = e.raios;
  const n = Math.max(3, Math.round(ry * 2 / (e.passo || 0.5)));
  const h = 2 * ry / n, plano = [[1, 0.42, 0], [0.42, 1, 0.01], [0.92, 0.62, 0.02], [0.62, 0.92, 0.03], [0.8, 0.8, 0.04]];
  e.cubos = [];
  for (let i = 0; i < n; i++) {
    const a = cy - ry + i * h, b = a + h, t = ((a + b) / 2 - cy) / ry;
    const f = Math.sqrt(Math.max(0.04, 1 - t * t));
    const cor = e.cor_topo ? P.mistura(e.cor, e.cor_topo, Math.max(0, Math.min(1, (t + 1) / 2))) : e.cor;
    plano.forEach(([fx, fz, d], k) => e.cubos.push(cubo(m, { nome: `${e.nome}_${i}${k ? '_' + k : ''}`, grupo: e.grupo,
      de: [cx - rx * f * fx, a + d, cz - rz * f * fz], ate: [cx + rx * f * fx, b - d, cz + rz * f * fz], cor, escala: e.escala || 1, semBorda: true, ruido: 0.012, ocultar: i > 0 ? ['down'] : [] })));
  }
  return e;
}

function montar() {
  const m = P.criar('phione', { semente: 489 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 4, 0], 'raiz');
  grupo(m, 'cabeca', [0, 7, 0], 'corpo');
  grupo(m, 'antena', [0, 17.4, 0.6], 'cabeca');
  grupo(m, 'braco_dir', [1.8, 5.2, 0], 'corpo');
  grupo(m, 'braco_esq', [-1.8, 5.2, 0], 'corpo');

  // Corpinho sob a cabeça com a joia vermelha e uma pontinha embaixo.
  elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 5.0, 0], raios: [1.8, 1.8, 1.6], passo: 0.6, cor: AZUL_ESC, cor_topo: AZUL });
  ponta(m, { nome: 'pontinha', grupo: 'corpo', a: [0, 3.6, 0], b: [0, 2.0, -0.2], r0: 1.2, r1: 0.2, cor: AZUL, n: 2 });
  cubo(m, { nome: 'joia', grupo: 'corpo', de: [-0.6, 4.0, -1.9], ate: [0.6, 5.4, -1.3], cor: VERMELHO, escala: 6, ruido: 0,
    faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, VERMELHO); p.ret(1, 1, 2, 2, '#ff9c90'); } } } });

  // Cabeça redonda (um pouco mais larga embaixo) que estreita no alto num "pescocinho" e termina no
  // LÓBULO ACHATADO (boné/boia larga e baixa) em cima — não em ponta.
  const cab = esfera(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 10.4, 0], raios: [5.0, 4.4, 4.6], passo: 0.5, cor: AZUL, cor_topo: AZUL_CLARO, escala: 5 });
  esfera(m, { nome: 'cab_topo', grupo: 'cabeca', centro: [0, 13.2, 0.2], raios: [3.6, 1.9, 3.4], passo: 0.5, cor: AZUL, cor_topo: AZUL_CLARO });
  elipsoide(m, { nome: 'colo_boia', grupo: 'cabeca', centro: [0, 14.9, 0.3], raios: [1.9, 0.9, 1.9], camadas: 3, cor: AZUL });
  esfera(m, { nome: 'boia', grupo: 'cabeca', centro: [0, 16.1, 0.4], raios: [3.3, 1.25, 3.0], passo: 0.45, cor: AZUL, cor_topo: AZUL_CLARO });

  // Rosto: olhos grandes com aro azul, círculos na testa ligados por traços, sorriso.
  // Rosto pintado direto na superfície da cabeça (só a frente): olhos com aro, círculos da testa
  // ligados aos olhos por traços, sorriso.
  const dist = (x, y, cx, cy, rx, ry) => Math.pow((x - cx) / rx, 2) + Math.pow((y - cy) / ry, 2);
  const rosto = (x, y, z) => {
    if (z > -2.2) return null;
    for (const s of [1, -1]) {
      const d = dist(x, y, s * 1.9, 10.2, 1.05, 1.35);
      if (d <= 0.45) return Math.abs(x - s * 1.75) < 0.3 && Math.abs(y - 10.7) < 0.3 ? '#ffffff' : PRETO;
      if (d <= 1) return AZUL_OLHO;
      if (dist(x, y, s * 1.15, 13.0, 0.6, 0.6) <= 1) return AZUL_OLHO;
      // traço da testa ao olho
      const t = (y - 11.5) / (12.4 - 11.5);
      if (t >= 0 && t <= 1 && Math.abs(x - s * (1.75 - (1.75 - 1.15) * t)) < 0.17) return AZUL_ESC;
    }
    if (Math.abs(x) < 0.7 && Math.abs(y - (8.3 - (0.49 - x * x) * 0.8)) < 0.16) return '#2a5a78';
    return null;
  };
  F.pintarCubos(m, cab.cubos, rosto);

  // Antena longa e achatada: sobe da bolinha, curva para trás e cai até uma ponta em dois lóbulos.
  tubo(m, { nome: 'antena', grupo: 'antena', pts: [[0, 16.8, 2.0, 1.8], [0, 18.0, 4.2, 1.9], [0, 17.4, 7.6, 1.9], [0, 14.6, 11.2, 1.9], [0, 10.6, 14.0, 1.9], [0, 7.4, 15.4, 2.0]], cor: AZUL, esp: 0.5 });
  for (const s of [1, -1]) elipsoide(m, { nome: 'lobulo_' + (s > 0 ? 'dir' : 'esq'), grupo: 'antena', centro: [s * 1.0, 6.6, 15.7], raios: [1.15, 1.4, 0.5], camadas: 3, cor: AZUL });

  // Braços-nadadeira: largos e achatados, abertos para os lados e para baixo.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', l = s > 0 ? 'dir' : 'esq';
    tubo(m, { nome: 'nadadeira_' + l, grupo: g, pts: [[s * 1.6, 5.2, 0, 1.0], [s * 3.6, 4.0, -0.4, 1.5], [s * 5.4, 3.0, -0.6, 1.8]], cor: AZUL, esp: 0.5 });
    // pá arredondada na ponta
    elipsoide(m, { nome: 'pa_' + l, grupo: g, centro: [s * 6.4, 2.6, -0.6], raios: [1.8, 1.3, 0.55], camadas: 4, cor: AZUL, cor_topo: AZUL_CLARO });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], antenas: ['antena'], andar: 'flutuar',
  });
  return m;
}
module.exports = { montar };
