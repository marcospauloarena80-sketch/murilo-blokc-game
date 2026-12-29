'use strict';
// Terapagos (#1024, forma Stellar) — a tartaruga vira uma cúpula enorme de cristal multicolorido, quase uma
// ovo apoiado no chão (altura ≈ largura): o casco é um domo prismático de placas (mosaico de Voronoi na
// esfera), cada placa num tom de tipo (vermelho, laranja, amarelo, verde, verde-água, azul, roxo, rosa…)
// escurecendo para o anil nas bordas, com emendas finas em branco perolado/ciano iridescente; em volta
// do domo, uma grinalda de joias de cristal chatas (placas hexagonais coloridas) a meia altura; no alto da frente, a cabecinha anil sai de um colar de
// pontas de cristal brancas (a coroa); em cima, flutuando, a estrela de cristal azul de quatro pontas;
// atrás, os véus de luz em ciano e arco-íris pastel. Silhueta própria (não é o terapagos.js).
// Referência: arte oficial da forma (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const A4 = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const ANIL = '#2a2a78';
const ANIL_ESC = '#1c1a52';
const ARESTA = '#d8ecff';
const TIPOS = ['#e8402e', '#f08a2a', '#f4d03a', '#5cc84a', '#38c8b4', '#3a8ef0', '#8a5ae0', '#e060b4', '#a8e0f4', '#6a4ab0', '#c8a060', '#e85a6a'];
const VEUS = ['#a8f0ff', '#d4c4ff', '#b8ffe2', '#fff2b8'];
const CRISTAL = ['#6a78e8', '#8a6ae0', '#5a9ae8', '#9ab8f4', '#b4a4f0', '#78d0ec', '#5a5ad0', '#c4d8fc'];
const ESTRELA = '#3a5ad8';
const ESTRELA_CL = '#9ab4ff';
const BRANCO = '#f4fbff';

// Centros das placas: espiral de Fibonacci na esfera.
const N = 46;
const CENTROS = Array.from({ length: N }, (_, i) => {
  const y = 1 - 2 * (i + 0.5) / N, r = Math.sqrt(1 - y * y), a = i * Math.PI * (3 - Math.sqrt(5));
  return [Math.cos(a) * r, y, Math.sin(a) * r];
});

function montar() {
  const m = P.criar('terapagos_stellar', { semente: 10241 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 0, 0.4], 'raiz');
  grupo(m, 'orbes', [0, 14, 0], 'corpo');
  grupo(m, 'cabeca', [0, 25, -6], 'corpo');
  grupo(m, 'estrela', [0, 35, -5], 'cabeca');
  grupo(m, 'veus', [3, 24, 5], 'corpo');

  // Domo de cristal em ovo: placas de Voronoi coloridas (centro vivo, borda puxando para o anil) e
  // emendas finas perolado-iridescentes.
  const Cc = [0, 13.4, 0.4], R = [12.6, 13.6, 12.4];
  const IRIS = ['#a8eef8', '#d8c8ff', '#c8ffe0', '#fff0c8'];
  elipsoide(m, { nome: 'domo', grupo: 'corpo', centro: Cc, raios: R, chao: 0, passo: 0.7, cor: ANIL, escala: 2,
    mundo: (x, y, z) => {
      const u = [(x - Cc[0]) / R[0], (y - Cc[1]) / R[1], (z - Cc[2]) / R[2]], l = Math.hypot(...u) || 1, d = u.map(v => v / l);
      let b1 = -2, b2 = -2, k1 = 0;
      CENTROS.forEach((c, k) => { const s = c[0] * d[0] + c[1] * d[1] + c[2] * d[2]; if (s > b1) { b2 = b1; b1 = s; k1 = k; } else if (s > b2) b2 = s; });
      // Cristal translúcido: base azul/violeta/anil iridescente, emendas largas branco-perolado/ciano e
      // brilho claro no centro de cada placa; só algumas placas (embaixo) num tom de tipo, puxado para o pastel.
      if (Math.acos(Math.min(1, b2)) - Math.acos(Math.min(1, b1)) < 0.06) return P.mistura('#f4fcff', IRIS[Math.floor((y + x * 0.5) / 3) & 3], 0.5);
      const meio = Math.acos(Math.min(1, b1));
      const base = (k1 % 5 === 2 && y < 12) ? P.mistura(TIPOS[(k1 * 7) % TIPOS.length], '#ffffff', 0.25) : CRISTAL[(k1 * 3) % CRISTAL.length];
      if (meio < 0.07) return P.mistura(base, '#ffffff', 0.6);
      if (meio < 0.16) return P.mistura(base, ANIL, 0.12);
      return P.mistura(base, ANIL, 0.38 + 0.14 * (k1 % 2));
    } });

  // Grinalda de joias chatas a meia altura: placa hexagonal colorida virada para fora e miolo claro.
  for (let k = 0; k < 14; k++) {
    const g = (k + 0.5) / 14 * 360, a = g * Math.PI / 180, y = 14.0 + Math.sin(k * 1.7) * 1.8, rr = 13.4;
    const cor = P.mistura(TIPOS[(k * 5) % TIPOS.length], '#ffffff', 0.2), c = [Math.sin(a) * rr, y, -Math.cos(a) * rr + 0.4];
    const hex = (cl) => (p) => { A.hexa(p, p.w / 2, p.h / 2, p.h / 2, P.mult(cor, 0.8)); A.hexa(p, p.w / 2, p.h / 2, p.h * 0.36, cl); };
    cubo(m, { nome: 'joia_' + k, grupo: 'orbes', de: [c[0] - 2.2, y - 2.5, c[2] - 0.6], ate: [c[0] + 2.2, y + 2.5, c[2] + 0.6], cor: P.mult(cor, 0.8), rot: [0, -g, 0], origem: c,
      escala: 4, semBorda: true, ruido: 0.005, faces: { north: { pintar: hex(cor) }, south: { pintar: hex(cor) } } });
    cubo(m, { nome: 'joia_miolo_' + k, grupo: 'orbes', de: [c[0] - 1.1, y - 1.3, c[2] - 1.0], ate: [c[0] + 1.1, y + 1.3, c[2] - 0.5], cor: P.mistura(cor, '#ffffff', 0.45), rot: [0, -g, 0], origem: c, ruido: 0 });
  }

  // Cabecinha anil saindo do colar de pontas de cristal brancas, no alto da frente.
  const HY = 27.0, HZ = -7.4;
  // Pescoço anil curto saindo do alto do domo até a cabeça.
  elipsoide(m, { nome: 'pescoco', grupo: 'cabeca', centro: [0, 24.6, -6.2], raios: [2.4, 2.4, 2.4], passo: 0.6, cor: ANIL, cor_topo: '#4646a8' });
  for (let k = 0; k < 12; k++) {
    const a = k * 30 * Math.PI / 180, b = [Math.sin(a) * 3.6, HY - 2.6, HZ + 1.6 - Math.cos(a) * 3.2];
    F.ponta(m, { nome: 'coroa_' + k, grupo: 'cabeca', a: b, b: [b[0] * 1.5, HY + 0.4 + (k % 2) * 1.2, HZ + 1.6 - Math.cos(a) * 4.4], r0: 1.4, r1: 0.2, n: 2, cor: k % 2 ? BRANCO : '#bfe4ff' });
  }
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, HY, HZ], raios: [3.6, 3.2, 3.6], passo: 0.5, cor: ANIL, cor_topo: '#4646a8', escala: 4 });
  const zf = P.frente(cab, 0, HY);
  for (const s of [1, -1]) cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [s * 1.6 - 1.2, HY - 1.0, zf - 0.1], ate: [s * 1.6 + 1.2, HY + 1.6, zf + 1.2], cor: ANIL, escala: 8, semBorda: true, ruido: 0,
    rot: [0, -s * 26, 0], origem: [s * 1.6, HY + 0.3, zf], faces: { north: { pintar: (p) => {
      P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, '#e85a8c'); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.38, p.h * 0.38, '#48c8f0');
      P.losango(p, p.w / 2, p.h / 2, p.w * 0.1, p.h * 0.3, '#ffffff'); P.losango(p, p.w / 2, p.h / 2, p.w * 0.3, p.h * 0.1, '#ffffff');
    } } } });

  // Quatro patas anil grossas aparecendo na base do domo, abertas para fora, com anel menta no tornozelo.
  for (const [n, x, z] of [['dd', 8.6, -6.6], ['de', -8.6, -6.6], ['td', 8.6, 7.4], ['te', -8.6, 7.4]]) {
    const sx = Math.sign(x), sz = Math.sign(z), xb = x + sx * 2.6, zb = z + sz * 2.4;
    A4.ponta(m, { nome: 'perna_' + n, grupo: 'corpo', a: [x, 5.0, z], b: [xb, 2.6, zb], r0: 3.8, r1: 3.4, n: 1, esp: 1, cor: ANIL, sobra: 0.2 });
    cubo(m, { nome: 'pe_' + n, grupo: 'corpo', de: [xb - 2.2, 0, zb - 2.2], ate: [xb + 2.2, 1.4, zb + 2.2], cor: ANIL_ESC });
    for (let k = 0; k < 8; k++) {
      const g = k * 45, r = g * Math.PI / 180, cx = xb + Math.sin(r) * 2.3, cz = zb - Math.cos(r) * 2.3;
      cubo(m, { nome: `anel_${n}_${k}`, grupo: 'corpo', de: [cx - 1.0, 1.6, cz - 0.7], ate: [cx + 1.0, 3.0, cz + 0.7], cor: '#7ad8be', rot: [0, -g, 0], origem: [cx, 2.3, cz] });
    }
  }

  // Estrela de cristal azul de quatro pontas, flutuando acima da cabeça.
  const E = [0, 36.4, -5.0];
  for (const [dx, dy, L] of [[0, 1, 5.4], [0, -1, 4.4], [1, 0, 3.0], [-1, 0, 3.0]]) {
    F.ponta(m, { nome: `estrela_${dx}_${dy}`, grupo: 'estrela', a: E, b: [E[0] + dx * L, E[1] + dy * L, E[2]], r0: 1.8, r1: 0.2, n: 2, esp: 0.5, cor: [ESTRELA, ESTRELA_CL] });
  }
  cubo(m, { nome: 'estrela_miolo', grupo: 'estrela', de: [E[0] - 0.6, E[1] - 1.0, E[2] - 0.4], ate: [E[0] + 0.6, E[1] + 1.0, E[2] + 0.4], cor: '#dfe8ff' });

  // Véus de luz atrás, em ciano e arco-íris pastel, esvoaçando para trás e para fora.
  for (const [s, k] of [[1, 1], [-1, 0.7]]) {
    F.tubo(m, { nome: 'veu_' + (s > 0 ? 'dir' : 'esq'), grupo: 'veus', esp: 0.25, cor: VEUS, ruido: 0.005,
      pts: [[s * 3.0, 23.6, 5.4, 3.4 * k], [s * 6.0, 25.0, 9.0, 4.6 * k], [s * 8.6, 26.2, 12.4, 4.0 * k], [s * 10.6, 27.8, 15.0, 2.4 * k], [s * 11.6, 29.4, 16.0, 0.8 * k]] });
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'orbes', antenas: ['estrela', 'veus'], andar: 'deslizar' });
  // O domo é enorme e apoiado no chão: nada de inclinar em volta da base (afundaria um lado) nem pular.
  // Andar: desliza com leve achatamento; dano: recua e achata; grito: estica para cima sem sair do chão,
  // cabeça ergue e a estrela gira; desmaio: o domo assenta (achata um pouco), a cabeça cai para a frente
  // sobre o domo, a estrela desce até a coroa, os véus murcham. Escalas em volta da base (y = 0).
  m.animacoes = m.animacoes.filter(a => !['faint', 'cry', 'recoil', 'ground_walk'].includes(a.nome));
  P.animacao(m, 'ground_walk', 1.0, true, [
    P.esc('corpo', [[0, 1, 1, 1], [0.25, 1.03, 0.97, 1.03], [0.5, 1, 1, 1], [0.75, 1.03, 0.97, 1.03], [1, 1, 1, 1]]),
    P.rot('cabeca', [[0, 0, 0, 0], [0.25, 0, 0, 3], [0.5, 0, 0, 0], [0.75, 0, 0, -3], [1, 0, 0, 0]]),
    P.rot('veus', [[0, 0, 0, 0], [0.5, 0, 0, 8], [1, 0, 0, 0]]),
  ]);
  P.animacao(m, 'recoil', 0.5, false, [
    P.pos('raiz', [[0, 0, 0, 0], [0.1, 0, 0, 1.6], [0.5, 0, 0, 0]]),
    P.esc('corpo', [[0, 1, 1, 1], [0.1, 1.06, 0.92, 1.06], [0.5, 1, 1, 1]]),
    P.rot('cabeca', [[0, 0, 0, 0], [0.1, 14, 0, 0], [0.5, 0, 0, 0]]),
  ]);
  P.animacao(m, 'cry', 1.0, false, [
    P.esc('corpo', [[0, 1, 1, 1], [0.15, 1.05, 0.94, 1.05], [0.35, 0.97, 1.07, 0.97], [0.55, 1.04, 0.96, 1.04], [0.75, 1, 1, 1], [1, 1, 1, 1]]),
    P.rot('cabeca', [[0, 0, 0, 0], [0.3, -18, 0, 0], [0.8, -18, 0, 0], [1, 0, 0, 0]]),
    P.pos('estrela', [[0, 0, 0, 0], [0.35, 0, 2.0, 0], [0.8, 0, 2.0, 0], [1, 0, 0, 0]]),
    P.rot('estrela', [[0, 0, 0, 0], [0.5, 0, 180, 0], [1, 0, 360, 0]]),
    P.rot('veus', [[0, 0, 0, 0], [0.35, 20, 0, 0], [1, 0, 0, 0]]),
  ]);
  P.animacao(m, 'faint', 1.2, false, [
    P.esc('corpo', [[0, 1, 1, 1], [0.2, 0.98, 1.03, 0.98], [0.8, 1.06, 0.88, 1.06], [1.2, 1.06, 0.88, 1.06]]),
    P.pos('cabeca', [[0, 0, 0, 0], [0.8, 0, -1.6, -1.2], [1.2, 0, -1.6, -1.2]]),
    P.rot('cabeca', [[0, 0, 0, 0], [0.8, 30, 0, 0], [1.2, 30, 0, 0]]),
    P.pos('estrela', [[0, 0, 0, 0], [0.6, 0, -3, 0], [0.9, 0, -5, 0], [1.2, 0, -5, 0]]),
    P.rot('estrela', [[0, 0, 0, 0], [0.9, 0, 0, 70], [1.2, 0, 0, 90]]),
    P.rot('veus', [[0, 0, 0, 0], [0.8, -40, 0, 0], [1.2, -40, 0, 0]]),
  ]);
  return m;
}
module.exports = { montar };
