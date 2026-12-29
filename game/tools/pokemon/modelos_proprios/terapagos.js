'use strict';
// Terapagos (#1024, forma Normal) — tartaruguinha azul-anil: pescoço comprido erguido, cabeça redonda com
// olho enorme azul de brilho em estrela (contorno rosa) e sorriso aberto rosa; antena de cristais em
// zigue-zague saindo do alto da cabeça (verde-água → lilás na ponta); casco de cristal facetado verde-água
// claro amarelado; anéis verde-água grossos no pescoço e nas quatro patas; estrelinhas de cristal de quatro
// pontas na bochecha, pescoço e pernas; cauda curta com estrela de cristal. Referência: arte #1024 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A4 = require('./lib/a4_formas');
const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : (Array.isArray(o.cor) ? o.cor[Math.min(i, o.cor.length - 1)] : o.cor);
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});
const { cubo, grupo, elipsoide } = P;

const ANIL = '#33318c';
const ANIL_ESC = '#24226a';
const ANIL_CLARO = '#4644a8';
const MENTA = '#7ad8be';
const MENTA_CLARO = '#b6f0dc';
const MENTA_ESC = '#4cae98';
const CASCO = '#c8ecc0';
const CASCO_AMARELO = '#eef2b0';
const LILAS = '#b49ad8';
const LILAS_CL = '#c8c0ec';
const AZUL_OLHO = '#48a8e8';
const ROSA = '#e85a8c';
const BRANCO = '#ffffff';

// Anel horizontal (8 cubos girados em Y) em volta do eixo vertical que passa por c.
function anel(m, nome, g, c, r, esp, alt, cor) {
  for (let k = 0; k < 8; k++) {
    const a = k * 45, rad = a * Math.PI / 180, x = c[0] + Math.sin(rad) * r, z = c[2] - Math.cos(rad) * r, lado = r * 0.85;
    cubo(m, { nome: `${nome}_${k}`, grupo: g, de: [x - lado / 2, c[1] - alt / 2, z - esp / 2], ate: [x + lado / 2, c[1] + alt / 2, z + esp / 2], cor, rot: [0, -a, 0], origem: [x, c[1], z] });
  }
}
// Estrela de cristal de 4 pontas pintada.
function estrela(p, cx, cy, r, c) { P.losango(p, cx, cy, r * 0.32, r, c); P.losango(p, cx, cy, r, r * 0.32, c); }

function montar(o = {}) {
  const m = P.criar(o.nome || 'terapagos', { semente: 1024 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 6, 1], 'raiz');
  grupo(m, 'cabeca', [0, 8, -3.4], 'corpo');
  grupo(m, 'antena', [0, 19.4, -6.0], 'cabeca');
  grupo(m, 'cauda', [0, 6.4, 7.2], 'corpo');
  const PATAS = [['pata_de_dir', 3.6, -1.6], ['pata_de_esq', -3.6, -1.6], ['pata_tr_dir', 3.6, 5.0], ['pata_tr_esq', -3.6, 5.0]];
  for (const [n, x, z] of PATAS) grupo(m, n, [x, 6, z], 'corpo');

  // Corpo anil e casco de cristal facetado grande e abaulado (placas poligonais menta → amarelo-claro).
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 6.4, 1.6], raios: [4.0, 2.6, 4.8], passo: 0.8, cor: ANIL_ESC, cor_topo: ANIL });
  const SEMC = [[0, 1, 0.1], [0.6, 0.7, -0.4], [-0.6, 0.7, -0.4], [0.6, 0.7, 0.5], [-0.6, 0.7, 0.5], [0, 0.7, -0.75], [0, 0.6, 0.85], [0.95, 0.3, 0], [-0.95, 0.3, 0], [0.7, 0.3, -0.7], [-0.7, 0.3, -0.7], [0.7, 0.3, 0.75], [-0.7, 0.3, 0.75]];
  const CC = [0, 7.0, 2.0], RC = [5.0, 4.2, 5.8];
  elipsoide(m, { nome: 'casco', grupo: 'corpo', centro: CC, raios: RC, chao: 7.0, passo: 0.5, cor: MENTA, escala: 3,
    mundo: (x, y, z) => {
      const v = [(x - CC[0]) / RC[0], (y - CC[1]) / RC[1], (z - CC[2]) / RC[2]], n = Math.hypot(...v) || 1;
      const d = SEMC.map((q) => -(q[0] * v[0] + q[1] * v[1] + q[2] * v[2]) / (n * Math.hypot(...q)));
      let i1 = 0; for (let i = 1; i < d.length; i++) if (d[i] < d[i1]) i1 = i;
      let i2 = i1 ? 0 : 1; for (let i = 0; i < d.length; i++) if (i !== i1 && d[i] < d[i2]) i2 = i;
      if (d[i2] - d[i1] < 0.035) return MENTA_ESC;
      const t = Math.max(0, Math.min(1, (y - 7.4) / 3.6));
      return P.mistura(i1 % 2 ? MENTA_CLARO : '#cdeec4', CASCO_AMARELO, t);
    } });
  anel(m, 'casco_borda', 'corpo', [0, 7.2, 2.0], 5.2, 1.0, 0.9, MENTA_ESC);

  // Pescoço grosso em S: sai da frente do casco, avança para a frente, sobe e volta um pouco; anel menta
  // grosso na base; cabeça GRANDE e arredondada, com focinho para a frente.
  tubo(m, { nome: 'pescoco', grupo: 'cabeca', pts: [[0, 7.0, -2.8, 3.2], [0, 8.4, -5.6, 3.1], [0, 10.6, -7.0, 3.0], [0, 12.8, -6.6, 2.9], [0, 14.4, -5.6, 2.9]], cor: ANIL, esp: 1 });
  anel(m, 'anel_pescoco', 'cabeca', [0, 9.0, -5.9], 2.9, 1.5, 1.9, '#5ee4cc');
  const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 16.4, -6.6], raios: [3.6, 3.4, 4.0], passo: 0.5, cor: ANIL, cor_topo: ANIL_CLARO, escala: 4 });
  elipsoide(m, { nome: 'focinho', grupo: 'cabeca', centro: [0, 15.4, -9.6], raios: [2.4, 1.8, 1.6], camadas: 4, cor: ANIL, cor_topo: ANIL_CLARO, escala: 4 });
  const zf = P.frente(cab, 0, 16.6);
  // olhos enormes nas laterais-frente da cabeça, virados ~40° para fora
  for (const s of [1, -1]) {
    const x = s * 2.3, z = P.frente(cab, x, 17.3) - 0.2;
    cubo(m, { nome: 'olho_' + s, grupo: 'cabeca', de: [x - 1.6, 15.6, z - 0.2], ate: [x + 1.6, 19.0, z + 1.0], cor: ANIL, escala: 8, semBorda: true, ruido: 0,
      rot: [0, -s * 32, 0], origem: [x, 17.3, z], faces: { north: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, ROSA);
        P.elipse(p, p.w / 2, p.h / 2, p.w * 0.44, p.h * 0.44, '#1a1a40');
        P.elipse(p, p.w / 2, p.h * 0.53, p.w * 0.38, p.h * 0.38, '#5cc0ff');
        P.elipse(p, p.w / 2, p.h * 0.6, p.w * 0.26, p.h * 0.2, '#9ae0ff');
        estrela(p, p.w / 2, p.h * 0.5, p.w * 0.24, BRANCO);
      } } } });
  }
  // sorriso aberto rosa embaixo do focinho
  const zm = P.frente(cab, 0, 14.6);
  void zm;
  // boca pequena embutida embaixo do focinho: sorriso aberto pintado (escuro com língua rosa), quase rente.
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-1.1, 13.9, -10.9], ate: [1.1, 14.8, -10.3], cor: ANIL, escala: 8, ruido: 0, semBorda: true, faces: { north: { pintar: (p) => {
    p.preencher(ANIL); P.elipse(p, p.w / 2, p.h * 0.3, p.w * 0.48, p.h * 0.75, '#5a1030'); P.elipse(p, p.w / 2, p.h * 0.7, p.w * 0.3, p.h * 0.3, ROSA); p.retf(0, 0, 1, 0.12, ANIL); } } } });
  // espinhos de cristal na nuca/bochecha (um de cada lado, para trás e para fora)
  for (const s of [1, -1]) A4.ponta(m, { nome: 'espinho_nuca_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 2.8, 16.0, -4.6], b: [s * 5.2, 15.4, -2.6], r0: 1.8, r1: 0.3, n: 2, esp: 0.8, cor: (i) => (i ? MENTA_CLARO : MENTA) });
  cubo(m, { nome: 'estrela_testa', grupo: 'cabeca', de: [1.0, 18.6, -9.0], ate: [2.4, 20.0, -8.0], cor: MENTA, rot: [0, 0, 45], origem: [1.7, 19.3, -8.5] });
  // antena: cristais em losango em zigue-zague, arqueando para trás e virando para a frente na ponta (lilás)
  [[0, 19.8, -5.4, 1.5, MENTA], [0.3, 21.2, -3.8, 1.4, MENTA_CLARO], [0, 22.2, -1.8, 1.3, MENTA], [0.3, 22.4, 0.4, 1.2, LILAS_CL], [0, 21.6, 2.2, 1.1, LILAS]].forEach(([x, y, z, r, c], i) =>
    cubo(m, { nome: 'cristal_antena_' + i, grupo: 'antena', de: [x - r * 0.45, y - r, z - r * 0.7], ate: [x + r * 0.45, y + r, z + r * 0.7], cor: c, rot: [i % 2 ? -40 : 40, 0, 0], origem: [x, y, z] }));

  // Patas grossas abertas para fora (pernas anil arredondadas), anel menta grosso no tornozelo, pés com dedos.
  const pata = (g, x, z) => {
    const sx = Math.sign(x), sz = z < 2 ? -1 : 1, xb = x + sx * 1.6, zb = z + sz * 0.8;
    A4.tubo(m, { nome: g + '_perna', grupo: g, pts: [[x, 7.0, z, 3.0], [x + sx * 0.9, 3.6, z + sz * 0.4, 2.8], [xb, 1.0, zb, 2.6]], cor: ANIL, esp: 1, escala: 4,
      faces: { north: { pintar: (p) => estrela(p, p.w / 2, p.h * 0.45, p.w * 0.3, MENTA) }, east: { pintar: (p) => estrela(p, p.w / 2, p.h * 0.45, p.w * 0.3, MENTA) }, west: { pintar: (p) => estrela(p, p.w / 2, p.h * 0.45, p.w * 0.3, MENTA) } } });
    cubo(m, { nome: g + '_pe', grupo: g, de: [xb - 1.8, 0, zb - 2.2], ate: [xb + 1.8, 1.1, zb + 1.6], cor: ANIL_ESC });
    for (const k of [-1, 0, 1]) cubo(m, { nome: `${g}_dedo_${k + 1}`, grupo: g, de: [xb + k * 1.1 - 0.4, 0, zb - 2.8], ate: [xb + k * 1.1 + 0.4, 0.7, zb - 2.1], cor: ANIL_ESC });
    anel(m, g + '_anel', g, [xb, 1.9, zb], 2.0, 1.3, 1.4, MENTA);
  };
  for (const [g, x, z] of PATAS) pata(g, x, z);

  // Cauda curta com estrela de cristal de quatro pontas.
  tubo(m, { nome: 'cauda', grupo: 'cauda', pts: [[0, 6.4, 6.4, 1.6], [0, 7.4, 9.0, 1.0]], cor: ANIL, esp: 1 });
  cubo(m, { nome: 'cauda_estrela_v', grupo: 'cauda', de: [-0.35, 6.0, 9.0], ate: [0.35, 10.0, 10.0], cor: MENTA });
  cubo(m, { nome: 'cauda_estrela_h', grupo: 'cauda', de: [-2.0, 7.6, 9.0], ate: [2.0, 8.4, 10.0], cor: MENTA });

  // Corpo baixo como na arte (pernas curtas e grossas): desce tudo o que não é perna 1,4; o topo das
  // pernas fica escondido dentro do casco.
  const DY = -1.4, PERNAS = new Set(PATAS.map((q) => q[0]));
  for (const c of m.cubos) if (!PERNAS.has(c.grupo)) { c.from[1] += DY; c.to[1] += DY; if (c.origem) c.origem[1] += DY; }
  for (const g of m.grupos) if (g.nome !== 'raiz' && !PERNAS.has(g.nome)) g.origem[1] += DY;
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['antena'], andar: 'pernas', passo: 24,
    pernas: [['pata_de_dir', 1], ['pata_de_esq', -1], ['pata_tr_dir', -1], ['pata_tr_esq', 1]],
  });
  return m;
}
module.exports = { montar };
