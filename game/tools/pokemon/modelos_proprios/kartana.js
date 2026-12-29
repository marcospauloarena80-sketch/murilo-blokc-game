'use strict';
// Kartana (#798) — Ultracriatura de origami: tudo papel branco dobrado em facetas. Cabeça em losango com
// a metade de cima laranja, duas lâminas brancas em V no alto e uma estrelinha amarela no rosto; tronco
// em losango pequeno com uma faixa laranja amarrada na cintura; tiras de papel amarelo pregueadas saindo
// dos ombros em diagonal; braço direito = lâmina enorme em meia-lua curvando para cima; braço esquerdo =
// lâmina reta e comprida na horizontal; pernas = dois cones de papel dobrado (branco com o lado de
// dentro laranja) que afinam em ponta. Referência: arte oficial #798 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo } = P;
const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : o.cor;
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});
const ponta = (m, o) => {
  const n = o.n || 3, cv = o.curva || [0, 0, 0], pts = [];
  for (let i = 0; i <= n; i++) { const t = i / n; pts.push([0, 1, 2].map(e => o.a[e] + (o.b[e] - o.a[e]) * t + cv[e] * t * t).concat([o.r0 + (o.r1 - o.r0) * t])); }
  return tubo(m, { ...o, pts, esp: o.esp != null ? o.esp : 1 });
};

const BRANCO = '#ffffff';
const PAPEL = '#eeeee8';
const DOBRA = '#b9b9b2';
const LARANJA = '#ec5f2a';
const LARANJA_CLARO = '#f58a3a';
const AMARELO = '#f4c43a';
const AMARELO_ESC = '#dc9a22';
const CINZA = '#6e6e70';

// vinco diagonal numa face de papel
const vinco = (p) => { for (let i = 0; i < Math.max(p.w, p.h); i++) p.px(Math.round(i * p.w / Math.max(p.w, p.h)), Math.round(i * p.h / Math.max(p.w, p.h)), DOBRA); };
const losango = (m, nome, g, c, lado, esp, cor, faces) => cubo(m, { nome, grupo: g, de: [c[0] - lado / 2, c[1] - lado / 2, c[2] - esp / 2], ate: [c[0] + lado / 2, c[1] + lado / 2, c[2] + esp / 2], cor, rot: [0, 0, 45], origem: c, faces });

// Lâmina de papel: tira fina (espessura absoluta, não proporcional à largura), largura variando ao longo
// dos pontos [x, y, z, largura]; sem borda escura entre os pedaços para ler como uma folha só.
function lamina(m, nome, g, pts, espAbs, cor) {
  for (let i = 0; i < pts.length - 1; i++) {
    const w = (pts[i][3] + pts[i + 1][3]) / 2;
    F.tuboC(m, { nome: `${nome}_${i}`, grupo: g, pts: [pts[i], pts[i + 1]], esp: espAbs / Math.max(0.2, w), cor: typeof cor === 'function' ? cor(i) : cor, semBorda: true, sobra: 0.15 });
  }
}

// Desmaio assentado: avalia a pose final do 'faint' (rotações dos grupos; X e Y de animação invertidos como
// no Blockbench) e põe a raiz na altura em que o ponto mais baixo do modelo encosta no chão (nem enterra,
// nem fica apoiado no ar).
function assentarDesmaio(m) {
  const an = m.animacoes.find(a => a.nome === 'faint');
  const fim = (c) => c.chaves[c.chaves.length - 1].slice(1);
  const R = {}, T = {};
  for (const c of an.canais) {
    if (c.canal === 'rotation') R[c.grupo] = fim(c);
    else if (c.canal === 'position' && c.grupo !== 'raiz') T[c.grupo] = fim(c);
  }
  const G = {};
  for (const g of m.grupos) G[g.nome] = g;
  const gira = (p, r) => {
    const [rx, ry, rz] = r.map(g => g * Math.PI / 180);
    p = [p[0], p[1] * Math.cos(rx) - p[2] * Math.sin(rx), p[1] * Math.sin(rx) + p[2] * Math.cos(rx)];
    p = [p[0] * Math.cos(ry) + p[2] * Math.sin(ry), p[1], -p[0] * Math.sin(ry) + p[2] * Math.cos(ry)];
    return [p[0] * Math.cos(rz) - p[1] * Math.sin(rz), p[0] * Math.sin(rz) + p[1] * Math.cos(rz), p[2]];
  };
  let minY = Infinity;
  for (const c of m.cubos) {
    const o = c.origem || c.from;
    for (let i = 0; i < 8; i++) {
      let q = gira([(i & 1 ? c.to[0] : c.from[0]) - o[0], (i & 2 ? c.to[1] : c.from[1]) - o[1], (i & 4 ? c.to[2] : c.from[2]) - o[2]], c.rotacao || [0, 0, 0]).map((v, e) => v + o[e]);
      for (let g = G[c.grupo]; g; g = g.pai ? G[g.pai] : null) {
        const r = R[g.nome], t = T[g.nome], go = g.origem;
        if (r) q = gira(q.map((v, e) => v - go[e]), [-r[0], -r[1], r[2]]).map((v, e) => v + go[e]);
        if (t) q = [q[0] - t[0], q[1] + t[1], q[2] + t[2]];
      }
      minY = Math.min(minY, q[1]);
    }
  }
  const raiz = an.canais.find(c => c.canal === 'position' && c.grupo === 'raiz');
  const y0 = raiz ? raiz.chaves[0][2] : 0;
  an.canais = an.canais.filter(c => c !== raiz);
  an.canais.push(P.pos('raiz', [[0, 0, y0, 0], [0.8, 0, -minY, 0], [1.2, 0, -minY, 0]]));
  return -minY;
}

function montar() {
  const m = P.criar('kartana', { semente: 798 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 11, 0], 'raiz');
  grupo(m, 'cabeca', [0, 18.6, 0], 'corpo');
  grupo(m, 'braco_dir', [2.4, 15.6, 0], 'corpo');
  grupo(m, 'braco_esq', [-2.4, 15.6, 0], 'corpo');
  for (const s of [1, -1]) grupo(m, 'perna_' + (s > 0 ? 'dir' : 'esq'), [s * 1.6, 11, 0], 'corpo');

  // Tronco em losango e faixa laranja na cintura com laço.
  losango(m, 'tronco', 'corpo', [0, 15.2, 0], 4.6, 2.6, BRANCO, { north: { pintar: vinco }, south: { pintar: vinco } });
  cubo(m, { nome: 'faixa', grupo: 'corpo', de: [-2.6, 12.4, -1.7], ate: [2.6, 13.8, 1.7], cor: LARANJA });
  cubo(m, { nome: 'laco', grupo: 'corpo', de: [-0.9, 11.2, -2.1], ate: [0.9, 13.4, -1.4], cor: LARANJA_CLARO });
  // ponta da faixa caindo
  cubo(m, { nome: 'faixa_ponta', grupo: 'corpo', de: [-0.6, 9.6, -2.0], ate: [0.6, 11.4, -1.6], cor: LARANJA, rot: [0, 0, 12], origem: [0, 11.4, -1.8] });

  // Cabeça: losango branco (baixo) e laranja (alto), estrela amarela no rosto, lâminas em V.
  losango(m, 'cab_laranja', 'cabeca', [0, 22.0, 0.3], 4.6, 2.6, LARANJA, { north: { pintar: vinco } });
  losango(m, 'cab_branca', 'cabeca', [0, 20.2, -0.2], 3.8, 2.6, BRANCO, { north: { pintar: vinco } });
  losango(m, 'estrela', 'cabeca', [0, 20.8, -1.7], 1.5, 0.5, AMARELO);
  cubo(m, { nome: 'estrela_v', grupo: 'cabeca', de: [-0.3, 19.6, -1.9], ate: [0.3, 22.0, -1.6], cor: AMARELO });
  cubo(m, { nome: 'estrela_h', grupo: 'cabeca', de: [-1.2, 20.6, -1.9], ate: [1.2, 21.0, -1.6], cor: AMARELO });
  cubo(m, { nome: 'olhos', grupo: 'cabeca', de: [-0.9, 21.3, -2.0], ate: [0.9, 21.7, -1.8], cor: CINZA });
  for (const s of [1, -1]) ponta(m, { nome: 'chifre_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 0.9, 23.6, 0.2], b: [s * 3.6, 29.4, 0.2], r0: 1.7, r1: 0.35, n: 2, esp: 0.4, cor: BRANCO });

  // Tiras pregueadas amarelas saindo dos ombros (três por lado, como sanfona de papel).
  for (const s of [1, -1]) for (let k = 0; k < 3; k++) {
    ponta(m, { nome: `prega_${s > 0 ? 'dir' : 'esq'}_${k}`, grupo: 'corpo', a: [s * 2.2, 16.4 + k * 0.4, 0.6 + k * 0.5], b: [s * (11.5 - k * 1.2), 21.2 + k * 1.2, 1.0 + k * 0.5], r0: 1.2, r1: 1.0, n: 1, esp: 0.3,
      cor: k % 2 ? AMARELO_ESC : AMARELO });
    cubo(m, { nome: `prega_tri_${s > 0 ? 'dir' : 'esq'}_${k}`, grupo: 'corpo', de: [s * (3.4 + k * 1.6) - 0.6, 16.3 + k * 0.6, 0.2], ate: [s * (3.4 + k * 1.6) + 0.6, 17.5 + k * 0.6, 0.6], cor: LARANJA, rot: [0, 0, 45], origem: [s * (3.4 + k * 1.6), 16.9 + k * 0.6, 0.4] });
  }

  // Braço direito: lâmina fina em meia-lua subindo por cima da cabeça (branca por fora, vinco cinza por
  // dentro); braço esquerdo: lâmina reta, fina e comprida, que alarga e termina em ponta afiada.
  const N = 18;
  const lua = (dr, wf) => Array.from({ length: N + 1 }, (_, i) => {
    const t = i / N, a = (-80 + 160 * t) * Math.PI / 180, R = 9.8 + dr;
    const w = t < 0.35 ? 1.6 + 2.6 * t / 0.35 : 4.2 * Math.pow((1 - t) / 0.65, 0.8) + 0.15;
    return [2.2 + R * Math.cos(a), 25.6 + 10 * Math.sin(a), -0.8, w * wf];
  });
  lamina(m, 'lamina_lua', 'braco_dir', lua(0, 1), 0.45, BRANCO);
  lamina(m, 'lamina_lua_vinco', 'braco_dir', lua(-1.1, 0.45), 0.6, (i) => (i < N - 2 ? DOBRA : PAPEL));
  const reta = [[-2.4, 15.6, -0.6, 1.4], [-5, 15.5, -0.6, 1.8], [-8, 15.3, -0.6, 2.2], [-11, 15.1, -0.6, 2.6], [-14, 14.9, -0.6, 2.9], [-16.5, 14.7, -0.6, 2.8],
    [-18.3, 14.55, -0.6, 2.0], [-19.8, 14.4, -0.6, 1.2], [-21.0, 14.3, -0.6, 0.5], [-21.8, 14.25, -0.6, 0.12]];
  lamina(m, 'lamina_reta', 'braco_esq', reta, 0.4, BRANCO);
  lamina(m, 'lamina_reta_vinco', 'braco_esq', reta.slice(1, 7).map(p => [p[0], p[1] - p[3] * 0.25, p[2] - 0.05, p[3] * 0.3]), 0.5, DOBRA);

  // Pernas: triângulos de papel dobrado, largos no quadril e afinando até a ponta no chão (pernas em A).
  // Uma placa larga de frente + uma aleta de profundidade (pirâmide de papel em qualquer vista) e a
  // faceta laranja do lado de dentro na altura do joelho.
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq', g = 'perna_' + l;
    const a = [s * 2.2, 11.6, 0], b = [s * 5.6, 0.05, -0.2];
    // placa da frente em duas facetas (metade de fora sombreada, como papel dobrado ao meio) com contorno
    F.pontaC(m, { nome: `perna_${l}`, grupo: g, a, b, r0: 5.4, r1: 0.15, n: 8, esp: 0.14, cor: BRANCO,
      pintar: (p) => { const h = Math.round(p.w / 2); p.ret(s > 0 ? h : 0, 0, p.w - h, p.h, '#c9c9c3'); p.linhaV(0, 0, p.h - 1, CINZA); p.linhaV(p.w - 1, 0, p.h - 1, CINZA); } });
    F.pontaC(m, { nome: `perna_aleta_${l}`, grupo: g, a: [a[0], a[1], a[2] + 0.2], b, r0: 1.1, r1: 0.1, n: 8, esp: 3.4, cor: PAPEL });
    // faceta laranja do joelho (lado de dentro, à frente da placa)
    F.pontaC(m, { nome: `perna_faceta_${l}`, grupo: g, a: [s * 2.4, 8.6, -0.75], b: [s * 3.6, 3.6, -0.7], r0: 1.6, r1: 0.15, n: 3, esp: 0.18, cor: LARANJA });
  }

  // Desmaio: a lâmina reta (lado que vai ao chão) gira para cima, colada à cabeça; a raiz fica na altura
  // exata em que o corpo encosta no chão.
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 16, extras: { faint: [P.rot('braco_esq', [[0, 0, 0, 0], [0.8, 0, 0, -84], [1.2, 0, 0, -84]])] },
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
  });
  assentarDesmaio(m);
  return m;
}
module.exports = { montar };
