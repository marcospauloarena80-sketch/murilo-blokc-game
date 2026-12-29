'use strict';
// Castform (#351, forma normal) — cabeça esférica cinza-lilás com a "gota" curva no alto (sobe e enrola
// a ponta para trás), máscara branca larga em volta dos olhos com o "bico" cinza descendo no meio e um
// sorrisinho embaixo; olhos grandes pretos com brilho; sob a cabeça, duas bolotas lado a lado (base) e a
// barbatana pontuda saindo atrás, à esquerda. Referências: arte oficial #351 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide } = P;

const CINZA = '#e6e2ee';
const CINZA_CLARO = '#f1eef6';
const CINZA_ESC = '#c6c0d6';
const BRANCO = '#ffffff';
const OLHO = '#17161d';
const TRACO = '#6d6782';
const CONTORNO = '#a49eb8';
const NARIZ = '#cfc9dd';

// Pinta as faces laterais (north/south/east/west) dos cubos dados em coordenadas de mundo: fn(x, y, z)
// devolve a cor do ponto (ou null = mantém). Serve para pintar padrões que atravessam as fatias.
function pintarMundo(m, cubos, fn) {
  const set = new Set(cubos);
  for (const f of m._faces) {
    if (!set.has(f.registro) || !['north', 'south', 'east', 'west'].includes(f.face)) continue;
    const r = f.registro, [x0, y0, z0] = r.from, [x1, y1, z1] = r.to, face = f.face;
    f.pintar = (p) => {
      for (let j = 0; j < p.h; j++) for (let i = 0; i < p.w; i++) {
        const u = (i + 0.5) / p.w, y = y1 - (j + 0.5) / p.h * (y1 - y0);
        let x, z;
        if (face === 'north') { x = x1 - u * (x1 - x0); z = z0; }
        else if (face === 'south') { x = x0 + u * (x1 - x0); z = z1; }
        else if (face === 'east') { x = x1; z = z1 - u * (z1 - z0); }
        else { x = x0; z = z0 + u * (z1 - z0); }
        const c = fn(x, y, z);
        if (c) p.px(i, j, c);
      }
    };
  }
}

function montar() {
  const m = P.criar('castform', { semente: 351 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 0, 0], 'raiz');
  grupo(m, 'cabeca', [0, 8, 0], 'corpo');
  grupo(m, 'gota', [0, 21.2, 0.6], 'cabeca');
  grupo(m, 'cauda', [-2.2, 4.8, 2.6], 'corpo');

  // Cabeça: esfera grande; máscara branca, bico cinza e boca pintados direto na superfície.
  const C = [0, 14.4, 0], R = [7.6, 7.0, 7.4];
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: C, raios: R, passo: 0.6, cor: CINZA, cor_topo: CINZA_CLARO, escala: 3 });
  // ombros da cúpula: segundo elipsoide mais largo no alto deixa o topo arredondado (não afunila).
  const cup = elipsoide(m, { nome: 'cab_cupula', grupo: 'cabeca', centro: [0, C[1] + 2.4, 0.3], raios: [6.9, 4.7, 6.6], passo: 0.6, cor: CINZA, cor_topo: CINZA_CLARO, escala: 2 });
  void cup;
  const D = Math.PI / 180;
  pintarMundo(m, cab.cubos, (x, y, z) => {
    const az = Math.atan2(x - C[0], -(z - C[2])) / D;           // 0 = frente, + = direita (+X)
    const el = Math.asin(Math.max(-1, Math.min(1, (y - C[1]) / R[1]))) / D;
    const base = P.mistura(CINZA_ESC, CINZA_CLARO, Math.max(0, Math.min(1, (y - (C[1] - R[1])) / (2 * R[1]) * 1.1)));
    // máscara: faixa branca larga atravessando o rosto (≈ 40% da altura), topo ondulado subindo nos
    // lados, contornada por um traço lilás como a linha da arte.
    const g = (c, w) => Math.exp(-Math.pow((Math.abs(az) - c) / w, 2));
    const topo = 9 + 14 * g(36, 30), fundo = -12 - 14 * g(34, 30) + 10 * Math.max(0, (Math.abs(az) - 70) / 18);
    const lim = Math.abs(az) < 88;
    const dentro = (d) => lim && el < topo - d && el > fundo + d && Math.abs(az) < 88 - d * 1.5;
    // narizinho pontudo cinza-lilás logo abaixo dos olhos (triângulo com a ponta para baixo)
    const nariz = el < -4 && el > -19 && Math.abs(az) < (el + 19) * 0.55;
    // sorriso logo abaixo do nariz
    const boca = Math.abs(az) < 10 && Math.abs(el - (-22.5 + az * az * 0.03)) < 1.3;
    if (boca) return TRACO;
    if (nariz) return Math.abs(az) > (el + 19) * 0.55 - 1.6 ? CONTORNO : NARIZ;
    if (dentro(1.6)) return BRANCO;
    if (dentro(0)) return CONTORNO;
    return base;
  });

  // Olhos: placas pretas ovais encostadas na esfera, viradas para fora (giro em Y = −azimute).
  const olho = (s) => {
    const x = 3.9 * s, y = C[1] + 0.3, z = P.frente(cab, x, y) - 0.1;
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [x - 1.7, y - 2.1, z - 0.3], ate: [x + 1.7, y + 2.1, z + 1.6], cor: BRANCO, semBorda: true, ruido: 0, escala: 6,
      rot: [0, -30 * s, 0], origem: [x, y, z], faces: { north: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, OLHO);
        P.elipse(p, p.w * 0.4, p.h * 0.32, p.w * 0.2, p.h * 0.16, '#ffffff');
        P.elipse(p, p.w * 0.62, p.h * 0.68, p.w * 0.08, p.h * 0.06, '#9a98a8');
      } } } });
  };
  olho(1); olho(-1);

  // Gota/crista em vírgula, separada da cabeça: bolota no alto e cauda fina que sobe e enrola para trás.
  elipsoide(m, { nome: 'gota_bola', grupo: 'gota', centro: [0, 23.0, 1.2], raios: [1.8, 1.7, 1.8], camadas: 4, cor: CINZA, cor_topo: CINZA_CLARO, escala: 2 });
  const pts = [];
  for (let i = 0; i <= 9; i++) {
    const t = i / 9;
    pts.push({ x: -2.6 * Math.pow(t, 2.2), y: 23.2 + 6.4 * Math.sin(t * Math.PI * 0.42) / Math.sin(Math.PI * 0.42), z: 0.2 - 1.4 * Math.sin(t * Math.PI) + 6.4 * Math.pow(t, 2.6), w: 1.7 * Math.pow(1 - t, 0.9) + 0.3 });
  }
  for (let i = 0; i < pts.length - 1; i++) {
    const a = pts[i], b = pts[i + 1];
    const dx = b.x - a.x, dy = b.y - a.y, dz = b.z - a.z, L = Math.hypot(dx, dy, dz), cx = (a.x + b.x) / 2, cy = (a.y + b.y) / 2, cz = (a.z + b.z) / 2, w = (a.w + b.w) / 2;
    const ang = Math.atan2(dz, dy) / D, angZ = Math.atan2(-dx, Math.hypot(dy, dz)) / D;
    cubo(m, { nome: 'gota_' + i, grupo: 'gota', de: [cx - w * 0.9, cy - L / 2 - 0.25, cz - w * 0.75], ate: [cx + w * 0.9, cy + L / 2 + 0.25, cz + w * 0.75], cor: i < 2 ? CINZA : CINZA_CLARO,
      rot: [ang, 0, angZ], origem: [cx, cy, cz] });
  }

  // Base: pescoço curto e duas bolotas lado a lado.
  elipsoide(m, { nome: 'pescoco', grupo: 'corpo', centro: [0, 7.6, 0.4], raios: [4.2, 2.2, 3.8], camadas: 3, cor: CINZA_ESC, cor_topo: CINZA });
  for (const s of [1, -1]) elipsoide(m, { nome: s > 0 ? 'bola_dir' : 'bola_esq', grupo: 'corpo', centro: [2.7 * s, 3.7, -0.6], raios: [3.4, 3.7, 3.5], passo: 0.9, cor: CINZA_ESC, cor_topo: CINZA, escala: 2 });

  // Barbatana pontuda atrás, à esquerda (−X, +Z), levemente erguida.
  const inc = { rot: [-18, 38, 0], origem: [-2.2, 4.8, 2.6] };
  cubo(m, { nome: 'cauda_1', grupo: 'cauda', de: [-3.4, 3.6, 2.2], ate: [-1.0, 6.4, 5.8], cor: CINZA, ...inc });
  cubo(m, { nome: 'cauda_2', grupo: 'cauda', de: [-3.0, 4.2, 5.8], ate: [-1.4, 6.0, 8.2], cor: CINZA, ...inc });
  cubo(m, { nome: 'cauda_3', grupo: 'cauda', de: [-2.6, 4.8, 8.2], ate: [-1.8, 5.6, 9.8], cor: CINZA_CLARO, ...inc });

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['gota'], andar: 'flutuar' });
  return m;
}
module.exports = { montar };
