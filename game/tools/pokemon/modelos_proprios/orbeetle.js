'use strict';
// Orbeetle (#826) — joaninha-psíquica flutuante: cúpula grande vermelha com manchas redondas índigo e a
// costura escura dos élitros no alto; sob a frente da cúpula, cabeça marrom-escura com chifre em lâmina e
// crista segmentada descendo até entre os olhos, máscara branca com olhos em espiral azul-claros, marca
// vermelha com presinhas embaixo; quatro antenas amarelas finas em "V" (duas de cada lado, uma íngreme
// e uma aberta); braços finos escuros com garras para os lados; embaixo, duas "botas" angulosas escuras
// com faixa vermelha e garras amarelas em foice curvadas para dentro. Paleta coerente com Blipbug/Dottler
// (índigo das manchas, olhos azul-claros). Referências: arte oficial #826 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente } = P;

const VERMELHO = '#e8322a';
const VERMELHO_CLARO = '#ff6a54';
const VERMELHO_ESC = '#a82a22';
const MANCHA = '#41428a';
const MANCHA_CLARA = '#5a5aa6';
const COSTURA = '#5a1a16';
const ESCURO = '#5c4846';
const ESCURO_2 = '#3e3234';
const MASCARA = '#e6ecec';
const MASCARA_ESC = '#bfc6c6';
const CIANO = '#8ce8e0';
const TEAL = '#2f9a9c';
const AMARELO = '#f6bc32';
const AMARELO_ESC = '#e0961e';
const LARANJA = '#e45a26';
const CONTORNO = '#221a1c';

// Manchas da cúpula: [azimute° (0 = frente, +90 = direita +X), elevação°, raio angular (rad)].
const MANCHAS = [[60, 12, 0.38], [24, 46, 0.24], [-10, 68, 0.17], [-42, 36, 0.30], [-78, 10, 0.40], [118, 28, 0.36], [-124, 34, 0.34], [168, 52, 0.30], [-172, 8, 0.34], [70, 70, 0.18]]
  .map(([az, el, r]) => { const a = az * Math.PI / 180, e = el * Math.PI / 180; return { d: [Math.sin(a) * Math.cos(e), Math.sin(e), -Math.cos(a) * Math.cos(e)], r }; });

// Cúpula em fatias que pinta cada texel pela posição no mundo (manchas e costura caem na superfície).
function cupula(m, o) {
  const { nome, grupo: g, centro: [cx, cy, cz], raios: [rx, ry, rz], chao, passo } = o;
  const n = Math.max(3, Math.round(ry * 2 / passo)), h = 2 * ry / n, esc = 2;
  const corEm = (x, y, z) => {
    const u = [(x - cx) / rx, (y - cy) / ry, (z - cz) / rz], l = Math.hypot(...u);
    const d = u.map(v => v / l);
    if (Math.abs(x - cx) < 0.45 && y > cy + ry * 0.35 && z > cz - rz * 0.62) return COSTURA;
    for (const s of MANCHAS) {
      const ang = Math.acos(Math.max(-1, Math.min(1, d[0] * s.d[0] + d[1] * s.d[1] + d[2] * s.d[2])));
      if (ang < s.r) return ang < s.r * 0.55 && d[1] > 0.4 ? MANCHA_CLARA : MANCHA;
      if (ang < s.r + 0.035) return P.mult(MANCHA, 0.7);
    }
    // brilho do verniz no alto à esquerda de quem olha (+X), sombra embaixo
    const luz = Math.min(1.12, 1.0 + 0.12 * Math.max(0, d[1]) + 0.05 * d[0]);
    return P.mult(d[1] > 0.55 && d[0] > 0.1 && d[0] < 0.45 && d[2] < 0 ? VERMELHO_CLARO : VERMELHO, luz);
  };
  const pint = (x0, y0, z0, x1, y1, z1) => (p, face) => {
    for (let ty = 0; ty < p.h; ty++) for (let tx = 0; tx < p.w; tx++) {
      const a = (tx + 0.5) / esc, b = (ty + 0.5) / esc;
      let w;
      if (face === 'north') w = [x1 - a, y1 - b, z0];
      else if (face === 'south') w = [x0 + a, y1 - b, z1];
      else if (face === 'east') w = [x1, y1 - b, z1 - a];
      else if (face === 'west') w = [x0, y1 - b, z0 + a];
      else if (face === 'up') w = [x0 + a, y1, z0 + b];
      else w = [x0 + a, y0, z1 - b];
      p.px(tx, ty, corEm(...w));
    }
  };
  const formas = [[1, 0.62, 0], [0.62, 1, 0.02], [0.86, 0.86, 0.04]];
  const sup = [];
  for (let i = 0; i < n; i++) {
    let a = cy - ry + i * h, b = a + h;
    if (b <= chao) continue;
    a = Math.max(a, chao);
    const t = ((a + b) / 2 - cy) / ry, f = Math.sqrt(Math.max(0.04, 1 - t * t));
    sup.push({ a, b, f });
    formas.forEach(([fx, fz, d], k) => {
      const x0 = cx - rx * f * fx, x1 = cx + rx * f * fx, z0 = cz - rz * f * fz, z1 = cz + rz * f * fz, y0 = a + d, y1 = b - d;
      const ocultar = a === chao ? [] : ['down'];
      cubo(m, { nome: `${nome}_${i}_${k}`, grupo: g, de: [x0, y0, z0], ate: [x1, y1, z1], cor: VERMELHO, pintar: pint(x0, y0, z0, x1, y1, z1), escala: esc, semBorda: true, ruido: 0.01, ocultar });
    });
  }
  return sup;
}

// Lâmina afinando (antenas amarelas, garras): ao longo de +Y a partir de base, girada por rot em base.
function lamina(m, nome, g, base, rot, comp, larg, prof, cores) {
  const perfil = [[0, 0.3, 1], [0.3, 0.6, 0.85], [0.6, 0.85, 0.6], [0.85, 1, 0.32]];
  perfil.forEach(([a, b, w], i) => cubo(m, { nome: `${nome}_${i}`, grupo: g, de: [base[0] - larg * w / 2, base[1] + a * comp, base[2] - prof / 2], ate: [base[0] + larg * w / 2, base[1] + b * comp, base[2] + prof / 2],
    cor: cores[Math.min(i, cores.length - 1)], rot, origem: base }));
}

function montar() {
  const m = P.criar('orbeetle', { semente: 826 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, -4], 'raiz');
  grupo(m, 'cabeca', [0, 15, -10], 'corpo');
  grupo(m, 'antenas', [0, 15, -15], 'cabeca');
  grupo(m, 'braco_dir', [4.2, 14.6, -7], 'corpo');
  grupo(m, 'braco_esq', [-4.2, 14.6, -7], 'corpo');
  grupo(m, 'braco2_dir', [4.0, 13.2, -3], 'corpo');
  grupo(m, 'braco2_esq', [-4.0, 13.2, -3], 'corpo');
  grupo(m, 'perna_dir', [3.0, 10.6, -4.5], 'corpo');
  grupo(m, 'perna_esq', [-3.0, 10.6, -4.5], 'corpo');

  // Cúpula vermelha com manchas (um pouco mais que meia esfera, recolhendo embaixo).
  cupula(m, { nome: 'cupula', grupo: 'corpo', centro: [0, 24, 2], raios: [15.5, 13, 15], chao: 18.6, passo: 1.1 });
  // Fundo escuro sob a cúpula.
  cubo(m, { nome: 'cupula_fundo', grupo: 'corpo', de: [-12.4, 18.6, -9.8], ate: [12.4, 19.2, 13.8], cor: ESCURO_2, semBorda: true });

  // Cabeça: bloco escuro sob a frente da cúpula, máscara branca com olhos em espiral.
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 16.0, -10.6], raios: [5.4, 4.6, 4.4], passo: 1.0, cor: ESCURO_2, cor_topo: ESCURO });
  const zf = frente(cab, 0, 15.2);
  cubo(m, { nome: 'mascara', grupo: 'cabeca', de: [-6.4, 10.6, zf - 1.6], ate: [6.4, 20.2, zf + 1.4], cor: ESCURO_2, semBorda: true, ruido: 0, escala: 4,
    faces: { north: { pintar: (p) => {
      const W = p.w, H = p.h;
      P.elipse(p, W / 2, H * 0.52, W * 0.5, H * 0.48, MASCARA_ESC);
      P.elipse(p, W / 2, H * 0.5, W * 0.46, H * 0.44, MASCARA);
      // olhos em espiral (anéis), um de cada lado da crista
      for (const s of [-1, 1]) {
        const ex = W / 2 + s * W * 0.27, ey = H * 0.6, r = W * 0.15;
        P.elipse(p, ex, ey, r + 1, r + 1, CONTORNO);
        P.elipse(p, ex, ey, r, r, CIANO);
        P.elipse(p, ex, ey, r * 0.72, r * 0.72, TEAL);
        P.elipse(p, ex, ey, r * 0.56, r * 0.56, CIANO);
        P.elipse(p, ex, ey, r * 0.3, r * 0.3, '#ffffff');
        // sobrancelha brava: tampa de cima do olho escura, descendo para o meio
        for (let x = Math.round(ex - r - 1); x <= ex + r + 1; x++) {
          const yb = ey - r * 0.2 + s * (x - ex) * -0.4;
          for (let y = Math.round(yb - 2); y < yb; y++) p.px(x, y, CONTORNO);
        }
      }
      // marca vermelha com presinhas embaixo
      p.ret(Math.round(W * 0.24), Math.round(H * 0.84), Math.round(W * 0.52), Math.round(H * 0.1), LARANJA);
      for (const fx of [0.36, 0.6]) P.losango(p, W * fx, H * 0.93, W * 0.04, H * 0.07, '#ffffff');
    } } } });
  // Crista segmentada: coluna escura do chifre até entre os olhos.
  [[16.4, 19.2, 1.4], [14.6, 16.4, 1.15], [13.2, 14.6, 0.9]].forEach(([y0, y1, w], i) =>
    cubo(m, { nome: 'crista_' + i, grupo: 'cabeca', de: [-w, y0, zf - 2.5], ate: [w, y1, zf + 0.4], cor: i % 2 ? ESCURO_2 : ESCURO }));
  // Chifre em lâmina, subindo à frente da cúpula.
  [[19.0, 22.0, 2.4, 2.6], [22.0, 25.0, 1.8, 2.2], [25.0, 27.6, 1.1, 1.6], [27.6, 29.4, 0.5, 1.0]].forEach(([y0, y1, w, d], i) =>
    cubo(m, { nome: 'chifre_' + i, grupo: 'cabeca', de: [-w, y0, zf - 1.8 - i * 0.15], ate: [w, y1, zf - 1.8 + d], cor: i === 0 ? ESCURO : ESCURO_2, rot: [-8, 0, 0], origem: [0, 19.0, zf] }));

  // Antenas amarelas em "V": de cada lado, uma íngreme e uma aberta, saindo de perto do meio.
  const ants = [];
  const zA = zf - 3.0;
  ants.push(['antena_dir_a', [1.0, 13.8, zA], [0, 0, -30], 13.0, 1.0]);
  ants.push(['antena_dir_b', [1.4, 14.2, zA], [0, 0, -64], 12.0, 1.0]);
  for (const [n, b, r, c, l] of ants) {
    lamina(m, n, 'antenas', b, r, c, l, 0.8, [AMARELO_ESC, AMARELO, AMARELO, AMARELO]);
    lamina(m, n.replace('_dir', '_esq'), 'antenas', [-b[0], b[1], b[2]], [r[0], -r[1], -r[2]], c, l, 0.8, [AMARELO_ESC, AMARELO, AMARELO, AMARELO]);
  }

  // Tórax e abdômen escuros com faixa vermelha embaixo.
  cubo(m, { nome: 'torax', grupo: 'corpo', de: [-2.4, 11.0, -9.0], ate: [2.4, 13.6, -5.0], cor: ESCURO });
  elipsoide(m, { nome: 'abdomen', grupo: 'corpo', centro: [0, 11.4, -3.6], raios: [3.4, 2.2, 3.0], passo: 1.0, cor: VERMELHO_ESC, cor_topo: ESCURO });

  // Braços finos: sobe para fora, cotovelo, antebraço para baixo e garra de três dedos.
  const bracos = (g, o, comp1, comp2, z) => {
    const pecas = [];
    pecas.push({ nome: `${g}_1`, grupo: g, de: [o[0], o[1] - 0.6, z - 0.6], ate: [o[0] + comp1, o[1] + 0.6, z + 0.6], cor: ESCURO, rot: [0, 0, 14], origem: o });
    const cot = [o[0] + comp1 * Math.cos(14 * Math.PI / 180), o[1] + comp1 * Math.sin(14 * Math.PI / 180), z];
    pecas.push({ nome: `${g}_cotovelo`, grupo: g, de: [cot[0] - 0.9, cot[1] - 0.9, z - 0.9], ate: [cot[0] + 0.9, cot[1] + 0.9, z + 0.9], cor: ESCURO_2 });
    pecas.push({ nome: `${g}_2`, grupo: g, de: [cot[0] - 0.55, cot[1] - comp2, z - 0.55], ate: [cot[0] + 0.55, cot[1], z + 0.55], cor: ESCURO, rot: [0, 0, 12], origem: cot });
    const mao = [cot[0] + comp2 * Math.sin(12 * Math.PI / 180), cot[1] - comp2 * Math.cos(12 * Math.PI / 180), z];
    for (const [k, rz] of [[0, -40], [1, 10], [2, 60]]) pecas.push({ nome: `${g}_dedo_${k}`, grupo: g, de: [mao[0] - 0.35, mao[1] - 2.2, z - 0.35], ate: [mao[0] + 0.35, mao[1], z + 0.35], cor: ESCURO_2, rot: [0, 0, rz], origem: mao });
    return pecas;
  };
  for (const c of [...bracos('braco_dir', [4.2, 14.6, -7], 8.2, 5.2, -7), ...bracos('braco2_dir', [4.0, 13.2, -3], 7.0, 4.6, -2.6)]) {
    cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), c.grupo.replace('_dir', '_esq')));
  }

  // "Botas": perna fina, bloco anguloso escuro com faixa vermelha e espinho em cima, garra amarela em foice.
  const bota = [];
  bota.push({ nome: 'perna_dir_fio', grupo: 'perna_dir', de: [2.6, 9.4, -5.1], ate: [5.4, 10.6, -3.9], cor: ESCURO, rot: [0, 0, -22], origem: [3.0, 10.6, -4.5] });
  const pc = [6.4, 6.8, -4.5];
  const inc = { rot: [0, 0, 10], origem: pc };
  bota.push({ nome: 'bota_dir', grupo: 'perna_dir', de: [4.4, 4.4, -6.6], ate: [8.4, 9.0, -2.4], cor: ESCURO, ...inc,
    faces: { north: { pintar: (p) => { for (let y = 0; y < p.h; y++) { const w = Math.round(p.w * 0.55 * (y / p.h)); p.ret(p.w - w, y, w, 1, y > p.h * 0.55 ? LARANJA : ESCURO); } } },
      west: { pintar: (p) => p.ret(0, Math.round(p.h * 0.6), p.w, Math.round(p.h * 0.4), LARANJA) } } });
  bota.push({ nome: 'bota_dir_topo', grupo: 'perna_dir', de: [4.9, 9.0, -6.1], ate: [7.9, 10.6, -2.9], cor: ESCURO_2, ...inc });
  [[10.6, 12.2, 1.1], [12.2, 13.6, 0.5]].forEach(([y0, y1, w], i) => bota.push({ nome: 'bota_dir_espinho_' + i, grupo: 'perna_dir', de: [6.4 - w, y0, -4.5 - w], ate: [6.4 + w, y1, -4.5 + w], cor: ESCURO_2, ...inc }));
  bota.push({ nome: 'bota_dir_base', grupo: 'perna_dir', de: [4.7, 3.4, -6.3], ate: [8.1, 4.4, -2.7], cor: LARANJA, ...inc });
  // garra em foice: segmentos que descem e curvam para dentro (−X)
  let ponto = [6.2, 3.6, -4.5], ang = 4;
  [[2.0, 2.8, AMARELO_ESC], [1.6, 2.2, AMARELO], [1.2, 1.8, AMARELO], [0.7, 1.4, AMARELO]].forEach(([w, c, cor], i) => {
    bota.push({ nome: 'garra_dir_' + i, grupo: 'perna_dir', de: [ponto[0] - w / 2, ponto[1] - c, -4.5 - w / 2], ate: [ponto[0] + w / 2, ponto[1], -4.5 + w / 2], cor, rot: [0, 0, -ang], origem: ponto });
    const r = ang * Math.PI / 180;
    ponto = [ponto[0] - Math.sin(r) * c * 0.92, ponto[1] - Math.cos(r) * c * 0.92, -4.5];
    ang += 14;
  });
  for (const c of bota) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), c.grupo.replace('_dir', '_esq'))); }

  // A foice desce abaixo de y = 0: sobe tudo para a ponta das garras ficar no chão.
  const sobe = -P.caixa(m).min[1];
  const vistos = new Set();
  const ajusta = (v) => { if (v && !vistos.has(v)) { vistos.add(v); v[1] += sobe; } };
  for (const c of m.cubos) { ajusta(c.from); ajusta(c.to); ajusta(c.origem); }
  for (const g of m.grupos) if (g.nome !== 'raiz') ajusta(g.origem);

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', antenas: ['antenas'], andar: 'flutuar',
    bracos: [['braco_dir', 1], ['braco_esq', -1], ['braco2_dir', 1], ['braco2_esq', -1]],
  });
  return m;
}
module.exports = { montar };
