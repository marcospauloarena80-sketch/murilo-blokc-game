'use strict';
// Blipbug (#824) — larvinha de cabeção: cabeça grande índigo com a faixa de baixo creme, dois olhos
// enormes de vidro (ovais inclinados, topo para dentro; branco no alto à esquerda de quem olha, cinza
// amarronzado embaixo, contorno escuro), antena em V no alto (uma lâmina quase em pé, outra aberta),
// dois espinhos em cada lado da cabeça, mandíbulas amarelas em gravata-borboleta no pescoço índigo;
// corpinho de lagarta deitado para trás: babador branco, segmento amarelo com pezinhos creme e cauda
// índigo com barbatana bifurcada. Referências: arte oficial #824 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente } = P;

const INDIGO = '#55579a';
const INDIGO_ESC = '#3e407c';
const INDIGO_CLARO = '#6e70b4';
const CREME = '#f1e6a6';
const CREME_ESC = '#d9cb86';
const BRANCO = '#f2f0ea';
const AMARELO = '#efb64a';
const AMARELO_ESC = '#d4922c';
const VIDRO = '#f4f5f8';
const VIDRO_CINZA = '#a99c93';
const CONTORNO = '#23233a';
const ARO = '#c8c8d2';

// Olho-bulbo em fatias: cada fatia é um cubo cuja face da frente pinta a parte correspondente do olho.
// cor(u, v): u = −1..1 da esquerda para a direita de quem olha, v = −1..1 de cima para baixo.
function bulbo(m, o) {
  const { nome, grupo: g, cx, cy, rx, ry, cab, n, inclina, salto, cor } = o;
  const h = 2 * ry / n, esc = 4;
  for (let i = 0; i < n; i++) {
    const a = cy - ry + i * h, b = a + h, ym = (a + b) / 2;
    const t = (ym - cy) / ry, f = Math.sqrt(Math.max(0.05, 1 - t * t));
    const xc = cx + inclina * (ym - cy), w = rx * f;
    // três colunas por fatia, cada uma encostada na curva da cabeça (o olho acompanha o volume)
    const nc = 3;
    for (let c = 0; c < nc; c++) {
    const x0 = xc - w + c * 2 * w / nc, x1 = x0 + 2 * w / nc;
    let zf = Infinity;
    for (let k = 0; k <= 4; k++) zf = Math.min(zf, frente(cab, x0 + k * (x1 - x0) / 4, ym));
    zf -= salto * (0.35 + 0.65 * f);
    cubo(m, { nome: `${nome}_${i}_${c}`, grupo: g, de: [x0, a, zf], ate: [x1, b, zf + 3.2], cor: ARO, semBorda: true, ruido: 0, escala: esc,
      faces: { north: { pintar: (p) => {
        for (let ty = 0; ty < p.h; ty++) for (let tx = 0; tx < p.w; tx++) {
          const wx = x1 - (tx + 0.5) / esc, wy = b - (ty + 0.5) / esc;
          const dx = wx - (cx + inclina * (wy - cy));
          p.px(tx, ty, cor(-dx / rx, -(wy - cy) / ry));
        }
      } } } });
    }
  }
}

function lamina(m, nome, g, base, rotz, comp, larg, cor, rotx = 0) {
  const perfil = [[0, 0.18, 0.55], [0.18, 0.5, 0.9], [0.5, 0.78, 0.75], [0.78, 0.92, 0.45], [0.92, 1, 0.2]];
  perfil.forEach(([a, b, w], i) => cubo(m, { nome: `${nome}_${i}`, grupo: g, de: [base[0] - larg * w / 2, base[1] + a * comp, base[2] - 0.5], ate: [base[0] + larg * w / 2, base[1] + b * comp, base[2] + 0.5],
    cor: i === 1 ? INDIGO_CLARO : cor, rot: [rotx, 0, rotz], origem: base }));
}

function montar() {
  const m = P.criar('blipbug', { semente: 824 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 0, 0], 'raiz');
  grupo(m, 'cabeca', [0, 7, 0], 'corpo');
  grupo(m, 'antena', [0, 22.6, 0.6], 'cabeca');
  grupo(m, 'cauda', [0, 4, 11], 'corpo');

  // Cabeça: índigo em cima, faixa creme embaixo (mesmo elipsoide cortado em dois).
  const cc = [0, 15, 0], cr = [7.6, 8.0, 7.0];
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: cc, raios: cr, chao: 13.4, passo: 1.0, cor: INDIGO, cor_topo: INDIGO_CLARO });
  elipsoide(m, { nome: 'cab_creme', grupo: 'cabeca', centro: cc, raios: cr, teto: 13.4, passo: 1.0, cor: CREME_ESC, cor_topo: CREME });

  // Olhos de vidro: branco no alto/esquerda de quem olha, cinza embaixo/direita, borda escura, brilho.
  const corOlho = (u, v) => {
    const r2 = u * u + v * v;
    if (r2 > 0.9) return P.mult(ARO, 0.8);
    if (r2 > 0.8) return ARO;
    if (r2 > 0.72) return CONTORNO;
    if (u < 0.72 - (v + 0.85) * 0.62) return (u < -0.55 && v < 0.1 && v > -0.6) ? '#ffffff' : VIDRO;
    return r2 > 0.62 && u > 0.2 ? '#8f8279' : VIDRO_CINZA;
  };
  for (const s of [1, -1]) bulbo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', cx: 3.5 * s, cy: 13.0, rx: 3.5, ry: 5.1, cab, n: 8, inclina: -0.22 * s, salto: 1.1, cor: corOlho });

  // Antena em V: lâmina quase em pé (para +X) e outra aberta (para −X), saindo de um toco.
  cubo(m, { nome: 'antena_toco', grupo: 'antena', de: [-0.7, 22.4, 0], ate: [0.7, 24.2, 1.2], cor: INDIGO_ESC });
  lamina(m, 'antena_a', 'antena', [0.2, 23.6, 0.6], -12, 9.5, 3.2, INDIGO, -12);
  lamina(m, 'antena_b', 'antena', [-0.2, 23.6, 0.6], 50, 8.5, 3.0, INDIGO, -8);

  // Espinhos laterais: dois de cada lado da cabeça.
  const espinhos = [];
  const esp = (n, y, rz, comp) => {
    const base = [6.4, y, 0.6];
    const perfil = [[0, 0.5, 1.4], [0.5, 0.85, 0.9], [0.85, 1, 0.45]];
    perfil.forEach(([a, b, w], i) => espinhos.push({ nome: `${n}_${i}`, grupo: 'cabeca', de: [base[0] - w / 2, base[1] + a * comp, 0.1], ate: [base[0] + w / 2, base[1] + b * comp, 1.1], cor: INDIGO, rot: [0, 0, rz], origem: base }));
  };
  esp('espinho_dir_a', 18.6, -58, 4.2); esp('espinho_dir_b', 17.0, -98, 3.8);
  for (const c of espinhos) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'))); }

  // Pescoço índigo e mandíbulas amarelas em gravata-borboleta.
  elipsoide(m, { nome: 'pescoco', grupo: 'corpo', centro: [0, 6.6, 0.4], raios: [3.6, 1.6, 3.2], camadas: 2, cor: INDIGO_ESC });
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-0.6, 7.6, frente(cab, 0, 8) - 0.2], ate: [0.6, 8.2, frente(cab, 0, 8) + 1], cor: CONTORNO, semBorda: true, ruido: 0 });
  const mand = [];
  const zm = -3.6;
  for (const [k, rz] of [[0, 24], [1, -24]]) {
    mand.push({ nome: `mand_dir_${k}`, grupo: 'cabeca', de: [0.5, 6.5 - 0.55, zm], ate: [4.4, 6.5 + 0.55, zm + 1.4], cor: AMARELO, rot: [0, 18, rz], origem: [0.5, 6.5, zm + 0.7],
      faces: { down: { cor: AMARELO_ESC }, south: { cor: AMARELO_ESC } } });
  }
  mand.push({ nome: 'mand_dir_meio', grupo: 'cabeca', de: [0.4, 5.6, zm + 0.1], ate: [2.2, 7.4, zm + 1.3], cor: AMARELO, rot: [0, 18, 0], origem: [0.5, 6.5, zm + 0.7] });
  for (const c of mand) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'))); }

  // Corpinho deitado para trás: babador branco, segmento amarelo, cauda índigo.
  elipsoide(m, { nome: 'babador', grupo: 'corpo', centro: [0, 3.0, 0.8], raios: [3.4, 3.0, 3.2], chao: 0.6, passo: 1.0, cor: '#d9d6cf', cor_topo: BRANCO });
  elipsoide(m, { nome: 'seg_amarelo', grupo: 'corpo', centro: [0, 2.9, 5.0], raios: [3.9, 2.9, 3.4], chao: 0.4, passo: 1.0, cor: AMARELO_ESC, cor_topo: AMARELO });
  elipsoide(m, { nome: 'seg_cauda', grupo: 'cauda', centro: [0, 3.0, 9.2], raios: [3.5, 2.9, 3.4], chao: 0.4, passo: 1.0, cor: INDIGO_ESC, cor_topo: INDIGO });
  // Barbatana bifurcada da cauda: uma ponta em pé, outra para trás.
  lamina(m, 'barbatana_a', 'cauda', [0, 5.0, 11.2], 0, 5.2, 1.9, INDIGO, -12);
  lamina(m, 'barbatana_b', 'cauda', [0, 4.4, 11.8], 0, 4.4, 1.7, INDIGO, -62);

  // Pezinhos creme: par da frente sob o babador, par de trás sob o segmento amarelo.
  const pes = [
    { nome: 'pe_dir_1', grupo: 'corpo', de: [1.0, 0, -2.6], ate: [3.0, 2.0, -0.6], cor: CREME },
    { nome: 'pe_dir_2', grupo: 'corpo', de: [1.6, 0, 4.0], ate: [3.8, 1.8, 6.2], cor: CREME },
  ];
  for (const c of pes) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'))); }

  // Desmaio: o cabeção tomba de lado; baixa o corpo até o flanco da cabeça encostar no chão.
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -1.4, 0, 0], [1.2, -1.4, 0, 0]])];
  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['antena'], andar: 'deslizar', extras: { faint: desmaio } });
  return m;
}
module.exports = { montar };
