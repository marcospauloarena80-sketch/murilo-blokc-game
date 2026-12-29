'use strict';
// Brute Bonnet (#986) — paradoxo antigo de Amoonguss: chapéu de cogumelo enorme e achatado, vermelho
// com um gomo cinza-claro, divisões e aba marrom-escuras, disco claro com anel marrom no topo e espinhos
// cônicos (vermelhos no vermelho, cinza no cinza); por baixo da aba pende uma franja verde de pontas
// irregulares que esconde em parte o rosto roxo de bico amarelo; tronco-caule branco-acinzentado com
// faixa marrom, pés marrons curtos, braço em disco tipo Poké Ball (vermelho em cima, claro embaixo, faixa
// marrom e botão) à frente do lado esquerdo e cauda marrom fina e pontuda atrás.
// Referência: arte oficial #986 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { tuboR } = require('./lib/lote_a1');
const { cubo, grupo, elipsoide } = P;

const VERMELHO = '#d8302c';
const VERMELHO_ESC = '#a41e1e';
const CINZA = '#dde2da';
const CINZA_ESC = '#b4bab0';
const MARROM = '#6a3624';
const MARROM_CL = '#8a4e32';
const VERDE = '#4ea03c';
const VERDE_CL = '#86cc62';
const VERDE_ESC = '#2e6a2a';
const ROXO = '#8a58a4';
const AMARELO = '#f2cc3a';
const PRETO = '#1e1620';

function montar() {
  const m = P.criar('brute_bonnet', { semente: 986 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 3, 0], 'raiz');
  grupo(m, 'cabeca', [0, 14, 0], 'corpo');
  grupo(m, 'braco_esq', [-5.0, 9.0, -1.5], 'corpo');
  grupo(m, 'braco_dir', [5.0, 9.0, -1.5], 'corpo');
  grupo(m, 'perna_dir', [3.0, 3, 0], 'corpo');
  grupo(m, 'perna_esq', [-3.0, 3, 0], 'corpo');
  grupo(m, 'cauda', [2.4, 5, 3.6], 'corpo');

  // Tronco-caule claro com faixa marrom embaixo.
  const tronco = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 9.0, 0.2], raios: [6.2, 6.8, 5.4], chao: 2.6, passo: 1.0, cor: CINZA_ESC, cor_topo: CINZA });
  F.pintarCubos(m, tronco.cubos, (x, y) => (y < 4.3 && y > 3.3 ? MARROM : null));

  // Rosto roxo sob a aba, com olhinhos e bico amarelo.
  const rosto = elipsoide(m, { nome: 'rosto', grupo: 'cabeca', centro: [0, 13.4, -2.0], raios: [3.6, 2.6, 3.0], passo: 0.8, cor: ROXO });
  const zr = P.frente(rosto, 0, 13.4);
  cubo(m, { nome: 'bico', grupo: 'cabeca', de: [-1.4, 11.6, zr - 1.4], ate: [1.4, 13.2, zr + 0.6], cor: AMARELO, rot: [0, 45, 0], origem: [0, 12.4, zr - 0.4] });
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [s * 1.9 - 0.6, 13.8, zr - 0.25], ate: [s * 1.9 + 0.6, 14.8, zr + 0.6], cor: PRETO });

  // Chapéu: domo achatado (vermelho, um gomo cinza, divisões e aba marrons, disco claro no topo).
  const ang0 = 18, ang1 = 118; // gomo cinza no lado direito-frente da criatura
  const chapeuCor = (x, y, z) => {
    const r = Math.hypot(x, z), a = P.angulo(x, z);
    if (y < 16.1) return MARROM;
    if (r < 2.6) return CINZA;
    if (r < 3.5) return MARROM;
    if (Math.abs(a - ang0) < 4 || Math.abs(a - ang1) < 4) return MARROM;
    if (a > ang0 && a < ang1) return CINZA;
    return null;
  };
  const chapeu = elipsoide(m, { nome: 'chapeu', grupo: 'cabeca', centro: [0, 15.4, 0.2], raios: [11.6, 6.8, 10.8], chao: 15.0, passo: 0.9, cor: VERMELHO_ESC, cor_topo: VERMELHO,
    faces: { down: { cor: MARROM } } });
  F.pintarCubos(m, chapeu.cubos, chapeuCor);
  // Espinhos cônicos no chapéu.
  [[40, 0.62], [80, 0.55], [-30, 0.6], [-95, 0.6], [-150, 0.55], [160, 0.6], [-60, 0.28]].forEach(([a, f], k) => {
    const r = a * Math.PI / 180, x = Math.sin(r) * 11.6 * f, z = -Math.cos(r) * 10.8 * f + 0.2;
    const t = 1 - f * f, y = 15.4 + 6.8 * Math.sqrt(t) - 0.6;
    const cinza = a > ang0 && a < ang1;
    F.ponta(m, { nome: 'espinho_' + k, grupo: 'cabeca', a: [x, y, z], b: [x * 1.12, y + 3.6, z * 1.12], r0: 3.2, r1: 0.5, n: 3, esp: 1, cor: cinza ? CINZA_ESC : VERMELHO });
  });

  // Franja verde pendurada sob a aba (pontas irregulares), mais curta na frente para mostrar o rosto.
  for (let k = 0; k < 28; k++) {
    const a = k * (360 / 28) - 180, rr = a * Math.PI / 180;
    const frente = Math.abs(a) < 22;
    const x = Math.sin(rr) * 10.4, z = -Math.cos(rr) * 9.6 + 0.2;
    const comp = frente ? 1.8 : 4.2 + ((k * 7) % 5) * 0.9;
    const giro = { rot: [0, -a, 0], origem: [x, 15.4, z] };
    cubo(m, { nome: 'franja_' + k, grupo: 'cabeca', de: [x - 1.35, 15.4 - comp * 0.55, z - 0.35], ate: [x + 1.35, 15.5, z + 0.35], cor: k % 2 ? VERDE : VERDE_CL, ...giro,
      faces: { north: { pintar: (p) => p.ret(0, 0, p.w, 2, VERDE_ESC) }, south: { pintar: (p) => p.ret(0, 0, p.w, 2, VERDE_ESC) } } });
    cubo(m, { nome: 'franja_ponta_' + k, grupo: 'cabeca', de: [x - 0.6, 15.4 - comp, z - 0.3], ate: [x + 0.6, 15.4 - comp * 0.55 + 0.1, z + 0.3], cor: k % 2 ? VERDE_CL : VERDE, ...giro });
  }

  // Braço esquerdo: disco tipo Poké Ball virado para a frente; braço direito menor, quase escondido.
  const bola = (x, y, z, cy) => (Math.abs(y - cy) < 0.45 ? MARROM : y > cy ? VERMELHO : CINZA);
  for (const s of [-1, 1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', n = s > 0 ? 'dir' : 'esq', R = s > 0 ? 2.4 : 3.6, cx = s * (s > 0 ? 5.6 : 6.4), cy = s > 0 ? 8.6 : 7.4, cz = s > 0 ? -2.8 : -4.6;
    F.tubo(m, { nome: 'braco_' + n, grupo: g, esp: 1, pts: [[s * 4.0, 9.0, -1.0, 1.8], [cx, cy + 0.6, cz + 1.2, 1.6]], cor: MARROM_CL });
    // Disco em faixas horizontais (cordas do círculo), virado para a frente.
    const nf = Math.round(R * 2 / 0.6), hf = 2 * R / nf;
    for (let i = 0; i < nf; i++) {
      const y0 = cy - R + i * hf, yc = y0 + hf / 2, meia = Math.sqrt(Math.max(0.05, R * R - (yc - cy) ** 2));
      cubo(m, { nome: `disco_${n}_${i}`, grupo: g, de: [cx - meia, y0, cz - R * 0.32], ate: [cx + meia, y0 + hf + 0.02, cz + R * 0.32], cor: bola(0, yc, 0, cy), ruido: 0.01, semBorda: true });
    }
    cubo(m, { nome: 'botao_' + n, grupo: g, de: [cx - R * 0.36, cy - R * 0.36, cz - R * 0.38 - 0.5], ate: [cx + R * 0.36, cy + R * 0.36, cz - R * 0.2], cor: CINZA, escala: 6, semBorda: true,
      faces: { north: { pintar: (p) => { p.preencher(MARROM); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.36, p.h * 0.36, '#f4f6f0'); } } } });
  }

  // Pés marrons curtos.
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'pe_dir' : 'pe_esq', grupo: s > 0 ? 'perna_dir' : 'perna_esq', de: [s * 3.0 - 2.0, 0, -2.4], ate: [s * 3.0 + 2.0, 3.4, 1.8], cor: MARROM, faces: { up: { cor: MARROM_CL } } });
  // Cauda marrom fina e pontuda.
  tuboR(m, { nome: 'cauda', grupo: 'cauda', sobra: 0.4, pts: [[2.4, 5.0, 3.6, 2.2], [4.0, 4.2, 5.4, 1.8], [5.8, 3.6, 6.8, 1.4], [7.6, 3.2, 7.8, 1.0], [9.4, 3.2, 8.4, 0.4]], cor: MARROM });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'pernas', passo: 18,
  });
  return m;
}
module.exports = { montar };
