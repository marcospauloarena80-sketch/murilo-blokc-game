'use strict';
// Slither Wing (#988) — paradoxo antigo de Volcarona, rastejante: corpo baixo de pelagem branca e
// felpuda (gola de tufos redondos com mechas caídas em volta da cabeça), cabeça baixa à frente com capuz vermelho-
// alaranjado de bordas recortadas e rosto azul-marinho em bico pontudo sob crista vermelha, olhos amarelos grandes com cruz, presas escuras
// para baixo; três asas de fogo por lado, placas largas e curvas abertas em leque nas costas (labaredas:
// vermelho na base, laranja e amarelo nas pontas recurvadas)
// com losangos verde-amarelados; patas escuras pontudas sob a pelagem e abdômen verde segmentado atrás.
// Referência: arte oficial #988 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { tuboR } = require('./lib/lote_a1');
const A = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const BRANCO = '#f8f8fa';
const BRANCO_SOM = '#d4d6de';
const VERMELHO = '#de4a26';
const VERMELHO_ESC = '#a8301c';
const LARANJA = '#ff9a2c';
const AMARELO = '#ffdc4a';
const LOSANGO = '#cce46a';
const MARINHO = '#2a2e66';
const MARINHO_ESC = '#1a1c40';
const OLHO = '#f4d23a';
const VERDE = '#2a8a78';
const VERDE_CL = '#5cba8a';
const VERDE_ESC = '#1c5e54';

// Asa em leque: placa plana em forma de labareda curva (larga no meio, ponta fina recurvada), com
// degradê vermelho → laranja → amarelo ao longo do comprimento e losangos verde-amarelados.
function asaLeque(m, o) {
  const { L, W, curva } = o;
  const eixo = (t) => curva * t * t * L;
  const meia = (t) => W * (0.55 + 0.75 * Math.sin(Math.PI * Math.min(1, t * 1.25))) * Math.pow(1 - t, 0.95);
  const dentro = (x, y) => {
    if (x < 0 || x > L) return false;
    const t = x / L, c = eixo(t), w = meia(t);
    // borda de cima recortada em chamas (dentes suaves)
    const dente = y > c ? 0.9 * Math.max(0, Math.sin(t * 14 + 0.6)) * t : 0;
    return Math.abs(y - c) < w - dente;
  };
  const losangos = o.losangos || [[0.3, 0.1], [0.45, -0.35], [0.55, 0.3], [0.7, -0.1]];
  const cores = (lx, ly) => {
    const t = lx / L, c = eixo(t), w = Math.max(0.5, meia(t));
    const v = (ly - c) / w;
    for (const [lt, lv] of losangos) if (Math.abs(t - lt) * L / 1.1 + Math.abs(v - lv) * w / 1.7 < 1) return LOSANGO;
    if (t < 0.3) return v > 0.55 ? VERMELHO_ESC : VERMELHO;
    if (t < 0.42) return (Math.floor(lx * 2) + Math.floor(ly * 2)) % 2 ? VERMELHO : LARANJA;
    if (t < 0.58) return LARANJA;
    if (t < 0.68) return (Math.floor(lx * 2) + Math.floor(ly * 2)) % 2 ? LARANJA : AMARELO;
    return AMARELO;
  };
  const yMin = Math.min(0, eixo(1)) - W * 1.2, yMax = Math.max(0, eixo(1)) + W * 1.2;
  return A.placa(m, { nome: o.nome, grupo: o.grupo, base: o.base, rot: o.rot, s: o.s, dentro, ext: [0, L, yMin, yMax], h: 0.7, esp: 0.9, cor: VERMELHO, escala: 3, cores });
}

function montar() {
  const m = P.criar('slither_wing', { semente: 988 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 4, 0], 'raiz');
  grupo(m, 'cabeca', [0, 6, -9], 'corpo');
  grupo(m, 'asa_dir', [2.4, 12.6, 2.6], 'corpo');
  grupo(m, 'asa_esq', [-2.4, 12.6, 2.6], 'corpo');
  grupo(m, 'asa2_dir', [4.2, 11.6, 4.6], 'corpo');
  grupo(m, 'asa2_esq', [-4.2, 11.6, 4.6], 'corpo');
  grupo(m, 'cauda', [0, 5, 11], 'corpo');
  for (const n of ['fd', 'fe', 'md', 'me', 'td', 'te']) grupo(m, 'perna_' + n, [n[1] === 'd' ? 6 : -6, 4, n[0] === 'f' ? -5 : n[0] === 'm' ? 1 : 7], 'corpo');

  // Corpo baixo de pelagem branca.
  elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 7.6, 1.6], raios: [8.4, 6.4, 9.6], chao: 1.6, passo: 1.0, cor: BRANCO_SOM, cor_topo: BRANCO });
  // Gola felpuda: tufos redondos e macios (bolotas brancas sobrepostas) em volta da cabeça, cada um
  // terminando numa mecha curta caída para baixo/fora — lê como pelo, não como espinho.
  let k = 0;
  for (let a = -130; a <= 130; a += 26) {
    const r = a * Math.PI / 180, x = Math.sin(r) * 6.6, y = 9.6 + Math.cos(r) * 3.0;
    elipsoide(m, { nome: 'gola_' + k, grupo: 'corpo', centro: [x, y, -4.6 + Math.abs(Math.sin(r)) * 0.8], raios: [2.6, 2.3, 2.2], camadas: 4, cor: k % 2 ? BRANCO : '#eceef4', cor_topo: BRANCO });
    F.ponta(m, { nome: 'mecha_' + k, grupo: 'corpo', a: [x * 1.05, y - 0.6, -5.4], b: [x * 1.24, y - 3.6, -6.4], r0: 2.0, r1: 0.5, n: 2, esp: 0.8, cor: (i) => (i === 1 ? MARINHO : BRANCO) });
    k++;
  }
  for (const s of [1, -1]) for (let j = 0; j < 5; j++) tuboR(m, { nome: `franja_${s > 0 ? 'd' : 'e'}_${j}`, grupo: 'corpo', pts: [[s * 7.2, 4.4, -3 + j * 3.4, 2.4], [s * 8.4, 2.8, -2.6 + j * 3.4, 1.4], [s * 9.0, 1.8, -2.4 + j * 3.4, 0.4]], cor: (i) => (i === 1 ? MARINHO : j % 2 ? BRANCO : BRANCO_SOM) });

  // Cabeça baixa: capuz vermelho recortado, rosto azul-marinho, olhos amarelos com pupila em X, presas.
  const cab = elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 6.2, -9.8], raios: [4.6, 4.2, 4.0], passo: 0.9, cor: MARINHO_ESC, cor_topo: MARINHO });
  const zf = P.frente(cab, 0, 6);
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-3.8, 3.4, zf - 0.4], ate: [3.8, 8.0, zf + 1.0], cor: MARINHO, escala: 6, semBorda: true,
    faces: { north: { pintar: (p) => {
      for (const fx of [0.23, 0.77]) {
        const cx = p.w * fx, cy = p.h * 0.42;
        P.elipse(p, cx, cy, p.w * 0.21, p.h * 0.36, MARINHO_ESC); P.elipse(p, cx, cy, p.w * 0.18, p.h * 0.31, OLHO);
        const r = Math.round(p.w * 0.12); P.linha(p, cx - r, cy - r, cx + r, cy + r, MARINHO_ESC); P.linha(p, cx - r, cy + r, cx + r, cy - r, MARINHO_ESC); P.linha(p, cx - r + 1, cy - r, cx + r + 1, cy + r, MARINHO_ESC);
      }
    } } } });
  // Capuz: placa vermelha sobre o alto e os lados da cabeça, com pontas recortadas.
  elipsoide(m, { nome: 'capuz', grupo: 'cabeca', centro: [0, 7.6, -8.6], raios: [5.0, 3.2, 5.0], chao: 7.8, passo: 0.8, cor: VERMELHO_ESC, cor_topo: VERMELHO });
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    F.ponta(m, { nome: 'capuz_ponta_' + n, grupo: 'cabeca', a: [s * 3.6, 8.4, -10.4], b: [s * 6.2, 11.0, -9.6], r0: 1.6, r1: 0.3, n: 2, cor: VERMELHO });
    F.ponta(m, { nome: 'capuz_lado_' + n, grupo: 'cabeca', a: [s * 4.0, 7.0, -8.0], b: [s * 7.4, 3.8, -9.4], r0: 2.4, r1: 0.3, n: 2, cor: VERMELHO });
    F.ponta(m, { nome: 'presa_' + n, grupo: 'cabeca', a: [s * 1.6, 3.8, zf + 0.2], b: [s * 2.0, 0.4, zf - 1.4], r0: 1.4, r1: 0.3, n: 2, cor: MARINHO_ESC });
  }
  F.ponta(m, { nome: 'capuz_crista', grupo: 'cabeca', a: [0, 9.6, -10.6], b: [0, 15.0, -5.6], r0: 3.2, r1: 0.4, n: 3, esp: 0.6, cor: VERMELHO });
  for (const s of [1, -1]) F.ponta(m, { nome: 'capuz_crista2_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 2.0, 9.4, -9.4], b: [s * 3.4, 13.2, -5.2], r0: 2.2, r1: 0.3, n: 2, esp: 0.6, cor: VERMELHO });
  // Bico marinho pontudo para a frente e para baixo, sob o capuz.
  F.ponta(m, { nome: 'bico', grupo: 'cabeca', a: [0, 4.4, zf + 0.2], b: [0, 0.8, zf - 3.6], r0: 3.6, r1: 0.4, n: 3, cor: MARINHO });

  // Asas de fogo em leque largo e curvo, erguidas nas costas: a grande sobe e recurva para trás, a do
  // meio abre para o lado, a pequena fica baixa atrás.
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    asaLeque(m, { nome: 'asa_' + n, grupo: 'asa_' + n, s, base: [s * 2.4, 12.6, 2.6], rot: [0, -28, 66], L: 23, W: 5.4, curva: -0.22,
      losangos: [[0.28, 0.0], [0.42, -0.4], [0.52, 0.35], [0.66, -0.05]] });
    asaLeque(m, { nome: 'asa_meio_' + n, grupo: 'asa2_' + n, s, base: [s * 4.2, 11.6, 4.6], rot: [0, -42, 34], L: 17, W: 4.6, curva: -0.26,
      losangos: [[0.32, 0.1], [0.5, -0.3], [0.62, 0.3]] });
    asaLeque(m, { nome: 'asa_baixa_' + n, grupo: 'asa2_' + n, s, base: [s * 5.0, 10.2, 6.6], rot: [0, -58, 8], L: 12, W: 3.6, curva: -0.3,
      losangos: [[0.35, 0.0], [0.6, 0.2]] });
  }

  // Patas escuras pontudas sob a pelagem.
  for (const n of ['fd', 'fe', 'md', 'me', 'td', 'te']) {
    const s = n[1] === 'd' ? 1 : -1, z = n[0] === 'f' ? -5 : n[0] === 'm' ? 1 : 7;
    tuboR(m, { nome: 'pata_' + n, grupo: 'perna_' + n, pts: [[s * 5.6, 4.0, z, 2.0], [s * 6.6, 2.2, z - 0.7, 1.3], [s * 7.4, 0.8, z - 1.4, 0.4]], cor: MARINHO });
  }

  // Abdômen verde segmentado atrás.
  [[12.0, 3.6, 3.2], [15.4, 3.0, 2.6], [18.2, 2.4, 2.0], [20.4, 1.7, 1.4]].forEach(([z, r, ry], i) =>
    elipsoide(m, { nome: 'abdomen_' + i, grupo: 'cauda', centro: [0, 2.2 + ry * 0.7, z], raios: [r, ry, 2.0], camadas: 3, cor: i % 2 ? VERDE : VERDE_ESC, cor_topo: VERDE_CL }));

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    asas: [['asa_dir', 1], ['asa_esq', -1], ['asa2_dir', 1], ['asa2_esq', -1]], andar: 'deslizar',
  });
  // Desmaio próprio: afunda e deita de barriga no chão (sem tombar de lado), cabeça encosta no chão,
  // asas descem e repousam abertas, patas abrem para os lados. Pose final medida: nada abaixo de y=0.
  const k3 = (g, x, y, z) => P.rot(g, [[0, 0, 0, 0], [0.3, x * 0.3, y * 0.3, z * 0.3], [0.9, x * 1.05, y * 1.05, z * 1.05], [1.2, x, y, z]]);
  const faint = [
    P.pos('corpo', [[0, 0, 0, 0], [0.3, 0, 0.4, 0], [0.9, 0, -1.2, 0], [1.2, 0, -1.1, 0]]),
    k3('cabeca', 12, 0, 0), k3('cauda', -6, 0, 0),
    k3('asa_dir', 0, 0, -70), k3('asa_esq', 0, 0, 70), k3('asa2_dir', 0, 0, -66), k3('asa2_esq', 0, 0, 66),
  ];
  for (const n of ['f', 'm', 't']) faint.push(k3('perna_' + n + 'd', 0, 0, 35), k3('perna_' + n + 'e', 0, 0, -35));
  const iF = m.animacoes.findIndex((x) => x.nome === 'faint');
  m.animacoes[iF] = { nome: 'faint', duracao: 1.2, loop: false, canais: faint };
  return m;
}
module.exports = { montar };
