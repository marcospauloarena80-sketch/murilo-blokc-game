'use strict';
// Flutter Mane (#987) — paradoxo antigo do Misdreavus, fantasma flutuante: cabeça azul-petróleo em forma
// de chapéu com o alto verde-água brilhante, três espinhos vermelhos no topo, juba de cabelo ondulado que varre para um
// lado só (mecha grande à esquerda terminando num leque de penas lilás-rosadas; mecha menor subindo à direita com penas roxo-lilás) (mais duas penas
// roxas longas subindo atrás); bordas do capuz descendo pelos lados do rosto; rosto embaixo com olhos amarelos de contorno vermelho,
// cacho de 4 contas vermelhas redondas sob o queixo e o corpo-saia esfarrapado que afina para baixo, com uma ponta vermelha.
// Referência: arte oficial #987 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide, frente } = P;
// Tubo de rotação correta (lib/a4_formas) para as mechas-asa em curva (andam em X, Y e Z ao mesmo tempo).
const A4 = require('./lib/a4_formas');

const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : o.cor;
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});

const PETROLEO = '#3a6d74';
const PETROLEO_ESC = '#29525a';
const VERDE_AGUA = '#5c9c8e';
const VERDE_BRILHO = '#7cb8a8';
const VERMELHO = '#d42a3a';
const VERMELHO_ESC = '#9a1626';
const LILAS = '#c89ad6';
const ROSA_PENA = '#e6b4e0';
const ROXO = '#7a4a9a';
const AMARELO = '#f2d23a';
const PRETO = '#141418';

function montar() {
  const m = P.criar('flutter_mane', { semente: 987 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 16, 0], 'corpo');
  grupo(m, 'asa_dir', [5, 21, 1], 'cabeca');
  grupo(m, 'asa_esq', [-5, 21, 1], 'cabeca');
  grupo(m, 'saia', [0, 12, 0], 'corpo');

  // Cabeça-chapéu: domo largo petróleo com o alto verde-água, mais estreito embaixo.
  const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 19.8, 0.8], raios: [7.4, 6.2, 7.2], passo: 0.7, cor: PETROLEO_ESC, cor_topo: VERDE_AGUA, escala: 3,
    mundo: (x, y, z) => (y > 23 && z < 3 && z > -5 && Math.abs(x + 1) < 3.4 ? VERDE_BRILHO : null) });
  // Rosto: placa encostada embaixo/frente da cabeça.
  const zf = frente(cab, 0, 17);
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4.8, 14.2, zf - 0.3], ate: [4.8, 19.0, zf + 2.6], cor: PETROLEO, semBorda: true, ruido: 0, escala: 6,
    faces: { north: { pintar: (p) => {
      p.preencher(PETROLEO);
      for (const fx of [0.24, 0.76]) {
        const cx = p.w * fx, cy = p.h * 0.5;
        P.elipse(p, cx, cy, p.w * 0.21, p.h * 0.34, VERMELHO);
        P.elipse(p, cx, cy + 1, p.w * 0.15, p.h * 0.23, AMARELO);
        p.ret(Math.round(cx) - 1, Math.round(cy - p.h * 0.05), 2, Math.round(p.h * 0.22), PRETO);
        // pálpebra pesada (olhar de lado)
        p.ret(Math.round(cx - p.w * 0.17), Math.round(cy - p.h * 0.26), Math.round(p.w * 0.34), Math.round(p.h * 0.12), PETROLEO_ESC);
      }
      p.ret(Math.round(p.w * 0.46), Math.round(p.h * 0.78), Math.round(p.w * 0.08), 2, PETROLEO_ESC);
    } } } });

  // Três espinhos vermelhos finos e pontudos no alto da frente da cabeça, subindo e abrindo um pouco.
  [[-2.8, -1.6, 6.4, -1], [0.2, -0.6, 7.8, 0], [3.0, -1.0, 6.0, 1]].forEach(([x, z, h, sx], i) =>
    A4.ponta(m, { nome: 'espinho_' + i, grupo: 'cabeca', a: [x, 24.2, z], b: [x + sx * 1.6, 24.2 + h, z + 2.2], curva: [0, 0, 0.8], r0: 1.7, r1: 0.2, n: 4, escala: 3,
      cor: (k) => (k < 1 ? VERMELHO_ESC : VERMELHO) }));
  // Duas penas roxas longas subindo atrás da cabeça.
  for (const s of [1, -1]) {
    tubo(m, { nome: 'pena_alta_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', pts: [[s * 3.0, 23.0, 5.0, 2.6], [s * 4.2, 27.0, 6.6, 2.4], [s * 5.0, 31.0, 8.0, 1.8], [s * 5.4, 34.4, 9.0, 0.8]], cor: (i) => [ROXO, ROXO, LILAS][i], esp: 0.45 });
  }

  // Capuz/véu: as bordas da cabeça descem pelos lados do rosto e terminam em pontas curvadas para dentro.
  for (const sx of [1, -1]) {
    A4.tubo(m, { nome: 'veu_' + (sx > 0 ? 'dir' : 'esq'), grupo: 'cabeca', esp: 0.6, escala: 3, cor: (i) => (i < 2 ? PETROLEO : PETROLEO_ESC),
      pts: [[sx * 6.2, 19.4, -1.0, 4.2], [sx * 6.4, 16.8, -2.2, 3.6], [sx * 5.8, 14.4, -3.4, 2.8], [sx * 4.6, 12.6, -4.4, 1.6], [sx * 3.6, 12.0, -4.8, 0.6]] });
  }

  // Juba: cabelo ondulado que varre para UM lado só — uma mecha grande e larga saindo do lado esquerdo
  // da cabeça (−X), ondulando para fora, para cima e para trás até um leque de penas lilás-rosadas; do lado
  // direito só uma mecha curta que se enrola para cima.
  {
    const g = 'asa_esq', s = -1;
    const pts = [];
    const N = 11;
    for (let i = 0; i <= N; i++) {
      const t = i / N;
      pts.push([s * (5.4 + 11.2 * Math.sin(t * Math.PI / 2)), 20.0 + 9.0 * Math.pow(t, 1.4) + Math.sin(t * Math.PI * 3) * 1.4 * t, 1.0 + 12.0 * t * t, 8.0 - 4.2 * t]);
    }
    A4.tubo(m, { nome: g + '_mecha', grupo: g, pts, esp: 0.42, escala: 3, cor: (i) => (i < 3 ? PETROLEO : (i < 8 ? VERDE_AGUA : PETROLEO)),
      faces: { north: { pintar: (p) => { p.ret(0, 0, Math.max(1, Math.round(p.w * 0.25)), p.h, VERDE_BRILHO); } } } });
    const pts2 = [];
    for (let i = 0; i <= 7; i++) { const t = i / 7; pts2.push([s * (5.2 + 8.0 * Math.sin(t * Math.PI / 2)), 18.4 + 5.0 * t + Math.sin(t * Math.PI * 2.5) * 1.0 * t, 2.2 + 9.6 * t * t, 5.8 - 2.6 * t]); }
    A4.tubo(m, { nome: g + '_mecha_baixa', grupo: g, pts: pts2, esp: 0.4, escala: 3, cor: PETROLEO_ESC });
    const e = pts[N];
    [[-30, 6.0], [-12, 7.0], [6, 7.4], [24, 6.6], [42, 5.4]].forEach(([ang, comp], i) => {
      const ox = e[0], oy = e[1], oz = e[2];
      cubo(m, { nome: `${g}_pena_${i}`, grupo: g, de: [ox - 2.2, oy - 0.3, oz], ate: [ox + 2.2, oy + 0.3, oz + comp * 1.5], cor: i % 2 ? LILAS : ROSA_PENA,
        rot: [ang, s * 30, 0], origem: [ox, oy, oz], escala: 3, faces: { up: { pintar: (p) => p.ret(Math.floor(p.w / 2), 0, 1, p.h, ROXO) } } });
    });
    [[s * 10.8, 23.0, 6.0], [s * 13.6, 25.6, 9.6], [s * 11.6, 21.0, 9.0]].forEach(([x, y, z], i) => cubo(m, { nome: `${g}_pena_borda_${i}`, grupo: g, de: [x - 1.2, y - 0.4, z], ate: [x + 1.2, y + 0.4, z + 7.0], cor: i % 2 ? ROSA_PENA : LILAS,
      rot: [20, s * 25, 0], origem: [x, y, z] }));
  }
  {
    // mecha do lado direito (+X): menor que a esquerda, sobe em curva para o alto e para fora, com penas
    // roxo-lilás na ponta (na arte é a mecha que sobe ao lado dos espinhos).
    const g = 'asa_dir';
    const pts = [];
    const N = 8;
    for (let i = 0; i <= N; i++) {
      const t = i / N;
      pts.push([5.2 + 5.4 * Math.sin(t * Math.PI * 0.6), 20.4 + 13.0 * t + Math.sin(t * Math.PI * 2) * 0.8, 1.2 + 6.0 * t * t, 6.4 - 3.6 * t]);
    }
    A4.tubo(m, { nome: g + '_mecha', grupo: g, pts, esp: 0.42, escala: 3, cor: (i) => (i < 2 ? PETROLEO : (i < 6 ? VERDE_AGUA : PETROLEO)),
      faces: { north: { pintar: (p) => { p.ret(0, 0, Math.max(1, Math.round(p.w * 0.25)), p.h, VERDE_BRILHO); } } } });
    const e = pts[N];
    [[-20, 5.0, ROXO], [0, 5.8, LILAS], [20, 5.0, ROSA_PENA]].forEach(([ang, comp, c], i) => cubo(m, { nome: `${g}_pena_${i}`, grupo: g,
      de: [e[0] - 1.1, e[1] - 0.3, e[2]], ate: [e[0] + 1.1, e[1] + 0.3, e[2] + comp * 1.3], cor: c, rot: [-55 + ang, 20, 0], origem: [e[0], e[1], e[2]], escala: 3 }));
    [[9.0, 27.0, 3.0], [10.2, 23.6, 2.2]].forEach(([x, y, z], i) => cubo(m, { nome: `${g}_pena_borda_${i}`, grupo: g, de: [x - 1.0, y - 0.4, z], ate: [x + 1.0, y + 0.4, z + 5.0], cor: i ? LILAS : ROSA_PENA,
      rot: [-10, 30, 0], origem: [x, y, z] }));
  }

  // Colar: cacho de 6 contas vermelhas redondas sob o queixo (4 em arco e 2 abaixo), na frente.
  [[-3.3, 13.6, -4.4, 1.2], [-1.1, 13.0, -5.3, 1.25], [1.1, 13.0, -5.3, 1.25], [3.3, 13.6, -4.4, 1.2], [-1.2, 10.9, -4.9, 1.15], [1.2, 10.9, -4.9, 1.15]].forEach(([x, y, z, r], k) =>
    elipsoide(m, { nome: 'conta_' + k, grupo: 'corpo', centro: [x, y, z], raios: [r, r, r], passo: 0.3, cor: VERMELHO_ESC, cor_topo: '#ec4a58',
      mundo: (px, py, pz) => (py > y + r * 0.35 && px < x && pz < z ? '#f48a92' : null) }));

  // Corpo-saia: afunila para baixo e termina em pontas esfarrapadas, uma vermelha na frente.
  elipsoide(m, { nome: 'saia', grupo: 'saia', centro: [0, 11.0, 0.6], raios: [3.6, 3.0, 3.4], passo: 0.8, cor: PETROLEO_ESC, cor_topo: PETROLEO });
  [[0, -2.2, VERMELHO, 5.2], [2.2, -0.6, PETROLEO, 6.0], [-2.2, -0.4, PETROLEO, 5.6], [1.6, 2.6, PETROLEO_ESC, 5.0], [-1.6, 2.6, PETROLEO_ESC, 5.4], [0, 3.4, PETROLEO, 4.4]].forEach(([x, z, c, h], i) => {
    [[2.2, 0, 0.5], [1.4, 0.5, 0.85], [0.6, 0.85, 1]].forEach(([w, a, b], k) => cubo(m, { nome: `farrapo_${i}_${k}`, grupo: 'saia', de: [x - w / 2, 9.4 - h * b, z - w / 2], ate: [x + w / 2, 9.4 - h * a, z + w / 2],
      cor: c, rot: [z * 4, 0, -x * 6], origem: [x, 9.4, z] }));
  });

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', asas: [['asa_dir', 1], ['asa_esq', -1]], andar: 'flutuar', voa: true,
    extras: { ground_idle: [P.rot('saia', [[0, 0, 0, 0], [1.2, 0, 10, 0], [2.4, 0, 0, 0]])] } });
  // Desmaio próprio: as duas mechas dobram para a frente e o corpo tomba de costas, deitado no chão com o
  // rosto para cima (a descida é calculada pelos cantos dos cubos já girados, para não afundar nem flutuar).
  const ANG = 80, DOBRA = -60;
  const rx = (p, o, g) => { const r = g * Math.PI / 180, y = p[1] - o[1], z = p[2] - o[2]; return [p[0], o[1] + y * Math.cos(r) - z * Math.sin(r), o[2] + y * Math.sin(r) + z * Math.cos(r)]; };
  const orig = (n) => m.grupos.find(x => x.nome === n).origem;
  let minY = Infinity, minZ = Infinity, maxZ = -Infinity;
  for (const c of m.cubos) {
    const [ax, ay, az] = (c.rotacao || [0, 0, 0]).map(v => v * Math.PI / 180), o = c.origem || c.from;
    for (let i = 0; i < 8; i++) {
      let q = [(i & 1 ? c.to[0] : c.from[0]) - o[0], (i & 2 ? c.to[1] : c.from[1]) - o[1], (i & 4 ? c.to[2] : c.from[2]) - o[2]];
      q = [q[0], q[1] * Math.cos(ax) - q[2] * Math.sin(ax), q[1] * Math.sin(ax) + q[2] * Math.cos(ax)];
      q = [q[0] * Math.cos(ay) + q[2] * Math.sin(ay), q[1], -q[0] * Math.sin(ay) + q[2] * Math.cos(ay)];
      q = [q[0] * Math.cos(az) - q[1] * Math.sin(az), q[0] * Math.sin(az) + q[1] * Math.cos(az), q[2]];
      let w = [q[0] + o[0], q[1] + o[1], q[2] + o[2]];
      if (c.grupo === 'asa_dir' || c.grupo === 'asa_esq') w = rx(w, orig(c.grupo), DOBRA);
      w = rx(w, [0, 0, 0], ANG);
      minY = Math.min(minY, w[1]); minZ = Math.min(minZ, w[2]); maxZ = Math.max(maxZ, w[2]);
    }
  }
  const desce = -minY, centraZ = -(minZ + maxZ) / 2; // recentra em Z para caber inteiro no quadro
  m.animacoes = m.animacoes.filter(x => x.nome !== 'faint');
  P.animacao(m, 'faint', 1.2, false, [
    P.rot('raiz', [[0, 0, 0, 0], [0.25, -8, 0, 0], [0.8, ANG, 0, 0], [1.2, ANG - 2, 0, 0]]),
    P.pos('raiz', [[0, 0, 1.9, 0], [0.8, 0, desce, centraZ], [1.2, 0, desce * 0.98, centraZ]]),
    P.rot('asa_dir', [[0, 0, 0, 0], [0.8, DOBRA, 0, 0], [1.2, DOBRA, 0, 0]]),
    P.rot('asa_esq', [[0, 0, 0, 0], [0.8, DOBRA, 0, 0], [1.2, DOBRA, 0, 0]]),
  ]);
  return m;
}
module.exports = { montar };
