'use strict';
// Tapu Fini (#788) — sereia preta e esguia dentro de uma concha roxa em crescente: a concha contorna o
// lado direito de cima a baixo (capuz sobre a cabeça, ponta de baixo enrolando na frente da cauda), com
// painéis branco e azul-claro contornados no trecho lateral (fora e dentro), sobe num chifre
// longo e fino inclinado para o lado esquerdo e tem uma barbatana ondulada no alto. Cabeça preta com
// marca branca na testa, olhos verde-água; cabelo azul-claro comprido caindo até a cintura; peito com
// dois lóbulos roxos; braços finos contínuos com garras roxas e babados azul-claros em leque; cauda preta afinando
// com nadadeiras azul-claras e um leque azul na ponta. Flutua. Referência: arte oficial #788 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A4 = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const ROXO = '#7a58b4';
const ROXO_ESC = '#523a84';
const ROXO_CLARO = '#9a7ad0';
const PRETO = '#25252d';
const AZUL = '#a8c8f0';
const AZUL_ESC = '#7ea2d8';
const BRANCO = '#eef0f8';
const OLHO = '#4cc0b8';
const GARRA = '#9a7ad0';

function montar() {
  const m = P.criar('tapu_fini', { semente: 788 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 14, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27, -2], 'corpo');
  grupo(m, 'concha', [0, 20, 3], 'corpo');
  grupo(m, 'braco_dir', [2.4, 23, -2], 'corpo');
  grupo(m, 'braco_esq', [-2.4, 23, -2], 'corpo');
  grupo(m, 'cauda', [0, 13, -2], 'corpo');

  // Concha em crescente: em vez de uma oval atrás do corpo, uma faixa grossa que contorna o lado direito
  // (+X) da sereia de cima a baixo — capuz por cima da cabeça, desce pela direita e a ponta de baixo enrola
  // para a esquerda NA FRENTE da cauda. Cada gomo é uma caixa girada no plano XY, funda em Z (a concha
  // envolve das costas até a frente); no trecho lateral a face da frente leva o padrão de retângulos claros
  // contornados de roxo-escuro. Atrás do corpo só uma placa fina escura (o lado de dentro da concha).
  const CX = 1.2, CY = 19.6, RX = 11.0, RY = 16.2;
  const ANG = [];
  for (let k = 0; k <= 15; k++) ANG.push(152 - k * (152 + 88) / 15); // abre mais em cima: capuz passa por cima da cabeça
  const pt = (a) => [CX + Math.cos(a * Math.PI / 180) * RX, CY + Math.sin(a * Math.PI / 180) * RY];
  for (let i = 0; i < ANG.length - 1; i++) {
    const a0 = ANG[i], a1 = ANG[i + 1], am = (a0 + a1) / 2;
    const [x0, y0] = pt(a0), [x1, y1] = pt(a1);
    const dx = x1 - x0, dy = y1 - y0, L = Math.hypot(dx, dy);
    const lat = Math.cos(am * Math.PI / 180); // 1 no meio do lado, ~−0,6 nas pontas
    const w = 2.4 + 6.4 * Math.max(0, lat) ** 0.8 + 1.8 * Math.max(0, Math.sin(am * Math.PI / 180)); // largura radial: grossa no meio, fina nas pontas
    const nx = Math.cos(am * Math.PI / 180), ny = Math.sin(am * Math.PI / 180) * RX / RY;
    const nn = Math.hypot(nx, ny);
    const cx = (x0 + x1) / 2 - nx / nn * w / 2, cy = (y0 + y1) / 2 - ny / nn * w / 2;
    // fundo em Z: no lado vai das costas (+5,4) até a frente (−4,4); nas pontas avança para a frente
    const pontaK = Math.max(0, -lat + 0.2);
    const capuz = Math.max(0, Math.sin(am * Math.PI / 180)) ** 2; // no alto a concha avança por cima da testa
    const z0 = -3.4 - pontaK * 3.6 - capuz * 3.0, z1 = 7.6 - pontaK * 5.0;
    const angZ = Math.atan2(-dx, dy) * 180 / Math.PI;
    const padrao = Math.abs(am) < 48;
    const clara = Math.floor(i / 3) % 2 ? '#d6dcf2' : '#a8b8e2'; // painéis branco / azul-claro
    // lado de dentro (voltado para a sereia): local +X do cubo aponta para (cos angZ, sen angZ)
    const dentroLeste = Math.cos(angZ * Math.PI / 180) * -nx + Math.sin(angZ * Math.PI / 180) * -ny > 0;
    const sep = i % 3 === 0; // painéis grandes (3 gomos cada), separados por uma linha roxo-escura
    const painel = (p) => { p.preencher(ROXO); const b = Math.max(1, Math.round(p.w * 0.14)); p.ret(b - 1, 0, p.w - 2 * b + 2, p.h, '#2e2250'); p.ret(b, sep ? 1 : 0, p.w - 2 * b, p.h - (sep ? 1 : 0), clara); };
    cubo(m, { nome: 'concha_' + i, grupo: 'concha', de: [cx - w / 2, cy - L / 2 - 0.25, z0], ate: [cx + w / 2, cy + L / 2 + 0.25, z1], cor: lat > 0.3 ? ROXO : ROXO_CLARO,
      rot: [0, 0, angZ], origem: [cx, cy, (z0 + z1) / 2], escala: 3,
      faces: { north: { pintar: (p) => {
        p.preencher(ROXO);
        if (padrao) painel(p);
        else p.ret(0, 0, p.w, 1, ROXO_ESC);
      } }, [dentroLeste ? 'east' : 'west']: { pintar: painel }, up: { cor: ROXO_CLARO }, down: { cor: ROXO_ESC } } });
  }
  // lado de dentro: placa fina escura atrás do corpo (aparece entre o corpo e a concha, como na arte)
  // Cúpula: a outra metade da concha, oca, atrás e em volta do corpo (boca virada para a frente). Em cada
  // fatia horizontal, gomos finos seguem a meia-elipse de trás (x = RX·f·cos φ, z = ZC + RZ·f·sen φ);
  // por dentro roxo-escuro, por fora roxo. De frente lê como capuz fundo envolvendo a sereia, não como moldura.
  {
    const CXc = 1.0, CYc = 20.0, RXc = 9.6, RYc = 16.0, RZc = 10.0, ZC0 = -2.6, nF = 16, nS = 12, T = 0.9;
    for (let i = 0; i < nF; i++) {
      const a = CYc - RYc + i * (2 * RYc / nF), b = a + 2 * RYc / nF;
      const tt = ((a + b) / 2 - CYc) / RYc, f = Math.sqrt(Math.max(0.05, 1 - tt * tt));
      const ZC = ZC0 - 3.4 * Math.max(0, tt) ** 2; // em cima (capuz) a cúpula avança por cima da testa
      // meia-concha: no alto (capuz) cobre a largura toda; abaixo do capuz só o lado +X e as costas — o lado −X fica ABERTO
      const fimPhi = tt > 0.45 ? Math.PI : 0.58 * Math.PI;
      for (let j = 0; j < nS; j++) {
        const p0 = j / nS * fimPhi, p1 = (j + 1) / nS * fimPhi;
        const x0 = CXc + RXc * f * Math.cos(p0), z0 = ZC + RZc * f * Math.sin(p0);
        const x1 = CXc + RXc * f * Math.cos(p1), z1 = ZC + RZc * f * Math.sin(p1);
        const mx = (x0 + x1) / 2, mz = (z0 + z1) / 2, L = Math.hypot(x1 - x0, z1 - z0) + 0.25;
        const ry = Math.atan2(-(z1 - z0), x1 - x0);
        // face local +Z (south) aponta para (sen ry, cos ry); dentro = a que aponta para o eixo da cúpula
        const sul = Math.sin(ry) * (CXc - mx) + Math.cos(ry) * (ZC + 1 - mz) > 0;
        const borda = j === 0 || (j === nS - 1 && fimPhi > 3);
        cubo(m, { nome: `cupula_${i}_${j}`, grupo: 'concha', de: [mx - L / 2, a, mz - T / 2], ate: [mx + L / 2, b + 0.02, mz + T / 2],
          rot: [0, ry * 180 / Math.PI, 0], origem: [mx, (a + b) / 2, mz], cor: borda ? ROXO_ESC : (tt > 0.3 ? ROXO_CLARO : ROXO),
          faces: { [sul ? 'south' : 'north']: { cor: borda ? '#1e1830' : (Math.abs(tt) > 0.75 ? '#2a2040' : '#3a2c5e') } } });
      }
    }
  }
  // chifre longo inclinado para a esquerda (−X) e barbatana ondulada no alto
  F.ponta(m, { nome: 'chifre', grupo: 'concha', a: [-3.4, 32.0, 0.0], b: [-15, 45, -1.0], r0: 3.4, r1: 0.4, n: 6, cor: (i) => (i < 3 ? ROXO : ROXO_ESC) });
  // barbatana ondulada no alto do capuz: lâmina roxa que sai para o lado direito (+X) e sobe, com a borda
  // de baixo em babado azul-claro
  const finY = (x) => 3.4 - x * 0.18; // altura da lâmina ao longo de x
  A4.placa(m, { nome: 'barbatana', grupo: 'concha', base: [2.0, 33.2, 1.2], rot: [0, 0, 22], s: 1, esp: 1.0, h: 0.4, passo: 0.2, ext: [0, 10, -1.6, 4], cor: ROXO, escala: 3,
    dentro: (x, y) => x < 9.6 && y < finY(x) && y > -1.2 * Math.abs(Math.sin(x * 1.1)) - 0.2 + x * 0.05,
    cores: (x, y) => (y < 0.5 ? AZUL : (y > finY(x) - 0.7 ? ROXO_CLARO : null)) });

  // Corpo: tronco preto fino, peito com dois lóbulos roxos.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 19, -2.6], raios: [2.2, 5, 1.8], passo: 1, cor: PRETO });
  for (const s of [1, -1]) elipsoide(m, { nome: s > 0 ? 'lobo_dir' : 'lobo_esq', grupo: 'corpo', centro: [s * 1.3, 22.4, -4.0], raios: [1.5, 1.4, 1.1], camadas: 3, cor: ROXO, cor_topo: ROXO_CLARO });
  // Cauda preta afinando com nadadeiras azul-claras.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', pts: [[0, 14.5, -2.6, 3.0], [0.4, 10, -2.6, 2.4], [0.2, 6, -2.4, 1.7], [-1.2, 3.0, -2.2, 1.2], [-3.4, 1.6, -2.0, 0.8]], cor: PRETO });
  // nadadeiras largas azul-claras nos quadris, abrindo para os lados com a borda de baixo em babado
  for (const s of [1, -1]) A4.placa(m, { nome: s > 0 ? 'nadadeira_dir' : 'nadadeira_esq', grupo: 'cauda', base: [s * 1.2, 14.0, -2.8], rot: [0, 0, -20], s, esp: 0.6, h: 0.4, passo: 0.2, ext: [0, 7, -7, 0], cor: AZUL, escala: 3,
    dentro: (x, y) => y < -x * 0.25 && y > -6.2 + x * 0.35 + 0.9 * Math.abs(Math.sin(x * 1.3)),
    cores: (x, y) => (y < -5.0 + x * 0.35 + 0.9 * Math.abs(Math.sin(x * 1.3)) ? AZUL_ESC : null) });

  // Barbatana da cauda: leque azul-claro largo e ondulado na ponta, na frente da concha (visível de frente e de lado).
  A4.placa(m, { nome: 'barbatana_cauda', grupo: 'cauda', base: [-3.0, 1.9, -3.0], rot: [0, 0, 160], s: 1, esp: 0.6, h: 0.35, passo: 0.2, ext: [0, 6.5, -4, 4], cor: AZUL, escala: 3,
    dentro: (x, y) => Math.abs(y) < 0.5 + x * 0.55 && x < 6.0 - 1.0 * Math.abs(Math.sin(y * 1.4)),
    cores: (x, y) => (Math.abs(Math.sin(Math.atan2(y, x + 0.5) * 9)) < 0.18 ? AZUL_ESC : (x > 5.0 - 1.0 * Math.abs(Math.sin(y * 1.4)) ? '#d8e6fa' : null)) });
  for (const s2 of [1, -1]) A4.ponta(m, { nome: s2 > 0 ? 'cauda_fio_a' : 'cauda_fio_b', grupo: 'cauda', a: [-1.0, 4.0, -2.8], b: [-1.0 + s2 * 2.4, 0.4, -3.0], r0: 1.4, r1: 0.3, n: 2, esp: 0.4, cor: AZUL_ESC });

  // Cabeça preta com marca branca na testa e olhos verde-água.
  cubo(m, { nome: 'pescoco', grupo: 'cabeca', de: [-0.8, 23.6, -3.2], ate: [0.8, 25.6, -1.8], cor: PRETO });
  const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 28, -2.6], raios: [2.8, 3.2, 2.6], passo: 0.8, cor: PRETO });
  const zf = P.frente(cab, 0, 28);
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-2.2, 25.6, zf - 0.25], ate: [2.2, 30.6, zf + 1.2], cor: PRETO, escala: 6, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    P.losango(p, p.w / 2, p.h * 0.18, p.w * 0.36, p.h * 0.16, BRANCO);
    for (const fx of [0.27, 0.73]) { P.elipse(p, p.w * fx, p.h * 0.48, p.w * 0.15, p.h * 0.13, OLHO); P.elipse(p, p.w * fx, p.h * 0.5, p.w * 0.06, p.h * 0.07, '#183034'); p.px(Math.round(p.w * fx - 1), Math.round(p.h * 0.42), '#ffffff'); }
  } } } });
  // Cabelo azul-claro: calota e mechas longas caindo nos lados e atrás.
  elipsoide(m, { nome: 'cabelo_topo', grupo: 'cabeca', centro: [0, 29.6, -1.8], raios: [3.2, 2.4, 3.0], passo: 0.8, cor: AZUL_ESC, cor_topo: AZUL });
  for (const s of [1, -1]) {
    F.tubo(m, { nome: s > 0 ? 'mecha_dir' : 'mecha_esq', grupo: 'cabeca', pts: [[s * 2.6, 29, -3.0, 2.6], [s * 3.6, 25, -3.8, 3.2], [s * 4.2, 20, -3.6, 3.0], [s * 4.8, 16, -3.0, 2.2], [s * 5.8, 13.0, -2.6, 1.2]], cor: (i) => (i % 2 ? AZUL : AZUL_ESC) });
    F.tubo(m, { nome: s > 0 ? 'mecha_tras_dir' : 'mecha_tras_esq', grupo: 'cabeca', pts: [[s * 1.6, 29, -0.4, 2.8], [s * 2.6, 24, 0.0, 3.0], [s * 3.0, 18, 0.2, 2.4], [s * 3.8, 14, 0.4, 1.4]], cor: AZUL });
  }

  // Braços finos abertos para baixo, garras roxas e babados azuis nos punhos.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    // braço contínuo (ombro, cotovelo, punho, mão) com babado azul em leque pendurado no antebraço
    A4.tubo(m, { nome: g, grupo: g, esp: 1, cor: PRETO, pts: [[s * 2.2, 23, -2.4, 1.6], [s * 6.2, 19.6, -4.0, 1.5], [s * 9.4, 15.8, -5.0, 1.4], [s * 10.6, 14.0, -5.4, 1.7]] });
    for (let k = 0; k < 4; k++) A4.ponta(m, { nome: `${g}_babado_${k}`, grupo: g, a: [s * (6.8 + k * 0.8), 18.6 - k * 1.0, -4.2 - k * 0.2], b: [s * (6.2 + k * 1.4), 13.6 - k * 1.2, -4.4 - k * 0.2], r0: 1.6, r1: 0.3, n: 2, esp: 0.35, cor: k % 2 ? AZUL_ESC : AZUL });
    for (let k = 0; k < 3; k++) A4.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: [s * 10.8, 13.6, -5.8 + k * 0.6], b: [s * (12.6 + k * 0.4), 11.4 - k * 0.5, -6.4 + k * 0.8], r0: 0.7, r1: 0.2, n: 2, cor: GARRA });
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'flutuar' });
  return m;
}
module.exports = { montar };
