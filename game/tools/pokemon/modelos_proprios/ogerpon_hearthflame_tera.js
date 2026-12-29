'use strict';
// Ogerpon (#1017) Máscara Fornalha Terastalizada — a imagem da PokeAPI desta forma repete a da Fornalha;
// conferido também com os renders HOME das outras máscaras Terastalizadas: o corpo continua igual (capuz e
// pernas pretos, vestidinho verde com o botão amarelo e a florzinha branca, rosto laranja com olhos de
// estrela amarelos); só as mangas em pétala e a máscara viram cristal Tera — facetas grandes e lisas nas
// cores da Fornalha (vermelho com a faixa dourada nas mangas), arestas claras finas. A máscara (mesmo
// desenho da forma Fornalha: rosto de oni vermelho, redemoinhos, bigode ciano, coroa de pétalas
// vermelhas e leque de chamas amarelas) fica maior e cristalina, com as pétalas de chama amarelas bem
// definidas. Corpo de lib/ogerpon_base.js; recoloração facetada só nas peças de cristal (sem pixel da arte).
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const B = require('./lib/ogerpon_base');
const { elipsoide } = P;

const VERMELHO = '#d42c2c';
const VERMELHO_ESC = '#7e1616';
const AMARELO = '#f8c838';
const LARANJA = '#ec8a2a';
const CIANO = '#3ec4dc';

// Máscara Fornalha (mesmo desenho de ogerpon_hearthflame.js), pétalas de chama amarelas com ponta laranja.
function mascara(m, g, C) {
  const [x, y, z] = C;
  [-70, -35, 0, 35, 70, 110, -110, 150, -150].forEach((ang, i) => {
    const a = ang * Math.PI / 180, r = 2.4, L = 4.8;
    A.tubo(m, { nome: 'masc_petala_' + i, grupo: g, esp: 0.35, escala: 3, cor: [AMARELO, AMARELO, LARANJA],
      pts: [[x + Math.sin(a) * r, y - 0.8 + Math.cos(a) * r, z + 0.9, 2.6], [x + Math.sin(a) * (r + L * 0.55), y - 0.8 + Math.cos(a) * (r + L * 0.55), z + 1.0, 3.4], [x + Math.sin(a) * (r + L), y - 0.8 + Math.cos(a) * (r + L), z + 1.1, 1.0]] });
  });
  const ros = elipsoide(m, { nome: 'masc_rosto', grupo: g, centro: [x, y - 1.0, z], raios: [3.4, 3.8, 2.4], passo: 0.6, cor: VERMELHO });
  A.decal(m, ros, { nome: 'masc_tracos', grupo: g, x: [x - 2.8, x + 2.8], y: [y - 4.0, y + 1.8], cor: VERMELHO, saliencia: 0.2, escala: 6, pintar: (p) => {
    p.ret(0, 0, p.w, p.h, VERMELHO);
    // duas facetas grandes do cristal (metade de cima mais clara, aresta clara na diagonal)
    for (let v = 0; v < p.h * 0.5; v++) p.ret(0, v, Math.round(p.w * (1 - v / p.h)), 1, '#e04440');
    P.linha(p, 0, Math.round(p.h * 0.5), Math.round(p.w * 0.5), 0, '#ffb0a0');
    for (const cx of [0.3, 0.7]) {
      P.elipse(p, p.w * cx, p.h * 0.2, p.w * 0.14, p.h * 0.1, VERMELHO_ESC); P.elipse(p, p.w * cx, p.h * 0.2, p.w * 0.08, p.h * 0.05, VERMELHO);
      P.elipse(p, p.w * cx, p.h * 0.44, p.w * 0.13, p.h * 0.1, '#f4ecec'); P.losango(p, p.w * cx, p.h * 0.44, p.w * 0.1, p.h * 0.04, '#9ad0e0');
    }
    for (let u = 0; u < p.w * 0.7; u++) { const v = Math.round(p.h * 0.68 + Math.sin(u * 0.7) * 1.2); p.ret(Math.round(p.w * 0.15) + u, v, 1, 3, CIANO); }
    // símbolo Terastal no olho direito (como nas outras formas Tera)
    P.losango(p, p.w * 0.7, p.h * 0.44, p.w * 0.06, p.h * 0.07, '#ffffff'); P.losango(p, p.w * 0.7, p.h * 0.44, p.w * 0.03, p.h * 0.035, '#f2a8c8');
  } });
  // Relevo do rosto de oni: sobrancelhas grossas, nariz, bochechas e o bigode ciano saltados da face.
  const zf = z - 2.4;
  for (const s of [1, -1]) {
    A.ponta(m, { nome: 'masc_sobrancelha_' + s, grupo: g, a: [x + s * 0.5, y + 0.3, zf - 0.4], b: [x + s * 3.0, y + 1.5, zf + 0.1], r0: 1.3, r1: 0.5, n: 2, esp: 0.8, escala: 3, cor: VERMELHO_ESC });
    elipsoide(m, { nome: 'masc_bochecha_' + s, grupo: g, centro: [x + s * 2.3, y - 2.6, zf + 0.6], raios: [1.2, 1.1, 0.9], camadas: 3, cor: VERMELHO });
    A.ponta(m, { nome: 'masc_bigode_' + s, grupo: g, a: [x, y - 2.0, zf - 0.6], b: [x + s * 2.8, y - 1.6, zf - 0.1], curva: [0, -1.0, 0], r0: 1.0, r1: 0.4, n: 3, esp: 0.8, escala: 3, cor: CIANO });
  }
  P.cubo(m, { nome: 'masc_nariz', grupo: g, de: [x - 0.7, y - 1.9, zf - 0.9], ate: [x + 0.7, y - 0.5, zf + 0.4], cor: VERMELHO, escala: 3 });
  [[-1.8, -14], [0, 0], [1.8, 14]].forEach(([dx, r], i) =>
    A.ponta(m, { nome: 'masc_coroa_' + i, grupo: g, a: [x + dx, y + 2.0, z + 0.2], b: [x + dx + Math.sin(r * Math.PI / 180) * 3.6, y + 2.0 + Math.cos(r * Math.PI / 180) * 3.6, z + 0.4], r0: 2.0, r1: 0.4, n: 2, esp: 0.6, cor: i === 1 ? VERMELHO_ESC : VERMELHO }));
}

// Facetas grandes e lisas (grade triangular inclinada em coordenadas de mundo): cada triângulo com um
// tom próprio bem variado e algumas facetas quase brancas (brilho de gema) — lê como cristal sem salpicar.
function faceta(base, T = 4.2) {
  return (x, y, z) => {
    const u = (x * 0.8 + y * 0.45 + z * 0.3) / T, v = (z * 0.8 - y * 0.45 + x * 0.25) / T;
    const fu = u - Math.floor(u), fv = v - Math.floor(v), tri = fu + fv > 1 ? 1 : 0;
    const h = Math.sin(Math.floor(u) * 12.9898 + Math.floor(v) * 78.233 + tri * 37.7) * 43758.5453, k = h - Math.floor(h);
    // sem arestas de 1 texel (salpicavam): facetas inteiras em tons diferentes; as mais claras brilham como gema.
    if (k > 0.74) return P.mistura(base, '#fff6f0', 0.55);
    return P.mistura(P.mult(base, 0.78 + 0.34 * k), '#ffffff', 0.14 * k);
  };
}
// Cristal por cima da pintura do corpo: só as facetas claras (brilho) e as escuras mudam; o resto mantém a
// pintura original (botão, manchas, flor), para o corpo todo ficar cristalino sem perder os detalhes.
function facetaSobre(base, T) {
  return (x, y, z) => {
    const u = (x * 0.8 + y * 0.45 + z * 0.3) / T, v = (z * 0.8 - y * 0.45 + x * 0.25) / T;
    const fu = u - Math.floor(u), fv = v - Math.floor(v), tri = fu + fv > 1 ? 1 : 0;
    const h = Math.sin(Math.floor(u) * 12.9898 + Math.floor(v) * 78.233 + tri * 37.7) * 43758.5453, k = h - Math.floor(h);
    if (k > 0.66) return P.mistura(base, '#f4f8ff', 0.4 + 0.3 * (k - 0.66));
    if (k < 0.22) return P.mult(base, 0.8);
    return null;
  };
}

function montar() {
  const m = B.montar('ogerpon_hearthflame_tera', { semente: 1025, manga: { cor: '#c42630', faixa: '#f2bc40', faixa_de: 1.6, faixa_ate: 3.8 }, mascara });
  // Máscara maior (×1,35 em volta do centro), encostada no lado do capuz (cobre o lado do rosto, presa
  // na mão direita) em vez de solta ao lado da cabeça.
  const MC = B.MC, K = 1.35, vistos = new Set();
  const amplia = (v) => { if (v && !vistos.has(v)) { vistos.add(v); for (let e = 0; e < 3; e++) v[e] = MC[e] + (v[e] - MC[e]) * K + [-2.2, -0.2, 0.2][e]; } };
  for (const c of m.cubos) if ((c.nome || '').startsWith('masc_')) { amplia(c.from); amplia(c.to); amplia(c.origem); }
  // Mangas: a base faz bolas (elipsoides); aqui elas saem e entram capas onduladas em pétala, como na arte:
  // painéis finos do ombro para fora, cada vez mais compridos para baixo (a capa cai), com onda em z.
  const bolas = new Set(m.cubos.filter(c => (c.nome || '').startsWith('manga_manga_')));
  m.cubos = m.cubos.filter(c => !bolas.has(c));
  m._faces = m._faces.filter(f => !bolas.has(f.registro));
  for (const s of [1, -1]) {
    const g = s > 0 ? 'manga_dir' : 'manga_esq', N = 10;
    for (let i = 0; i < N; i++) {
      const t = i / (N - 1), x = s * (4.8 + i * 1.15), zc = 2.6 + 0.8 * Math.sin(i * 1.3) + t * 0.8;
      // perfil de folha caída: desce para fora e arredonda a ponta (últimos painéis encolhem por cima e por baixo)
      const r = Math.max(0, (t - 0.7) / 0.3);
      const topo = 25.4 - 2.2 * t - 2.6 * r * r, base = 18.8 - 3.8 * t + 3.4 * r * r - 0.4 * Math.sin(i * 1.7);
      P.cubo(m, { nome: `manga_capa_${g}_${i}`, grupo: g, de: [x - 0.8, base, zc - 0.6], ate: [x + 0.8, topo, zc + 0.6], cor: '#c42630', escala: 2,
        rot: [0, 0, -s * 4 * t], origem: [x, topo, zc] });
    }
  }
  // Pernas um pouco mais grossas (as da base ficavam finas demais nesta escala).
  const vp = new Set();
  for (const c of m.cubos) if (/^perna_[de]_/.test(c.nome || '')) {
    const cx = (c.from[0] + c.to[0]) / 2, cz = (c.from[2] + c.to[2]) / 2;
    for (const v of [c.from, c.to]) if (!vp.has(v)) { vp.add(v); v[0] = cx + (v[0] - cx) * 1.4; v[2] = cz + (v[2] - cz) * 1.4; }
  }
  // Marca Terastal (como nas outras formas Tera, lib/d_ogerpon_tera.js): dois chifres de cristal irregulares
  // no alto da máscara (cristal dourado-claro, da cor da Fornalha).
  const mc = [MC[0] - 2.2, MC[1] - 0.2, MC[2] + 0.2];
  for (const s of [1, -1]) {
    A.ponta(m, { nome: 'tera_chifre_' + (s > 0 ? 'dir' : 'esq'), grupo: 'braco_dir', a: [mc[0] + s * 2.8, mc[1] + 3.4, mc[2] - 0.6], b: [mc[0] + s * 5.8, mc[1] + 10.6, mc[2] - 0.4],
      r0: 2.6, r1: 0.4, n: 3, curva: [s * 0.9, 0, 0], esp: 0.9, escala: 3, cor: (i) => (i < 2 ? '#ffe08a' : '#fff8e4') });
    A.ponta(m, { nome: 'tera_galho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'braco_dir', a: [mc[0] + s * 3.8, mc[1] + 6.0, mc[2] - 0.6], b: [mc[0] + s * 6.8, mc[1] + 7.4, mc[2] - 0.5],
      r0: 1.4, r1: 0.3, n: 1, esp: 0.8, escala: 3, cor: '#fff0c8' });
  }
  // Cristal só nas mangas (com a faixa dourada) e na máscara; o resto do corpo fica como na base.
  for (const f of m._faces) {
    const nome = f.registro.nome || '', r = f.registro;
    if (nome === 'masc_tracos') continue;
    if (nome.startsWith('masc_') || nome.startsWith('tera_')) { const b = f.cor; f.ruido = 0.005; f.pintar = P.pintarNoMundo(r.from, r.to, null, faceta(b)); continue; }
    if (!nome.startsWith('manga_') && !nome.startsWith('ombro_')) {
      // resto do corpo (capuz, chifres, pernas, vestido, braços) também cristalino; o rosto laranja fica liso.
      if (nome.startsWith('rosto') || nome.startsWith('flor_')) continue;
      f.ruido = 0.005; f.pintar = P.pintarNoMundo(r.from, r.to, f.pintar, facetaSobre(f.cor, 2.4));
      continue;
    }
    f.cor = '#c42630'; f.ruido = 0.005;
    const fx = faceta('#c42630'), fy = faceta('#f2bc40');
    f.pintar = P.pintarNoMundo(r.from, r.to, null, (x, y, z) => { const d = Math.abs(x) - 4.0; return (nome.startsWith('manga_') && d > 6.6 && d < 8.6) ? fy(x, y, z) : fx(x, y, z); });
  }
  return m;
}
module.exports = { montar };
