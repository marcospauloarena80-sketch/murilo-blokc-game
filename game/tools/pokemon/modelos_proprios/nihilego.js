'use strict';
// Nihilego (#793) — Ultra Besta água-viva, translúcida e branca: chapéu em cúpula branco-gelo com um
// anel de estrelas cinza (cinco pontas) em volta do alto; aba ondulada como babado com borda azul-céu;
// por baixo da aba, o corpo-tronco que desce afinando, com a mancha lilás-acinzentada escura no meio
// (o "núcleo" visto pela pele); dois tentáculos-braço que saem dos lados e dobram para cima; embaixo, quatro
// tentáculos largos de ponta arredondada (os de fora abrem para os lados, com dois círculos pequenos
// na ponta) e dois fios longos e finos no centro descendo até quase o chão. Flutua.
// Referência: arte oficial #793 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const BRANCO = '#ffffff';
const BRANCO_SOMBRA = '#eef1f8';
const GELO = '#f2f6fb';
const ESTRELA = '#bcc8dc';
const ESTRELA_CL = '#ffffff';
const AZUL = '#78d8ff';
const AZUL_ESC = '#5ccafc';
const LILAS = '#c6c0de';
const LILAS_ESC = '#6e6698';

// Estrelas de cinco pontas numa faixa em volta do alto da cúpula (centro da cúpula em x = 0, y = 22,4,
// z = 0) + uma estrela branca grande no topo. Coordenadas esféricas: azimute/elevação do ponto.
const CY = 22.4, RX = 6.0, RY = 4.6, RZ = 5.6;
const estrelas = [];
for (let k = 0; k < 5; k++) estrelas.push(-180 + 36 + k * 72);
function estrela(dx, dy, r, rot) {
  const d = Math.hypot(dx, dy);
  const t = Math.atan2(dy, dx) - rot;
  const raio = r * (0.4 + 0.6 * Math.pow((1 + Math.cos(5 * t)) / 2, 2));
  return d < raio ? (d < raio - 0.45 ? 2 : 1) : 0;
}
function padraoCupula(x, y, z) {
  if (y < CY + 0.4) return null;
  const nx = x / RX, ny = (y - CY) / RY, nz = z / RZ;
  const el = Math.atan2(ny, Math.hypot(nx, nz));
  const az = Math.atan2(nx, -nz);
  // estrela branca do topo
  if (el > 1.1) {
    const e = estrela(x, z, 2.2, 0.3);
    if (e) return e === 2 ? ESTRELA_CL : ESTRELA;
  }
  for (const a of estrelas) {
    let da = az - a * Math.PI / 180;
    da = Math.atan2(Math.sin(da), Math.cos(da));
    const e = estrela(da * Math.cos(el) * 6.0, (el - 0.55) * 5.0, 3.0, Math.PI / 2);
    if (e) return e === 2 ? ESTRELA_CL : ESTRELA;
  }
  return null;
}

function montar() {
  const m = P.criar('nihilego', { semente: 793 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 14, 0], 'raiz');
  grupo(m, 'cabeca', [0, 20, 0], 'corpo');
  grupo(m, 'braco_dir', [3.0, 15.5, 0], 'corpo');
  grupo(m, 'braco_esq', [-3.0, 15.5, 0], 'corpo');
  const tent = [['tent_fd', 2.6, 0], ['tent_fe', -2.6, 0], ['tent_id', 1.0, 0.4], ['tent_ie', -1.0, 0.4], ['fio_d', 0.5, -0.6], ['fio_e', -0.5, -0.6]];
  for (const [g, x, z] of tent) grupo(m, g, [x, 10.5, z], 'corpo');

  // ---------- Cúpula (chapéu) ----------
  elipsoide(m, { nome: 'cupula', grupo: 'cabeca', centro: [0, 22.4, 0], raios: [6.0, 4.6, 5.6], chao: 20.6, passo: 0.75, escala: 6, cor: GELO, cor_topo: BRANCO, mundo: padraoCupula });
  // Aba em babado: anel ondulado com borda azul (cima branca) e dobras.
  const N = 28, anel = [], anel2 = [];
  for (let i = 0; i <= N; i++) {
    const a = i / N * Math.PI * 2;
    const ond = Math.sin(a * 6);
    const r = 7.0 + 0.35 * ond;
    anel.push([r * Math.sin(a), 20.6 + 0.7 * ond, -r * Math.cos(a), 0.95]);
    anel2.push([(r - 1.0) * Math.sin(a), 21.0 + 0.6 * ond, -(r - 1.0) * Math.cos(a), 1.8]);
  }
  F.tuboC(m, { nome: 'aba', grupo: 'cabeca', pts: anel, esp: 1.0, sobra: 0.35, cor: (i) => (i % 2 ? AZUL : AZUL_ESC) });
  F.tuboC(m, { nome: 'aba_cima', grupo: 'cabeca', pts: anel2, esp: 0.9, sobra: 0.35, cor: BRANCO });
  // Lado de baixo da aba: anel de dobrinhas lilás-claro em volta do pescoço.
  for (let i = 0; i < 12; i++) {
    const a = i / 12 * Math.PI * 2;
    const x = 4.6 * Math.sin(a), z = -4.6 * Math.cos(a);
    elipsoide(m, { nome: 'dobra_' + i, grupo: 'cabeca', centro: [x, 20.2, z], raios: [1.3, 0.8, 1.3], camadas: 2, cor: LILAS, cor_topo: BRANCO_SOMBRA });
  }

  // ---------- Tronco com o núcleo lilás ----------
  const nucleo = (x, y, z) => {
    const t = Math.max(0, 1 - Math.abs(y - 14.6) / 5.2) * Math.max(0, 1 - Math.abs(x) / 3.6);
    return t > 0.02 ? P.mistura(BRANCO_SOMBRA, LILAS_ESC, Math.min(1, t * 1.25)) : null;
  };
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 15.2, 0], raios: [3.6, 5.8, 3.2], passo: 0.8, cor: BRANCO_SOMBRA, mundo: nucleo });
  elipsoide(m, { nome: 'pescoco', grupo: 'corpo', centro: [0, 19.6, 0], raios: [4.0, 1.6, 3.6], camadas: 3, cor: LILAS, cor_topo: LILAS });
  elipsoide(m, { nome: 'saia', grupo: 'corpo', centro: [0, 10.4, 0], raios: [4.0, 2.2, 3.4], camadas: 4, cor: BRANCO, mundo: nucleo });

  // ---------- Braços que dobram para cima ----------
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tuboC(m, { nome: g, grupo: g, esp: 1, pts: [[s * 2.8, 17.0, 0, 1.3], [s * 5.4, 17.8, -0.2, 1.1], [s * 7.8, 17.4, -0.2, 1.0], [s * 9.4, 15.6, -0.2, 0.9], [s * 10.0, 13.0, -0.2, 0.8], [s * 9.8, 10.6, -0.2, 0.7]], cor: (i) => (i ? BRANCO : BRANCO_SOMBRA) });
    elipsoide(m, { nome: g + '_ponta', grupo: g, centro: [s * 9.7, 10.4, -0.2], raios: [0.6, 0.6, 0.6], camadas: 2, cor: BRANCO });
  }

  // ---------- Tentáculos de baixo ----------
  const circulos = (p) => { P.elipse(p, p.w * 0.35, p.h * 0.55, p.w * 0.14, p.h * 0.1, AZUL_ESC); P.elipse(p, p.w * 0.65, p.h * 0.6, p.w * 0.12, p.h * 0.09, AZUL_ESC); P.elipse(p, p.w * 0.35, p.h * 0.55, p.w * 0.07, p.h * 0.05, BRANCO); P.elipse(p, p.w * 0.65, p.h * 0.6, p.w * 0.06, p.h * 0.045, BRANCO); };
  for (const s of [1, -1]) {
    // de fora: abrem para o lado e descem, ponta arredondada com dois círculos
    const g = s > 0 ? 'tent_fd' : 'tent_fe';
    F.tuboC(m, { nome: g, grupo: g, esp: 0.8, pts: [[s * 2.6, 10.6, 0, 2.6], [s * 4.6, 8.2, -0.2, 2.6], [s * 6.0, 5.4, -0.2, 2.5], [s * 6.4, 3.2, -0.2, 2.3]], cor: (i) => (i ? BRANCO : BRANCO_SOMBRA) });
    elipsoide(m, { nome: g + '_ponta', grupo: g, centro: [s * 6.4, 2.6, -0.2], raios: [1.2, 1.2, 1.0], camadas: 3, cor: BRANCO });
    cubo(m, { nome: g + '_marca', grupo: g, de: [s * 6.4 - 1.0, 2.2, -1.5], ate: [s * 6.4 + 1.0, 3.6, -1.1], cor: BRANCO, escala: 8, semBorda: true, ruido: 0, faces: { north: { pintar: circulos } } });
    // de dentro: descem retos e mais curtos
    const gi = s > 0 ? 'tent_id' : 'tent_ie';
    F.tuboC(m, { nome: gi, grupo: gi, esp: 0.8, pts: [[s * 1.4, 10.0, 0.6, 2.4], [s * 2.2, 7.0, 0.8, 2.3], [s * 2.6, 4.4, 0.8, 2.1], [s * 2.6, 2.8, 0.8, 1.6]], cor: (i) => (i ? BRANCO : BRANCO_SOMBRA) });
    elipsoide(m, { nome: gi + '_ponta', grupo: gi, centro: [s * 2.6, 2.6, 0.8], raios: [1.0, 0.9, 0.9], camadas: 2, cor: BRANCO });
    // fios longos e finos no centro
    const gf = s > 0 ? 'fio_d' : 'fio_e';
    F.tuboC(m, { nome: gf, grupo: gf, esp: 1, pts: [[s * 0.7, 10.2, -1.4, 0.7], [s * 0.9, 6.0, -1.8, 0.6], [s * 0.8, 2.4, -1.8, 0.5], [s * 0.5, 0.4, -1.6, 0.35]], cor: BRANCO });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'flutuar',
    antenas: ['tent_fd', 'tent_fe', 'tent_id', 'tent_ie', 'fio_d', 'fio_e'],
  });
  return m;
}
module.exports = { montar };
