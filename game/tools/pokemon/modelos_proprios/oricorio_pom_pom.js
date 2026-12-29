'use strict';
// Oricorio (#741, estilo Pompom) — passarinho amarelo-claro de líder de torcida: corpo roliço e cabeça
// redonda quase sem pescoço, bico rosado aberto apontando para cima, olhos pretos redondos com a
// "florzinha" verde-limão em volta; topete fofo no alto e um tufo grande atrás da cabeça (amarelo com
// pontas verde-limão); no peito a marca em "V" amarelo-forte; as asas abertas para os lados terminam
// em dois pompons enormes e fofos (bolotas amarelas em cima, verde-limão embaixo); "shortinho" creme
// de babado na cintura; pose de torcida: em pé numa perna fina rosada (com um pompom verde-limão no
// tornozelo) e a outra chutada para o alto, na direção do pompom da direita da criatura.
// Geometria própria do estilo (não é o Baile recolorido). Referências: arte oficial (estilo Pompom) e
// render HOME (só olhadas).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, espelhar, elipsoide } = P;

const CORPO = '#fbf49a';
const CORPO_CL = '#fffbc6';
const CORPO_ESC = '#ece27a';
const V = '#f0d81c';
const POM = '#f6ee2c';
const POM_CL = '#fbf680';
const LIMA = '#d2ec3c';
const LIMA_ESC = '#94b41e';
const SHORT = '#fdfcf4';
const SHORT_ESC = '#e6e2cc';
const PERNA = '#eba3b0';
const PERNA_ESC = '#d4848f';
const BICO = '#f2a6b0';
const BICO_DENTRO = '#c9506a';
const PRETO = '#1c1a1a';
const D = Math.PI / 180;

// Pompom fofo: miolo e bolotas espalhadas na superfície (espiral de Fibonacci); amarelo em cima e
// verde-limão embaixo.
function pompom(m, nome, g, c, R, nb, o = {}) {
  const corDe = (y) => {
    const t = (y - c[1]) / R;
    if (t < (o.corte != null ? o.corte : -0.25)) return o.baixo || LIMA;
    return P.mistura(o.meio || POM, o.alto || POM_CL, Math.max(0, Math.min(1, (t + 0.2) / 1.2)));
    // (borda de baixo verde-limão claro; o resto amarelo-limão vivo)
  };
  elipsoide(m, { nome: nome + '_miolo', grupo: g, centro: c, raios: [R * 0.8, R * 0.8, R * 0.8], camadas: Math.max(3, Math.round(R * 1.6)), cor: o.miolo || POM, cor_topo: o.meio || POM, escala: 2 });
  const ouro = Math.PI * (3 - Math.sqrt(5));
  for (let i = 0; i < nb; i++) {
    const y = 1 - (i + 0.5) / nb * 2, r = Math.sqrt(1 - y * y), th = i * ouro;
    const p = [c[0] + Math.cos(th) * r * R * 0.78, c[1] + y * R * 0.78, c[2] + Math.sin(th) * r * R * 0.78];
    const rb = R * (0.38 + 0.06 * Math.sin(i * 2.3));
    elipsoide(m, { nome: `${nome}_${i}`, grupo: g, centro: p, raios: [rb, rb, rb], camadas: 3, cor: corDe(p[1]), escala: 2 });
  }
}

function montar() {
  const m = P.criar('oricorio_pom_pom', { semente: 7412 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 11, 0], 'raiz');
  grupo(m, 'cabeca', [0, 19, -0.6], 'corpo');
  grupo(m, 'asa_dir', [3.0, 16.6, 0.2], 'corpo');
  grupo(m, 'asa_esq', [-3.0, 16.6, 0.2], 'corpo');
  grupo(m, 'cauda', [0, 12.6, 3.0], 'corpo');
  grupo(m, 'perna_dir', [1.2, 11.0, 0.4], 'corpo');
  grupo(m, 'perna_esq', [-1.2, 11.0, 0.4], 'corpo');

  // Tronco roliço amarelo-claro com o "V" amarelo-forte no peito.
  const tr = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 15.2, 0.4], raios: [3.7, 4.2, 3.5], passo: 0.7, cor: CORPO_ESC, cor_topo: CORPO, escala: 3 });
  F.pintarCubos(m, tr.cubos, (x, y, z, face) => {
    if (face !== 'north' || z > -1) return null;
    const yv = 14.0 + Math.abs(x) * 0.9;       // braços do V subindo para os lados
    if (Math.abs(x) < 2.4 && y > yv - 0.75 && y < yv + 0.75) return V;
    return null;
  });
  // "Shortinho" creme com barra de babado.
  const sh = elipsoide(m, { nome: 'short', grupo: 'corpo', centro: [0, 11.8, 0.5], raios: [3.9, 2.1, 3.7], camadas: 4, cor: SHORT_ESC, cor_topo: SHORT, escala: 3 });
  F.pintarCubos(m, sh.cubos, (x, y, z, face) => {
    if (face === 'up' || face === 'down') return null;
    const a = Math.atan2(x, z);
    return y < 10.3 + 0.35 * Math.sin(a * 7) ? SHORT_ESC : null;
  });

  // Cabeça redonda.
  const H = [0, 21.8, -1.0];
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: H, raios: [3.9, 3.8, 3.8], passo: 0.6, cor: CORPO, cor_topo: CORPO_CL, escala: 3 });

  // Olhos pretos redondos com a florzinha verde-limão em volta, nas laterais da frente.
  const pintaOlho = (p) => {
    const cx = p.w / 2, cy = p.h / 2;
    for (let k = 0; k < 4; k++) { const a = k * Math.PI / 2 + Math.PI / 4; P.elipse(p, cx + Math.cos(a) * p.w * 0.3, cy + Math.sin(a) * p.h * 0.3, p.w * 0.2, p.h * 0.2, LIMA); }
    P.elipse(p, cx, cy, p.w * 0.3, p.h * 0.3, PRETO);
    P.elipse(p, cx - p.w * 0.08, cy - p.h * 0.1, p.w * 0.08, p.h * 0.08, '#ffffff');
  };
  const ye = H[1] + 0.5, ze = H[2] - 1.9, xe = P.lado(cab, ye, ze);
  const olho = { nome: 'olho_dir', grupo: 'cabeca', de: [xe - 0.9, ye - 1.5, ze - 1.5], ate: [xe + 0.25, ye + 1.5, ze + 1.5], cor: CORPO, semBorda: true, ruido: 0, escala: 6,
    rot: [0, 32, 0], origem: [xe, ye, ze], faces: { east: { pintar: pintaOlho } } };
  cubo(m, olho); cubo(m, espelhar(olho, 'olho_esq'));

  // Bico rosado aberto, apontando para a frente e para cima (de "grito de torcida").
  const zf = P.frente(cab, 0, H[1] - 0.4);
  const bicoRot = { rot: [-28, 0, 0], origem: [0, H[1] - 0.2, zf + 0.6] };
  cubo(m, { nome: 'bico_sup', grupo: 'cabeca', de: [-1.0, H[1] - 0.2, zf - 2.4], ate: [1.0, H[1] + 0.9, zf + 0.8], cor: BICO, faces: { down: { cor: BICO_DENTRO } }, ...bicoRot });
  cubo(m, { nome: 'bico_ponta', grupo: 'cabeca', de: [-0.6, H[1] - 0.5, zf - 3.0], ate: [0.6, H[1] + 0.5, zf - 2.2], cor: PERNA_ESC, ...bicoRot });
  cubo(m, { nome: 'bico_inf', grupo: 'cabeca', de: [-0.85, H[1] - 1.7, zf - 1.5], ate: [0.85, H[1] - 0.9, zf + 0.6], cor: BICO, faces: { up: { cor: BICO_DENTRO } }, rot: [10, 0, 0], origem: [0, H[1] - 1.0, zf + 0.6] });

  // Topete fofo no alto e o tufo grande atrás da cabeça.
  pompom(m, 'topete', 'cabeca', [0, H[1] + 4.6, H[2] - 0.2], 2.3, 12, { corte: -0.55 });
  pompom(m, 'tufo', 'cabeca', [0, H[1] + 2.4, H[2] + 3.4], 2.7, 14, { corte: -0.2 });

  // Rabinho fofo atrás.
  pompom(m, 'cauda', 'cauda', [0, 13.0, 4.0], 1.6, 7, { corte: -0.2, meio: CORPO, alto: CORPO_CL, baixo: LIMA, miolo: CORPO });

  // Asas abertas para os lados (braço curto amarelo-claro) com os pompons enormes.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    F.tuboC(m, { nome: g + '_braco', grupo: g, esp: 0.7, cor: CORPO, pts: [[3.0 * s, 16.6, 0.2, 2.4], [6.2 * s, 18.0, 0.0, 2.2], [9.0 * s, 19.0, -0.2, 2.0]] });
    pompom(m, g + '_pompom', g, [13.4 * s, 19.6, -0.4], 5.4, 26, { corte: -0.6 });
  }

  // Perna de apoio (−X): fina, rosada, com o pompom verde-limão no tornozelo e três dedos + esporão.
  F.tuboC(m, { nome: 'perna_esq', grupo: 'perna_esq', esp: 1, cor: PERNA, pts: [[-1.2, 11.0, 0.4, 0.8], [-1.0, 5.6, 0.4, 0.7], [-0.9, 0.6, 0.2, 0.7]] });
  pompom(m, 'tornozelo', 'perna_esq', [-1.0, 3.4, 0.3], 1.5, 8, { corte: 10, baixo: LIMA, meio: LIMA, alto: LIMA, miolo: LIMA });
  const pe = [
    { nome: 'dedo_esq_1', grupo: 'perna_esq', de: [-1.25, 0, -2.4], ate: [-0.55, 0.6, 0.6], cor: PERNA },
    { nome: 'dedo_esq_2', grupo: 'perna_esq', de: [-0.75, 0, -1.9], ate: [-0.15, 0.6, 0.4], cor: PERNA, rot: [0, -28, 0], origem: [-0.9, 0, 0.3] },
    { nome: 'dedo_esq_3', grupo: 'perna_esq', de: [-1.65, 0, -1.9], ate: [-1.05, 0.6, 0.4], cor: PERNA, rot: [0, 28, 0], origem: [-0.9, 0, 0.3] },
    { nome: 'dedo_esq_4', grupo: 'perna_esq', de: [-1.2, 0, 0.4], ate: [-0.6, 0.6, 1.6], cor: PERNA_ESC },
  ];
  pe.forEach(c => cubo(m, c));

  // Perna chutada (+X): sobe para a frente e para fora, pé rosado aberto perto do pompom.
  F.tuboC(m, { nome: 'perna_dir', grupo: 'perna_dir', esp: 1, cor: PERNA, pts: [[1.2, 11.0, 0.4, 0.8], [3.4, 13.2, -1.4, 0.75], [5.8, 15.8, -2.6, 0.7], [7.0, 17.4, -3.0, 0.7]] });
  [[-30, 0], [0, 1], [30, 2]].forEach(([g, i]) => {
    const a = (40 + g) * D, L = 2.2;
    const b = [7.0 + Math.sin(a) * L * 0.5, 17.4 + Math.cos(a) * L, -3.0 - 0.4];
    F.tuboC(m, { nome: 'dedo_dir_' + i, grupo: 'perna_dir', esp: 1, cor: PERNA, pts: [[7.0, 17.4, -3.0, 0.55], [b[0], b[1], b[2], 0.45]] });
  });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', asas: [['asa_dir', 1], ['asa_esq', -1]],
    pernas: [['perna_esq', 1]], andar: 'pulo', passo: 14, voa: true,
  });
  // Desmaio próprio: cai de costas (os pompons ficam deitados no chão dos dois lados, corpo entre eles,
  // pernas para o alto) em vez de tombar de lado apoiado num pompom.
  m.animacoes = m.animacoes.filter(x => x.nome !== 'faint');
  const zmax = P.caixa(m).max[2];
  P.animacao(m, 'faint', 1.2, false, [
    P.rot('raiz', [[0, 0, 0, 0], [0.25, -8, 0, 0], [0.8, 86, 0, 0], [1.2, 84, 0, 0]]),
    P.pos('raiz', [[0, 0, 0, 0], [0.25, 0, 0, 0], [0.8, 0, zmax * 1.0, 0], [1.2, 0, zmax * 0.98, 0]]),
    P.rot('cabeca', [[0, 0, 0, 0], [0.8, -10, 0, 0], [1.2, -10, 0, 0]]),
  ]);
  return m;
}
module.exports = { montar };
