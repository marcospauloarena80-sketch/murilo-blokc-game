'use strict';
// Zygarde (#718, forma Completa) — gigante humanoide negro: cabeça pequena com coroa de espinhos e
// máscara verde, colar de lâminas pretas erguidas atrás da cabeça; peito largo com a placa verde e a
// linha em zigue-zague colorida (branco/laranja/azul) atravessada, abdômen com o "osso" verde vertical;
// ombreiras pretas redondas; antebraços em manoplas verdes hexagonais com garras brancas; pernas grossas
// com joelheiras de hexágonos verdes e brancos e pés de garras brancas; nas costas, as duas grandes capas-
// asa: a direita sobe acima do ombro e cai em arco, a esquerda desce varrendo até o chão com hexágonos
// vermelhos e laranja; forro azul-marinho atrás das pernas; cauda grossa preta com hexágonos verdes.
// Referência: arte oficial (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const PRETO = '#2e2b2c';
const PRETO_CL = '#4a4547';
const CINZA = '#6a6264';
const VERDE = '#8fd040';
const VERDE_CL = '#b6e86a';
const VERDE_ESC = '#5f9a26';
const BRANCO = '#f6f8f2';
const VERMELHO = '#c8302c';
const LARANJA = '#e0603a';
const AZUL = '#2e4482';
const AZUL_LINHA = '#5a8ad8';
const LARANJA_LINHA = '#f0a040';

// hexágono verde com miolo branco opcional (placas de armadura) numa face
function placaHex(p, branco) {
  A.hexa(p, p.w / 2, p.h / 2, Math.min(p.w * 0.57, p.h / 2), VERDE_ESC);
  A.hexa(p, p.w / 2, p.h / 2, Math.min(p.w * 0.5, p.h / 2.3), VERDE);
  if (branco) A.hexa(p, p.w / 2, p.h / 2, Math.min(p.w * 0.25, p.h / 4.5), BRANCO);
}

function montar() {
  const m = P.criar('zygarde_complete', { semente: 7182 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 18, 0], 'raiz');
  grupo(m, 'cabeca', [0, 32, -0.5], 'corpo');
  grupo(m, 'braco_dir', [8.6, 30, 0], 'corpo');
  grupo(m, 'braco_esq', [-8.6, 30, 0], 'corpo');
  grupo(m, 'perna_dir', [4, 18, 1], 'corpo');
  grupo(m, 'perna_esq', [-4, 18, 1], 'corpo');
  grupo(m, 'asa_dir', [3.6, 32, 4], 'corpo');
  grupo(m, 'asa_esq', [-3.6, 32, 4], 'corpo');
  grupo(m, 'cauda', [0, 17, 3.6], 'corpo');

  // Quadril, cintura e peito largo.
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 18.4, 0.8], raios: [5.0, 2.8, 3.4], passo: 1.0, cor: PRETO, cor_topo: PRETO_CL });
  const cint = elipsoide(m, { nome: 'cintura', grupo: 'corpo', centro: [0, 22.4, 0.4], raios: [3.6, 3.0, 3.0], passo: 1.0, cor: PRETO, cor_topo: PRETO_CL });
  const peito = elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 28.0, 0], raios: [7.4, 4.4, 4.6], passo: 0.9, cor: PRETO, cor_topo: PRETO_CL });
  // Osso verde no abdômen e placa verde no peito com o zigue-zague colorido.
  F.pintarCubos(m, cint.cubos.concat(peito.cubos), (x, y, z, face) => {
    if (face !== 'north' && face !== 'up') return null;
    // osso: barra vertical com pontas alargadas
    if (y < 26) { const w = 0.9 + (Math.abs(y - 22.4) > 2.0 ? 0.9 : 0); return Math.abs(x) < w && y > 19.8 ? VERDE : null; }
    // zigue-zague: linha branca no meio, laranja à direita, azul à esquerda
    const zz = 29.4 + 0.9 * (Math.abs(((x + 20) % 2.4) - 1.2) - 0.6);
    if (Math.abs(x) < 6.4 && Math.abs(y - zz) < 0.32) return x > 2.4 ? LARANJA_LINHA : x < -2.4 ? AZUL_LINHA : BRANCO;
    if (Math.abs(x) < 4.2 && y > 26.0 && y < zz - 0.6 && Math.abs(x) < 1.6 + (y - 26.0) * 1.0) return VERDE;
    return null;
  });
  // Ombreiras pretas redondas.
  for (const s of [1, -1]) elipsoide(m, { nome: s > 0 ? 'ombro_dir' : 'ombro_esq', grupo: 'corpo', centro: [8.0 * s, 30.2, 0], raios: [3.4, 3.0, 3.6], passo: 0.9, cor: PRETO, cor_topo: PRETO_CL });

  // Colar de lâminas pretas erguidas atrás da cabeça.
  [-48, -26, -8, 8, 26, 48].forEach((a, i) => cubo(m, { nome: 'colar_' + i, grupo: 'corpo', de: [-1.0, 31, 2.2], ate: [1.0, 31 + 8 - Math.abs(a) * 0.06, 3.0], cor: i % 2 ? PRETO : PRETO_CL,
    rot: [-10, 0, a * 0.5], origem: [a * 0.06, 31, 2.6] }));

  // Cabeça pequena: máscara verde, olho branco, coroa de espinhos.
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 34.6, -1.0], raios: [2.2, 2.4, 2.3], camadas: 6, cor: PRETO, cor_topo: PRETO_CL });
  A.decal(m, cab, { nome: 'mascara', grupo: 'cabeca', x: [-1.6, 1.6], y: [33.0, 35.6], cor: PRETO, saliencia: 0.3, escala: 8, pintar: (p) => {
    P.elipse(p, p.w / 2, p.h * 0.6, p.w * 0.46, p.h * 0.4, VERDE);
    A.hexa(p, p.w / 2, p.h * 0.36, p.h * 0.18, BRANCO);
    P.elipse(p, p.w / 2, p.h * 0.85, p.w * 0.2, p.h * 0.1, VERDE_ESC);
  } });
  [[0, 0], [-1.2, -18], [1.2, 18], [-2.0, -34], [2.0, 34]].forEach(([x, r], i) => F.ponta(m, { nome: 'coroa_' + i, grupo: 'cabeca', a: [x * 0.8, 36.2, -0.6], b: [x * 0.8 + Math.sin(r * Math.PI / 180) * 3, 36.2 + Math.cos(r * Math.PI / 180) * (i ? 2.6 : 3.4), 0.2], r0: 0.9, r1: 0.2, cor: i ? PRETO_CL : PRETO, n: 2 }));
  cubo(m, { nome: 'pescoco', grupo: 'cabeca', de: [-1.4, 31.4, -1.6], ate: [1.4, 33.2, 1.0], cor: PRETO });

  // Braços: braço preto, manopla verde hexagonal, garras brancas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g + '_sup', grupo: g, esp: 1, cor: PRETO, pts: [[9.0 * s, 29.6, 0, 3.2], [10.4 * s, 24.6, -0.8, 2.8], [11.0 * s, 22.4, -1.2, 2.6]] });
    cubo(m, { nome: g + '_manopla', grupo: g, de: [11.0 * s - 2.4, 15.6, -3.8], ate: [11.0 * s + 2.4, 22.6, 1.2], cor: VERDE, escala: 3,
      faces: { north: { pintar: (p) => placaHex(p, true) }, [s > 0 ? 'east' : 'west']: { pintar: (p) => placaHex(p, false) }, south: { cor: VERDE_ESC }, up: { cor: VERDE_CL } } });
    [-1.4, 0, 1.4].forEach((dx, k) => F.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: [11.0 * s + dx, 16.0, -2.6], b: [11.0 * s + dx * 1.4, 12.4, -3.8], r0: 0.9, r1: 0.15, cor: BRANCO, n: 2 }));
  }

  // Pernas grossas com joelheira hexagonal verde/branca e pé de garras brancas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    A.segs(m, { nome: g, grupo: g, esp: 1, cor: PRETO, pts: [[4.0 * s, 18.4, 1.0, 4.4], [5.6 * s, 10.8, -1.0, 3.8], [6.0 * s, 3.4, 1.0, 3.2], [6.0 * s, 1.4, 0.4, 3.0]] });
    cubo(m, { nome: g + '_joelho', grupo: g, de: [5.6 * s - 2.2, 8.6, -3.4], ate: [5.6 * s + 2.2, 13.2, -2.0], cor: VERDE, escala: 3, faces: { north: { pintar: (p) => placaHex(p, true) } } });
    cubo(m, { nome: g + '_canela_hex', grupo: g, de: [6.0 * s - 1.6, 3.8, -1.4], ate: [6.0 * s + 1.6, 6.8, -0.6], cor: PRETO, ruido: 0, semBorda: true, escala: 4, faces: { north: { pintar: (p) => placaHex(p, false) } } });
    cubo(m, { nome: g + '_pe', grupo: g, de: [6.0 * s - 2.0, 0, -2.6], ate: [6.0 * s + 2.0, 1.8, 2.2], cor: PRETO_CL });
    [-1.2, 0, 1.2].forEach((dx, k) => F.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: [6.0 * s + dx, 0.8, -2.4], b: [6.0 * s + dx * 1.3, 0.5, -4.6], r0: 1.0, r1: 0.2, cor: BRANCO, n: 1 }));
  }
  // Forro azul-marinho atrás das pernas.
  cubo(m, { nome: 'forro', grupo: 'corpo', de: [-6.6, 6.0, 3.4], ate: [6.6, 18.0, 4.0], cor: AZUL, rot: [12, 0, 0], origem: [0, 18, 3.6] });

  // Capas-asa nas costas: painéis finos em arco.
  // subdivide o arco (Catmull-Rom) para os painéis virarem pouco de um segmento para o outro.
  const suave = (pts, k = 3) => {
    const out = [];
    for (let i = 0; i < pts.length - 1; i++) {
      const p0 = pts[Math.max(0, i - 1)], p1 = pts[i], p2 = pts[i + 1], p3 = pts[Math.min(pts.length - 1, i + 2)];
      for (let j = 0; j < k; j++) { const t = j / k, t2 = t * t, t3 = t2 * t; out.push(p1.map((_, e) => 0.5 * (2 * p1[e] + (-p0[e] + p2[e]) * t + (2 * p0[e] - 5 * p1[e] + 4 * p2[e] - p3[e]) * t2 + (-p0[e] + 3 * p1[e] - 3 * p2[e] + p3[e]) * t3))); }
    }
    out.push(pts[pts.length - 1]);
    return out;
  };
  const capa = (g, pts, pintar) => A.segs(m, { nome: g, grupo: g, esp: 0.18, sobra: 0.6, cor: (i) => (Math.floor(i / 3) % 2 ? PRETO : PRETO_CL), pts: suave(pts), pintar: (i) => pintar(Math.floor(i / 3)) });
  const linhasHex = (i) => (p, face) => {
    if (face !== 'north' && face !== 'south') return;
    for (let y = 2; y < p.h; y += 7) A.hexa(p, p.w / 2, y + 2, Math.min(p.w * 0.3, 3), CINZA);
    for (let y = 2; y < p.h; y += 7) A.hexa(p, p.w / 2, y + 2, Math.min(p.w * 0.3, 3) - 1, i % 2 ? PRETO : PRETO_CL);
  };
  capa('asa_dir', [[3.6, 32.4, 4.0, 4.0], [8.0, 39.4, 5.6, 5.6], [11.6, 41.0, 6.6, 6.0], [14.0, 35.0, 7.6, 5.8], [14.8, 24.0, 8.4, 5.2], [14.4, 13.0, 8.6, 4.4], [13.4, 5.0, 8.4, 3.0]], linhasHex);
  capa('asa_esq', [[-3.6, 32.4, 4.0, 4.0], [-8.0, 35.6, 5.8, 5.8], [-12.0, 31.0, 7.4, 6.6], [-15.6, 22.0, 8.6, 6.6], [-18.6, 12.6, 9.0, 5.6], [-20.6, 4.0, 8.6, 3.6]],
    (i) => (p, face) => {
      if (face !== 'north' && face !== 'south') return;
      if (i === 2 || i === 3) { A.hexa(p, p.w / 2, p.h * 0.3, Math.min(p.w * 0.36, p.h * 0.2), VERMELHO); A.hexa(p, p.w / 2, p.h * 0.72, Math.min(p.w * 0.3, p.h * 0.16), VERMELHO); }
      if (i === 4) P.losango(p, p.w / 2, p.h * 0.45, p.w * 0.3, p.h * 0.14, LARANJA);
    });

  // Cauda grossa preta com hexágonos verdes, descendo atrás até o chão.
  const cpts = suave([[0, 17.2, 3.4, 4.4], [1.6, 10.6, 7.6, 3.8], [4.4, 5.0, 10.6, 3.0], [8.6, 2.2, 12.0, 2.2], [12.0, 1.6, 11.6, 1.4]], 2);
  A.segs(m, { nome: 'cauda', grupo: 'cauda', esp: 0.9, sobra: 0.5, cor: (i) => (Math.floor(i / 2) % 2 ? PRETO : PRETO_CL), pts: cpts,
    pintar: (i) => (p, face) => { if (i < 6 && i % 2 === 0 && (face === 'east' || face === 'west' || face === 'south')) A.hexa(p, p.w / 2, p.h / 2, Math.min(p.w * 0.3, p.h * 0.25), VERDE); } });

  // Desmaio: as capas encostariam no chão; recolhe para junto do corpo.
  const desmaio = [P.rot('asa_dir', [[0, 0, 0, 0], [0.8, -20, 0, 0], [1.2, -20, 0, 0]]), P.rot('asa_esq', [[0, 0, 0, 0], [0.8, -20, 0, 0], [1.2, -20, 0, 0]])];
  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 18, extras: { faint: desmaio },
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]] });
  return m;
}
module.exports = { montar };
