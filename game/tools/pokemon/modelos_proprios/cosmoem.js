'use strict';
// Cosmoem (#790) — casulo em forma de lente deitada (mais largo que alto): casca amarelo-clara lisa;
// na frente, oito pétalas douradas finas e pontudas, inclinadas para trás até encostar na casca, em cata-vento (nascem na borda do núcleo, estreitas,
// alargam e afinam numa ponta curva que passa da casca) deixam à mostra o núcleo grande azul vivo/violeta estrelado; no meio, um rosto preto redondo com olhos fechados (arcos amarelos) e marquinhas azul e
// vermelha; uma estrela branca grande no núcleo. Flutua. Referência: arte oficial #790 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const A = require('./lib/a4_formas');
const OURO = '#fff08c';
const OURO_ESC = '#e2b440';
const OURO_MED = '#ffe46c';
const OURO_CLARO = '#fff8c4';
const AZUL = '#2c44d8';
const AZUL_ESC = '#1c2a90';
const ROXO = '#8a62e0';
const ROSA = '#c890f0';
const PRETO = '#18181e';
const AMARELO = '#f4d840';

function montar() {
  const m = P.criar('cosmoem', { semente: 790 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 10, 0], 'raiz');
  grupo(m, 'gomos', [0, 10, -4], 'corpo');

  // Casca: lente dourada clara mais larga que alta, poucas emendas finas.
  const mundoCasca = (x, y) => {
    const a = Math.atan2(y - 10, x) * 180 / Math.PI;
    return ((a + 382) % 90) < 2.2 ? OURO_ESC : null;
  };
  elipsoide(m, { nome: 'casca', grupo: 'corpo', centro: [0, 10, 1.6], raios: [12.6, 8.4, 6.0], passo: 0.9, cor: OURO_MED, cor_topo: OURO_CLARO, mundo: mundoCasca });
  // Pontas da lente nos lados.
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'ponta_dir' : 'ponta_esq', grupo: 'corpo', a: [s * 11.4, 10, 1.0], b: [s * 15.0, 10, 1.2], r0: 4.0, r1: 0.6, n: 3, cor: OURO_MED });

  // Núcleo estrelado grande na frente: azul vivo em cima, violeta/rosado embaixo, pontinhos brancos.
  const estrelas = [[3.6, 14.2], [-4.6, 6.8], [5.2, 7.2], [-2.2, 15.4], [1.4, 4.8], [-5.8, 11.6], [6.0, 11.0]];
  const nucleo = elipsoide(m, { nome: 'nucleo', grupo: 'corpo', centro: [0, 10, -2.4], raios: [8.0, 7.0, 4.8], passo: 0.7, cor: AZUL, cor_topo: AZUL,
    mundo: (x, y) => {
      for (const [sx, sy] of estrelas) if (Math.abs(x - sx) + Math.abs(y - sy) < 0.45) return '#ffffff';
      if (((Math.floor(x * 2) * 7 + Math.floor(y * 2) * 13) % 29) === 0) return '#e8e8ff';
      if (y < 7.4) return (x + y * 0.5) % 3 < 1.5 ? ROSA : ROXO;
      if (y < 9.6) return ROXO;
      if (Math.hypot(x, y - 10) > 6.6) return AZUL_ESC;
      return null;
    } });
  // Brilho branco grande no alto-esquerdo do rosto.
  const zf = P.frente(nucleo, -3.0, 12.2);
  cubo(m, { nome: 'estrela', grupo: 'corpo', de: [-4.2, 11.0, zf - 0.4], ate: [-2.0, 13.2, zf + 0.5], cor: '#ffffff', semBorda: true, ruido: 0 });
  // Rosto preto redondo com olhos fechados (arcos amarelos) e marquinhas azul/vermelha.
  const zr = P.frente(nucleo, 0, 10) - 0.3;
  elipsoide(m, { nome: 'rosto_bola', grupo: 'corpo', centro: [0.4, 10.2, zr + 0.6], raios: [3.0, 3.0, 2.0], camadas: 6, cor: PRETO });
  cubo(m, { nome: 'rosto', grupo: 'corpo', de: [-1.5, 8.3, zr - 1.6], ate: [2.3, 12.1, zr - 0.4], cor: PRETO, escala: 8, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    for (const fx of [0.3, 0.72]) for (let k = -3; k <= 3; k++) p.px(Math.round(p.w * fx + k), Math.round(p.h * 0.55 + (3 - Math.abs(k)) * 0.6), AMARELO);
    p.ret(Math.round(p.w * 0.12), Math.round(p.h * 0.12), 2, Math.round(p.h * 0.28), '#4aa8f8');
    p.ret(Math.round(p.w * 0.22), Math.round(p.h * 0.62), 2, Math.round(p.h * 0.26), '#f04a6a');
  } } } });

  // Oito espinhos dourados finos em cata-vento: lâminas estreitas e pontudas, levemente curvas, que nascem
  // na borda do rosto e saem por cima do núcleo até passar da casca (deixam o núcleo à mostra).
  const angs = [8, 52, 98, 142, 188, 232, 278, 322];
  angs.forEach((ang, i) => {
    const r = ang * Math.PI / 180;
    const dx = Math.sin(r), dy = Math.cos(r);
    const R = 9.6 + Math.abs(dx) * 4.4 + (i % 2 ? -0.6 : 0.4);
    const r0 = 3.4, L = R - r0, W = 1.7;
    const theta = Math.atan2(dy, dx) * 180 / Math.PI;
    const eixo = (t) => -0.22 * t * t * L; // recurva no sentido do cata-vento
    const meia = (t) => W * Math.pow(Math.sin(Math.PI * Math.min(1, 0.12 + t * 0.98)), 0.75) * Math.pow(1 - t, 0.35);
    const dentro = (x, y) => x >= 0 && x <= L && Math.abs(y - eixo(x / L)) < meia(x / L);
    const cores = (lx, ly) => {
      const t = lx / L, v = (ly - eixo(t)) / Math.max(0.5, meia(t));
      if (Math.abs(v) > 0.78) return OURO_ESC;
      if (v > 0.1 && v < 0.35) return OURO_CLARO;
      return v < 0 ? OURO_MED : OURO;
    };
    A.placa(m, { nome: 'gomo_' + i, grupo: 'gomos', s: 1, base: [dx * r0, 10 + dy * r0, -7.2], rot: [0, -30, theta], dentro, ext: [0, L, -W * 1.3, W * 1.3], h: 0.45, esp: 0.8, cor: OURO, escala: 4, cores });
  });

  P.animacoes(m, { corpo: 'corpo', antenas: ['gomos'], andar: 'flutuar' });
  return m;
}
module.exports = { montar };
