'use strict';
// Zacian (#888), Guerreiro Heroico (forma base) — loba esguia e alta: pelagem azul desgrenhada cobrindo
// costas, flancos e ombros em pontas que pendem; juba azul longa caindo da cabeça na frente do peito;
// pernas finas creme na frente e cinza-areia atrás, cascos pretos; cabeça azul de focinho creme e nariz
// rosado, máscara preta em volta dos olhos amarelos, sobrancelha salmão; orelhas azuis pontudas;
// chamas salmão nos ombros com a fita salmão retorcida que desce pelo flanco e volta até o quadril;
// listra preta curva no ombro; cicatrizes brancas (X e riscos) nos flancos; cauda longa e cheia,
// vermelho-salmão escuro, caída para trás. Sem espada na forma base (a espada só aparece na Coroada).
// montar({ coroado: true, nome }) = Espada Coroada: elmo dourado com coroa de pontas e orelhas douradas,
// grandes "asas" de lâminas douradas saindo dos ombros para trás e para cima, espada dourada gigante
// presa na boca (cabo do lado direito, lâmina descendo pelo flanco esquerdo) e a capa salmão larga que
// envolve o corpo e termina em ponta virada para cima atrás (ver zacian_crowned.js).
// Referências: arte oficial #888 e render HOME das duas formas (só olhadas).
const P = require('./lib/proprio');
const A = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;
const { tubo, ponta } = A;

const AZUL = '#3f7fd0';
const AZUL_ESC = '#2a5aa4';
const AZUL_CL = '#66a0ea';
const SALMAO = '#ff9c88';
const SALMAO_ESC = '#f27a66';
const CAUDA = '#f4826e';
const CAUDA_ESC = '#d8604f';
const CREME = '#f6eedc';
const AREIA = '#a89c90';
const PRETO = '#24242c';
const BRANCO = '#fbfbff';
const AMARELO = '#f0c63a';
const ROSA = '#f09a9a';
const OURO = '#ffd84a';
const OURO_ESC = '#f0b828';
const VERMELHO = '#d0484a';

// Cicatrizes brancas: X no quadril, três riscos no meio do flanco; listra preta curva no ombro.
function marcas(x, y, z) {
  if (Math.abs(x) < 3.0) return null;
  { const dz = z - 5.4, dy = y - 20.4; if (Math.abs(dz) < 1.8 && Math.abs(dy) < 1.8 && (Math.abs(dz - dy) < 0.5 || Math.abs(dz + dy) < 0.5)) return BRANCO; }
  for (const z0 of [-0.6, 0.8, 2.2]) { const dz = z - z0 - (y - 19) * 0.35; if (Math.abs(dz) < 0.32 && y > 17.6 && y < 20.6) return BRANCO; }
  { const d = Math.hypot(z + 2.6, y - 18.4); if (d > 3.0 && d < 3.9 && y > 18.4 && z < -1.0) return PRETO; }
  return null;
}

function montar(o = {}) {
  const coroado = !!o.coroado;
  const m = P.criar(o.nome || 'zacian', { semente: coroado ? 8881 : 888 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 17, 0], 'raiz');
  grupo(m, 'cabeca', [0, 25, -11], 'corpo');
  grupo(m, 'cauda', [0, 19.5, 9.5], 'corpo');
  const pernas = [['pd_dir', 2.9, -6.6], ['pd_esq', -2.9, -6.6], ['pt_dir', 2.9, 6.4], ['pt_esq', -2.9, 6.4]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 12, z], 'raiz');

  // Tronco esguio azul (alto das costas mais claro), ventre areia.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 19.2, 0.4], raios: [4.0, 3.8, 9.8], passo: 1.0, cor: AZUL_ESC, cor_topo: AZUL, escala: 2, mundo: marcas });
  elipsoide(m, { nome: 'ventre', grupo: 'corpo', centro: [0, 16.4, 0.4], raios: [2.8, 2.0, 8.0], passo: 1.0, cor: AREIA, cor_topo: AREIA });
  // pontas de pelo azul pendendo dos flancos (deixam ver o ventre entre elas)
  for (const s of [1, -1]) [[-6.8, 0], [-3.6, 1], [-0.4, 0], [2.8, 1], [6.0, 0], [8.8, 1]].forEach(([z, k], i) =>
    ponta(m, { nome: `pelo_${s > 0 ? 'd' : 'e'}${i}`, grupo: 'corpo', a: [s * 3.7, 18.4, z], b: [s * 4.3, 12.4 + k * 1.4, z + 0.8], r0: 2.4, r1: 0.4, n: 2, esp: 0.5, cor: k ? AZUL : AZUL_ESC }));
  // pontas espetadas nas costas (pelo arrepiado para trás)
  [[-4.0, 0], [-0.5, 1], [3.0, 0], [6.4, 1]].forEach(([z, k], i) =>
    ponta(m, { nome: 'dorso_' + i, grupo: 'corpo', a: [0, 22.4, z], b: [k ? 0.8 : -0.8, 24.6, z + 2.6], r0: 2.0, r1: 0.4, n: 2, esp: 0.6, cor: k ? AZUL_CL : AZUL }));

  // Pescoço alto e juba azul longa caindo na frente do peito.
  tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1.0, cor: AZUL, pts: [[0, 19.0, -7.4, 5.6], [0, 22.6, -9.4, 5.0], [0, 26.0, -10.6, 4.4]] });
  // massa de pelo da juba em volta do pescoço (tira a cara de cavalo)
  elipsoide(m, { nome: 'crina', grupo: 'corpo', centro: [0, 22.6, -9.0], raios: [4.6, 5.0, 4.2], passo: 1.0, cor: AZUL_ESC, cor_topo: AZUL });
  [[0, 0], [-1.6, 1], [1.6, 1], [-3.0, 0], [3.0, 0], [-4.0, 1], [4.0, 1]].forEach(([x, k], i) =>
    ponta(m, { nome: 'juba_' + i, grupo: 'corpo', a: [x * 0.7, 23.6, -11.0 + Math.abs(x) * 0.3], b: [x * 1.15, 12.4 + k * 1.4 + Math.abs(x) * 0.4, -11.6 + Math.abs(x) * 0.6], r0: 3.6, r1: 0.4, n: 3, esp: 0.6, cor: k ? AZUL_ESC : AZUL }));

  // Pernas finas: creme na frente, areia atrás; coxas traseiras cobertas de azul; cascos pretos.
  for (const [g, x, z] of pernas) {
    const tras = z > 0;
    const perna = { north: { pintar: (p) => p.preencher(CREME) }, east: { pintar: (p) => { p.preencher(CREME); p.ret(Math.round(p.w * 0.55), 0, p.w, p.h, AREIA); } }, west: { pintar: (p) => { p.preencher(CREME); p.ret(0, 0, Math.round(p.w * 0.45), p.h, AREIA); } } };
    cubo(m, { nome: g + '_coxa', grupo: g, de: [x - 1.6, 6.4, z - 1.9], ate: [x + 1.6, 14.0, z + 1.9], cor: tras ? AZUL_ESC : AREIA, faces: tras ? undefined : perna });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 1.1, 1.0, z - 1.1 + (tras ? 0.8 : 0)], ate: [x + 1.1, 7.2, z + 1.1 + (tras ? 0.8 : 0)], cor: AREIA, escala: 3, rot: [tras ? 8 : -3, 0, 0], origem: [x, 7.0, z], faces: perna });
    cubo(m, { nome: g + '_casco', grupo: g, de: [x - 1.3, 0, z - 1.8], ate: [x + 1.3, 1.2, z + 1.2], cor: PRETO });
    if (tras) ponta(m, { nome: g + '_pelo', grupo: g, a: [x, 11.6, z + 1.0], b: [x + (x > 0 ? 0.6 : -0.6), 6.2, z + 2.6], r0: 2.2, r1: 0.4, n: 2, esp: 0.6, cor: AZUL });
  }

  // Cabeça: crânio azul, focinho creme com nariz rosado, máscara preta e olhos amarelos.
  elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 27.4, -12.6], raios: [2.8, 2.8, 3.2], passo: 0.8, cor: AZUL });
  const fRot = { rot: [8, 0, 0], origem: [0, 26.4, -14.4] };
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.6, 25.4, -17.4], ate: [1.6, 27.8, -14.0], cor: CREME, escala: 4, ...fRot,
    faces: { north: { pintar: (p) => { p.preencher(CREME); p.ret(Math.round(p.w * 0.2), 0, Math.round(p.w * 0.6), Math.round(p.h * 0.4), ROSA); p.ret(Math.round(p.w * 0.25), Math.round(p.h * 0.75), Math.round(p.w * 0.5), 1, '#8a6a6a'); } },
      up: { pintar: (p) => { p.preencher(CREME); p.ret(0, Math.round(p.h * 0.75), p.w, p.h, AZUL); } } } });
  cubo(m, { nome: 'mandibula', grupo: 'cabeca', de: [-1.4, 24.4, -16.6], ate: [1.4, 25.6, -14.0], cor: CREME, ...fRot });
  for (const s of [1, -1]) {
    const lado = s > 0 ? 'dir' : 'esq';
    // máscara preta: faixa do olho para trás pela lateral da cabeça
    cubo(m, { nome: 'mascara_' + lado, grupo: 'cabeca', de: [s * 2.2 - 0.7, 26.4, -15.4], ate: [s * 2.2 + 0.7, 28.6, -11.0], cor: PRETO, rot: [0, -16 * s, -10 * s], origem: [s * 2.1, 27.4, -14],
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { p.preencher(PRETO); const x0 = s > 0 ? p.w - 4 : 1; p.ret(x0, 1, 3, Math.max(1, p.h - 2), AMARELO); p.px(x0 + 1, Math.round(p.h / 2), PRETO); } },
        north: { pintar: (p) => { p.preencher(PRETO); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.35, p.h * 0.35, AMARELO); } } } });
    // sobrancelha salmão subindo para trás
    ponta(m, { nome: 'sobrancelha_' + lado, grupo: 'cabeca', a: [s * 1.6, 28.6, -14.6], b: [s * 2.4, 30.0, -11.2], r0: 1.2, r1: 0.4, n: 2, esp: 0.6, cor: SALMAO });
    // tufo salmão atrás da mandíbula
    ponta(m, { nome: 'bochecha_' + lado, grupo: 'cabeca', a: [s * 2.2, 25.6, -12.0], b: [s * 3.4, 24.0, -10.4], r0: 1.6, r1: 0.4, n: 2, esp: 0.6, cor: SALMAO });
    // orelhas: azuis (base) ou douradas (coroada)
    ponta(m, { nome: 'orelha_' + lado, grupo: 'cabeca', a: [s * 1.6, 29.4, -11.8], b: [s * 2.4, 32.6, -10.4], r0: 2.0, r1: 0.3, n: 2, esp: 0.6, cor: coroado ? OURO : AZUL });
  }
  // juba do alto da cabeça para trás (mechas azuis compridas sobre a nuca)
  [[0, 0], [1.6, 1], [-1.6, 1]].forEach(([x, k], i) =>
    ponta(m, { nome: 'nuca_' + i, grupo: 'cabeca', a: [x, 29.4, -11.0], b: [x * 1.6, 25.6 - k, -6.0], r0: 2.6, r1: 0.4, n: 2, esp: 0.6, cor: k ? AZUL_ESC : AZUL_CL }));

  // Chamas salmão dos ombros.
  for (const s of [1, -1]) {
    const lado = s > 0 ? 'dir' : 'esq';
    ponta(m, { nome: 'chama_' + lado, grupo: 'corpo', a: [s * 3.4, 21.6, -5.0], b: [s * 5.0, 25.2, -2.0], curva: [0, 0, 1.4], r0: 2.2, r1: 0.4, n: 3, esp: 0.6, cor: SALMAO });
    ponta(m, { nome: 'chama2_' + lado, grupo: 'corpo', a: [s * 3.6, 20.4, -4.0], b: [s * 5.0, 21.6, 0.4], r0: 1.6, r1: 0.3, n: 2, esp: 0.6, cor: SALMAO_ESC });
  }

  if (!coroado) {
    // Fita salmão retorcida: desce do ombro pelo flanco, passa sob a barriga e volta até o quadril.
    const guia = [[3.9, 21.0, -3.4], [4.5, 17.4, -2.4], [4.4, 14.2, 0.0], [4.0, 13.0, 3.0], [4.3, 14.2, 6.2], [4.4, 17.8, 8.0], [4.0, 20.6, 8.6]];
    for (const s of [1, -1]) {
      const pts = [];
      for (let i = 0; i < guia.length - 1; i++) for (let k = 0; k < 2; k++) {
        const t = k / 2, a = guia[i], b = guia[i + 1];
        pts.push([s * (a[0] + (b[0] - a[0]) * t), a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, pts.length % 2 ? 0.8 : 1.6]);
      }
      pts.push([s * guia[guia.length - 1][0], guia[guia.length - 1][1], guia[guia.length - 1][2], 1.0]);
      tubo(m, { nome: 'fita_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', esp: 1.0, pts, cor: (i) => (i % 2 ? SALMAO_ESC : SALMAO) });
    }
  } else {
    // Capa vermelho-salmão grande (no lugar das fitas): cai dos ombros pelos flancos até a cauda, com a
    // borda de baixo em pontas, e ponta virada para cima atrás.
    const capa = (p) => { p.preencher(SALMAO); p.ret(0, p.h - 2, p.w, 2, SALMAO_ESC); for (let x = 0; x < p.w; x += 5) p.ret(x, 0, 1, p.h, SALMAO_ESC); };
    for (const s of [1, -1]) {
      const lado = s > 0 ? 'dir' : 'esq';
      cubo(m, { nome: 'capa_' + lado, grupo: 'corpo', de: [s * 5.0 - 0.35, 12.6, -6.4], ate: [s * 5.0 + 0.35, 22.4, 11.6], cor: SALMAO, escala: 3,
        rot: [0, 0, s * 10], origem: [s * 4.6, 22.4, 2.6], faces: { east: { pintar: capa }, west: { pintar: capa } } });
      // dobra do ombro ligando a capa ao pescoço
      cubo(m, { nome: 'capa_ombro_' + lado, grupo: 'corpo', de: [s * 3.0 - 1.6, 21.4, -7.4], ate: [s * 3.0 + 1.6, 23.2, -2.0], cor: SALMAO, rot: [0, 0, s * -22], origem: [s * 3.0, 22.3, -4.7] });
      [[-4.0, 0], [0.6, 1], [5.2, 0], [9.8, 1]].forEach(([z, k], i) =>
        ponta(m, { nome: `capa_franja_${lado}${i}`, grupo: 'corpo', a: [s * 6.6, 13.8, z], b: [s * 6.8, 9.6 - k, z + 1.0], r0: 2.4, r1: 0.4, n: 2, esp: 0.3, cor: k ? SALMAO_ESC : SALMAO }));
    }
    ponta(m, { nome: 'capa_ponta', grupo: 'corpo', a: [0, 21.6, 10.0], b: [0, 26.8, 15.4], curva: [0, 1.4, 0], r0: 3.6, r1: 0.4, n: 3, esp: 0.4, cor: SALMAO });

    // Elmo dourado com coroa de pontas, marca vermelha na testa.
    cubo(m, { nome: 'elmo', grupo: 'cabeca', de: [-3.0, 27.0, -15.8], ate: [3.0, 30.0, -9.8], cor: OURO, escala: 3, rot: [8, 0, 0], origem: [0, 28.5, -12.8],
      faces: { north: { pintar: (p) => { p.preencher(OURO); P.losango(p, p.w / 2, p.h * 0.45, p.w * 0.16, p.h * 0.45, VERMELHO); p.ret(0, p.h - 1, p.w, 1, OURO_ESC); } },
        east: { pintar: (p) => p.moldura(OURO_ESC) }, west: { pintar: (p) => p.moldura(OURO_ESC) } } });
    for (const [x, h, z] of [[0, 5.2, -13.2], [1.6, 3.8, -12.6], [-1.6, 3.8, -12.6], [2.8, 2.6, -11.6], [-2.8, 2.6, -11.6]])
      ponta(m, { nome: 'coroa_' + (x > 0 ? 'd' : x < 0 ? 'e' : 'c') + Math.abs(Math.round(x)), grupo: 'cabeca', a: [x, 29.6, z], b: [x * 1.15, 29.6 + h, z + 0.6], r0: 1.4, r1: 0.3, n: 2, esp: 0.6, cor: x ? OURO_ESC : OURO });
    // abas douradas do elmo descendo pelas bochechas
    for (const s of [1, -1]) ponta(m, { nome: 'elmo_aba_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 2.8, 28.4, -13.0], b: [s * 4.2, 25.4, -10.6], r0: 1.6, r1: 0.4, n: 2, esp: 0.6, cor: OURO });

    // "Asas" de lâminas douradas saindo dos ombros para trás e para cima (pelo azul entre elas).
    for (const s of [1, -1]) {
      const lado = s > 0 ? 'd' : 'e';
      [[-3.0, 13.0, 9.0, 9.0], [-1.4, 10.0, 13.0, 8.0], [0.4, 6.0, 15.0, 6.6]].forEach(([z0, h, dz, dx], i) =>
        ponta(m, { nome: `lamina_${lado}${i}`, grupo: 'corpo', a: [s * 3.2, 22.0, z0], b: [s * dx, 22.0 + h, z0 + dz], curva: [s * -1.6, -3.0, 0], r0: 1.4, r1: 0.6, n: 4, esp: 3.6, escala: 3,
          cor: (k) => (k === 0 ? OURO_ESC : OURO) }));
      [[-2.6, 9.0, 5.0], [0.0, 8.0, 6.4]].forEach(([z0, h, dz], i) =>
        ponta(m, { nome: `pena_azul_${lado}${i}`, grupo: 'corpo', a: [s * 3.0, 21.6, z0], b: [s * 4.6, 21.6 + h, z0 + dz], r0: 1.0, r1: 0.3, n: 2, esp: 2.6, cor: AZUL }));
    }

    // Espada dourada na boca: cabo e guarda do lado direito, lâmina descendo pelo flanco esquerdo.
    const S = { grupo: 'cabeca' };
    cubo(m, { ...S, nome: 'espada_cabo', de: [0.4, 25.0, -16.6], ate: [4.6, 26.2, -15.4], cor: OURO_ESC });
    cubo(m, { ...S, nome: 'espada_pomo', de: [4.6, 24.6, -17.0], ate: [5.8, 26.6, -15.0], cor: OURO });
    cubo(m, { ...S, nome: 'espada_guarda', de: [-2.2, 23.6, -17.4], ate: [-1.2, 27.6, -14.6], cor: OURO, faces: { east: { pintar: (p) => { p.preencher(OURO); p.ret(Math.round(p.w * 0.35), Math.round(p.h * 0.35), Math.round(p.w * 0.3), Math.round(p.h * 0.3), VERMELHO); } } } });
    // lâmina salmão-rosada com fio dourado, longa e mais larga que a cabeça
    const lamina = (p) => { p.preencher(SALMAO); p.ret(0, 0, 1, p.h, OURO); p.ret(p.w - 1, 0, 1, p.h, OURO); p.ret(Math.floor(p.w / 2), 0, 1, p.h, '#ffd0c4'); };
    tubo(m, { ...S, nome: 'espada_lamina', esp: 5.0, escala: 3, sobra: 0.1,
      pts: [[-1.8, 25.6, -16.0, 0.8], [-5.0, 23.4, -5.0, 0.8], [-6.6, 20.6, 4.0, 0.7], [-7.4, 18.4, 11.0, 0.5], [-7.6, 17.8, 13.6, 0.15]],
      faces: { east: { pintar: lamina }, west: { pintar: lamina }, up: { pintar: (p) => p.preencher(OURO) }, down: { pintar: (p) => p.preencher(OURO) } },
      cor: SALMAO });
  }

  // Cauda longa e cheia, vermelho-salmão escuro, caída para trás em mechas.
  for (const [dx, k] of [[0, 0], [1.6, 1], [-1.6, 1], [0.8, 2], [-0.8, 2]]) tubo(m, { nome: 'cauda_' + (k ? (dx > 0 ? 'd' : 'e') + k : 'c'), grupo: 'cauda', esp: 0.8, escala: 2,
    cor: (i, n) => (i === n - 1 ? CAUDA_ESC : CAUDA),
    pts: [[dx * 0.4, 20.0, 9.0, 3.0], [dx, 19.0, 12.6 + (k === 2 ? 0.8 : 0), 4.4], [dx * 1.5, 14.8, 15.8 + (k === 2 ? 0.6 : 0), 4.6], [dx * 1.8, 9.4 + k, 17.2, 3.4], [dx * 1.9, 6.0 + k, 17.6, 0.8]] });

  // Corpo de lobo: tronco, pescoço e cauda descem 3 (pernas mais curtas); a cabeça desce mais e vai à frente.
  const mover = (gr, dy, dz) => {
    for (const c of m.cubos) if (gr.includes(c.grupo)) { for (const v of [c.from, c.to, c.origem]) if (v) { v[1] += dy; v[2] += dz; } }
    for (const g of m.grupos) if (gr.includes(g.nome)) { g.origem = [g.origem[0], g.origem[1] + dy, g.origem[2] + dz]; }
  };
  mover(['corpo', 'cauda'], -3, 0);
  mover(['cabeca'], -5, -1.4);

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['pd_dir', 1], ['pt_esq', 1], ['pd_esq', -1], ['pt_dir', -1]], andar: 'pernas', passo: 24,
  });
  return m;
}
module.exports = { montar };
