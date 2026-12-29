'use strict';
// Great Tusk (#984) — paradoxo antigo de Donphan: quadrúpede atarracado de barriga azul-acinzentada
// coberto por uma carapaça roxo-escura com fileiras de espinhos rosa-avermelhados; na frente, a tromba
// blindada enrolada em roda (gomos roxos com espinhos rosa), rosto claro sob a aba da carapaça com boca
// em zigue-zague e olho amarelo; duas presas creme enormes que sobem curvando para trás; patas curtas
// com tufos de pelo rosa e unhas creme; cauda pontuda com espinhos; manchinhas vermelhas no flanco.
// Referência: arte oficial #984 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const AZUL = '#9eaecb';
const AZUL_CL = '#b8c6de';
const AZUL_ESC = '#6c7a98';
const ROXO = '#3c2e5c';
const ROXO_CL = '#5a4a86';
const ROXO_ESC = '#261c3e';
const ROSA = '#e43a6c';
const ROSA_CL = '#f27aa0';
const CREME = '#efe4c8';
const CREME_ESC = '#c8b896';
const VERMELHO = '#c8203a';
const AMARELO = '#f2d23a';
const PRETO = '#1a1626';

function montar() {
  const m = P.criar('great_tusk', { semente: 984 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 5, 0], 'raiz');
  grupo(m, 'cabeca', [0, 10, -10], 'corpo');
  grupo(m, 'perna_dir', [6, 5, -5], 'corpo');
  grupo(m, 'perna_esq', [-6, 5, -5], 'corpo');
  grupo(m, 'pata_tras_dir', [6, 5, 9], 'corpo');
  grupo(m, 'pata_tras_esq', [-6, 5, 9], 'corpo');
  grupo(m, 'cauda', [0, 9, 13], 'corpo');

  // Barriga/corpo claro e carapaça roxa por cima (cortada embaixo).
  const corpo = elipsoide(m, { nome: 'barriga', grupo: 'corpo', centro: [0, 9.6, 2.0], raios: [8.6, 6.8, 10.8], chao: 3.2, passo: 1.1, cor: AZUL_ESC, cor_topo: AZUL_CL });
  const cara = { centro: [0, 13.0, 2.0], raios: [9.8, 7.4, 12.6] };
  const casco = elipsoide(m, { nome: 'casco', grupo: 'corpo', centro: cara.centro, raios: cara.raios, chao: 11.2, passo: 1.0, cor: ROXO_ESC, cor_topo: ROXO_CL });
  // Gomos da carapaça: faixas escuras transversais.
  F.pintarCubos(m, casco.cubos, (x, y, z, f) => (f !== 'down' && Math.abs(((z + 40) % 5) - 2.5) < 0.35 ? ROXO_ESC : (f === 'up' && Math.abs(Math.abs(x) - 4.4) < 0.3 ? ROXO : null)));
  // Manchinhas vermelhas no flanco.
  for (const s of [1, -1]) {
    const xs = P.lado(corpo, 8.6, 2) * s;
    [[8.2, 0.2], [9.6, 1.6], [7.8, 2.4], [9.2, -1.2]].forEach(([y, z], k) => cubo(m, { nome: `mancha_${s > 0 ? 'dir' : 'esq'}_${k}`, grupo: 'corpo',
      de: [s > 0 ? xs - 0.4 : xs - 0.3, y, z], ate: [s > 0 ? xs + 0.3 : xs + 0.4, y + 1.2, z + 1.2], cor: VERMELHO, rot: [45, 0, 0], origem: [xs, y + 0.6, z + 0.6] }));
  }

  // Espinhos rosa em fileiras sobre a carapaça (normal à superfície).
  const [cx, cy, cz] = cara.centro, [rx, ry, rz] = cara.raios;
  let k = 0;
  for (const xr of [0, 0.42, -0.42, 0.75, -0.75]) for (let zz = -9; zz <= 12; zz += 3.6) {
    const x = xr * rx, t = 1 - (x / rx) ** 2 - ((zz - cz) / rz) ** 2;
    if (t < 0.12 || (xr !== 0 && Math.abs(xr) < 0.6 && (zz * 10) % 2)) continue;
    const y = cy + ry * Math.sqrt(t) - 0.6;
    const nx = x / rx ** 2, ny = (y - cy) / ry ** 2, nz = (zz - cz) / rz ** 2, nl = Math.hypot(nx, ny, nz);
    const L = xr === 0 ? 3.6 : 2.6;
    F.ponta(m, { nome: 'espinho_' + k++, grupo: 'corpo', a: [x, y, zz], b: [x + nx / nl * L + 0, y + ny / nl * L, zz + nz / nl * L + 1.0], r0: xr === 0 ? 2.2 : 1.8, r1: 0.4, n: 2, esp: 0.6, cor: (i) => (i ? ROSA_CL : ROSA) });
  }
  // Aba da carapaça sobre a cara.
  cubo(m, { nome: 'aba', grupo: 'cabeca', de: [-7.0, 12.0, -14.0], ate: [7.0, 14.4, -8.0], cor: ROXO, rot: [-12, 0, 0], origem: [0, 13, -9] });

  // Rosto claro sob a aba: olho amarelo e boca em zigue-zague.
  const face = elipsoide(m, { nome: 'rosto', grupo: 'cabeca', centro: [0, 9.6, -8.8], raios: [6.2, 4.4, 4.2], passo: 1.0, cor: AZUL, cor_topo: AZUL_CL });
  const zf = P.frente(face, 0, 9.4);
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-4.6, 7.2, zf - 0.3], ate: [4.6, 9.8, zf + 0.8], cor: AZUL, escala: 4, semBorda: true,
    faces: { north: { pintar: (p) => { for (let x = 0; x < p.w; x++) { const y = Math.round(p.h / 2 + (Math.abs((x % 6) - 3) - 1.5) * 1.2); p.ret(x, y - 1, 1, 3, PRETO); p.px(x, y, '#ffffff'); } } } } });
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: s > 0 ? [3.0, 10.6, zf + 0.2] : [-5.6, 10.6, zf + 0.2], ate: s > 0 ? [5.6, 12.0, zf + 1.2] : [-3.0, 12.0, zf + 1.2], cor: PRETO, escala: 6, semBorda: true,
    faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.42, p.h * 0.36, AMARELO); p.ret(Math.round(p.w / 2) - 1, 1, 2, p.h - 2, PRETO); } } } });

  // Tromba blindada enrolada em roda na frente (anel de gomos roxos no plano YZ) com espinhos rosa.
  const RC = [0, 8.6, -15.4], R = 5.6, N = 12;
  const anel = [];
  for (let i = 0; i <= N; i++) { const a = (i / N) * Math.PI * 2 - Math.PI / 2; anel.push([0, RC[1] + Math.sin(a) * R, RC[2] + Math.cos(a) * R, 5.4]); }
  F.tubo(m, { nome: 'tromba', grupo: 'cabeca', esp: 0.78, pts: anel, cor: (i) => (i % 2 ? ROXO : ROXO_CL),
    faces: { north: { pintar: (p) => p.ret(0, 0, p.w, 1, ROXO_ESC) } } });
  cubo(m, { nome: 'tromba_miolo', grupo: 'cabeca', de: [-2.2, RC[1] - 3.4, RC[2] - 3.4], ate: [2.2, RC[1] + 3.4, RC[2] + 3.4], cor: ROXO_ESC });
  F.tubo(m, { nome: 'tromba_raiz', grupo: 'cabeca', esp: 1, pts: [[0, 8.6, -10.4, 4.6], [0, 11.4, -13.0, 4.6], [0, 13.6, -15.4, 4.4]], cor: ROXO });
  for (let i = 0; i < 6; i++) {
    const a = (i / 6) * Math.PI * 2 - Math.PI / 2 + 0.5;
    const pa = [0, RC[1] + Math.sin(a) * (R + 1.6), RC[2] + Math.cos(a) * (R + 1.6)];
    if (pa[1] < 4.5) continue;
    for (const s of [1, -1]) F.ponta(m, { nome: `tromba_esp_${i}_${s > 0 ? 'd' : 'e'}`, grupo: 'cabeca', a: [s * 1.6, pa[1], pa[2]], b: [s * 2.4, RC[1] + Math.sin(a) * (R + 4.0), RC[2] + Math.cos(a) * (R + 4.0)], r0: 1.4, r1: 0.3, n: 1, cor: ROSA });
  }

  // Presas creme enormes, subindo e curvando para trás.
  for (const s of [1, -1]) F.tubo(m, { nome: s > 0 ? 'presa_dir' : 'presa_esq', grupo: 'cabeca', esp: 1,
    pts: [[s * 4.6, 7.4, -11.4, 3.0], [s * 6.4, 10.6, -16.4, 2.8], [s * 7.4, 16.0, -18.0, 2.5], [s * 7.8, 21.0, -15.4, 2.1], [s * 7.6, 23.6, -10.6, 1.6], [s * 7.2, 22.8, -6.4, 1.0], [s * 6.8, 20.6, -4.4, 0.4]],
    cor: (i) => (i < 1 ? CREME_ESC : CREME), faces: { east: { pintar: (p) => p.linhaH(0, p.w - 1, Math.round(p.h / 2), CREME_ESC) } } });

  // Patas curtas com tufo de pelo rosa e unhas creme.
  const pata = (g, x, z, n) => {
    cubo(m, { nome: 'perna_' + n, grupo: g, de: [x - 2.4, 0.8, z - 2.4], ate: [x + 2.4, 6.4, z + 2.4], cor: AZUL_ESC });
    for (let j = 0; j < 8; j++) {
      const a = (j / 8) * Math.PI * 2, px = x + Math.sin(a) * 2.6, pz = z - Math.cos(a) * 2.6;
      cubo(m, { nome: `pelo_${n}_${j}`, grupo: g, de: [px - 1.2, 1.4, pz - 1.0], ate: [px + 1.2, 4.6, pz + 1.0], cor: j % 2 ? ROSA : ROSA_CL, rot: [0, -a * 180 / Math.PI, 28], origem: [px, 3.0, pz] });
    }
    for (let j = 0; j < 3; j++) F.ponta(m, { nome: `unha_${n}_${j}`, grupo: g, a: [x + (j - 1) * 1.6, 1.1, z - 2.2], b: [x + (j - 1) * 1.9, 0.6, z - 4.0], r0: 1.1, r1: 0.4, n: 1, cor: CREME });
  };
  pata('perna_dir', 6.0, -5.4, 'fd'); pata('perna_esq', -6.0, -5.4, 'fe'); pata('pata_tras_dir', 6.0, 9.0, 'td'); pata('pata_tras_esq', -6.0, 9.0, 'te');

  // Cauda pontuda com espinhos.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 0.8, pts: [[0, 9.6, 12.6, 4.4], [0, 8.6, 17.0, 3.2], [0, 7.6, 21.0, 2.0], [0, 6.8, 24.4, 0.6]], cor: (i) => (i < 1 ? ROXO : AZUL_ESC) });
  for (let j = 0; j < 3; j++) F.ponta(m, { nome: 'cauda_esp_' + j, grupo: 'cauda', a: [0, 10.4 - j * 1.0, 14.6 + j * 3.6], b: [0, 12.6 - j * 1.2, 16.4 + j * 3.6], r0: 1.4, r1: 0.3, n: 1, cor: ROSA });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['perna_dir', 1], ['perna_esq', -1], ['pata_tras_dir', -1], ['pata_tras_esq', 1]], andar: 'pernas', passo: 18,
  });
  return m;
}
module.exports = { montar };
