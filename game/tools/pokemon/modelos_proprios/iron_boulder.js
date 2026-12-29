'use strict';
// Iron Boulder (#1022) — robô paradoxo (Terrakion futurista), quadrúpede: corpo de metal cinza brilhante;
// casco marrom-escuro arredondado que envolve a cabeça e corre pelo dorso (rebordo grosso em volta do rosto);
// rosto cinza com olhos amarelos afiados sob viseira escura em "W"; lâminas de energia laranja chapadas e
// angulosas ("<" e ">") dos dois lados do capacete, como na arte (não chifres de carneiro); pernas grossas cinza abertas, cada uma com faixa de energia
// laranja brilhante perto do casco preto; aleta laranja e espinho cinza na traseira.
// Referência: arte oficial #1022 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : (Array.isArray(o.cor) ? o.cor[Math.min(i, o.cor.length - 1)] : o.cor);
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});
const { cubo, grupo, elipsoide } = P;

const CINZA = '#b8bcc4';
const CINZA_CLARO = '#d8dce2';
const CINZA_ESC = '#8a8e98';
const MARROM = '#4a3a34';
const MARROM_CLARO = '#4c3c36';
const LARANJA = '#ffb238';
const AMARELO = '#ffe680';
const PRETO = '#26262c';

function montar() {
  const m = P.criar('iron_boulder', { semente: 1022 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 10, 2], 'raiz');
  grupo(m, 'cabeca', [0, 13, -5], 'corpo');
  grupo(m, 'cauda', [0, 13, 8.4], 'corpo');
  for (const [n, x, z] of [['pata_de_dir', 5, -3], ['pata_de_esq', -5, -3], ['pata_tr_dir', 5, 6.4], ['pata_tr_esq', -5, 6.4]]) grupo(m, n, [x, 10, z], 'corpo');

  // Corpo de metal e casco marrom pelo dorso.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 12.4, 2.2], raios: [6.0, 5.2, 6.6], passo: 1.0, cor: CINZA_ESC, cor_topo: CINZA_CLARO });
  elipsoide(m, { nome: 'dorso', grupo: 'corpo', centro: [0, 15.4, 2.6], raios: [4.8, 2.8, 6.0], passo: 0.9, chao: 15.0, cor: MARROM, cor_topo: MARROM_CLARO });

  // Cabeça: casco marrom grande envolvendo, rosto cinza saliente, olhos amarelos.
  elipsoide(m, { nome: 'casco', grupo: 'cabeca', centro: [0, 15.5, -5.5], raios: [7, 7.2, 5.4], passo: 1.0, cor: MARROM, cor_topo: MARROM_CLARO });
  // rebordo do rosto (anel claro) e rosto cinza na frente do casco
  const zr = -10.6;
  cubo(m, { nome: 'rebordo', grupo: 'cabeca', de: [-5.2, 9.4, zr - 0.6], ate: [5.2, 19.6, zr + 1.6], cor: MARROM_CLARO });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-3.8, 10, zr - 2.4], ate: [3.8, 18.6, zr], cor: CINZA, escala: 4, faces: { north: { pintar: (p) => {
    p.preencher(MARROM);
    // rosto oval cinza dentro do anel escuro do capacete
    for (let y = 0; y < p.h; y++) { const t = (y - p.h * 0.52) / (p.h * 0.5), w = Math.sqrt(Math.max(0, 1 - t * t)) * p.w * 0.5;
      p.ret(Math.round(p.w / 2 - w), y, Math.round(w * 2), 1, P.mistura ? P.mistura(CINZA_CLARO, CINZA_ESC, y / p.h) : (y < p.h / 2 ? CINZA_CLARO : CINZA)); }
    for (const s of [-1, 1]) {
      const cx = p.w * (0.5 + s * 0.24), cy = p.h * 0.34;
      for (let k = 0; k < 4; k++) p.ret(Math.round(cx - p.w * 0.12 + (s > 0 ? k : -k) * 0 ), Math.round(cy + k * 0.6 - 1), Math.round(p.w * 0.22) - k, 1, k < 2 ? PRETO : AMARELO);
      P.elipse(p, cx, cy + 1.5, p.w * 0.07, p.h * 0.045, AMARELO);
    }
    p.retf(0.5, 0.05, 0.02, 0.5, CINZA_ESC);
  } } } });
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-2.6, 10.0, zr - 3.0], ate: [2.6, 12.6, zr - 1.8], cor: CINZA_CLARO, escala: 4, faces: { north: { pintar: (p) => {
    // boca em arco para baixo (cara brava)
    for (let u = 1; u < p.w - 1; u++) { const t = (u - p.w / 2) / (p.w / 2); p.ret(u, Math.round(p.h * 0.35 + t * t * p.h * 0.3), 1, 2, PRETO); }
  } } } });
  // Viseira angular escura sobre os olhos (crista em "W" do capacete que desce até o rosto).
  for (const s of [1, -1]) {
    cubo(m, { nome: 'viseira_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [s > 0 ? 0 : -4.4, 16.2, zr - 3.0], ate: [s > 0 ? 4.4 : 0, 17.6, zr - 2.0],
      cor: PRETO, rot: [0, 0, s * 16], origem: [0, 17.4, zr - 2.5] });
  }
  // crista escura no alto da cabeça: três pontas em "W" (capacete)
  for (const [x, h, inc] of [[-2.4, 3.0, 22], [0, 4.0, 0], [2.4, 3.0, -22]]) {
    cubo(m, { nome: 'crista_' + (x < 0 ? 'e' : x > 0 ? 'd' : 'c'), grupo: 'cabeca', de: [x - 1.3, 20.6, -11.2], ate: [x + 1.3, 20.6 + h, -8.6],
      cor: MARROM, rot: [-22, 0, inc], origem: [x, 20.6, -9.9] });
  }
  // Lâminas de energia laranja (não chifre de carneiro): uma de cada lado do capacete, chapadas, em
  // "<" e ">" angulosos — braço de cima sobe até a crista, braço de baixo desce para a frente passando
  // pela bochecha; borda interna marrom-escura.
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    // lâminas retas e chapadas: cada braço é um triângulo afiado (largo no vértice, ponta fina), o de baixo
    // aponta para a frente — faca, não chifre
    const vert = [s * 9.0, 20.2, -12.6];
    const cima = [s * 4.6, 23.6, -9.8], baixo = [s * 7.6, 13.4, -17.0];
    F.tuboC(m, { nome: 'lamina_' + n + '_c', grupo: 'cabeca', pts: [[...cima, 0.5], [...vert, 5.6]], cor: LARANJA, esp: 0.4, semBorda: true });
    F.tuboC(m, { nome: 'lamina_' + n + '_b', grupo: 'cabeca', pts: [[...vert, 5.6], [...baixo, 0.5]], cor: LARANJA, esp: 0.4, semBorda: true });
    F.tuboC(m, { nome: 'lamina_' + n + '_bc', grupo: 'cabeca', pts: [[cima[0] + s * 0.5, cima[1] - 1.4, cima[2] - 0.3, 0.3], [vert[0] - s * 0.9, vert[1], vert[2] - 0.3, 1.8]], cor: AMARELO, esp: 0.3, semBorda: true });
    F.tuboC(m, { nome: 'lamina_' + n + '_bb', grupo: 'cabeca', pts: [[vert[0] - s * 0.9, vert[1], vert[2] - 0.3, 1.8], [baixo[0] - s * 0.2, baixo[1] + 1.6, baixo[2] - 0.2, 0.3]], cor: AMARELO, esp: 0.3, semBorda: true });
  }

  // Pernas grossas, abertas, faixa de energia laranja e casco preto.
  const pata = (g, x, z) => {
    const s = Math.sign(x);
    cubo(m, { nome: g + '_coxa', grupo: g, de: [x - 2.2, 6, z - 2.2], ate: [x + 2.2, 11, z + 2.2], cor: CINZA, rot: [0, 0, s * 14], origem: [x, 10, z] });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x + s * 1.2 - 2.0, 1.4, z - 2.0], ate: [x + s * 1.2 + 2.0, 7, z + 2.0], cor: CINZA_CLARO, escala: 3,
      faces: { north: { pintar: (p) => p.retf(0, 0.55, 1, 0.3, LARANJA) }, east: { pintar: (p) => p.retf(0, 0.55, 1, 0.3, LARANJA) }, west: { pintar: (p) => p.retf(0, 0.55, 1, 0.3, LARANJA) }, south: { pintar: (p) => p.retf(0, 0.55, 1, 0.3, LARANJA) } } });
    // faixa de energia saliente (anel laranja aberto)
    cubo(m, { nome: g + '_energia', grupo: g, de: [x + s * 1.2 - 2.8, 1.8, z - 2.8], ate: [x + s * 1.2 + 2.8, 4.8, z + 2.8], cor: LARANJA, semBorda: true, escala: 3,
      pintar: (p) => { p.retf(0, 0.38, 1, 0.24, AMARELO); p.retf(0.2, 0, 0.12, 1, AMARELO); p.retf(0.68, 0, 0.12, 1, AMARELO); } });
    cubo(m, { nome: g + '_casco', grupo: g, de: [x + s * 1.2 - 2.2, 0, z - 2.6], ate: [x + s * 1.2 + 2.2, 1.6, z + 2.2], cor: PRETO });
  };
  pata('pata_de_dir', 5, -3); pata('pata_de_esq', -5, -3); pata('pata_tr_dir', 5, 6.4); pata('pata_tr_esq', -5, 6.4);

  // Traseira: espinho cinza e aleta laranja em raio.
  tubo(m, { nome: 'espinho', grupo: 'cauda', pts: [[0, 13, 8.4, 2], [0, 13.6, 10.8, 1.2], [0, 14, 12.4, 0.4]], cor: CINZA_CLARO, esp: 1 });
  cubo(m, { nome: 'aleta_1', grupo: 'cauda', de: [-0.4, 15.8, 7.0], ate: [0.4, 18.0, 8.6], cor: LARANJA, rot: [-25, 0, 0], origem: [0, 15.8, 7.8] });
  cubo(m, { nome: 'aleta_2', grupo: 'cauda', de: [-0.4, 17.4, 7.8], ate: [0.4, 18.8, 10.0], cor: LARANJA, rot: [20, 0, 0], origem: [0, 18.0, 8.8] });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 20,
    pernas: [['pata_de_dir', 1], ['pata_de_esq', -1], ['pata_tr_dir', -1], ['pata_tr_esq', 1]],
  });
  // Desmaio: em vez de rolar de lado (as lâminas, bem mais largas que o corpo, entrariam no chão ou
  // deixariam o corpo suspenso), desaba de barriga: o corpo desce, as patas abrem para os lados, tomba um
  // pouco de lado e a cabeça pende.
  const fnt = m.animacoes.find((a) => a.nome === 'faint');
  const L = (g, canal, fim) => ({ grupo: g, canal, chaves: [[0, 0, 0, 0], [0.8, ...fim], [1.2, ...fim]], interpolacao: 'linear' });
  fnt.canais = [L('raiz', 'rotation', [0, 0, 12]), L('raiz', 'position', [0, 1.6, 0]), L('corpo', 'position', [0, -5.2, 0]), L('cabeca', 'rotation', [-14, 0, 0]),
    L('pata_de_dir', 'rotation', [0, 0, 68]), L('pata_tr_dir', 'rotation', [0, 0, 68]), L('pata_de_esq', 'rotation', [0, 0, -68]), L('pata_tr_esq', 'rotation', [0, 0, -68])];
  return m;
}
module.exports = { montar };
