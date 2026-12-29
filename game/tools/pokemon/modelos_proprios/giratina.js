'use strict';
// Giratina (#487, Forma Alterada) — hexápode cinza de listras pretas, seis pernas curtas com garras e
// esporões dourados; tronco ereto grosso e curto com faixas vermelhas e pretas na frente, abraçado por
// costelas douradas em pares; cabeça com rosto preto, olhos vermelhos e elmo dourado que cobre o topo
// (crescente na testa) e as laterais do rosto; grandes asas pretas esfarrapadas com garras vermelhas; cauda curta escura.
// Referência: arte oficial #487 (Alterada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const CINZA = '#bfc0c8';
const CINZA_SOMBRA = '#9a9ba6';
const PRETO = '#2a2830';
const PRETO_ASA = '#3a3236';
const VERMELHO = '#c8484a';
const VERMELHO_CLARO = '#e2706a';
const OURO = '#e8c54a';
const OURO_ESC = '#b8902a';
const OLHO = '#d42a2a';

function montar() {
  const m = P.criar('giratina', { semente: 487 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 9, 5], 'raiz');
  grupo(m, 'cabeca', [0, 26, -6], 'corpo');
  grupo(m, 'asa_dir', [6, 22, -2], 'corpo');
  grupo(m, 'asa_esq', [-6, 22, -2], 'corpo');
  grupo(m, 'cauda', [0, 8, 16], 'corpo');
  const pernas = [];
  [-2, 6, 13].forEach((z, i) => { for (const s of [1, -1]) { const g = `perna_${i}_${s > 0 ? 'd' : 'e'}`; grupo(m, g, [s * 6, 8, z], 'corpo'); pernas.push([g, s * (i % 2 ? -1 : 1), s, z]); } });

  // Corpo horizontal cinza com faixas pretas transversais.
  const faixas = (x, y, z, face) => (face !== 'down' && (Math.abs(((z + 40) % 4.6) - 2.3) < 0.45) && y > 8 ? PRETO : null);
  elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 10, 6], raios: [6.6, 5.4, 11], passo: 1.0, cor: CINZA, cor_topo: CINZA, mundo: faixas });

  // Tronco ereto GROSSO e curto (não um pescoço): frente com faixas vermelhas e pretas, laterais cinza.
  const frenteFaixas = (p) => { for (let y = 0; y < p.h; y++) p.ret(Math.round(p.w * 0.22), y, Math.round(p.w * 0.56), 1, Math.floor(y / 3) % 2 ? VERMELHO : PRETO); };
  F.tubo(m, { nome: 'tronco', grupo: 'corpo', pts: [[0, 8, -1.0, 10.0], [0, 14, -3.4, 9.4], [0, 19, -4.6, 8.4], [0, 23.4, -5.2, 7.0], [0, 26.0, -5.6, 5.6]], esp: 0.82, cor: CINZA, escala: 3,
    faces: { north: { pintar: frenteFaixas } } });
  // Costelas douradas: 4 pares de placas largas que abraçam o tronco e apontam para a frente e para baixo.
  [[11.0, -2.4, 4.8], [15.2, -3.8, 4.6], [19.4, -4.8, 4.2], [23.2, -5.4, 3.6]].forEach(([y, z, r], i) => {
    for (const s of [1, -1]) {
      F.tubo(m, { nome: `costela_${i}_${s > 0 ? 'd' : 'e'}`, grupo: 'corpo', esp: 0.7, cor: (k) => (k === 0 ? OURO_ESC : OURO),
        pts: [[s * (r - 0.6), y + 0.6, z + 3.0, 3.2], [s * (r + 1.4), y, z + 0.4, 3.4], [s * (r + 1.6), y - 1.0, z - 2.4, 3.0], [s * (r + 0.4), y - 2.6, z - 4.2, 0.6]] });
    }
  });

  // Cabeça: rosto preto com olhos vermelhos, emoldurado pelo ELMO dourado (topo em crescente baixo e placas
  // largas descendo pelas laterais do rosto, abrindo para fora e para trás).
  const rosto = (p) => {
    p.preencher(PRETO);
    for (const fx of [0.3, 0.7]) { P.elipse(p, p.w * fx, p.h * 0.42, p.w * 0.12, p.h * 0.1, OLHO); }
    p.ret(Math.round(p.w * 0.3), Math.round(p.h * 0.74), Math.round(p.w * 0.4), 1, VERMELHO);
  };
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-2.2, 26.2, -10.6], ate: [2.2, 30.8, -6.0], cor: PRETO, escala: 4, faces: { north: { pintar: rosto } } });
  cubo(m, { nome: 'queixo', grupo: 'cabeca', de: [-2.0, 25.2, -10.2], ate: [2.0, 26.6, -6.4], cor: '#4a4650' });
  // calota do elmo
  elipsoide(m, { nome: 'elmo', grupo: 'cabeca', centro: [0, 31.0, -7.2], raios: [3.6, 2.4, 4.2], passo: 0.7, cor: OURO, cor_topo: OURO,
    mundo: (x, y, z) => (z < -10.4 && y < 31.2 ? OURO_ESC : null) });
  // crescente na testa
  for (const s of [1, -1]) F.tubo(m, { nome: 'crescente_' + (s > 0 ? 'd' : 'e'), grupo: 'cabeca', esp: 0.8, cor: OURO,
    pts: [[0, 33.0, -9.0, 1.6], [s * 1.6, 34.4, -9.4, 1.2], [s * 2.2, 36.0, -9.6, 0.8], [s * 1.6, 37.0, -9.6, 0.4]] });
  for (const s of [1, -1]) {
    // placas laterais que cobrem as bochechas e abrem para fora/trás (como na arte)
    F.tubo(m, { nome: 'elmo_lado_' + (s > 0 ? 'd' : 'e'), grupo: 'cabeca', esp: 1.1, cor: (k) => (k === 0 ? OURO : (k === 1 ? OURO : OURO_ESC)),
      pts: [[s * 2.6, 31.0, -8.6, 2.6], [s * 3.4, 29.0, -8.2, 2.8], [s * 4.8, 27.6, -6.4, 2.2], [s * 6.8, 27.0, -3.6, 0.6]] });
    F.ponta(m, { nome: 'elmo_aba_' + (s > 0 ? 'd' : 'e'), grupo: 'cabeca', a: [s * 3.0, 32.0, -6.0], b: [s * 6.6, 33.6, -2.6], r0: 2.4, r1: 0.4, n: 2, esp: 0.8, cor: OURO });
  }

  // Asas pretas esfarrapadas (placas em leque) com garras vermelhas na borda de baixo.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    const base = [s * 6, 22, -1];
    const borda = (p) => { for (let x = 0; x < p.w; x += 3) p.ret(x, p.h - 2 - (x % 2), 2, 2 + (x % 2), '#241e22'); };
    [[20, 13, 6.0], [-5, 14, 5.6], [-30, 12, 5.0], [-55, 9, 4.4]].forEach(([ang, comp, larg], k) => {
      const a = ang * Math.PI / 180, ux = Math.cos(a), uy = Math.sin(a);
      const c = [base[0] + s * ux * comp / 2, base[1] + uy * comp / 2 + 3, base[2] + 1 + k * 0.4];
      cubo(m, { nome: `${g}_placa_${k}`, grupo: g, de: [c[0] - comp / 2, c[1] - larg / 2, c[2] - 0.4], ate: [c[0] + comp / 2, c[1] + larg / 2, c[2] + 0.4], cor: PRETO_ASA, escala: 2,
        rot: [0, 0, s * ang], origem: c, faces: { north: { pintar: borda }, south: { pintar: borda } } });
      const t = [base[0] + s * ux * comp * 0.92, base[1] + uy * comp * 0.92 + 3 - larg * 0.3, c[2]];
      F.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: t, b: [t[0] + s * 0.6, t[1] - 4.2, t[2] - 0.6], r0: 1.4, r1: 0.3, n: 2, cor: (i) => (i ? VERMELHO_CLARO : VERMELHO) });
    });
  }

  // Seis pernas curtas: coxa cinza, pé com três garras e esporão dourados.
  for (const [g, , s, z] of pernas) {
    const x = s * 6.0;
    elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [x, 6.4, z], raios: [2.4, 3.6, 2.6], camadas: 5, cor: CINZA_SOMBRA, cor_topo: CINZA });
    cubo(m, { nome: g + '_pe', grupo: g, de: [x - 2.0, 0.6, z - 2.2], ate: [x + 2.0, 3.4, z + 1.8], cor: CINZA_SOMBRA, faces: { up: { pintar: (p) => p.ret(0, Math.round(p.h / 2), p.w, 1, PRETO) } } });
    for (let k = 0; k < 3; k++) F.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: [x + (k - 1) * 1.3, 1.4, z - 1.8], b: [x + (k - 1) * 1.6, 0, z - 3.8], r0: 1.1, r1: 0.25, n: 1, cor: OURO });
    F.ponta(m, { nome: g + '_esporao', grupo: g, a: [x + s * 1.8, 7, z], b: [x + s * 4.0, 5.6, z + 0.4], r0: 1.4, r1: 0.3, n: 1, cor: OURO });
  }

  // Cauda curta escura.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', pts: [[0, 9, 15.6, 4.4], [0, 6.6, 19.6, 3.4], [0, 4.4, 22.6, 2.0], [0, 3.2, 24.6, 0.6]], esp: 0.9, cor: '#5a6274',
    faces: { up: { pintar: (p) => { for (let y = 2; y < p.h; y += 4) p.ret(0, y, p.w, 1, PRETO); } } } });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', asas: [['asa_dir', 1], ['asa_esq', -1]],
    pernas: pernas.map(([g, f]) => [g, f]), andar: 'pernas', passo: 16,
  });
  return m;
}
module.exports = { montar };
