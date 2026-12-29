'use strict';
// Swalot (#317) — saco roxo-lavanda alto em forma de projétil, base em babado ondulado; lábios grossos
// (dois gomos) na frente do alto da cabeça, um bigode amarelo fino de cada lado caindo em curva para fora,
// olhinho rosa pequeno em cada lateral, losangos pretos no corpo (dois na frente-lateral sob as mãos,
// dois atrás) e mãozinhas de três dedos. Referências: arte oficial #317 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente, lado } = P;

const ROXO = '#968bd8';
const ROXO_CLARO = '#aea6ec';
const ROXO_ESCURO = '#776cbd';
const LOSANGO = '#1c1b26';
const BIGODE = '#f3d468';
const BIGODE_ESCURO = '#d6b04a';
const OLHO = '#e8607a';

function montar() {
  const m = P.criar('swalot', { semente: 317 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 0, 0], 'raiz');
  grupo(m, 'cabeca', [0, 16, -4], 'corpo');
  grupo(m, 'braco_dir', [9.5, 12, -4], 'corpo');
  grupo(m, 'braco_esq', [-9.5, 12, -4], 'corpo');

  // Corpo: tronco quase vertical que alarga um pouco para baixo + cúpula no alto (forma de projétil).
  // Losangos pretos pintados direto na superfície (atravessam as caixas sem emenda): dois na frente-lateral,
  // sob as mãos, e dois atrás. Coordenada horizontal em graus a partir da frente.
  const losangos = [[50, 8.2], [-50, 8.2], [132, 8.6], [-132, 8.6]];
  const mundo = (x, y, z) => {
    const a = P.angulo(x, z);
    for (const [a0, y0] of losangos) {
      let d = Math.abs(a - a0); if (d > 180) d = 360 - d;
      if (d / 19 + Math.abs(y - y0) / 4.9 <= 1) return LOSANGO;
    }
    return null;
  };
  const tronco = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 0, 0], raios: [11.6, 30, 10.6], chao: 2.4, teto: 14, passo: 1.6, cor: ROXO, escala: 2, mundo });
  const cupula = elipsoide(m, { nome: 'cupula', grupo: 'cabeca', centro: [0, 14, -0.2], raios: [10.6, 13, 9.8], chao: 14, passo: 1.1, cor: ROXO, cor_topo: ROXO_CLARO });
  // Babado da base: miolo + gomos em volta (borda ondulada do desenho).
  elipsoide(m, { nome: 'base', grupo: 'corpo', centro: [0, 1.4, 0], raios: [12, 1.6, 11], chao: 0, camadas: 2, cor: ROXO_ESCURO });
  for (let i = 0; i < 8; i++) {
    const a = (i / 8 + 1 / 16) * Math.PI * 2;
    const x = Math.sin(a) * 11.6, z = -Math.cos(a) * 10.6;
    cubo(m, { nome: 'babado_' + i, grupo: 'corpo', de: [x - 4.6, 0, z - 3.0], ate: [x + 4.6, 4.2, z + 3.0], cor: ROXO, semBorda: true, rot: [0, -a * 180 / Math.PI, 0], origem: [x, 0, z] });
  }

  // Lábios: dois gomos grossos e redondos saltando da frente do alto (o de cima maior e mais à frente).
  // Lábios: cacho de 4 gomos redondos saltando bem à frente da face, a ~70–85% da altura.
  const zl = frente(cupula, 0, 20.5);
  const gomo = (n, x, y, dz, r, cor) => elipsoide(m, { nome: n, grupo: 'cabeca', centro: [x, y, zl - dz], raios: [r, r * 0.85, r], camadas: 4, cor, cor_topo: ROXO_CLARO, escala: 3 });
  gomo('labio_cima', 0, 22.6, 3.6, 3.4, ROXO);
  gomo('labio_cima_dir', 2.6, 21.0, 2.6, 2.4, ROXO); gomo('labio_cima_esq', -2.6, 21.0, 2.6, 2.4, ROXO);
  gomo('labio_baixo', 0, 18.6, 3.0, 2.9, ROXO_ESCURO);
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-3.4, 20.4, zl - 6.4], ate: [3.4, 20.9, zl + 0.5], cor: '#4a4080', semBorda: true, ruido: 0 });

  // Bigodes: saem do canto da boca, descem rente à frente e abrem para fora em curva (segmentos finos).
  const segs = [[4.4, 20.4, 5.0, 17.4], [5.0, 17.4, 5.2, 14.6], [5.2, 14.6, 6.4, 12.6], [6.4, 12.6, 8.4, 12.0]];
  segs.forEach(([xa, ya, xb, yb], i) => {
    const comp = Math.hypot(xb - xa, yb - ya), ang = Math.atan2(xb - xa, ya - yb) * 180 / Math.PI;
    const z = frente(tronco.fatias ? (yb > 14 ? cupula : tronco) : cupula, (xa + xb) / 2, Math.max(14.2, (ya + yb) / 2)) - 0.7;
    const c = { nome: 'bigode_dir_' + i, grupo: 'cabeca', de: [xa - 0.4, ya - comp, z - 0.4], ate: [xa + 0.4, ya, z + 0.4], cor: i % 2 ? BIGODE_ESCURO : BIGODE,
      rot: [0, 0, ang], origem: [xa, ya, z], semBorda: true, escala: 4 };
    cubo(m, c); cubo(m, espelhar(c, 'bigode_esq_' + i));
  });

  // Olhos: pontinho rosa com brilho, um em cada lateral do alto da cabeça.
  const yo = 21.2;
  const xo = lado(cupula, yo, -3.4);
  const olho = { nome: 'olho_dir', grupo: 'cabeca', de: [xo - 0.6, yo - 0.9, -4.3], ate: [xo + 0.35, yo + 0.9, -2.5], cor: OLHO, escala: 4, semBorda: true, ruido: 0,
    faces: { east: { pintar: (p) => { p.px(1, 1, '#ffffff'); p.px(2, 1, '#ffd0da'); } } } };
  cubo(m, olho); cubo(m, espelhar(olho, 'olho_esq'));

  // Mãos de três dedos nas laterais, à frente, sobre os losangos da frente.
  const xm = lado(tronco, 12, -4);
  const bolota = (n, x, y, z, w) => ({ nome: n, grupo: 'braco_dir', de: [x - w, y - w, z - w], ate: [x + w, y + w, z + w], cor: ROXO_CLARO,
    pintar: (p, face) => { if (face !== 'up' && face !== 'down') p.ret(0, p.h - 1, p.w, 1, ROXO_ESCURO); }, escala: 3 });
  const pecas = [bolota('mao_dir', xm + 0.8, 12.6, -4.4, 2.6), bolota('dedo_dir_1', xm + 2.6, 14.4, -6.4, 1.7), bolota('dedo_dir_2', xm + 2.8, 11.0, -6.8, 1.7), bolota('dedo_dir_3', xm + 1.2, 12.6, -7.6, 1.6)];
  for (const c of pecas) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'braco_esq')); }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'deslizar' });
  return m;
}
module.exports = { montar };
