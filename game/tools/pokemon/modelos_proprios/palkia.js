'use strict';
// Palkia (#484) — dragão bípede branco-lilás com listras roxas: ombreiras redondas com pérola rosada
// (aro vermelho) e gomos roxos; duas grandes asas-barbatana nas costas, inclinadas para trás com nervuras;
// pescoço longo e cabeça com crista que se alonga para trás, olhos vermelhos; braços cinza-escuros com
// garras e esporões brancos nos punhos; peito/ventre cinza; babado de placas brancas na cintura; coxas
// grossas listradas, pés com garras; cauda longa curvada para cima. Referência: arte oficial #484.
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const BRANCO = '#ebe6ef';
const SOMBRA = '#cbc2d4';
const ROXO = '#8a4f9c';
const ROXO_ESC = '#683a7a';
const CINZA = '#6c6676';
const CINZA_ESC = '#4e4958';
const PEROLA = '#f4c4bc';
const ARO = '#c43a3a';
const OLHO = '#d0302a';

// listras roxas verticais (por coordenada de mundo): faixas em torno do eixo y.
function listras(cx, cz, n, larg) {
  return (x, y, z, face) => {
    if (face === 'up' || face === 'down') return null;
    const a = Math.atan2(x - cx, -(z - cz)) * 180 / Math.PI;
    const passo = 360 / n;
    const d = Math.abs(((a % passo) + passo) % passo - passo / 2);
    return d < larg ? ROXO : null;
  };
}

function montar() {
  const m = P.criar('palkia', { semente: 484 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 16, 1], 'raiz');
  grupo(m, 'cabeca', [0, 33, -3], 'corpo');
  grupo(m, 'braco_dir', [7, 27, 0], 'corpo');
  grupo(m, 'braco_esq', [-7, 27, 0], 'corpo');
  grupo(m, 'perna_dir', [4.6, 15, 1.5], 'corpo');
  grupo(m, 'perna_esq', [-4.6, 15, 1.5], 'corpo');
  grupo(m, 'asa_dir', [3, 31, 4], 'corpo');
  grupo(m, 'asa_esq', [-3, 31, 4], 'corpo');
  grupo(m, 'cauda', [0, 15, 5], 'corpo');

  // Tronco: branco com peito/ventre cinza à frente.
  const peito = (x, y, z, face) => (face === 'north' && Math.abs(x) < 3.4 && y > 15 && y < 26 ? (Math.abs(x) > 2.8 ? CINZA_ESC : CINZA) : null);
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 21.5, 1.2], raios: [5.4, 7.2, 4.6], passo: 1.0, cor: BRANCO, mundo: peito });
  // Babado da cintura: placas brancas em leque à frente e nos lados.
  for (let i = 0; i < 7; i++) {
    const g = -75 + i * 25, a = g * Math.PI / 180, r = 4.8;
    const cx = Math.sin(a) * r, cz = 1.2 - Math.cos(a) * r;
    cubo(m, { nome: 'babado_' + i, grupo: 'corpo', de: [cx - 1.3, 15.4, cz - 0.4], ate: [cx + 1.3, 19.6, cz + 0.4], cor: i % 2 ? BRANCO : SOMBRA, rot: [-18, -g, 0], origem: [cx, 19.6, cz],
      faces: { north: { pintar: (p) => { p.ret(0, 0, 1, p.h, SOMBRA); p.ret(p.w - 1, 0, 1, p.h, SOMBRA); } } } });
  }

  // Ombreiras: esferas com gomos roxos e pérola rosada no lado de fora.
  for (const s of [1, -1]) {
    const lado = s > 0 ? 'dir' : 'esq';
    const c = [s * 7.6, 27, 1.0];
    elipsoide(m, { nome: 'ombro_' + lado, grupo: 'corpo', centro: c, raios: [3.9, 4.2, 4.2], passo: 0.9, cor: BRANCO, mundo: (x, y, z, face) => {
      if (face === 'up' || face === 'down') return null;
      const a = Math.atan2(y - c[1], z - c[2]) * 180 / Math.PI; // gomos em volta do eixo X
      const d = Math.abs(((a % 60) + 60) % 60 - 30);
      return d > 25 && s * (x - c[0]) < 2.6 ? ROXO : null;
    } });
    const pe = (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, ARO); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.43, p.h * 0.43, PEROLA); P.elipse(p, p.w * 0.38, p.h * 0.36, p.w * 0.12, p.h * 0.12, '#ffffff'); };
    cubo(m, { nome: 'perola_' + lado, grupo: 'corpo', de: s > 0 ? [c[0] + 3.5, c[1] - 1.8, c[2] - 1.8] : [c[0] - 4.3, c[1] - 1.8, c[2] - 1.8], ate: s > 0 ? [c[0] + 4.3, c[1] + 1.8, c[2] + 1.8] : [c[0] - 3.5, c[1] + 1.8, c[2] + 1.8],
      cor: ARO, escala: 6, semBorda: true, faces: { [s > 0 ? 'east' : 'west']: { pintar: pe } } });
  }

  // Braços cinza-escuros dobrados à frente, garras e esporões brancos no punho.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g + '_sup', grupo: g, pts: [[s * 7.4, 25, 0, 3.0], [s * 7.8, 21, -1.5, 2.6], [s * 7.2, 19, -5.0, 2.4]], esp: 1, cor: CINZA });
    F.tubo(m, { nome: g + '_ante', grupo: g, pts: [[s * 7.2, 19, -5.0, 2.4], [s * 6.6, 21.5, -8.2, 2.4]], esp: 1, cor: CINZA_ESC });
    cubo(m, { nome: g + '_mao', grupo: g, de: [s * 6.6 - 1.4, 21, -10.2], ate: [s * 6.6 + 1.4, 24, -8.2], cor: CINZA_ESC });
    for (let k = 0; k < 3; k++) F.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: [s * 6.6 + (k - 1) * 0.9, 24, -9.6], b: [s * 6.6 + (k - 1) * 1.1, 25.8, -10.8], r0: 0.7, r1: 0.15, n: 1, cor: BRANCO });
    for (let k = 0; k < 3; k++) F.ponta(m, { nome: `${g}_esporao_${k}`, grupo: g, a: [s * 7.6, 20 + k * 0.9, -6.4 + k * 0.2], b: [s * 9.6, 19.4 + k * 1.4, -5.4 + k * 0.4], r0: 0.7, r1: 0.15, n: 1, cor: BRANCO });
  }

  // Pescoço e cabeça.
  F.tubo(m, { nome: 'pescoco', grupo: 'cabeca', pts: [[0, 27, 0.2, 4.2], [0, 31, -1.6, 3.6], [0, 35, -3.8, 3.2]], esp: 1, cor: BRANCO,
    faces: { north: { pintar: (p) => p.ret(0, 0, p.w, p.h, SOMBRA) }, east: { pintar: (p) => p.ret(Math.round(p.w * 0.4), 0, 2, p.h, ROXO) }, west: { pintar: (p) => p.ret(Math.round(p.w * 0.6) - 2, 0, 2, p.h, ROXO) } } });
  const lat = (s) => (p) => {
    const fx = s > 0 ? 0.72 : 0.28;
    P.elipse(p, p.w * fx, p.h * 0.35, p.w * 0.09, p.h * 0.13, '#1c1a22');
    P.elipse(p, p.w * fx, p.h * 0.36, p.w * 0.06, p.h * 0.09, OLHO);
    P.linha(p, Math.round(p.w * (s > 0 ? 0.95 : 0.05)), Math.round(p.h * 0.72), Math.round(p.w * (s > 0 ? 0.45 : 0.55)), Math.round(p.h * 0.6), ROXO_ESC);
  };
  cubo(m, { nome: 'cranio', grupo: 'cabeca', de: [-2.2, 34.4, -9.6], ate: [2.2, 38.4, -3.2], cor: BRANCO, escala: 4, faces: { east: { pintar: lat(1) }, west: { pintar: lat(-1) } } });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.6, 34.8, -12.0], ate: [1.6, 37.4, -9.4], cor: BRANCO });
  cubo(m, { nome: 'mandibula', grupo: 'cabeca', de: [-1.5, 33.4, -11.4], ate: [1.5, 34.8, -6.0], cor: SOMBRA, faces: { up: { pintar: (p) => p.preencher('#c06070') } } });
  // Crista: lâmina que se alonga para trás e para cima a partir do topo da cabeça.
  F.tubo(m, { nome: 'crista', grupo: 'cabeca', pts: [[0, 38.6, -10.4, 2.6], [0, 39.6, -6, 3.0], [0, 40.2, -1.5, 2.6], [0, 40.0, 3.5, 1.6], [0, 39.4, 7.0, 0.5]], esp: 0.6, cor: BRANCO,
    faces: { east: { pintar: (p) => p.ret(0, p.h - 2, p.w, 1, ROXO) }, west: { pintar: (p) => p.ret(0, p.h - 2, p.w, 1, ROXO) } } });
  for (const s of [1, -1]) F.ponta(m, { nome: 'chifre_' + (s > 0 ? 'd' : 'e'), grupo: 'cabeca', a: [s * 2.0, 37.6, -5.0], b: [s * 2.8, 37.0, 0.4], r0: 1.4, r1: 0.3, n: 2, cor: SOMBRA });

  // Asas: três lâminas em leque nas costas, longas para trás, com nervuras cinza.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    [[0, 18.0, 4.0], [1, 15.0, -6.0], [2, 11.5, -15.0]].forEach(([k, comp, inc]) => {
      cubo(m, { nome: `${g}_${k}`, grupo: g, de: [s * 3.2 - 0.3, 29.6 - k * 1.2, 4.0], ate: [s * 3.2 + 0.3, 33.6 - k * 1.2, 4.0 + comp], cor: k === 2 ? SOMBRA : BRANCO, escala: 2,
        rot: [-12 + k * 9 + inc * 0, s * 30, 0], origem: [s * 3.2, 31.6 - k * 1.2, 4.0],
        faces: { east: { pintar: (p) => { for (let x = 3; x < p.w; x += 5) p.ret(x, 0, 1, p.h, '#c4b8cc'); p.ret(0, 0, p.w, 1, ROXO); } }, west: { pintar: (p) => { for (let x = 3; x < p.w; x += 5) p.ret(x, 0, 1, p.h, '#c4b8cc'); p.ret(0, 0, p.w, 1, ROXO); } }, up: { pintar: (p) => p.preencher(BRANCO) } } });
    });
  }

  // Pernas grossas listradas e pés com garras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [s * 5.0, 11.5, 1.6], raios: [3.6, 5.2, 4.2], passo: 1.0, cor: BRANCO, mundo: listras(s * 5.0, 1.6, 5, 4) });
    F.tubo(m, { nome: g + '_canela', grupo: g, pts: [[s * 5.2, 7, 2.4, 3.2], [s * 5.4, 3.0, 2.0, 2.8]], esp: 1, cor: SOMBRA,
      faces: { north: { pintar: (p) => p.ret(Math.round(p.w / 2) - 1, 0, 2, p.h, ROXO) } } });
    cubo(m, { nome: g + '_pe', grupo: g, de: [s * 5.4 - 2.2, 0, -2.4], ate: [s * 5.4 + 2.2, 2.4, 3.8], cor: BRANCO, faces: { up: { pintar: (p) => p.ret(0, Math.round(p.h * 0.6), p.w, 1, ROXO) } } });
    for (let k = 0; k < 3; k++) F.ponta(m, { nome: `${g}_unha_${k}`, grupo: g, a: [s * 5.4 + (k - 1) * 1.5, 0.9, -2.2], b: [s * 5.4 + (k - 1) * 1.7, 0.2, -4.4], r0: 1.2, r1: 0.3, n: 1, cor: SOMBRA });
  }

  // Cauda longa curvando para cima.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', pts: [[0, 15, 4.8, 4.4], [0, 11, 10, 3.8], [0, 8.6, 16, 3.2], [0, 9.6, 22, 2.4], [0, 13.6, 26.4, 1.6], [0, 19, 28.4, 0.6]], esp: 1, cor: BRANCO,
    faces: { east: { pintar: (p) => p.ret(0, Math.round(p.h * 0.5), p.w, 1, ROXO) }, west: { pintar: (p) => p.ret(0, Math.round(p.h * 0.5), p.w, 1, ROXO) } } });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', asas: [['asa_dir', 1], ['asa_esq', -1]],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'pernas', passo: 18,
  });
  return m;
}
module.exports = { montar };
