'use strict';
// Magearna (#801) — boneca mecânica de 500 anos: corpo cinza-claro rosado; saia grande em bola (metade de
// cima clara com crescentes dourados em "sorriso", faixa escura no meio com a fivela-anel dourada de
// trinco quadrado na frente, metade de baixo mais escura em gomos) e tampa redonda em cima; no "pescoço" a
// esfera de vidro com o Soul-Heart (bolinha metade vermelha, metade azul); ombros redondos e braços finos
// de mão em garra pontuda; cabeça redonda com engrenagem por trás (dentes no lado esquerdo e no alto),
// olhos grandes rosa de contorno dourado com fios dourados subindo, boquinha em "o"; duas "abas" em meia-
// lua no alto (tipo touca) com borda dourada; pernas finas pontudas. Referência: arte oficial #801 e
// render HOME (só olhadas).
const P = require('./lib/proprio');
const A = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const CLARO = '#ebe6e9';
const CINZA = '#cbc4c9';
const CINZA_ESC = '#a69ea4';
const FAIXA = '#3c383b';
const OURO = '#e8c94c';
const OURO_ESC = '#b8982c';
const VIDRO = '#d6e6ee';
const VERMELHO = '#e3415a';
const AZUL = '#3a7fca';
const ROSA = '#f59fb0';
const ROSA_ESC = '#e2546e';

// Crescente em "sorriso" (aberto para cima): u, v em unidades locais.
const sorriso = (u, v, a, b) => (u * u) / (a * a) + (v * v) / (b * b) <= 1 && (u * u) / (a * a) + ((v - b * 0.75) ** 2) / (b * b) > 1;

function montar() {
  const m = P.criar('magearna', { semente: 801, largura: 512, altura: 512 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 6, 0], 'raiz');
  grupo(m, 'cabeca', [0, 15.4, 0], 'corpo');
  grupo(m, 'braco_dir', [3.5, 13.8, 0], 'corpo');
  grupo(m, 'braco_esq', [-3.5, 13.6, 0], 'corpo');
  grupo(m, 'perna_dir', [1.5, 3.4, 0], 'raiz');
  grupo(m, 'perna_esq', [-1.5, 3.4, 0], 'raiz');

  // ---- Pernas finas e pontudas ----
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    A.ponta(m, { nome: 'perna_' + g, grupo: g, a: [s * 1.5, 4.8, 0.2], b: [s * 1.9, 0.12, 0.1], r0: 1.4, r1: 0.4, n: 3, cor: (i) => [CINZA, CINZA, CINZA_ESC][i], esp: 1 });
  }

  // ---- Saia em bola ----
  const CRESC = [];
  for (const g of [-150, -110, -70, -32, 32, 70, 110, 150, 180]) CRESC.push([g, 7.9]);
  for (const g of [-130, -90, -50, 50, 90, 130]) CRESC.push([g, 9.7]);
  const saiaPint = (x, y, z) => {
    if (Math.abs(y - 5.4) < 0.28) return FAIXA;
    const g = P.angulo(x, z);
    if (y < 5.4) {
      // gomos da metade de baixo
      const k = ((g + 202.5) % 45 + 45) % 45;
      if (k < 1.6 || y < 3.4) return CINZA_ESC;
      return null;
    }
    const r = Math.hypot(x, z);
    for (const [gc, yc] of CRESC) {
      let dg = g - gc; if (dg > 180) dg -= 360; if (dg < -180) dg += 360;
      if (sorriso(dg * Math.PI / 180 * r, y - yc, 1.7, 0.75)) return OURO;
    }
    return y > 5.4 ? CLARO : null;
  };
  const saia = elipsoide(m, { nome: 'saia', grupo: 'corpo', centro: [0, 5.5, 0], raios: [6.9, 5.5, 6.5], teto: 10.6, chao: 2.9, passo: 0.36, cor: CINZA, mundo: saiaPint, escala: 2 });
  // Tampa redonda com aro.
  elipsoide(m, { nome: 'tampa', grupo: 'corpo', centro: [0, 10.5, 0], raios: [3.7, 0.35, 3.5], camadas: 1, cor: CLARO,
    mundo: (x, y, z) => { const r = Math.hypot(x / 3.7, z / 3.5); return r > 0.72 && r < 0.8 ? CINZA_ESC : null; }, escala: 3 });
  // Fivela dourada na frente.
  const zf = P.frente(saia, 0, 5.4);
  cubo(m, { nome: 'fivela', grupo: 'corpo', de: [-1.9, 3.5, zf - 0.35], ate: [1.9, 7.3, zf + 0.6], cor: CINZA, escala: 8, ruido: 0, semBorda: true,
    faces: { north: { pintar: (p) => {
      const w = p.w, h = p.h;
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const yy = 7.3 - (y + 0.5) / h * 3.8;
        p.px(x, y, Math.abs(yy - 5.4) < 0.28 ? FAIXA : yy > 5.4 ? CLARO : CINZA);
      }
      P.elipse(p, w / 2, h / 2, w * 0.5, h * 0.5, OURO_ESC);
      P.elipse(p, w / 2, h / 2, w * 0.42, h * 0.42, OURO);
      P.elipse(p, w / 2, h / 2, w * 0.3, h * 0.3, CLARO);
      p.ret(Math.round(w * 0.36), Math.round(h * 0.52), Math.round(w * 0.28), Math.round(h * 0.3), OURO_ESC);
      p.ret(Math.round(w * 0.41), Math.round(h * 0.57), Math.round(w * 0.18), Math.round(h * 0.2), CLARO);
    } } } });

  // ---- Esfera de vidro com o Soul-Heart ----
  const orbe = elipsoide(m, { nome: 'orbe', grupo: 'corpo', centro: [0, 12.8, 0], raios: [2.1, 2.1, 2.0], passo: 0.4, cor: VIDRO, escala: 3,
    mundo: (x, y, z) => {
      if (z > -0.6) return null;
      const r = Math.hypot(x, y - 12.8);
      if (r < 1.25) {
        if (Math.abs(x) < 0.16) return '#f6f6f6';
        if (Math.hypot(x, y - 12.8) < 0.35) return '#ffffff';
        return x > 0 ? VERMELHO : AZUL;
      }
      if (r < 1.42) return '#26323a';
      if (r > 1.85) return OURO;
      return null;
    } });

  // ---- Ombros e braços com mão em garra ----
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    const ys = s > 0 ? 13.8 : 13.6;
    elipsoide(m, { nome: 'ombro_' + g, grupo: g, centro: [s * 3.6, ys, 0], raios: [1.45, 1.45, 1.45], camadas: 4, cor: CLARO });
    const yh = s > 0 ? 13.9 : 12.9;
    A.tubo(m, { nome: 'haste_' + g, grupo: g, pts: [[s * 4.6, ys, 0, 0.5], [s * 5.7, yh, -0.1, 0.5]], cor: CINZA_ESC, esp: 1 });
    // Mão em pinça: punho redondo e duas garras curvas (a de cima longa, a de baixo curta).
    elipsoide(m, { nome: 'punho_' + g, grupo: g, centro: [s * 6.0, yh, -0.1], raios: [0.75, 0.75, 0.75], camadas: 3, cor: CINZA });
    A.ponta(m, { nome: 'garra_sup_' + g, grupo: g, a: [s * 6.3, yh + 0.35, -0.1], b: [s * 9.6, yh + 0.3, -0.3], curva: [0, 0.9, 0], r0: 1.0, r1: 0.15, n: 4, cor: (i) => [CLARO, CLARO, CLARO, CINZA][i], esp: 0.7 });
    A.ponta(m, { nome: 'garra_inf_' + g, grupo: g, a: [s * 6.3, yh - 0.35, -0.1], b: [s * 8.3, yh - 0.9, -0.2], curva: [0, 0.6, 0], r0: 0.75, r1: 0.12, n: 3, cor: (i) => [CLARO, CINZA, CINZA][i], esp: 0.7 });
  }

  // ---- Cabeça com engrenagem ----
  const cab = 'cabeca';
  const cE = elipsoide(m, { nome: 'cabeca', grupo: cab, centro: [0, 18.0, 0], raios: [3.0, 3.0, 2.7], passo: 0.45, cor: CLARO, escala: 2 });
  // Disco da engrenagem por trás (deslocado para −X) e dentes no lado esquerdo e no alto.
  elipsoide(m, { nome: 'engrenagem', grupo: cab, centro: [-0.4, 18.0, 0.9], raios: [3.5, 3.5, 1.3], passo: 0.45, cor: CINZA, escala: 2 });
  for (const gd of [8, -28, -64, -100, -136, 44]) {
    const a = gd * Math.PI / 180, r = 3.75, x = -0.4 + Math.sin(a) * r, y = 18.0 + Math.cos(a) * r;
    cubo(m, { nome: 'dente_' + (gd + 200), grupo: cab, de: [x - 0.75, y - 0.7, 0.0], ate: [x + 0.75, y + 0.7, 1.9], cor: gd === 44 ? CINZA : CLARO, rot: [0, 0, -gd], origem: [x, y, 1.0] });
  }
  // Olhos rosa com contorno dourado.
  for (const s of [1, -1]) {
    const x = s * 1.15, y = 17.7, z = P.frente(cE, x, y);
    cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: cab, de: [x - 1.0, y - 1.3, z - 0.3], ate: [x + 1.0, y + 1.3, z + 0.9], cor: CLARO, escala: 10, ruido: 0, semBorda: true,
      rot: [0, -16 * s, 0], origem: [x, y, z], faces: { north: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, OURO);
        P.elipse(p, p.w / 2, p.h / 2, p.w * 0.4, p.h * 0.42, ROSA);
        P.elipse(p, p.w / 2, p.h / 2, p.w * 0.27, p.h * 0.28, ROSA_ESC);
        P.elipse(p, p.w / 2, p.h / 2, p.w * 0.17, p.h * 0.18, ROSA);
        p.ret(Math.round(p.w / 2) - 1, Math.round(p.h * 0.3), 2, Math.round(p.h * 0.4), '#ffffff');
        p.ret(Math.round(p.w * 0.32), Math.round(p.h / 2) - 1, Math.round(p.w * 0.36), 2, '#ffffff');
      } } } });
    // Fio dourado subindo do olho pela testa.
    const zt = (yy, xx) => P.frente(cE, xx, yy) - 0.05;
    A.tubo(m, { nome: 'fio_' + (s > 0 ? 'dir' : 'esq'), grupo: cab, pts: [[s * 1.0, 18.9, zt(18.9, s * 1.0), 0.32], [s * 1.25, 20.0, zt(20.0, s * 1.25), 0.3], [s * 1.6, 20.9, zt(20.9, s * 1.6) + 0.3, 0.28]], cor: OURO, esp: 1, ruido: 0 });
  }
  const zb = P.frente(cE, 0, 16.0);
  cubo(m, { nome: 'boca', grupo: cab, de: [-0.35, 15.75, zb - 0.15], ate: [0.35, 16.35, zb + 0.4], cor: '#5a3238', ruido: 0 });
  cubo(m, { nome: 'nariz', grupo: cab, de: [-0.2, 16.65, P.frente(cE, 0, 16.8) - 0.12], ate: [0.2, 17.0, P.frente(cE, 0, 16.8) + 0.4], cor: '#6c9fd6', ruido: 0 });

  // Abas em meia-lua no alto, com borda dourada.
  for (const s of [1, -1]) {
    const R = 3.7;
    A.placa(m, { nome: 'aba_' + (s > 0 ? 'dir' : 'esq'), grupo: cab, base: [s * 3.5, 20.3, 0.6], rot: [-8, -14, 22], s, ext: [-R, R, 0, R], h: 0.3, passo: 0.15, esp: 0.5,
      dentro: (x, y) => x * x + y * y < R * R, cor: CINZA, escala: 3,
      cores: (lx, ly) => (Math.hypot(lx, ly) > R - 0.45 ? OURO : ly < 0.35 ? CINZA_ESC : null) });
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], pernas: [['perna_dir', 1], ['perna_esq', -1]], andar: 'pernas', passo: 16,
    extras: { faint: [P.rot('braco_esq', [[0, 0, 0, 0], [0.8, 0, 90, 0], [1.2, 0, 90, 0]])] } });
  return m;
}
module.exports = { montar };
