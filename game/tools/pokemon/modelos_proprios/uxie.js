'use strict';
// Uxie (#480) — ser do conhecimento (trio dos lagos), flutuando: corpo pequeno cinza-azulado, bracinhos
// finos de três pontas, pernas dobradas que afinam em pés pontudos; duas caudas longas e finas que fazem
// um arco para baixo e sobem até pontas em flor de quatro pétalas com joia vermelha (e "dentes" no talo);
// cabeça com elmo amarelo-ouro redondo em gomos (como um cérebro), dois gomos laterais enrolando-se para
// baixo em volta do rosto; olhos FECHADOS (traço); joia vermelha na testa. Referência: arte oficial #480.
// corpoLago() é reaproveitado por azelf.js (mesma família, cabeça diferente).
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

const PELE = '#a8bcdc';
const PELE_ESC = '#8098c0';
const PELE_CLARA = '#c4d4ec';
const VERMELHO = '#d02c34';
const AMARELO = '#f2c95a';
const AMARELO_ESC = '#d8a63c';
const AMARELO_CLARO = '#fbe08a';

// Corpo, braços, pernas e caudas comuns ao trio. Cria os grupos raiz/corpo/cabeca/braços/cauda.
function corpoLago(m) {
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 9, 0], 'raiz');
  grupo(m, 'cabeca', [0, 13.6, 0], 'corpo');
  grupo(m, 'braco_dir', [2.0, 12.4, 0], 'corpo');
  grupo(m, 'braco_esq', [-2.0, 12.4, 0], 'corpo');
  grupo(m, 'cauda', [0, 8, 1.6], 'corpo');
  // tronco em pera (estreito no peito, largo no quadril)
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 10.8, 0], raios: [1.6, 2.8, 1.5], passo: 0.6, cor: PELE, cor_topo: PELE_CLARA });
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 8.3, 0.2], raios: [2.1, 1.6, 1.8], passo: 0.6, cor: PELE_ESC, cor_topo: PELE });
  cubo(m, { nome: 'pescoco', grupo: 'corpo', de: [-0.7, 12.6, -0.6], ate: [0.7, 14.4, 0.6], cor: PELE_CLARA });
  // pernas dobradas: coxa para a frente, canela para baixo, pé pontudo
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    tubo(m, { nome: 'perna_' + l, grupo: 'corpo', pts: [[s * 1.4, 8.0, 0.0, 1.7], [s * 1.9, 7.2, -2.0, 1.5], [s * 1.9, 4.8, -1.8, 1.0], [s * 1.9, 3.6, -2.6, 0.4]], cor: PELE, esp: 0.9 });
  }
  // braços finos com três pontinhas
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', l = s > 0 ? 'dir' : 'esq';
    tubo(m, { nome: 'braco_' + l, grupo: g, pts: [[s * 1.6, 12.4, 0, 0.8], [s * 3.4, 10.8, -0.4, 0.7], [s * 4.4, 9.4, -0.6, 0.6]], cor: PELE, esp: 1 });
    for (let k = -1; k <= 1; k++) ponta(m, { nome: `dedo_${l}${k + 1}`, grupo: g, a: [s * 4.4, 9.4, -0.6], b: [s * (4.8 + 0.3 * k), 8.4 + k * 0.2, -0.6 + k * 0.6], r0: 0.4, r1: 0.15, cor: PELE_CLARA, n: 1 });
  }
  // duas caudas: descem em arco por trás e sobem até as flores de quatro pétalas com joia
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    const pts = [[s * 0.5, 8.0, 1.8, 0.8], [s * 0.8, 4.4, 3.6, 0.7], [s * 1.0, 2.2, 7.0, 0.6], [s * 1.2, 3.4, 10.6, 0.55], [s * 1.6, 7.6, 12.2, 0.5], [s * 1.8, 11.6, 12.0, 0.5]];
    tubo(m, { nome: 'cauda_' + l, grupo: 'cauda', pts, cor: PELE_ESC, esp: 1 });
    const [x, y, z] = [s * 1.8, 12.4, 12.0];
    // dentes do talo
    for (const k of [0, 1]) cubo(m, { nome: `dente_${l}${k}`, grupo: 'cauda', de: [x - 0.9, 10.6 + k * 0.6, z - 0.2], ate: [x + 0.9, 10.9 + k * 0.6, z + 0.2], cor: PELE_ESC });
    // bulbo central com a joia vermelha (de frente)
    elipsoide(m, { nome: 'bulbo_' + l, grupo: 'cauda', centro: [x, y + 0.8, z], raios: [1.6, 1.7, 1.1], camadas: 4, cor: PELE_CLARA });
    cubo(m, { nome: 'joia_cauda_' + l, grupo: 'cauda', de: [x - 0.6, y + 0.1, z - 1.15], ate: [x + 0.6, y + 1.6, z - 0.7], cor: VERMELHO, ruido: 0 });
    // quatro pétalas pontudas (duas para os lados, duas para cima)
    for (const [ax, ay] of [[1, 0.6], [-1, 0.6], [0.35, 1], [-0.35, 1]]) ponta(m, { nome: `petala_${l}_${ax}_${ay}`.replace(/[.-]/g, 'm'), grupo: 'cauda', a: [x + ax * 0.6, y + 1.0, z], b: [x + ax * 4.0, y + 1.0 + ay * 3.6, z], r0: 2.6, r1: 0.3, cor: PELE_ESC, n: 2, esp: 0.45 });
  }
}

// Joia vermelha da testa (decalque) — em frente da cabeça no ponto (y, z).
function joiaTesta(m, y, z) {
  cubo(m, { nome: 'joia_testa', grupo: 'cabeca', de: [-0.7, y - 0.9, z - 0.5], ate: [0.7, y + 0.9, z + 0.4], cor: VERMELHO, escala: 6, ruido: 0,
    faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, VERMELHO); p.ret(Math.round(p.w * 0.3), Math.round(p.h * 0.2), 2, 2, '#ff9a9a'); } } } });
}

function montar() {
  const m = P.criar('uxie', { semente: 480 });
  corpoLago(m);
  // cabeça: rosto cinza-azulado pequeno sob o elmo amarelo
  const cab = elipsoide(m, { nome: 'rosto_base', grupo: 'cabeca', centro: [0, 15.6, -0.4], raios: [2.0, 2.0, 1.8], passo: 0.6, cor: PELE_CLARA });
  const zf = P.frente(cab, 0, 15.4);
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-1.6, 14.2, zf - 0.2], ate: [1.6, 16.4, zf + 0.6], cor: PELE_CLARA, escala: 8, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    // olhos fechados: traços curvos; boquinha
    for (const fx of [0.25, 0.75]) for (let i = -3; i <= 3; i++) p.px(Math.round(p.w * fx + i), Math.round(p.h * 0.42 + Math.abs(i) * 0.4), '#3a3a50');
    p.ret(Math.round(p.w * 0.45), Math.round(p.h * 0.78), Math.round(p.w * 0.1), 1, '#6a6a86');
  } } } });
  // elmo amarelo em gomos: calota grande arredondada, sulcos verticais, um pouco à frente
  elipsoide(m, { nome: 'elmo', grupo: 'cabeca', centro: [0, 18.4, 0.2], raios: [4.0, 3.4, 3.6], passo: 0.6, cor: AMARELO, cor_topo: AMARELO_CLARO, escala: 3,
    mundo: (x, y, z) => (Math.abs(x) % 2.2 < 0.25 && y > 16.5 ? AMARELO_ESC : null) });
  // gomos laterais que descem e se enrolam para dentro em volta do rosto
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    tubo(m, { nome: 'gomo_' + l, grupo: 'cabeca', pts: [[s * 3.0, 17.2, -1.0, 2.4], [s * 3.4, 15.0, -1.4, 2.2], [s * 2.8, 13.4, -1.6, 1.8], [s * 1.8, 13.2, -2.0, 1.3]], cor: AMARELO, esp: 1 });
    // olho do caracol do gomo
    cubo(m, { nome: 'caracol_' + l, grupo: 'cabeca', de: [s * 3.6 - 0.2, 14.0, -2.4], ate: [s * 3.6 + 0.2, 16.0, -0.4], cor: AMARELO,
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.4, p.h * 0.4, AMARELO_ESC); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.22, p.h * 0.22, AMARELO); } } } });
  }
  // aba da frente do elmo (franja) sobre a testa, com a joia
  tubo(m, { nome: 'franja', grupo: 'cabeca', pts: [[0, 20.6, -2.0, 2.2], [0, 19.2, -3.2, 2.2], [0, 17.6, -3.2, 1.8]], cor: AMARELO, esp: 0.8 });
  joiaTesta(m, 18.0, -3.8);

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'flutuar',
  });
  return m;
}
module.exports = { montar, corpoLago, joiaTesta, cores: { PELE, PELE_ESC, PELE_CLARA, VERMELHO } };
