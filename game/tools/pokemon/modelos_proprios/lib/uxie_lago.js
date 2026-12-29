'use strict';
// Uxie (#480) — ser do conhecimento (trio dos lagos), flutuando: corpo pequeno cinza-azulado, bracinhos
// finos de três pontas, SEM pernas (corpo afunila embaixo); duas caudas longas e finas que fazem
// um arco para baixo e sobem até pontas em flor de quatro pétalas com joia vermelha (e "dentes" no talo);
// cabeça com elmo amarelo-ouro de DOIS lobos curvos (como um cérebro) sobre os olhos, pontas laterais enrolando-se para
// baixo em volta do rosto; olhos FECHADOS (traço); joia vermelha na testa. Referência: arte oficial #480.
// corpoLago() é reaproveitado por azelf.js (mesma família, cabeça diferente).
const P = require('./proprio');
const F = require('./formas');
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

// Cone/gota em fatias horizontais (voxel arredondado, sem degraus grossos): o = { nome, grupo, y0, y1,
// r0:[rx,rz] na base, r1:[rx,rz] no topo, perfil(t) → fator extra do raio (default 1), cx(t), cz(t) → centro
// em x/z ao longo da altura (permite pontas curvadas), passo, cor, cor_topo }.
function fatias(m, o) {
  const n = Math.max(2, Math.round((o.y1 - o.y0) / (o.passo || 0.5)));
  const h = (o.y1 - o.y0) / n, out = [];
  for (let i = 0; i < n; i++) {
    const a = o.y0 + i * h, b = a + h, t = (i + 0.5) / n;
    const k = o.perfil ? o.perfil(t) : 1;
    const rx = (o.r0[0] + (o.r1[0] - o.r0[0]) * t) * k, rz = (o.r0[1] + (o.r1[1] - o.r0[1]) * t) * k;
    const cx = o.cx ? o.cx(t) : 0, cz = o.cz ? o.cz(t) : 0;
    const cor = o.cor_topo ? mistura(o.cor, o.cor_topo, t) : o.cor;
    [[1, 0.62, 0], [0.62, 1, 0.02], [0.86, 0.86, 0.04]].forEach(([fx, fz, d], j) => {
      out.push(cubo(m, { nome: `${o.nome}_${i}${j ? '_' + j : ''}`, grupo: o.grupo, de: [cx - rx * fx, a + d, cz - rz * fz], ate: [cx + rx * fx, b - d, cz + rz * fz],
        cor, semBorda: true, ruido: 0.012, ocultar: i > 0 ? ['down'] : [] }));
    });
  }
  return out;
}
function mistura(a, b, t) {
  const h = (c) => [1, 3, 5].map(i => parseInt(c.slice(i, i + 2), 16));
  const A = h(a), B = h(b);
  return '#' + A.map((v, i) => Math.round(v + (B[i] - v) * t).toString(16).padStart(2, '0')).join('');
}
// Espiral (caracol) pintada numa face.
function espiral(p, claro, escuro) {
  P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, claro);
  P.elipse(p, p.w / 2, p.h / 2, p.w * 0.42, p.h * 0.42, escuro);
  P.elipse(p, p.w * 0.54, p.h * 0.46, p.w * 0.3, p.h * 0.3, claro);
  P.elipse(p, p.w * 0.56, p.h * 0.44, p.w * 0.18, p.h * 0.18, escuro);
  P.elipse(p, p.w * 0.58, p.h * 0.42, p.w * 0.08, p.h * 0.08, claro);
}

// Corpo, braços e caudas comuns ao trio. Cria os grupos raiz/corpo/cabeca/braços/cauda.
// Sem pernas: o trio flutua e o corpo afunila embaixo numa ponta arredondada que curva para a frente.
// As duas caudas descem por trás e sobem juntas para o lado esquerdo da criatura (−X), como na arte.
function corpoLago(m) {
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 9, 0], 'raiz');
  grupo(m, 'cabeca', [0, 13.6, 0], 'corpo');
  grupo(m, 'braco_dir', [2.0, 12.4, 0], 'corpo');
  grupo(m, 'braco_esq', [-2.0, 12.4, 0], 'corpo');
  grupo(m, 'cauda', [0, 8, 1.6], 'corpo');
  // tronco em pera (estreito no peito, barriga redonda)
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 10.8, 0], raios: [2.1, 2.9, 1.9], passo: 0.6, cor: PELE, cor_topo: PELE_CLARA });
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 8.5, -0.1], raios: [2.6, 1.9, 2.2], passo: 0.6, cor: PELE, cor_topo: PELE_CLARA });
  cubo(m, { nome: 'pescoco', grupo: 'corpo', de: [-0.7, 12.6, -0.6], ate: [0.7, 14.4, 0.6], cor: PELE_CLARA });
  // parte de baixo afunilando (sem pernas) com a ponta curvando para a frente
  fatias(m, { nome: 'base', grupo: 'corpo', y0: 4.2, y1: 7.6, r0: [0.6, 0.6], r1: [2.4, 2.0], passo: 0.45,
    perfil: (t) => Math.sqrt(t) * 0.75 + 0.25 * t + 0.0, cz: (t) => -1.1 * (1 - t) * (1 - t), cor: PELE_ESC, cor_topo: PELE });
  // braços finos com três pontinhas
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', l = s > 0 ? 'dir' : 'esq';
    tubo(m, { nome: 'braco_' + l, grupo: g, pts: [[s * 1.9, 12.4, 0, 0.9], [s * 3.6, 10.8, -0.4, 0.8], [s * 4.5, 9.4, -0.6, 0.7]], cor: PELE, esp: 1 });
    for (let k = -1; k <= 1; k++) ponta(m, { nome: `dedo_${l}${k + 1}`, grupo: g, a: [s * 4.4, 9.4, -0.6], b: [s * (4.8 + 0.3 * k), 8.4 + k * 0.2, -0.6 + k * 0.6], r0: 0.4, r1: 0.15, cor: PELE_CLARA, n: 1 });
  }
  // duas caudas: FITAS largas e achatadas que descem em arco por trás e sobem lado a lado; cada uma termina
  // em ponta de TRÊS folhas (duas abertas para os lados, uma para cima) em volta de um bulbo com gema vermelha,
  // com dois "dentes" no talo logo abaixo.
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    const ex = -4.4 + s * 2.0, ez = 9.0 + s * 0.4;
    const pts = [[s * 0.6, 7.4, 1.6, 1.5], [s * 0.6 - 0.4, 4.2, 3.2, 1.5], [s * 0.8 - 1.2, 2.2, 5.6, 1.4], [s * 1.0 - 2.4, 3.0, 8.0, 1.35], [ex + 0.2, 6.4, ez + 0.4, 1.3], [ex, 9.6, ez, 1.3]];
    F.tuboC(m, { nome: 'cauda_' + l, grupo: 'cauda', pts, cor: PELE_ESC, esp: 0.42 });
    const [x, y, z] = [ex, 10.6, ez];
    for (const k of [0, 1]) cubo(m, { nome: `dente_${l}${k}`, grupo: 'cauda', de: [x - 1.3, 8.6 + k * 0.7, z - 0.35], ate: [x + 1.3, 9.0 + k * 0.7, z + 0.35], cor: PELE_ESC });
    elipsoide(m, { nome: 'bulbo_' + l, grupo: 'cauda', centro: [x, y + 0.6, z], raios: [1.3, 1.4, 0.8], camadas: 4, cor: PELE });
    cubo(m, { nome: 'joia_cauda_' + l, grupo: 'cauda', de: [x - 0.55, y + 0.0, z - 0.95], ate: [x + 0.55, y + 1.4, z + 0.95], cor: VERMELHO, ruido: 0 });
    for (const [ax, ay, c] of [[1, 0.75, 3.0], [-1, 0.75, 3.0], [0, 1, 3.4]]) F.pontaC(m, { nome: `folha_${l}_${ax + 1}`, grupo: 'cauda', a: [x + ax * 0.5, y + 0.8, z], b: [x + ax * c * 0.85, y + 0.8 + ay * c, z], r0: 2.2, r1: 0.25, cor: PELE_ESC, n: 3, esp: 0.36 });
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
  const cab = elipsoide(m, { nome: 'rosto_base', grupo: 'cabeca', centro: [0, 14.8, -0.4], raios: [2.3, 2.1, 2.0], passo: 0.6, cor: PELE_CLARA });
  const zf = P.frente(cab, 0, 14.8);
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-1.9, 13.4, zf - 0.2], ate: [1.9, 16.0, zf + 0.6], cor: PELE_CLARA, escala: 8, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    // olhos fechados: traços curvos; boquinha
    for (const fx of [0.25, 0.75]) for (let i = -3; i <= 3; i++) { const yy = Math.round(p.h * 0.42 + Math.abs(i) * 0.6); p.px(Math.round(p.w * fx + i), yy, '#2e2e44'); p.px(Math.round(p.w * fx + i), yy + 1, '#2e2e44'); }
    p.ret(Math.round(p.w * 0.45), Math.round(p.h * 0.78), Math.round(p.w * 0.1), 1, '#6a6a86');
  } } } });
  // elmo: cúpula amarela larga (cogumelo) cobrindo o alto e a nuca; na frente, DOIS lóbulos grossos em
  // GANCHO que saem do alto, avançam e descem por cima de cada olho e enrolam de volta para dentro;
  // nas laterais as pontas descem e se enrolam em caracol ao lado do rosto.
  elipsoide(m, { nome: 'elmo', grupo: 'cabeca', centro: [0, 19.0, 0.6], raios: [4.0, 2.6, 3.6], passo: 0.5, cor: AMARELO, cor_topo: AMARELO_CLARO, escala: 3 });
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    // gancho sobre o olho
    // (corrente de bolotas ao longo de uma curva: arredondado, sem lajes retas)
    const curva = [[1.5, 21.2, -1.4, 1.4], [1.65, 21.3, -2.6, 1.4], [1.8, 20.8, -3.6, 1.35], [1.9, 19.8, -4.1, 1.3], [1.95, 18.8, -4.2, 1.2], [1.9, 17.9, -3.9, 1.05], [1.7, 17.4, -3.4, 0.9], [1.45, 17.6, -2.9, 0.7]];
    curva.forEach(([x, y, z, r], i) => elipsoide(m, { nome: `gancho_${l}${i}`, grupo: 'cabeca', centro: [s * x, y, z], raios: [r * 1.05, r, r], camadas: 4,
      cor: i < 3 ? AMARELO_CLARO : (i < 6 ? AMARELO : AMARELO_ESC) }));
    // lóbulo lateral em ESPIRAL: disco grosso de cada lado da cabeça (acima/ao lado dos olhos), com o
    // caracol pintado por fora e de frente — não desce como cabelo.
    elipsoide(m, { nome: 'lobo_lado_' + l, grupo: 'cabeca', centro: [s * 3.9, 17.6, -1.0], raios: [1.5, 2.2, 2.3], passo: 0.5, cor: AMARELO, cor_topo: AMARELO_CLARO });
    cubo(m, { nome: 'espiral_lado_' + l, grupo: 'cabeca', de: [s * 5.42 - 0.12, 15.8, -2.9], ate: [s * 5.42 + 0.12, 19.4, 0.9], cor: AMARELO, escala: 8, ruido: 0,
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => espiral(p, AMARELO, AMARELO_ESC) } } });
    cubo(m, { nome: 'espiral_frente_' + l, grupo: 'cabeca', de: [s * 4.0 - 1.15, 16.3, -3.42], ate: [s * 4.0 + 1.15, 18.9, -3.1], cor: AMARELO, escala: 8, ruido: 0,
      faces: { north: { pintar: (p) => espiral(p, AMARELO, AMARELO_ESC) } } });
  }
  // fenda escura entre os dois ganchos
  cubo(m, { nome: 'sulco', grupo: 'cabeca', de: [-0.25, 17.4, -3.6], ate: [0.25, 21.0, 0.6], cor: AMARELO_ESC, ruido: 0 });
  // joia vermelha na frente do gancho direito (+X), como na arte
  cubo(m, { nome: 'joia_testa', grupo: 'cabeca', de: [1.3, 18.8, -5.65], ate: [2.6, 20.4, -5.2], cor: VERMELHO, escala: 6, ruido: 0,
    faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, VERMELHO); p.ret(Math.round(p.w * 0.3), Math.round(p.h * 0.2), 2, 2, '#ff9a9a'); } } } });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'flutuar',
  });
  return m;
}
module.exports = { montar, corpoLago, joiaTesta, fatias, mistura, cores: { PELE, PELE_ESC, PELE_CLARA, VERMELHO } };
