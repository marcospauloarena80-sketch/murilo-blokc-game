'use strict';
// Iron Bundle (#991) — paradoxo futuro do Delibird, robô: corpo em ovo vermelho brilhante, máscara branca
// com crista de espinhos brancos no alto, dois "óculos" redondos pretos com pontos azuis de LED, bico
// amarelo, babador branco em zigue-zague no peito, ponto azul na barriga; asinhas vermelhas com
// propulsores pretos de anel azul; pés amarelos achatados; atrás, à esquerda, o saco azul translúcido
// salpicado de branco com uma janela branca (ventilador de gelo). Referência: arte oficial #991 (só olhada).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente } = P;

const VERMELHO = '#d42c2a';
const VERMELHO_ESC = '#a01c1e';
const VERMELHO_CLARO = '#ee5a4e';
const BRANCO = '#f4f4f6';
const CINZA = '#c8ccd4';
const PRETO = '#1c1c22';
const AZUL_LED = '#4ab8ff';
const AMARELO = '#f2c432';
const AMARELO_ESC = '#c8961c';
const AZUL_SACO = '#4aa0e6';
const AZUL_SACO_CLARO = '#7cc0f4';

function montar() {
  const m = P.criar('iron_bundle', { semente: 991 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 2, 0], 'raiz');
  grupo(m, 'cabeca', [0, 14, 0], 'corpo');
  grupo(m, 'asa_dir', [6, 10, 0], 'corpo');
  grupo(m, 'asa_esq', [-6, 10, 0], 'corpo');
  grupo(m, 'perna_dir', [2.6, 2, 0], 'corpo');
  grupo(m, 'perna_esq', [-2.6, 2, 0], 'corpo');
  grupo(m, 'cauda', [-3, 8, 5], 'corpo');

  // Corpo em ovo: babador branco em zigue-zague e ponto azul na barriga, pintados na superfície.
  const C = [0, 10.4, 0];
  const bib = (x, y, z) => {
    if (z > -2) return null;
    if (Math.hypot(x - 2.2, y - 6.4) < 1.0) return AZUL_LED;
    // babador: de y 8,5 a 12, borda inferior em dentes
    const dente = 9.4 - 1.6 * Math.abs(((x + 12) % 3) - 1.5) / 1.5;
    if (y > dente && y < 12.6 && Math.abs(x) < 4.6 - Math.max(0, 9.8 - y) * 0.4) return BRANCO;
    return null;
  };
  const corpo = elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: C, raios: [6.4, 9.0, 6.0], chao: 2.2, passo: 0.8, cor: VERMELHO_ESC, cor_topo: VERMELHO_CLARO, escala: 3, mundo: bib });
  // reflexo claro no ombro
  cubo(m, { nome: 'brilho', grupo: 'corpo', de: [-4.6, 12.2, -5.4], ate: [-3.4, 13.4, -4.6], cor: '#ffb0a0' });

  // Máscara branca (placa larga) com os óculos e o bico.
  const zf = frente(corpo, 0, 15.2);
  cubo(m, { nome: 'mascara', grupo: 'cabeca', de: [-5.4, 12.6, zf - 0.6], ate: [5.4, 17.8, zf + 3.0], cor: BRANCO, escala: 4, faces: { north: { pintar: (p) => {
    p.preencher(BRANCO);
    for (const fx of [0.27, 0.73]) {
      const cx = p.w * fx, cy = p.h * 0.48;
      P.elipse(p, cx, cy, p.w * 0.2, p.h * 0.42, CINZA);
      P.elipse(p, cx, cy, p.w * 0.17, p.h * 0.36, PRETO);
      for (let k = -2; k <= 2; k++) for (let j = -2; j <= 2; j++) if (k * k + j * j <= 5 && (k + j) % 2 === 0) p.px(Math.round(cx + k * 1.4), Math.round(cy + j * 1.4), AZUL_LED);
    }
    p.ret(Math.round(p.w * 0.47), 0, Math.round(p.w * 0.06), p.h, CINZA);
  } } } });
  cubo(m, { nome: 'mascara_fundo', grupo: 'cabeca', de: [-5.0, 12.6, zf + 3.0], ate: [5.0, 18.6, 2.4], cor: BRANCO });
  // bico amarelo com a ponta para baixo e um dentinho
  cubo(m, { nome: 'bico', grupo: 'cabeca', de: [-1.4, 11.8, zf - 2.4], ate: [1.4, 14.0, zf - 0.4], cor: AMARELO, faces: { down: { pintar: (p) => p.preencher(AMARELO_ESC) } } });
  cubo(m, { nome: 'bico_dente', grupo: 'cabeca', de: [-0.5, 11.0, zf - 1.4], ate: [0.5, 11.8, zf - 0.6], cor: BRANCO });

  // Crista de espinhos brancos (leque) no alto da cabeça.
  [[-40, 9.6, -1.2], [-18, 6.0, 0], [4, 5.0, 0.6], [24, 7.0, -0.6], [46, 10.4, 0.2], [64, 6.4, 0.8], [-62, 6.2, 0.8]].forEach(([ang, h, dz], i) => {
    [[3.0, 0, 0.45], [1.9, 0.45, 0.8], [0.8, 0.8, 1]].forEach(([w, a, b], k) => cubo(m, { nome: `crista_${i}_${k}`, grupo: 'cabeca', de: [-w / 2, 17.0 + h * a, dz - w * 0.35], ate: [w / 2, 17.0 + h * b, dz + w * 0.35],
      cor: BRANCO, rot: [0, 0, ang], origem: [0, 17.0, dz] }));
  });

  // Asinhas vermelhas com propulsor preto de anel azul atrás.
  const asa = { nome: 'asa_dir', grupo: 'asa_dir', de: [5.4, 5.4, -2.2], ate: [7.4, 11.4, 2.4], cor: VERMELHO, rot: [0, 0, 12], origem: [6, 10, 0] };
  const prop = { nome: 'propulsor_dir', grupo: 'asa_dir', de: [5.8, 6.4, 2.4], ate: [8.2, 9.6, 4.6], cor: PRETO, rot: [0, 0, 12], origem: [6, 10, 0],
    faces: { south: { pintar: (p) => { p.moldura(AZUL_LED); } }, east: { pintar: (p) => p.ret(0, Math.floor(p.h / 2), p.w, 1, AZUL_LED) } } };
  for (const c of [asa, prop]) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'asa_esq')); }

  // Pés amarelos achatados apontando para a frente/fora.
  const pe = { nome: 'pe_dir', grupo: 'perna_dir', de: [1.2, 0, -5.0], ate: [4.6, 1.2, 1.0], cor: AMARELO, rot: [0, -14, 0], origem: [2.6, 0, 0],
    faces: { up: { pintar: (p) => p.ret(Math.floor(p.w / 2), 0, 1, Math.round(p.h * 0.6), AMARELO_ESC) } } };
  const perna = { nome: 'perna_dir_c', grupo: 'perna_dir', de: [1.8, 1.0, -1.2], ate: [3.6, 2.6, 0.8], cor: PRETO };
  for (const c of [pe, perna]) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'perna_esq')); }

  // Saco azul (translúcido, com pontos brancos) atrás, à esquerda, e a janela branca do ventilador.
  const pontos = (x, y, z) => ((Math.round(x * 1.3) * 7 + Math.round(y * 1.3) * 13 + Math.round(z * 1.3) * 5) % 11 === 0 ? '#e8f4ff' : null);
  elipsoide(m, { nome: 'saco', grupo: 'cauda', centro: [-8.6, 7.2, 6.8], raios: [5.2, 5.6, 5.0], passo: 0.8, cor: AZUL_SACO, cor_topo: AZUL_SACO_CLARO, escala: 2, mundo: pontos });
  cubo(m, { nome: 'saco_janela', grupo: 'cauda', de: [-14.0, 5.0, 4.8], ate: [-13.0, 9.4, 9.0], cor: BRANCO, escala: 4, faces: { west: { pintar: (p) => {
    p.moldura(AZUL_SACO_CLARO); for (let k = 0; k < 4; k++) P.linha(p, p.w / 2, p.h / 2, p.w / 2 + Math.cos(k * 1.57) * p.w * 0.4, p.h / 2 + Math.sin(k * 1.57) * p.h * 0.4, CINZA);
  } } } });
  // alça vermelha ligando o saco às costas
  cubo(m, { nome: 'saco_alca', grupo: 'cauda', de: [-5.6, 9.6, 3.4], ate: [-2.4, 11.4, 6.6], cor: VERMELHO_ESC, rot: [0, 30, -20], origem: [-4, 10.5, 5] });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', asas: [['asa_dir', 1], ['asa_esq', -1]],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], andar: 'pernas', passo: 22,
  });
  return m;
}
module.exports = { montar };
