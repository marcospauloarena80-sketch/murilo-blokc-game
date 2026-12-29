'use strict';
// Dottler (#825) — casca em cúpula geodésica amarelo-ouro (topo achatado, faces lisas, mais escura nos
// lados), com bolotas índigo nos vértices; por baixo da borda da frente espia o corpinho laranja com dois
// olhos altos azul-claros de aro laranja-escuro, contorno escuro e faixa em "U" mais escura em volta;
// garras índigo em ponta de flecha saindo dos lados e pés índigo ovais. Paleta coerente com Blipbug
// (índigo) e Orbeetle. Referências: arte oficial #825 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente } = P;

const OURO = '#f2b632';
const OURO_CLARO = '#fbd462';
const OURO_ESC = '#dc9e26';
const ARESTA = '#7a5c1c';
const INDIGO = '#525286';
const INDIGO_CLARO = '#7a7cb0';
const INDIGO_ESC = '#3c3c6a';
const LARANJA = '#f0a050';
const LARANJA_ESC = '#c9561e';
const AZUL = '#6cc8e8';
const AZUL_CLARO = '#bdeefa';
const CONTORNO = '#23233a';

// Triângulo plano feito de faixas: base local u ao longo de uma aresta, normal n para fora; a rotação
// de Euler (X, depois Y, depois Z, como o Blockbench) leva os eixos locais para [u, v, −n].
const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const unit = (a) => { const l = Math.hypot(...a); return a.map(v => v / l); };
let nTri = 0;
function triangulo(m, A, B, C, cor, aresta = true) {
  const O = [0, 1, 2].map(i => (A[i] + B[i] + C[i]) / 3);
  // aresta-base com menor componente em z (evita a trava de cardã da rotação Y = ±90°)
  const u = [sub(B, A), sub(C, B), sub(A, C)].map(unit).sort((p, q) => Math.abs(p[2]) - Math.abs(q[2]))[0];
  let n = unit(cross(sub(B, A), sub(C, A)));
  const fora = [O[0], Math.max(0.3, O[1] - 9), O[2]];
  if (dot(n, fora) < 0) n = n.map(v => -v);
  const v = cross(u, n);
  const R = [[u[0], v[0], -n[0]], [u[1], v[1], -n[1]], [u[2], v[2], -n[2]]];
  const ry = Math.asin(Math.max(-1, Math.min(1, -R[2][0]))), rx = Math.atan2(R[2][1], R[2][2]), rz = Math.atan2(R[1][0], R[0][0]);
  const g = (x) => x * 180 / Math.PI;
  const pts = [A, B, C].map(p => { const d = sub(p, O); return [dot(d, u), dot(d, v)]; });
  const t0 = Math.min(...pts.map(p => p[1])), t1 = Math.max(...pts.map(p => p[1]));
  const ext = (t) => { // intervalo em s do triângulo na altura t
    const xs = [];
    for (let i = 0; i < 3; i++) {
      const [p, q] = [pts[i], pts[(i + 1) % 3]];
      if ((t - p[1]) * (t - q[1]) <= 0 && p[1] !== q[1]) xs.push(p[0] + (q[0] - p[0]) * (t - p[1]) / (q[1] - p[1]));
      else if (p[1] === t) xs.push(p[0]);
    }
    return xs.length ? [Math.min(...xs), Math.max(...xs)] : null;
  };
  const nf = 8, h = (t1 - t0) / nf, id = nTri++;
  for (let i = 0; i < nf; i++) {
    const a = t0 + i * h, b = a + h;
    const e1 = ext(a + 0.001), e2 = ext(b - 0.001);
    if (!e1 || !e2) continue;
    const s0 = Math.min(e1[0], e2[0]) - 0.05, s1 = Math.max(e1[1], e2[1]) + 0.05;
    if (s1 - s0 < 0.2) continue;
    cubo(m, { nome: `face_${id}_${i}`, grupo: 'casca', de: [O[0] + s0, O[1] + a, O[2]], ate: [O[0] + s1, O[1] + b + 0.02, O[2] + 0.8], cor: P.mult(cor, 0.9),
      rot: [g(rx), g(ry), g(rz)], origem: O, semBorda: true, ruido: 0.008, escala: 3,
      faces: { north: { cor, pintar: aresta ? (p) => {
        p.linhaV(0, 0, p.h - 1, ARESTA); p.linhaV(p.w - 1, 0, p.h - 1, ARESTA);
        if (i === 0) p.linhaH(0, p.w - 1, p.h - 1, ARESTA);
        if (i === nf - 1) p.linhaH(0, p.w - 1, 0, ARESTA);
      } : null } } });
  }
}
// Anéis de vértices V[0..3] (5 cada, alternados): faixas de 10 triângulos + tampa pentagonal.
function triangulos(m, V, tons) {
  const cen = [0, V[0][0][1], 0];
  for (let k = 0; k < 5; k++) triangulo(m, cen, V[0][k], V[0][(k + 1) % 5], tons[0], false);
  for (let r = 0; r < 3; r++) {
    const [S, T] = [V[r], V[r + 1]];
    const des = (r % 2 === 0); // anel de baixo defasado +36°
    for (let k = 0; k < 5; k++) {
      const k1 = (k + 1) % 5;
      if (des) {
        triangulo(m, S[k], S[k1], T[k], tons[1 + (r === 2 ? 2 : 0)]);
        triangulo(m, T[k], T[(k + 4) % 5], S[k], r === 2 ? tons[1] : tons[2]);
      } else {
        triangulo(m, S[k], S[(k + 4) % 5], T[k], tons[1]);
        triangulo(m, T[k], T[k1], S[k], tons[2]);
      }
    }
  }
}

function montar() {
  const m = P.criar('dottler', { semente: 825 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 0, 0], 'raiz');
  grupo(m, 'casca', [0, 4, 0], 'corpo');
  grupo(m, 'barriga', [0, 3.8, -4.4], 'corpo');
  grupo(m, 'garra_dir', [6.0, 2.6, -10.4], 'corpo');
  grupo(m, 'garra_esq', [-6.0, 2.6, -10.4], 'corpo');
  grupo(m, 'pe_dir', [4.2, 1.6, -8.5], 'corpo');
  grupo(m, 'pe_esq', [-4.2, 1.6, -8.5], 'corpo');

  // Casca geodésica de verdade: quatro anéis de 5 vértices alternados (antiprismas) formam 30 triângulos
  // planos, de tons alternados claro/médio, com arestas escuras; tampa pentagonal achatada no alto.
  // Cada triângulo é feito de faixas finas (cubos) num plano inclinado (rotação calculada da normal).
  const niveis = [[6.8, 20.6, 0], [12.4, 15.6, 36], [14.0, 9.8, 0], [12.4, 5.0, 36]]; // raio, y, defasagem°
  const V = niveis.map(([r, y, d]) => [0, 1, 2, 3, 4].map(k => { const t = (d + 72 * k) * Math.PI / 180; return [Math.sin(t) * r, y, -Math.cos(t) * r]; }));
  triangulos(m, V, [OURO_CLARO, OURO, OURO_CLARO, OURO_ESC]);

  // Fundo escuro sob a casca (não se vê o vazio de dentro).
  cubo(m, { nome: 'casca_fundo', grupo: 'casca', de: [-8.6, 5.4, -8.6], ate: [8.6, 6.0, 8.6], cor: '#3a2c14', semBorda: true });
  cubo(m, { nome: 'casca_fundo_2', grupo: 'casca', de: [-8.6, 5.42, -8.6], ate: [8.6, 5.98, 8.6], cor: '#3a2c14', semBorda: true, rot: [0, 45, 0], origem: [0, 5.7, 0] });

  // Poucas bolotas índigo, grandes e redondas, só nos vértices (cantos da tampa e cintura).
  const bolota = (nome, th, r, y, elev, d) => {
    const t = th * Math.PI / 180, x = Math.sin(t) * (r + 0.1), z = -Math.cos(t) * (r + 0.1);
    const o = { grupo: 'casca', rot: [elev, -th, 0], origem: [x, y, z], semBorda: true, ruido: 0, cor: INDIGO };
    cubo(m, { nome, ...o, de: [x - d, y - d * 0.45, z - 0.35], ate: [x + d, y + d * 0.45, z + 0.9] });
    cubo(m, { nome: nome + '_v', ...o, de: [x - d * 0.45, y - d, z - 0.33], ate: [x + d * 0.45, y + d, z + 0.9] });
    cubo(m, { nome: nome + '_m', ...o, de: [x - d * 0.8, y - d * 0.8, z - 0.31], ate: [x + d * 0.8, y + d * 0.8, z + 0.9],
      faces: { north: { pintar: (p) => p.ret(Math.round(p.w * 0.2), Math.round(p.h * 0.18), Math.max(1, Math.round(p.w * 0.3)), Math.max(1, Math.round(p.h * 0.22)), INDIGO_CLARO) } } });
  };
  for (let j = 0; j < 5; j++) {
    bolota('bolota_a' + j, 72 * j, niveis[0][0], niveis[0][1] - 0.4, 62, 2.0);
    bolota('bolota_c' + j, 72 * j, niveis[2][0], niveis[2][1], 4, 2.6);
  }

  // Corpo laranja sob a casca, com a frente aparecendo embaixo da borda.
  const corpo = elipsoide(m, { nome: 'corpo', grupo: 'barriga', centro: [0, 3.8, -4.4], raios: [7.4, 3.6, 9.4], chao: 0.8, passo: 1.0, cor: LARANJA_ESC, cor_topo: LARANJA });
  // Rosto: faixa em "U" escura e os dois olhos altos.
  const zr = frente(corpo, 0, 3.6);
  cubo(m, { nome: 'rosto', grupo: 'barriga', de: [-3.9, 1.0, zr - 0.25], ate: [3.9, 6.4, zr + 1.0], cor: LARANJA, semBorda: true, ruido: 0, escala: 4,
    faces: { north: { pintar: (p) => {
      P.elipse(p, p.w / 2, p.h * 0.1, p.w * 0.5, p.h * 0.95, LARANJA_ESC);
      P.elipse(p, p.w / 2, p.h * 0.05, p.w * 0.44, p.h * 0.84, LARANJA);
      P.elipse(p, p.w / 2, p.h * 0.0, p.w * 0.4, p.h * 0.74, LARANJA_ESC);
      P.elipse(p, p.w / 2, p.h * -0.05, p.w * 0.36, p.h * 0.66, LARANJA);
    } } } });
  // Olho alto de cantos redondos: contorno escuro, aro laranja-escuro, contorno, azul com brilho branco.
  const olhoP = (p) => {
    const sup = (x, y, k) => { const u = Math.abs((x + 0.5 - p.w / 2) / (p.w / 2 - k)), v = Math.abs((y + 0.5 - p.h / 2) / (p.h / 2 - k)); return u ** 3 + v ** 3 <= 1; };
    for (let y = 0; y < p.h; y++) for (let x = 0; x < p.w; x++) {
      let c = LARANJA;
      if (sup(x, y, 0)) c = CONTORNO;
      if (sup(x, y, 1.2)) c = LARANJA_ESC;
      if (sup(x, y, 2.4)) c = CONTORNO;
      if (sup(x, y, 3.2)) c = y < p.h * 0.32 ? AZUL_CLARO : AZUL;
      p.px(x, y, c);
    }
    p.ret(Math.round(p.w / 2) - 1, Math.round(p.h * 0.3), 2, Math.round(p.h * 0.4), '#ffffff');
  };
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'barriga', de: s > 0 ? [0.25, 3.0, zr - 0.7] : [-3.35, 3.0, zr - 0.7], ate: s > 0 ? [3.35, 7.6, zr + 0.8] : [-0.25, 7.6, zr + 0.8],
    cor: LARANJA_ESC, semBorda: true, ruido: 0, escala: 4, faces: { north: { pintar: olhoP } } });

  // Garras em ponta de flecha (duas lâminas em "V" abertas para fora) dos lados da frente.
  const pecas = [];
  const lam = (n, rz, ry, comp, larg) => {
    const o = [6.0, 2.6, -10.4];
    [[0, 0.45, 1], [0.45, 0.8, 0.7], [0.8, 1, 0.35]].forEach(([a, b, w], i) => pecas.push({ nome: `${n}_${i}`, grupo: 'garra_dir', de: [o[0] + a * comp, o[1] - larg * w / 2, o[2] - 0.6], ate: [o[0] + b * comp, o[1] + larg * w / 2, o[2] + 0.6],
      cor: INDIGO, rot: [0, ry, rz], origem: o, faces: { up: { cor: INDIGO_CLARO }, down: { cor: INDIGO_ESC } } }));
  };
  lam('garra_dir_a', 24, 40, 6.4, 2.8); lam('garra_dir_b', -14, 46, 5.6, 2.4);
  pecas.push({ nome: 'garra_dir_base', grupo: 'garra_dir', de: [5.0, 1.4, -11.2], ate: [7.2, 3.8, -9.2], cor: INDIGO_ESC });
  // Pés ovais índigo.
  pecas.push({ nome: 'pe_dir', grupo: 'pe_dir', de: [2.6, 0, -11.4], ate: [6.6, 1.9, -6.4], cor: INDIGO });
  pecas.push({ nome: 'pe_dir_ponta', grupo: 'pe_dir', de: [3.1, 0, -12.4], ate: [6.1, 1.5, -11.4], cor: INDIGO });
  pecas.push({ nome: 'pe_dir_tras', grupo: 'pe_dir', de: [2.4, 0, 3.4], ate: [6.0, 1.6, 7.0], cor: INDIGO });
  for (const c of pecas) {
    cubo(m, c);
    const g = c.grupo.replace('_dir', '_esq');
    cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), g));
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'casca', pernas: [['pe_dir', 1], ['pe_esq', -1]], bracos: [['garra_dir', 1], ['garra_esq', -1]], andar: 'pernas', passo: 16,
  });
  // Desmaio próprio: tombar de lado deixaria a cúpula em pé na borda. Em vez disso o bichinho se recolhe
  // na casca (corpo, garras e pés encolhem para dentro) e a casca assenta no chão, levemente inclinada.
  const dm = m.animacoes.find(a => a.nome === 'faint');
  const encolhe = (g) => P.esc(g, [[0, 1, 1, 1], [0.6, 0.25, 0.25, 0.25], [1.2, 0.25, 0.25, 0.25]]);
  dm.canais = [
    P.rot('raiz', [[0, 0, 0, 0], [0.25, 0, 0, -6], [0.8, 0, 0, 7], [1.2, 0, 0, 6]]),
    P.pos('casca', [[0, 0, 0, 0], [0.5, 0, 0, 0], [0.9, 0, -4.0, 0], [1.2, 0, -3.8, 0]]),
    P.esc('barriga', [[0, 1, 1, 1], [0.7, 0.55, 0.45, 0.55], [1.2, 0.55, 0.45, 0.55]]),
    P.pos('barriga', [[0, 0, 0, 0], [0.7, 0, -1.6, 3.2], [1.2, 0, -1.6, 3.2]]),
    encolhe('garra_dir'), encolhe('garra_esq'), encolhe('pe_dir'), encolhe('pe_esq'),
  ];
  return m;
}
module.exports = { montar };
