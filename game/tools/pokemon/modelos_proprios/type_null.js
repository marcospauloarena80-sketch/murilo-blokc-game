'use strict';
// Type: Null (#772) — quimera quadrúpede presa por um elmo de controle: cabeça inteira coberta por um
// capacete cor de cobre arredondado, frente reta com fenda escura (viseira) e parafuso verde em X de cada
// lado; sobre o elmo uma lâmina cinza enorme (machado) presa por uma braçadeira de cobre, com gancho na
// frente apontando para baixo e franja recortada atrás; gola de cobre no pescoço com quatro espinhos em
// estrela, cada um com um ponto verde. Peito e ombros com juba cinza desgrenhada; patas dianteiras
// verde-escuras escamadas com garras de ave e esporões; traseira marrom-escura com placas roxas em fila
// na parte de trás das coxas; patas de felino; cauda curta com barbatana de peixe cinza-clara de bordas e
// raios azul-escuros.
// Referência: arte oficial #772 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const COBRE = '#b48a70';
const COBRE_CLARO = '#c89e84';
const COBRE_ESC = '#7a5444';
const VERDE_PARAF = '#4caa3c';
const LAMINA = '#a6abb2';
const LAMINA_CLARA = '#d2d8de';
const LAMINA_ESC = '#7c8088';
const JUBA = '#b8bcc0';
const JUBA_SOMBRA = '#8e9398';
const MARROM = '#4a443e';
const MARROM_ESC = '#33302c';
const ROXO = '#5c4c86';
const ROXO_ESC = '#3e3260';
const VERDE = '#56786a';
const VERDE_ESC = '#34503f';
const AZUL = '#2c4c7c';
const BARB = '#c4ccd4';
const PRETO = '#1c1a1c';

function franja(p, c, passo = 3, alt = 2) {
  for (let x = 0; x < p.w; x++) { const h = alt - Math.abs((x % passo) - passo / 2) * (alt / (passo / 2)); p.ret(x, p.h - Math.round(h) - 1, 1, Math.round(h) + 1, c); }
}

function montar() {
  const m = P.criar('type_null', { semente: 772 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 13, 4], 'raiz');
  grupo(m, 'cabeca', [0, 21, -4], 'corpo');
  grupo(m, 'lamina', [0, 29, -6], 'cabeca');
  grupo(m, 'perna_fd', [4, 13, -2], 'corpo');
  grupo(m, 'perna_fe', [-4, 13, -2], 'corpo');
  grupo(m, 'perna_td', [4, 13, 10], 'corpo');
  grupo(m, 'perna_te', [-4, 13, 10], 'corpo');
  grupo(m, 'cauda', [0, 15, 14], 'corpo');

  // Traseira marrom-escura.
  elipsoide(m, { nome: 'traseira', grupo: 'corpo', centro: [0, 13.6, 8], raios: [4.8, 4.4, 7.2], passo: 1.2, cor: MARROM_ESC, cor_topo: MARROM });
  // Peito e juba cinza desgrenhada caindo em mechas.
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 15.6, -1.2], raios: [5.8, 5.4, 5.0], passo: 1.1, cor: JUBA_SOMBRA, cor_topo: JUBA });
  for (let i = 0; i < 7; i++) {
    const a = (i / 6 - 0.5) * 2;
    const x = a * 5.0, z = -4.6 + Math.abs(a) * 2.4;
    cubo(m, { nome: 'mecha_' + i, grupo: 'corpo', de: [x - 1.3, 8.2 + Math.abs(a) * 1.4 + (i % 2) * 0.8, z - 1.1], ate: [x + 1.3, 13.6, z + 1.3], cor: JUBA, rot: [8, 0, a * 12], origem: [x, 13.6, z],
      faces: { north: { pintar: (p) => franja(p, JUBA_SOMBRA) } } });
  }
  // mechas laterais/de trás da juba (sobre a junção com a traseira)
  for (const s of [1, -1]) for (let k = 0; k < 3; k++) {
    const z = 0.2 + k * 1.8;
    cubo(m, { nome: `mecha_lado_${s > 0 ? 'd' : 'e'}${k}`, grupo: 'corpo', de: [s > 0 ? 4.6 : -6.0, 9.6 + k * 0.6, z - 0.9], ate: [s > 0 ? 6.0 : -4.6, 17.4, z + 0.9], cor: k === 1 ? JUBA_SOMBRA : JUBA,
      rot: [0, 0, s * 8], origem: [s * 5.2, 17, z], faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => franja(p, JUBA_SOMBRA) } } });
  }

  // Pescoço curto (dentro da gola) e gola de cobre com quatro espinhos em estrela.
  cubo(m, { nome: 'pescoco', grupo: 'cabeca', de: [-2.4, 17.6, -6.4], ate: [2.4, 23.0, -1.6], cor: MARROM, rot: [-20, 0, 0], origem: [0, 20, -4] });
  const gola = elipsoide(m, { nome: 'gola', grupo: 'cabeca', centro: [0, 21.0, -4.8], raios: [3.8, 1.4, 3.6], camadas: 2, cor: COBRE_ESC, cor_topo: COBRE,
    mundo: (x, y, z) => (Math.abs(y - 21.0) < 0.3 ? VERDE_PARAF : null) });
  void gola;
  const espinhos = [[[3.2, 21.2, -5.0], [9.4, 24.6, -6.2]], [[-3.2, 21.2, -5.0], [-9.4, 24.6, -6.2]], [[2.0, 20.4, -7.4], [5.4, 15.2, -11.2]], [[-2.0, 20.4, -7.4], [-5.4, 15.2, -11.2]]];
  espinhos.forEach(([a, b], i) => {
    const seg = F.pontaC(m, { nome: 'espinho_gola_' + i, grupo: 'cabeca', a, b, r0: 1.3, r1: 0.25, n: 3, cor: (k) => (k === 1 ? VERDE_PARAF : COBRE) });
    void seg;
    // ombreira em leque na base do espinho
    const mx = a[0] + (b[0] - a[0]) * 0.18, my = a[1] + (b[1] - a[1]) * 0.18, mz = a[2] + (b[2] - a[2]) * 0.18;
    cubo(m, { nome: 'espinho_base_' + i, grupo: 'cabeca', de: [mx - 0.9, my - 0.9, mz - 0.9], ate: [mx + 0.9, my + 0.9, mz + 0.9], cor: COBRE, rot: [0, 45, 0], origem: [mx, my, mz] });
  });

  // Elmo: domo de cobre + placa frontal reta com fenda escura, parafusos verdes nos lados.
  const elmo = elipsoide(m, { nome: 'elmo', grupo: 'cabeca', centro: [0, 25.4, -7.0], raios: [4.0, 4.0, 4.4], passo: 0.9, cor: COBRE_ESC, cor_topo: COBRE_CLARO });
  const zf = P.frente(elmo, 0, 24.4);
  cubo(m, { nome: 'placa_frente', grupo: 'cabeca', de: [-3.4, 21.4, zf - 1.0], ate: [3.4, 27.4, zf + 1.6], cor: COBRE, escala: 6, faces: { north: { pintar: (p) => {
    p.ret(0, 0, p.w, 1, COBRE_CLARO);
    const y0 = Math.round(p.h * 0.36), hh = Math.round(p.h * 0.3);
    p.ret(Math.round(p.w * 0.14), y0, Math.round(p.w * 0.72), hh, PRETO);
    p.ret(Math.round(p.w * 0.14), y0 + hh, Math.round(p.w * 0.72), 1, COBRE_ESC);
    // olho apagado no fundo da fenda
    P.elipse(p, p.w * 0.66, y0 + hh * 0.5, p.w * 0.06, hh * 0.28, '#5c6066');
    for (const fx of [0.08, 0.92]) P.elipse(p, p.w * fx, p.h * 0.18, 1, 1, COBRE_ESC);
  } } } });
  // queixo/mandíbula do elmo
  cubo(m, { nome: 'queixo', grupo: 'cabeca', de: [-2.6, 20.6, zf - 0.4], ate: [2.6, 21.8, zf + 3.0], cor: COBRE_ESC });
  for (const s of [1, -1]) {
    const xs = P.lado(elmo, 25.6, -7.0) * s;
    cubo(m, { nome: s > 0 ? 'parafuso_dir' : 'parafuso_esq', grupo: 'cabeca', de: [s > 0 ? xs - 0.4 : xs - 0.6, 23.4, -9.2], ate: [s > 0 ? xs + 0.6 : xs + 0.4, 27.8, -4.8], cor: COBRE, escala: 6, semBorda: true,
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, COBRE_ESC); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.42, p.h * 0.42, COBRE_CLARO);
        const c = p.w / 2, r = p.w * 0.32;
        for (let t = -r; t <= r; t += 0.5) { for (const d of [-0.8, 0, 0.8]) { p.px(Math.round(c + t + d), Math.round(c + t), VERDE_PARAF); p.px(Math.round(c + t + d), Math.round(c - t), VERDE_PARAF); } }
      } } } });
  }
  // rebites na traseira do elmo
  cubo(m, { nome: 'elmo_nuca', grupo: 'cabeca', de: [-2.2, 22.0, -3.6], ate: [2.2, 27.0, -2.4], cor: COBRE_ESC });

  // Lâmina cinza (machado) sobre o elmo: lâmina inclinada, gancho na frente, franja recortada atrás,
  // presa por braçadeira de cobre.
  const ROT = [-24, 0, 0], OR = [0, 31, -6];
  cubo(m, { nome: 'lamina', grupo: 'lamina', de: [-1.0, 28.6, -15.0], ate: [1.0, 35.6, 4.0], cor: LAMINA, escala: 3, rot: ROT, origem: OR,
    faces: { east: { pintar: (p) => { p.ret(p.w - 3, 0, 3, p.h, LAMINA_CLARA); p.ret(0, p.h - 1, p.w, 1, LAMINA_ESC); } }, west: { pintar: (p) => { p.ret(0, 0, 3, p.h, LAMINA_CLARA); p.ret(0, p.h - 1, p.w, 1, LAMINA_ESC); } }, north: { cor: LAMINA_CLARA } } });
  cubo(m, { nome: 'lamina_gancho', grupo: 'lamina', de: [-0.9, 25.2, -15.0], ate: [0.9, 29.0, -12.2], cor: LAMINA_CLARA, rot: [ROT[0] + 18, 0, 0], origem: [0, 28.8, -13.6] });
  // franja de trás: três tiras com recortes
  [[34.4, 1], [32.0, 0], [29.8, 1]].forEach(([y, k], i) => cubo(m, { nome: 'lamina_franja_' + i, grupo: 'lamina', de: [-0.8, y - 0.95, 3.6], ate: [0.8, y + 0.95, 7.4 - k * 1.2], cor: i === 1 ? LAMINA_ESC : LAMINA, rot: ROT, origem: OR }));
  // braçadeira de cobre envolvendo o meio da lâmina
  cubo(m, { nome: 'bracadeira', grupo: 'lamina', de: [-1.9, 27.6, -7.8], ate: [1.9, 36.6, -3.4], cor: COBRE, rot: ROT, origem: OR,
    faces: { up: { cor: COBRE_CLARO }, east: { pintar: (p) => { p.ret(0, 0, 1, p.h, COBRE_ESC); for (const fy of [0.25, 0.75]) P.elipse(p, p.w * 0.5, p.h * fy, 1, 1, COBRE_ESC); } }, west: { pintar: (p) => { p.ret(p.w - 1, 0, 1, p.h, COBRE_ESC); for (const fy of [0.25, 0.75]) P.elipse(p, p.w * 0.5, p.h * fy, 1, 1, COBRE_ESC); } } } });

  // Patas dianteiras: ombro com juba, antebraço verde escamado com esporões, garras de ave.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_fd' : 'perna_fe', x = s * 4.0, n = s > 0 ? 'd' : 'e';
    cubo(m, { nome: 'ombro_f' + n, grupo: g, de: [x - 2.0, 8.4, -5.6], ate: [x + 2.0, 14.6, -1.0], cor: JUBA, faces: { north: { pintar: (p) => franja(p, JUBA_SOMBRA) }, [s > 0 ? 'east' : 'west']: { pintar: (p) => franja(p, JUBA_SOMBRA) } } });
    cubo(m, { nome: 'antebraco_f' + n, grupo: g, de: [x - 1.3, 2.0, -6.0], ate: [x + 1.3, 9.2, -3.4], cor: VERDE, rot: [-12, 0, 0], origem: [x, 9, -4.7],
      faces: { north: { pintar: (p) => { for (let y = 1; y < p.h; y += 3) for (let xx = (y % 2); xx < p.w; xx += 2) p.px(xx, y, VERDE_ESC); } } } });
    for (let k = 0; k < 2; k++) F.pontaC(m, { nome: `esporao_f${n}${k}`, grupo: g, a: [x, 7.4 - k * 3, -3.6 + k * 0.6], b: [x, 8.6 - k * 3, -1.4 + k * 0.6], r0: 0.7, r1: 0.2, n: 2, cor: VERDE_ESC });
    cubo(m, { nome: 'mao_f' + n, grupo: g, de: [x - 1.5, 0.3, -8.4], ate: [x + 1.5, 2.6, -4.6], cor: VERDE });
    [-1, 0, 1].forEach((d, k) => F.pontaC(m, { nome: `garra_f${n}${k}`, grupo: g, a: [x + d * 0.9, 1.3, -8.0], b: [x + d * 2.4, 0.3, -11.6], r0: 0.85, r1: 0.3, n: 2, cor: k === 1 ? VERDE_ESC : VERDE }));
    F.pontaC(m, { nome: 'garra_tras_f' + n, grupo: g, a: [x, 1.2, -4.8], b: [x, 0.3, -2.2], r0: 0.7, r1: 0.25, n: 2, cor: VERDE_ESC });
  }

  // Patas traseiras: coxa e canela marrons com placas roxas em fila na parte de trás, pata redonda.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_td' : 'perna_te', x = s * 4.0, n = s > 0 ? 'd' : 'e';
    cubo(m, { nome: 'coxa_t' + n, grupo: g, de: [x - 1.8, 7.2, 7.0], ate: [x + 1.8, 15.6, 13.6], cor: MARROM });
    cubo(m, { nome: 'canela_t' + n, grupo: g, de: [x - 1.3, 1.6, 9.0], ate: [x + 1.3, 8.6, 11.8], cor: MARROM, rot: [12, 0, 0], origem: [x, 8.2, 10.4] });
    cubo(m, { nome: 'pata_t' + n, grupo: g, de: [x - 1.7, 0, 7.2], ate: [x + 1.7, 2.0, 11.0], cor: MARROM_ESC, faces: { north: { pintar: (p) => { for (let k = 1; k < 3; k++) p.ret(Math.round(p.w * k / 3), 0, 1, p.h, PRETO); } } } });
    // placas roxas (escamas ovais) descendo pela parte de trás da coxa e da canela
    [[14.2, 13.9], [12.2, 14.1], [10.2, 13.9], [7.6, 12.6], [5.2, 12.3], [3.0, 12.0]].forEach(([y, z], k) => cubo(m, { nome: `placa_t${n}${k}`, grupo: g, de: [x - 1.4, y - 1.0, z - 0.8], ate: [x + 1.4, y + 1.0, z + 0.5], cor: k % 2 ? ROXO_ESC : ROXO, escala: 4,
      faces: { south: { pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, ROXO_ESC); } } } }));
  }

  // Cauda: toco marrom e barbatana de peixe cinza-clara em leque, raios e bordas azul-escuros.
  F.tuboC(m, { nome: 'cauda_haste', grupo: 'cauda', pts: [[0, 15, 14, 2.4], [0, 16.4, 17, 2.0], [0, 18.0, 19.4, 1.6]], cor: MARROM });
  [[-10, 9.0], [-35, 10.5], [-60, 10.0], [-85, 8.0]].forEach(([ang, comp], i) => cubo(m, { nome: 'barbatana_' + i, grupo: 'cauda', de: [-0.45, 17.6, 18.0], ate: [0.45, 17.6 + comp, 20.6], cor: i % 2 ? BARB : LAMINA_CLARA, escala: 3,
    rot: [ang, 0, 0], origem: [0, 17.6, 19.3], faces: { east: { pintar: (p) => { p.ret(0, 0, p.w, 1, AZUL); p.ret(p.w - 1, 0, 1, p.h, AZUL); } }, west: { pintar: (p) => { p.ret(0, 0, p.w, 1, AZUL); p.ret(0, 0, 1, p.h, AZUL); } } } }));
  // raios azuis espetados na borda de cima e de baixo
  F.pontaC(m, { nome: 'raio_cima', grupo: 'cauda', a: [0, 18.4, 19.0], b: [0, 28.4, 21.6], r0: 0.9, r1: 0.2, n: 3, cor: AZUL });
  F.pontaC(m, { nome: 'raio_baixo', grupo: 'cauda', a: [0, 17.6, 20.0], b: [0, 15.0, 29.0], r0: 0.9, r1: 0.2, n: 3, cor: AZUL });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['lamina'],
    pernas: [['perna_fd', 1], ['perna_te', 1], ['perna_fe', -1], ['perna_td', -1]], andar: 'pernas', passo: 24,
  });
  return m;
}

module.exports = { montar };
