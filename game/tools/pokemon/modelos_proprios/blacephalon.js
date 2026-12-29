'use strict';
// Blacephalon (#806) — Ultracriatura palhaço: cabeça = bola branca com bolinhas magenta e ciano e uma
// estrela ciano de miolo amarelo e contorno magenta de cada lado; logo abaixo, uma gola de nuvem branca
// enorme e franzida com a boca (buraco cinza-escuro) na frente; pescoço fino listrado; corpo em pera com
// listras amarelas, ciano e magenta; braços finos (magenta à direita, ciano à esquerda) terminando em
// luvas de nuvem branca; pernas brancas finas com pompons nos joelhos (ciano e magenta) e botas brancas
// bufantes de bico. Referência: arte oficial #806 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;
const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : o.cor;
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});

const BRANCO = '#fbfbfb';
const NUVEM = '#e9e9ee';
const MAGENTA = '#d9408e';
const CIANO = '#2fa6cf';
const AMARELO = '#f4e04a';
const BURACO = '#55545c';

function montar() {
  const m = P.criar('blacephalon', { semente: 806 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 14, 0], 'raiz');
  grupo(m, 'cabeca', [0, 26, 0], 'corpo');
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    grupo(m, 'braco_' + l, [s * 3.6, 20.4, 0], 'corpo');
    grupo(m, 'perna_' + l, [s * 1.8, 14.4, 0.4], 'corpo');
  }

  // Corpo em pera com listras horizontais (amarelo, ciano, amarelo, magenta…).
  const faixas = [AMARELO, CIANO, AMARELO, MAGENTA];
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 18.0, 0.6], raios: [4.6, 5.0, 4.2], passo: 0.7, cor: AMARELO,
    mundo: (x, y) => faixas[((Math.floor((y - 12.4) / 1.6) % 4) + 4) % 4] });
  elipsoide(m, { nome: 'pompom_ombro', grupo: 'corpo', centro: [3.8, 22.4, -0.8], raios: [1.6, 1.6, 1.6], camadas: 3, cor: BRANCO });
  tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1, cor: (i) => (i % 2 ? CIANO : AMARELO), pts: [[0, 22.4, 0.6, 1.4], [0.2, 24.0, 0.4, 1.2], [0.2, 25.6, 0.2, 1.2], [0, 27.0, 0, 1.2]] });

  // Gola de nuvem: disco largo + gomos em volta, boca escura na frente.
  elipsoide(m, { nome: 'gola', grupo: 'cabeca', centro: [0, 28.4, 0], raios: [8.6, 2.2, 6.0], camadas: 3, cor: NUVEM, cor_topo: BRANCO });
  for (let k = 0; k < 12; k++) {
    const a = k / 12 * Math.PI * 2;
    elipsoide(m, { nome: 'gola_gomo_' + k, grupo: 'cabeca', centro: [Math.sin(a) * 8.2, 28.2 + (k % 3 - 1) * 0.6, -Math.cos(a) * 5.4], raios: [2.8, 2.0, 2.6], camadas: 3, cor: NUVEM, cor_topo: BRANCO });
  }
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-2.2, 27.4, -8.1], ate: [2.2, 29.2, -7.0], cor: BRANCO, escala: 4, semBorda: true,
    faces: { north: { pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, BURACO) } } });

  // Cabeça-bola com bolinhas e as duas estrelas laterais.
  const C = [0, 35.6, 0.4], R = 5.4;
  const estrela = (du, dv) => {
    const d = Math.hypot(du, dv), th = Math.atan2(dv, du);
    const r = 3.0 * (0.55 + 0.45 * Math.cos(5 * (th - Math.PI / 2)));
    if (d < 1.0) return AMARELO;
    if (d < r - 0.5) return CIANO;
    if (d < r + 0.25) return MAGENTA;
    return null;
  };
  elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: C, raios: [R, R, R - 0.2], passo: 0.6, cor: BRANCO, escala: 3,
    mundo: (x, y, z) => {
      const az = P.angulo(x - C[0], z - C[2]);
      for (const lado of [90, -90]) {
        const du = (az - lado) * Math.PI / 180 * R, dv = y - C[1] - 0.6;
        const c = estrela(du, dv); if (c) return c;
      }
      // bolinhas em grade (azimute × altura), alternando magenta e ciano
      const gu = (az + 180) / 20, gv = (y - C[1] + R) / 1.5;
      const iu = Math.round(gu), iv = Math.round(gv);
      const du = (gu - iu) * 20 * Math.PI / 180 * R * Math.cos(Math.asin(Math.min(1, Math.abs(y - C[1]) / R))), dv = (gv - iv) * 1.5;
      if ((iu + iv) % 2 === 0 && Math.hypot(du, dv) < 0.42) return (iv % 2 ? CIANO : MAGENTA);
      return null;
    } });

  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq', corB = s > 0 ? MAGENTA : CIANO;
    // braço fino em ângulo até a luva de nuvem
    tubo(m, { nome: 'braco_' + l, grupo: 'braco_' + l, esp: 1, cor: corB, pts: [[s * 3.8, 20.4, 0.2, 0.9], [s * 7.6, 24.2, -0.4, 0.9], [s * 11.6, 25.8, -1.0, 0.9]] });
    elipsoide(m, { nome: 'luva_' + l, grupo: 'braco_' + l, centro: [s * 13.4, 26.2, -1.2], raios: [2.4, 2.2, 2.2], camadas: 4, cor: NUVEM, cor_topo: BRANCO });
    for (let k = 0; k < 3; k++) elipsoide(m, { nome: `dedo_${l}_${k}`, grupo: 'braco_' + l, centro: [s * (15.0 + k * 0.4), 27.4 - k * 1.4, -1.4 + k * 0.2], raios: [1.3, 1.0, 1.1], camadas: 2, cor: BRANCO });
    // perna branca fina dobrada, pompom no joelho, bota bufante de bico
    const pr = 'perna_' + l, xj = s * 2.8;
    tubo(m, { nome: 'coxa_' + l, grupo: pr, esp: 1, cor: BRANCO, pts: [[s * 1.8, 14.6, 0.6, 1.1], [xj, 8.6, -0.6, 1.0]] });
    tubo(m, { nome: 'canela_' + l, grupo: pr, esp: 1, cor: BRANCO, pts: [[xj, 8.6, -0.6, 1.0], [s * 3.2, 3.0, 0.8, 1.0]] });
    elipsoide(m, { nome: 'pompom_' + l, grupo: pr, centro: [s * 3.4, 8.8, -1.6], raios: [2.2, 2.2, 2.2], camadas: 4, cor: s > 0 ? CIANO : MAGENTA });
    elipsoide(m, { nome: 'bota_' + l, grupo: pr, centro: [s * 3.2, 1.8, 0], raios: [1.8, 1.9, 2.2], camadas: 3, chao: 0, cor: NUVEM, cor_topo: BRANCO });
    tubo(m, { nome: 'bico_' + l, grupo: pr, esp: 1, cor: BRANCO, pts: [[s * 3.2, 0.8, -1.6, 1.6], [s * 3.4, 0.9, -3.6, 1.0], [s * 3.4, 1.6, -5.0, 0.5]] });
  }

  const desce = Math.max(0, -P.caixa(m).min[0] * 0.9 * 0.97 - 9.0);
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 22,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
    extras: { faint: [P.rot('braco_esq', [[0, 0, 0, 0], [0.8, 0, 0, -60], [1.2, 0, 0, -60]]), P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]])] },
  });
  return m;
}
module.exports = { montar };
