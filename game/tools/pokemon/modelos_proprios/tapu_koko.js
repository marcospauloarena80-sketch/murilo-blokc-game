'use strict';
// Tapu Koko (#785) — guardião-galo de Melemele: corpinho preto pequeno no meio de duas conchas enormes
// amarelo-limão (uma em cada braço) que, fechadas, formam a cabeça de um galo: cada concha tem um bico preto
// grande e achatado na frente, apontando para baixo/fora; faixa branca com zigue-zague preto e crista amarela
// de quatro lóbulos em cima, atrás; lado de dentro com borda preta. Cabeça preta com crista laranja larga,
// achatada de frente, que sobe inclinada para o lado (serra no lado de fora, faixa amarela no de dentro);
// rosto preto com máscara: faixa laranja no meio terminando em bico laranja, listras brancas verticais na
// testa e olhos amarelo/turquesa; conchas = meias-cascas achatadas; braços pretos finos com punhos amarelos; da cintura caem três
// penas laranja largas (sem pernas). Flutua. Cor da concha: amarelo-limão (arte oficial um pouco oliva,
// HOME bem amarelo; usado o meio-termo).
// Referência: arte oficial #785 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const PRETO = '#26262a';
const PRETO_ESC = '#18181b';
const LARANJA = '#ff8a34';
const LARANJA_ESC = '#c8561a';
const AMARELO = '#eee43e';
const AMARELO_ESC = '#c0b228';
const OLIVA = '#e4dc34';
const OLIVA_CLARO = '#f6f06a';
const OLIVA_ESC = '#b4ac22';
const OLIVA_FUNDO = '#6e6a1a';
const BRANCO = '#f6f2e6';
const MARROM = '#2a1c18';
const TURQUESA = '#3cc6d0';

function montar() {
  const m = P.criar('tapu_koko', { semente: 785, largura: 512, altura: 512 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 17, 0], 'raiz');
  grupo(m, 'cabeca', [0, 22, 0], 'corpo');
  grupo(m, 'crista', [0, 25.5, 0], 'cabeca');
  grupo(m, 'braco_dir', [2.2, 20.5, 0], 'corpo');
  grupo(m, 'braco_esq', [-2.2, 20.5, 0], 'corpo');
  grupo(m, 'penas', [0, 16, 0], 'corpo');

  // Saia de penas laranja: quatro penas largas e grossas em folha (a da frente maior), abertas em leque
  // também para trás, para não sumirem de lado.
  [[0, 0, 13.0, -0.9, 0], [1, -28, 11.0, 0, 0], [-1, 28, 11.0, 0, 0], [0, 0, 10.5, 1.0, 1]].forEach(([k, ang, L, dz, tras], i) => {
    A.placa(m, { nome: 'pena_' + i, grupo: 'penas', base: [k * 1.0, 16.4, -0.2 + dz], rot: [tras ? -14 : 10, 0, 180 + ang], s: 1, esp: 1.5, h: 0.5, passo: 0.2, ext: [-3.4, 3.4, 0, L], cor: LARANJA, escala: 3,
      dentro: (x, y) => { const t = y / L; return Math.abs(x) < 3.2 * Math.sin(Math.PI * Math.min(1, t * 1.15 + 0.08)) * (1 - t * 0.35); },
      cores: (x, y) => (Math.abs(x) < 0.3 ? LARANJA_ESC : null) });
  });
  elipsoide(m, { nome: 'cintura', grupo: 'corpo', centro: [0, 16.6, 0], raios: [2.4, 1.4, 2.0], camadas: 2, cor: LARANJA_ESC, cor_topo: LARANJA });

  // Tronco e cabeça pretos.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 19.2, 0], raios: [2.0, 2.4, 1.7], passo: 1, cor: PRETO });
  const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 23.6, -0.2], raios: [2.9, 3.0, 2.4], passo: 0.8, cor: PRETO });
  const zf = P.frente(cab, 0, 23.4);
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-2.6, 21.0, zf - 0.5], ate: [2.6, 26.2, zf + 1.0], cor: PRETO, escala: 10, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    const W = p.w, Hh = p.h, R = (x0, y0, x1, y1, c) => p.ret(Math.round(W * x0), Math.round(Hh * y0), Math.max(1, Math.round(W * (x1 - x0))), Math.max(1, Math.round(Hh * (y1 - y0))), c);
    // máscara: faixa laranja no meio que desce da crista e termina num bico laranja apontando para baixo
    R(0.42, 0, 0.58, 0.72, LARANJA);
    for (let k = 0; k < 6; k++) R(0.34 + k * 0.025, 0.7 + k * 0.04, 0.66 - k * 0.025, 0.74 + k * 0.04, LARANJA);
    // listras brancas verticais na testa, dos dois lados da faixa laranja
    R(0.26, 0.0, 0.34, 0.42, BRANCO); R(0.66, 0.0, 0.74, 0.42, BRANCO);
    R(0.1, 0.06, 0.16, 0.34, BRANCO); R(0.84, 0.06, 0.9, 0.34, BRANCO);
    for (const fx of [0.24, 0.76]) {
      P.elipse(p, W * fx, Hh * 0.55, W * 0.14, Hh * 0.1, AMARELO);
      P.elipse(p, W * fx, Hh * 0.55, W * 0.095, Hh * 0.07, TURQUESA);
      P.elipse(p, W * fx, Hh * 0.56, W * 0.04, Hh * 0.04, PRETO_ESC);
    }
    // faixas brancas embaixo dos olhos (bochechas)
    R(0.1, 0.68, 0.3, 0.74, BRANCO); R(0.7, 0.68, 0.9, 0.74, BRANCO);
  } } } });

  // Crista de penas: leque de seis penas laranja recortadas e pontudas que sobe da cabeça inclinando para o
  // lado esquerdo da criatura (−X); duas penas com a metade de cima amarela (as pontas amarelas da arte).
  [[-14, 10.5, 0], [0, 14.5, 0], [14, 17.0, 1], [28, 16.0, 0], [42, 13.5, 1], [56, 10.0, 0], [70, 6.5, 0]].forEach(([ang, L, am], k) => {
    const Wm = 2.7;
    const larg = (y) => { const t = y / L; return Wm * Math.sin(Math.PI * Math.min(1, t * 1.05 + 0.12)) * Math.pow(1 - t, 0.4) * (1 - 0.3 * ((y * 0.9) % 1)); };
    A.placa(m, { nome: 'pena_crista_' + k, grupo: 'crista', base: [-0.3 - k * 0.15, 25.4, 0.4 + (k % 2) * 0.5], rot: [-12, 0, ang], s: 1, esp: 1.3, h: 0.4, passo: 0.2, ext: [-3.0, 3.0, 0, L], cor: LARANJA, escala: 3,
      dentro: (x, y) => Math.abs(x) < larg(y),
      cores: (x, y) => (am && y > L * 0.5 ? (Math.abs(x) < 0.3 ? AMARELO_ESC : AMARELO) : (Math.abs(x) < 0.3 ? LARANJA_ESC : (x > larg(y) - 0.5 ? LARANJA_ESC : null))) });
  });
  // dentes da serra descendo pela nuca
  for (let k = 0; k < 3; k++) {
    const y = 24.4 - k * 1.5, z = 1.8 + k * 0.1;
    F.pontaC(m, { nome: 'serra_' + k, grupo: 'crista', a: [0, y, z], b: [0, y + 1.0, z + 2.0 - k * 0.3], r0: 0.9, r1: 0.15, esp: 1.2, n: 2, cor: k % 2 ? LARANJA_ESC : LARANJA });
  }

  // Braços pretos finos com punhos amarelos segurando as conchas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', n = s > 0 ? 'dir' : 'esq';
    F.tuboC(m, { nome: 'braco_' + n, grupo: g, pts: [[s * 1.8, 20.6, 0, 1.0], [s * 4.0, 21.4, -0.4, 0.8], [s * 6.6, 21.0, -0.2, 0.8]], cor: PRETO });
    elipsoide(m, { nome: 'punho_' + n, grupo: g, centro: [s * 7.0, 21.0, -0.2], raios: [1.0, 1.3, 1.3], camadas: 2, cor: AMARELO_ESC, cor_topo: AMARELO });

    // Concha = meia-casca em cúpula (lado convexo para fora, boca lisa e escura virada para o corpo).
    // No espaço local: boca no plano x = cx, cúpula crescendo para +s·x. Depois a casca inteira gira
    // YAW em torno do eixo vertical (a borda da frente curva para o meio, fechando na frente do corpo,
    // e a face convexa olha para a frente/fora, como na arte) e inclina ROLL com o alto para fora.
    const cx = s * 8.0, cy = 20.0, cz = 0.8;
    const RX = 4.4, RY = 8.4, RZ = 6.2;
    const yaw = s * 50, roll = -s * 14;
    const ry = yaw * Math.PI / 180, rz = roll * Math.PI / 180;
    // ponto local (absoluto, sem giro) → mundo, na ordem do Blockbench (Y, depois Z)
    const R = (p) => {
      let x = p[0] - cx, y = p[1] - cy, z = p[2] - cz;
      [x, z] = [x * Math.cos(ry) + z * Math.sin(ry), -x * Math.sin(ry) + z * Math.cos(ry)];
      [x, y] = [x * Math.cos(rz) - y * Math.sin(rz), x * Math.sin(rz) + y * Math.cos(rz)];
      return [x + cx, y + cy, z + cz];
    };
    const ini = m.cubos.length;
    const pint = (x, y, z) => {
      const lx = s * (x - cx), ly = y - cy, lz = z - cz;
      const e = (ly / RY) ** 2 + (lz / RZ) ** 2;
      if (lx < 0.05) return e > 0.72 ? PRETO : OLIVA_FUNDO; // boca: borda preta, fundo oliva escuro
      // bico/borda preta: a parte da frente e de baixo da casca (o bico do galo da arte)
      if (lz < -RZ * 0.42 + Math.max(0, ly) * 0.35 && ly < RY * 0.3) return PRETO;
      const yc = RY * 0.42, d = ly - yc;
      if (Math.abs(d) > 2.2) return lx > RX * 0.9 ? OLIVA_CLARO : null;
      if (Math.abs(d) > 1.7) return MARROM;
      const t = (lz / RZ + 1) * 3.0, zig = Math.abs((t % 1) - 0.5) * 2;
      const linha = -1.1 + zig * 2.2;
      if (Math.abs(d - linha) < 0.45) return MARROM;
      return d < linha ? OLIVA_ESC : BRANCO;
    };
    const nF = 18;
    for (let i = 0; i < nF; i++) {
      const a = cy - RY + i * (2 * RY / nF), b = a + 2 * RY / nF;
      const tt = ((a + b) / 2 - cy) / RY, f = Math.sqrt(Math.max(0.03, 1 - tt * tt));
      const cor = P.mistura ? P.mistura(OLIVA_ESC, OLIVA_CLARO, (tt + 1) / 2) : OLIVA;
      [[1, 0.62, 0], [0.62, 1, 0.02], [0.86, 0.86, 0.04]].forEach(([fx, fz, dd], k) => {
        const x0 = cx, x1 = cx + s * RX * f * fx;
        const de = [Math.min(x0, x1), a + dd, cz - RZ * f * fz], ate = [Math.max(x0, x1), b - dd, cz + RZ * f * fz];
        cubo(m, { nome: `concha_${n}_${i}_${k}`, grupo: g, de, ate, cor: OLIVA, escala: 3, semBorda: true, ruido: 0.012,
          ocultar: i > 0 ? ['down'] : [], pintar: (p, face) => {
            const [X0, Y0, Z0] = de, [X1, Y1, Z1] = ate;
            for (let v = 0; v < p.h; v++) for (let u = 0; u < p.w; u++) {
              const fu = (u + 0.5) / p.w, fv = (v + 0.5) / p.h;
              let pt;
              if (face === 'north') pt = [X1 - fu * (X1 - X0), Y1 - fv * (Y1 - Y0), Z0];
              else if (face === 'south') pt = [X0 + fu * (X1 - X0), Y1 - fv * (Y1 - Y0), Z1];
              else if (face === 'east') pt = [X1, Y1 - fv * (Y1 - Y0), Z1 - fu * (Z1 - Z0)];
              else if (face === 'west') pt = [X0, Y1 - fv * (Y1 - Y0), Z0 + fu * (Z1 - Z0)];
              else if (face === 'up') pt = [X0 + fu * (X1 - X0), Y1, Z0 + fv * (Z1 - Z0)];
              else pt = [X0 + fu * (X1 - X0), Y0, Z1 - fv * (Z1 - Z0)];
              p.px(u, v, pint(pt[0], pt[1], pt[2]) || cor);
            }
          } });
      });
    }
    const casca = m.cubos.slice(ini);
    for (const c of casca) { c.rotacao = [0, yaw, roll]; c.origem = [cx, cy, cz]; }
    // bico preto grande na borda da frente da casca, descendo e apontando para baixo/frente
    // bico: ponta preta curta que nasce de dentro da borda da frente e aponta para baixo (sem tocos soltos)
    F.pontaC(m, { nome: 'bico_' + n, grupo: g, a: R([cx + s * 1.8, cy - 3.0, cz - RZ * 0.62]), b: R([cx + s * 2.2, cy - 10.5, cz - RZ * 0.85]), r0: 3.2, r1: 0.4, esp: 0.9, n: 3, cor: (k) => (k === 0 ? PRETO : PRETO_ESC) });
    // crista amarela de quatro lóbulos no alto, para trás
    [[0, -0.5], [1, 1.5], [2, 3.5], [3, 5.2]].forEach(([k, dz]) => F.pontaC(m, { nome: `crista_concha_${n}_${k}`, grupo: g, a: R([cx + s * 1.4, cy + RY * 0.8 - k * 0.4, cz + dz]), b: R([cx + s * 2.2, cy + RY + 3.6 - k * 0.9, cz + dz + 2.6]), r0: 1.9, r1: 1.0, esp: 0.9, n: 2,
      cor: k % 2 ? AMARELO_ESC : AMARELO }));
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], antenas: ['crista', 'penas'], andar: 'flutuar' });
  // Desmaio próprio: desce até os bicos das conchas apoiarem no chão, o tronco inclina um pouco para a
  // frente, a cabeça pende e as conchas abrem um pouco para os lados, apoiadas.
  const lin = (g, canal, chaves) => ({ grupo: g, canal, chaves, interpolacao: 'linear' });
  const i = m.animacoes.findIndex(a => a.nome === 'faint');
  m.animacoes[i] = { nome: 'faint', duracao: 1.2, loop: false, canais: [
    lin('raiz', 'position', [[0, 0, 0, 0], [0.25, 0, 0.6, 0], [0.8, 0, -3.0, 0], [1.2, 0, -3.0, 0]]),
    lin('corpo', 'rotation', [[0, 0, 0, 0], [0.8, 14, 0, 0], [1.2, 12, 0, 0]]),
    lin('cabeca', 'rotation', [[0, 0, 0, 0], [0.8, 20, 0, 0], [1.2, 18, 0, 0]]),
    lin('braco_dir', 'rotation', [[0, 0, 0, 0], [0.8, -12, 0, -10], [1.2, -12, 0, -10]]),
    lin('braco_esq', 'rotation', [[0, 0, 0, 0], [0.8, -12, 0, 10], [1.2, -12, 0, 10]]),
  ] };
  return m;
}

module.exports = { montar };
