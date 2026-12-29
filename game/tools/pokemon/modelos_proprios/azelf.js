'use strict';
// Azelf (#482) — ser da força de vontade (trio dos lagos), flutuando: mesmo corpo do trio (uxie.js →
// corpoLago: corpo cinza-azulado, pernas dobradas, duas caudas finas com flores de joia vermelha), com a
// cabeça própria: elmo azul-petróleo em cúpula larga com ponta grossa que curva para trás, abas laterais
// que descem e caem junto às bochechas; corpo SEM pernas (afunila); olhos ABERTOS amarelos com pupila preta; joia vermelha na
// testa, logo acima dos olhos. Referência: arte oficial #482 (só olhada).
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
const { cubo, elipsoide } = P;
const { corpoLago, joiaTesta, fatias, cores } = require('./lib/uxie_lago');

const AZUL = '#3aa6b8';
const AZUL_ESC = '#2a8296';
const AZUL_CLARO = '#5cc4d0';
const AMARELO = '#f2d23a';

function montar() {
  const m = P.criar('azelf', { semente: 482 });
  corpoLago(m);
  const cab = elipsoide(m, { nome: 'rosto_base', grupo: 'cabeca', centro: [0, 15.6, -0.4], raios: [2.1, 2.0, 1.9], passo: 0.6, cor: cores.PELE_CLARA });
  const zf = P.frente(cab, 0, 15.4);
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-2.0, 13.8, zf - 0.2], ate: [2.0, 16.4, zf + 0.6], cor: cores.PELE_CLARA, escala: 8, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    for (const fx of [0.26, 0.74]) {
      P.elipse(p, p.w * fx, p.h * 0.44, p.w * 0.21, p.h * 0.34, '#f8f8f8');
      P.elipse(p, p.w * fx, p.h * 0.46, p.w * 0.16, p.h * 0.27, AMARELO);
      P.elipse(p, p.w * fx, p.h * 0.48, p.w * 0.06, p.h * 0.18, '#1c1c24');
    }
    p.ret(Math.round(p.w * 0.45), Math.round(p.h * 0.82), Math.round(p.w * 0.1), 1, '#6a6a86');
  } } } });
  // elmo: CÚPULA azul larga e arredondada sobre a testa; do alto dela sai uma ponta grossa que sobe pouco
  // e termina numa PONTA CÔNICA ÚNICA no topo, com a pontinha dobrando para trás.
  elipsoide(m, { nome: 'cupula', grupo: 'cabeca', centro: [0, 17.8, 0.0], raios: [4.4, 3.2, 4.2], passo: 0.5, cor: AZUL_ESC, cor_topo: AZUL, escala: 3 });
  fatias(m, { nome: 'ponta_base', grupo: 'cabeca', y0: 19.4, y1: 23.4, r0: [3.7, 3.6], r1: [0.4, 0.4], passo: 0.4, cz: (t) => 0.4 + 3.4 * t * t, cor: AZUL, cor_topo: AZUL_CLARO });
  F.tuboC(m, { nome: 'ponta', grupo: 'cabeca', pts: [[0, 23.1, 3.4, 0.7], [0, 23.4, 4.6, 0.5], [0, 23.2, 5.6, 0.25]], cor: AZUL_CLARO, esp: 1 });
  // abas laterais: saem dos lados da cúpula na HORIZONTAL, largas e achatadas, e só a ponta cai um pouco;
  // por baixo, faixa mais clara.
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    F.tuboC(m, { nome: 'aba_' + l, grupo: 'cabeca', pts: [[s * 3.4, 16.9, -0.4, 2.6], [s * 4.6, 15.8, -0.6, 2.0], [s * 5.0, 14.4, -0.7, 1.5], [s * 4.9, 13.2, -0.7, 0.8]], cor: AZUL_ESC, esp: 0.55 });
    F.tuboC(m, { nome: 'aba_baixo_' + l, grupo: 'cabeca', pts: [[s * 3.4, 15.8, -0.4, 1.4], [s * 4.6, 15.0, -0.6, 1.2], [s * 4.9, 13.8, -0.7, 0.8]], cor: AZUL_CLARO, esp: 0.5 });
  }
  // duas joias vermelhas ovais nos lados da frente da cúpula (como na arte), acima dos olhos
  for (const s of [1, -1]) cubo(m, { nome: 'joia_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [s * 2.3 - 0.8, 17.4, -3.9], ate: [s * 2.3 + 0.8, 19.4, -3.3], cor: cores.VERMELHO, escala: 6, ruido: 0, semBorda: true,
    rot: [0, -s * 22, s * -12], origem: [s * 2.3, 18.4, -3.6], faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, cores.VERMELHO); p.ret(Math.round(p.w * 0.3), Math.round(p.h * 0.2), 2, 2, '#ff9a9a'); } } } });
  // sobe o elmo para os olhos aparecerem sob a borda
  for (const c of m.cubos) {
    if (!/^(cupula|ponta|aba|joia)/.test(c.nome)) continue;
    c.from = [c.from[0], c.from[1] + 0.9, c.from[2]]; c.to = [c.to[0], c.to[1] + 0.9, c.to[2]];
    if (c.origem) c.origem = [c.origem[0], c.origem[1] + 0.9, c.origem[2]];
  }
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'flutuar',
  });
  return m;
}
module.exports = { montar };
