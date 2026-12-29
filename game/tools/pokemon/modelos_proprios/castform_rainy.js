'use strict';
// Castform (#351, forma Chuva) — a cabeça vira uma grande gota d'água azul-clara: base redonda e corpo
// que afina até uma ponta alta, curvada levemente para trás; dentro da gota, na frente,
// a "carinha" esférica azul-escura aparece pela janela da gota (borda azul-clara em volta), com a
// máscara azul-pálida em dois lóbulos em volta dos olhos pretos de brilho branco, ligados por uma ponte
// em cima e separados pelo "bico" azul-escuro que desce no meio; manchinha clara na testa; boca aberta
// vermelha com língua rosa embaixo. Sob a gota, a base de nuvem cinza em bolotas (festões). Reflexos
// brancos na gota. Não é a forma normal recolorida: a geometria é a da forma Chuva.
// Referências: arte oficial (forma Chuva) e render HOME (só olhadas).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const GOTA = '#5cc0f6';
const GOTA_CL = '#98dcfc';
const GOTA_ESC = '#38a2ea';
const BRILHO = '#f4fcff';
const CARA = '#1f74e0';
const CARA_CL = '#3a92f2';
const TESTA = '#7cbcf0';
const MASCARA = '#d4f0fa';
const CONTORNO = '#16418c';
const OLHO = '#14161c';
const BOCA = '#b8283c';
const LINGUA = '#f2909c';
const NUVEM = '#aeb0b6';
const NUVEM_CL = '#e4e5e9';
const D = Math.PI / 180;

function montar() {
  const m = P.criar('castform_rainy', { semente: 3512 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 4, 0], 'raiz');
  grupo(m, 'cabeca', [0, 7, 0.6], 'corpo');

  // Gota: fatias com planta arredondada (três caixas por fatia, como o elipsoide). Embaixo meia esfera;
  // em cima afina até a ponta, que vai um pouco para −X.
  const yc = 13.8, RX = 8.6, RZ = 7.2, ZC = 0.6, TOPO = 32;
  const perfil = (y) => {
    if (y <= yc) { const t = (y - yc) / RX; return Math.sqrt(Math.max(0.03, 1 - t * t)); }
    const t = (y - yc) / (TOPO - yc);
    return Math.max(0.05, Math.pow(1 - t, 1.05) * (1 + 0.25 * Math.sin(t * Math.PI) * (1 - t)));
  };
  const desvio = (y) => (y <= yc ? 0 : 2.8 * Math.pow((y - yc) / (TOPO - yc), 2));   // ponta curvada para trás (+Z)
  const gota = [];
  const passo = 0.7;
  let n = 0;
  for (let a = yc - RX + 0.15; a < TOPO - 0.2; a += passo, n++) {
    const b = Math.min(TOPO, a + passo), y = (a + b) / 2, f = perfil(y), dx = 0, dz = desvio(y);
    const g = 'cabeca';
    const cor = P.mistura(GOTA_ESC, GOTA_CL, Math.max(0, Math.min(1, (y - 6) / 22)));
    [[1, 0.62, 0], [0.62, 1, 0.02], [0.86, 0.86, 0.04]].forEach(([fx, fz, d], k) => {
      gota.push(cubo(m, { nome: `gota_${n}${k ? '_' + k : ''}`, grupo: g, de: [dx - RX * f * fx, a + d, ZC + dz - RZ * f * fz], ate: [dx + RX * f * fx, b - d, ZC + dz + RZ * f * fz],
        cor, escala: 2, semBorda: true, ruido: 0.01, ocultar: n > 0 ? ['down'] : [] }));
    });
  }
  // Reflexos brancos na gota (manchas alongadas na frente-direita e no alto) e borda clara da janela.
  F.pintarCubos(m, gota, (x, y, z, face) => {
    if (face === 'down' || face === 'up') return null;
    const brilho = (cx, cy, cz, rx, ry) => Math.pow((x - cx) / rx, 2) + Math.pow((y - cy) / ry, 2) < 1 && Math.abs(z - cz) < 4.5;
    if (brilho(2.4, 24.5, -1.5, 1.0, 2.6) || brilho(5.6, 18.5, -3, 0.9, 1.5)) return BRILHO;
    if (z < -3 && Math.hypot(x / 1.0, (y - 13.4) / 0.95) < 7.6) return GOTA_CL;
    return null;
  });

  // Carinha: esfera azul-escura saltando pela frente da gota.
  const C = [0, 13.4, -2.8], R = [6.6, 6.0, 5.6];
  const cab = elipsoide(m, { nome: 'cara', grupo: 'cabeca', centro: C, raios: R, passo: 0.6, cor: CARA, cor_topo: CARA_CL, escala: 3 });
  F.pintarCubos(m, cab.cubos, (x, y, z) => {
    if (z > C[2] + 0.5) return null;
    const az = Math.atan2(x - C[0], -(z - C[2])) / D;
    const el = Math.asin(Math.max(-1, Math.min(1, (y - C[1]) / R[1]))) / D;
    const lobo = (s, d) => Math.pow((az - 32 * s) / (29 + d), 2) + Math.pow((el - 4) / (24 + d), 2) <= 1;
    const ponte = (d) => Math.abs(az) < 26 && el > 8 - d && el < 26 + d;
    // bico azul-escuro: triângulo com a ponta para baixo, entre os lóbulos
    const bico = el < 12 && el > -16 && Math.abs(az) < (el + 16) * 0.5;
    const boca = Math.pow(az / 19, 2) + Math.pow((el + 31) / 13, 2) <= 1 && el < -20;
    if (boca) return Math.pow(az / 12, 2) + Math.pow((el + 37) / 7, 2) <= 1 ? LINGUA : BOCA;
    if (Math.pow(az / 11, 2) + Math.pow((el - 44) / 9, 2) <= 1) return TESTA;
    if (bico) return Math.abs(az) > (el + 16) * 0.5 - 2 ? CONTORNO : null;
    if (lobo(1, 0) || lobo(-1, 0) || ponte(0)) return MASCARA;
    if (lobo(1, 3) || lobo(-1, 3) || ponte(3)) return CONTORNO;
    return null;
  });
  // Olhos: placas pretas ovais encostadas na esfera, viradas para fora.
  for (const s of [1, -1]) {
    const x = 2.9 * s, y = C[1] + 0.6, z = P.frente(cab, x, y) - 0.1;
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [x - 1.0, y - 1.25, z - 0.3], ate: [x + 1.0, y + 1.25, z + 1.4], cor: MASCARA, semBorda: true, ruido: 0, escala: 8,
      rot: [0, -22 * s, 0], origem: [x, y, z], faces: { north: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, OLHO);
        P.elipse(p, p.w * 0.38, p.h * 0.32, p.w * 0.18, p.h * 0.15, '#ffffff');
      } } } });
  }

  // Base de nuvem cinza: anel de bolotas (festões) e o miolo, encostados no chão.
  const bolas = [[0, 3.4, 0.6, 5.6, 3.2, 5.0]];
  for (let i = 0; i < 7; i++) {
    const a = (i / 7) * Math.PI * 2 + 0.2;
    bolas.push([Math.sin(a) * 5.6, 3.1, 0.6 - Math.cos(a) * 4.8, 3.1, 3.1, 3.0]);
  }
  A.nuvem(m, { nome: 'nuvem', grupo: 'corpo', cor: NUVEM, cor_topo: NUVEM_CL, bolas, passo: 0.8 });

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', andar: 'flutuar' });
  return m;
}
module.exports = { montar };
