'use strict';
// Silvally (#773) — quimera quadrúpede: dianteira coberta por juba branca desgrenhada (peito e ombros),
// pescoço alto e cabeça branca com elmo branco de bico pontudo, máscara grafite com marcas VERMELHAS em volta
// dos olhos (olhos na cor da Memória), disco da Memória de cada lado, focinho grafite com boca aberta; capuz
// BRANCO alto atrás da cabeça com três penas longas varridas para trás; patas dianteiras verde-escuras terminando em garras de ave;
// traseira preta-acinzentada com manchas roxas, patas de felino; cauda com barbatana larga de peixe (faixa
// azul-marinho no alto, membrana em lóbulos embaixo). A Memória muda SÓ penas, membrana da barbatana, olhos e
// disco; capuz branco, faixa marinho e máscara vermelha são iguais em todas as formas.
// Referência: arte oficial #773 (só olhada).
//
// API estável (reutilizada pela frente MODELOS-A): montar({ tipo = 'normal', nome = 'silvally' }).
// PALETAS[tipo] = { crista, crista_esc, olho, disco? } — crista = penas e membrana da cauda; disco (opcional) = disco lateral.
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const PALETAS = {
  normal: { crista: '#eceff3', crista_esc: '#c6cbd4', olho: '#ff6a78', disco: '#b4b9c4' },
  fighting: { crista: '#a8402c', crista_esc: '#6e2418', olho: '#d4583a' },
  flying: { crista: '#b8a8f2', crista_esc: '#8a78d0', olho: '#c8b8ff' },
  poison: { crista: '#b45ab8', crista_esc: '#84388a', olho: '#d070d8' },
  ground: { crista: '#e2c46e', crista_esc: '#b89a48', olho: '#f0d480' },
  rock: { crista: '#c2ac58', crista_esc: '#8e7c3a', olho: '#d8c470' },
  bug: { crista: '#b2c42a', crista_esc: '#84941a', olho: '#c8dc40' },
  ghost: { crista: '#7e66a8', crista_esc: '#56447c', olho: '#a088d0' },
  steel: { crista: '#8a96ae', crista_esc: '#5e6a84', olho: '#b4c0d8' },
  fire: { crista: '#f28a3a', crista_esc: '#c85e1e', olho: '#ffa050' },
  water: { crista: '#6c96f0', crista_esc: '#4a6ec8', olho: '#88b0ff' },
  grass: { crista: '#7cca56', crista_esc: '#56a03a', olho: '#98e070' },
  electric: { crista: '#f6d438', crista_esc: '#d0a81c', olho: '#ffe460' },
  psychic: { crista: '#f6648e', crista_esc: '#cc4068', olho: '#ff88aa' },
  ice: { crista: '#9cdcdc', crista_esc: '#6eb4b4', olho: '#b8f0f0' },
  dragon: { crista: '#7848f0', crista_esc: '#5028c0', olho: '#9a70ff' },
  dark: { crista: '#46454c', crista_esc: '#2a292e', olho: '#a8a4b4' },
  fairy: { crista: '#f0a2b6', crista_esc: '#d07890', olho: '#ffb8cc' },
};

const BRANCO = '#f2f3f6';
const BRANCO_SOMBRA = '#cfd2da';
const PRATA = '#b4b9c4';
const PRATA_ESC = '#7e8492';
const GRAFITE = '#4a4950';
const VERMELHO = '#dc2f45';
const MARINHO = '#24508c';
const MARINHO_ESC = '#173866';
const CINZA_PONTA = '#aeb3be';
const PRETO = '#3b3a3e';
const PRETO_ESC = '#28272b';
const ROXO = '#6a5a9a';
const VERDE = '#4e6c5a';
const VERDE_ESC = '#33493c';
const BOCA = '#5a1e2a';
const LINGUA = '#d8607a';

function franja(p, c, passo = 4, alt = 3) {
  for (let x = 0; x < p.w; x++) { const h = alt - Math.abs((x % passo) - passo / 2) * (alt / (passo / 2)); p.ret(x, p.h - Math.round(h) - 1, 1, Math.round(h) + 1, c); }
}

function montar(o = {}) {
  const tipo = o.tipo || 'normal';
  const pal = PALETAS[tipo];
  if (!pal) throw new Error('tipo de Silvally desconhecido: ' + tipo);
  const disco = pal.disco || pal.crista;
  const m = P.criar(o.nome || 'silvally', { semente: 773 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 15, 4], 'raiz');
  grupo(m, 'cabeca', [0, 27, -5], 'corpo');
  grupo(m, 'crista', [0, 32, -5], 'cabeca');
  grupo(m, 'perna_fd', [4, 15, -3], 'corpo');
  grupo(m, 'perna_fe', [-4, 15, -3], 'corpo');
  grupo(m, 'perna_td', [4, 15, 11], 'corpo');
  grupo(m, 'perna_te', [-4, 15, 11], 'corpo');
  grupo(m, 'cauda', [0, 17, 15], 'corpo');

  // Traseira preta com manchas roxas (padrão no mundo, atravessa as fatias).
  const manchas = [[4.8, 14, 10], [-4.8, 13, 11], [5, 17, 6], [-5, 17.5, 6.5], [4.6, 12, 13.5], [-4.6, 15.5, 13]];
  const mundoManchas = (x, y, z) => {
    for (const [mx, my, mz] of manchas) if (Math.sign(x) === Math.sign(mx) && Math.hypot(y - my, z - mz) < 1.6) return ROXO;
    return null;
  };
  elipsoide(m, { nome: 'traseira', grupo: 'corpo', centro: [0, 15.5, 8.5], raios: [5.4, 4.8, 7.6], passo: 1.2, cor: PRETO_ESC, cor_topo: PRETO, mundo: mundoManchas });

  // Peito e juba branca desgrenhada.
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 18, -1.5], raios: [6.6, 6.4, 5.8], passo: 1.1, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
  for (let i = 0; i < 7; i++) {
    const a = (i / 6 - 0.5) * 2; // -1..1 em x
    const x = a * 5.6, z = -5.2 + Math.abs(a) * 2.4;
    cubo(m, { nome: 'tufo_' + i, grupo: 'corpo', de: [x - 1.4, 9.0 + Math.abs(a) * 1.5, z - 1.2], ate: [x + 1.4, 15, z + 1.4], cor: BRANCO, rot: [8, 0, a * 10], origem: [x, 15, z],
      faces: { north: { pintar: (p) => franja(p, BRANCO_SOMBRA, 3, 2) } } });
  }
  // Pescoço alto e branco.
  cubo(m, { nome: 'pescoco', grupo: 'cabeca', de: [-3.2, 19, -7.4], ate: [3.2, 29, -1.2], cor: BRANCO, rot: [-14, 0, 0], origem: [0, 22, -4],
    faces: { north: { pintar: (p) => franja(p, BRANCO_SOMBRA, 3, 2) } } });

  // Cabeça: crânio branco arredondado, elmo branco com bico pontudo sobre a cara, máscara grafite com as marcas
  // vermelhas em volta dos olhos (olhos na cor da Memória), disco da Memória de cada lado, focinho grafite.
  elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 29.6, -7.6], raios: [3.3, 3.0, 4.1], passo: 0.9, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
  cubo(m, { nome: 'elmo', grupo: 'cabeca', de: [-3.5, 31.4, -11.8], ate: [3.5, 33.2, -4.4], cor: BRANCO, faces: { up: { pintar: (p) => p.ret(Math.floor(p.w / 2) - 1, 0, 2, p.h, BRANCO_SOMBRA) } } });
  F.ponta(m, { nome: 'elmo_ponta', grupo: 'cabeca', a: [0, 32.4, -11.0], b: [0, 29.4, -15.6], r0: 5.6, r1: 1.0, esp: 0.36, n: 3, curva: [0, -0.6, 0], cor: (k) => (k < 2 ? BRANCO : BRANCO_SOMBRA) });
  const pintaMascara = (p) => {
    for (const fx of [0.24, 0.76]) {
      const cx = p.w * fx, s = fx < 0.5 ? -1 : 1;
      P.elipse(p, cx, p.h * 0.44, p.w * 0.21, p.h * 0.4, VERMELHO); // marca vermelha em volta do olho
      for (let y = Math.round(p.h * 0.55); y < p.h; y++) p.ret(Math.round(cx - s * p.w * 0.05 - 1), y, 3, 1, VERMELHO); // lágrima descendo
      P.elipse(p, cx + s * p.w * 0.02, p.h * 0.42, p.w * 0.12, p.h * 0.24, PRETO_ESC);
      P.elipse(p, cx + s * p.w * 0.02, p.h * 0.42, p.w * 0.085, p.h * 0.17, pal.olho);
      p.ret(Math.round(cx + s * p.w * 0.02 - 1), Math.round(p.h * 0.3), 2, 2, '#ffffff');
    }
    p.ret(Math.round(p.w * 0.47), 0, Math.round(p.w * 0.06), Math.round(p.h * 0.3), VERMELHO); // ponta da máscara no meio da testa
  };
  const pintaMascaraLado = (frente) => (p) => { // faixa vermelha do olho para trás, com o canto do olho
    p.ret(0, Math.round(p.h * 0.18), p.w, Math.round(p.h * 0.5), VERMELHO);
    P.elipse(p, frente ? p.w * 0.22 : p.w * 0.78, p.h * 0.42, p.w * 0.16, p.h * 0.2, pal.olho);
  };
  cubo(m, { nome: 'viseira', grupo: 'cabeca', de: [-3.2, 27.0, -12.4], ate: [3.2, 31.6, -10.2], cor: GRAFITE, escala: 6, semBorda: true,
    faces: { north: { pintar: pintaMascara }, east: { pintar: pintaMascaraLado(false) }, west: { pintar: pintaMascaraLado(true) } } });
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'marca_dir' : 'marca_esq', grupo: 'cabeca', de: [s > 0 ? 2.7 : -3.5, 28.6, -10.6], ate: [s > 0 ? 3.5 : -2.7, 30.4, -8.0], cor: VERMELHO, semBorda: true });
  // focinho grafite com narinas, boca aberta e queixo branco
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-2.1, 26.4, -14.6], ate: [2.1, 28.6, -11.0], cor: GRAFITE, escala: 4, faces: { north: { pintar: (p) => { for (const fx of [0.3, 0.7]) P.elipse(p, p.w * fx, p.h * 0.3, p.w * 0.08, p.h * 0.12, PRETO_ESC); } } } });
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-1.9, 25.2, -14.0], ate: [1.9, 26.6, -10.8], cor: BOCA, faces: { up: { pintar: (p) => p.ret(1, Math.floor(p.h * 0.3), p.w - 2, Math.ceil(p.h * 0.5), LINGUA) } } });
  cubo(m, { nome: 'queixo', grupo: 'cabeca', de: [-1.8, 24.0, -13.4], ate: [1.8, 25.4, -10.2], cor: BRANCO, rot: [10, 0, 0], origem: [0, 25, -10.6] });
  // placas brancas recortadas das bochechas (descem pelos lados da cara)
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'bochecha_dir' : 'bochecha_esq', grupo: 'cabeca', a: [s * 2.9, 28.4, -9.4], b: [s * 3.4, 23.6, -11.6], r0: 1.4, r1: 0.3, esp: 2.6, n: 2, cor: BRANCO });
  // disco da Memória de cada lado da cabeça
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'parafuso_dir' : 'parafuso_esq', grupo: 'cabeca', de: [s > 0 ? 3.2 : -4.0, 27.8, -8.4], ate: [s > 0 ? 4.0 : -3.2, 31.0, -5.2], cor: BRANCO, escala: 6, semBorda: true,
    faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, PRATA_ESC); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.38, p.h * 0.38, disco); for (let k = -1; k <= 1; k++) p.ret(Math.round(p.w * 0.3), Math.round(p.h / 2 + k * p.h * 0.18), Math.round(p.w * 0.4), 1, PRATA_ESC); } } } });

  // Capuz BRANCO (igual em todas as formas): placa alta atrás da cabeça, abas laterais que emolduram a cara e
  // placas pontudas no alto; as três penas longas, varridas para trás, levam a cor da Memória.
  const pintCapuz = (p) => { p.ret(0, 0, p.w, Math.max(1, Math.round(p.h * 0.12)), BRANCO_SOMBRA); };
  cubo(m, { nome: 'capuz', grupo: 'crista', de: [-4.2, 31.0, -6.4], ate: [4.2, 38.4, -3.4], cor: BRANCO, rot: [-22, 0, 0], origem: [0, 32, -5], faces: { north: { pintar: pintCapuz } } });
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'capuz_aba_dir' : 'capuz_aba_esq', grupo: 'crista', de: [s > 0 ? 3.3 : -5.3, 26.0, -8.0], ate: [s > 0 ? 5.3 : -3.3, 35.0, -3.4], cor: BRANCO, rot: [-12, 0, s * -10], origem: [s * 4.3, 32, -5],
    faces: { north: { pintar: (p) => franja(p, BRANCO_SOMBRA, 3, 2) } } });
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'capuz_placa_dir' : 'capuz_placa_esq', grupo: 'crista', a: [s * 3.0, 33.4, -6.6], b: [s * 3.6, 40.2, -11.2], r0: 2.4, r1: 0.3, esp: 1.8, n: 3, curva: [0, 0, 1.4], cor: (k) => (k < 2 ? BRANCO : BRANCO_SOMBRA) });
  // penas em folha (largas no meio, pontudas), varridas para trás quase paralelas
  [[38.2, -4.4, 48.6, 7.4], [36.4, -3.4, 43.6, 12.8], [34.6, -2.6, 38.4, 16.6]].forEach(([y0, z0, y1, z1], i) => {
    const larg = [0.55, 0.95, 1.0, 0.8, 0.45, 0.15];
    const pts = larg.map((r, k) => { const t = k / (larg.length - 1); return [0, y0 + (y1 - y0) * t + 1.4 * t * (1 - t) * 2, z0 + (z1 - z0) * t - 1.2 * t * (1 - t) * 2, r]; });
    F.tubo(m, { nome: 'pena_' + i, grupo: 'crista', pts, esp: 3.6, cor: (k) => (k < 3 ? pal.crista : pal.crista_esc) });
  });

  // Patas dianteiras: ombro branco peludo, antebraço verde-escuro, garras de ave no chão.
  const pd = 'perna_fd';
  cubo(m, { nome: 'ombro_fd', grupo: pd, de: [2.6, 9.5, -6.0], ate: [6.6, 16.5, -1.0], cor: BRANCO, faces: { north: { pintar: (p) => franja(p, BRANCO_SOMBRA, 3, 2) }, east: { pintar: (p) => franja(p, BRANCO_SOMBRA, 3, 2) } } });
  cubo(m, { nome: 'antebraco_fd', grupo: pd, de: [3.0, 2.2, -6.4], ate: [5.8, 10.4, -3.6], cor: VERDE, rot: [-14, 0, 0], origem: [4.4, 10, -5], faces: { north: { pintar: (p) => { for (let y = 2; y < p.h; y += 4) p.ret(0, y, p.w, 1, VERDE_ESC); } } } });
  cubo(m, { nome: 'mao_fd', grupo: pd, de: [2.8, 0.4, -9.2], ate: [6.0, 2.8, -4.8], cor: VERDE });
  [[-1.0, -1], [0, 0], [1.0, 1]].forEach(([dx, a], k) => F.ponta(m, { nome: 'garra_fd_' + k, grupo: pd, a: [4.4 + dx, 1.4, -8.8], b: [4.4 + dx * 2.6, 0.3, -12.8], r0: 0.9, r1: 0.3, n: 2, curva: [0, -0.4, 0], cor: k === 1 ? VERDE_ESC : VERDE }));
  F.ponta(m, { nome: 'esporao_fd', grupo: pd, a: [4.4, 1.6, -5.0], b: [4.4, 0.4, -2.2], r0: 0.7, r1: 0.25, n: 2, cor: VERDE_ESC });

  // Patas traseiras: coxa preta grossa com mancha roxa, canela, pata redonda escura.
  const pt = 'perna_td';
  cubo(m, { nome: 'coxa_td', grupo: pt, de: [3.0, 8.0, 7.8], ate: [6.6, 17.0, 14.6], cor: PRETO, faces: { east: { pintar: (p) => { P.elipse(p, p.w * 0.4, p.h * 0.45, p.w * 0.18, p.h * 0.12, ROXO); P.elipse(p, p.w * 0.65, p.h * 0.7, p.w * 0.14, p.h * 0.09, ROXO); } } } });
  cubo(m, { nome: 'canela_td', grupo: pt, de: [3.4, 1.6, 9.4], ate: [6.0, 9.0, 12.4], cor: PRETO, rot: [12, 0, 0], origem: [4.7, 8.5, 11], faces: { east: { pintar: (p) => P.elipse(p, p.w * 0.5, p.h * 0.55, p.w * 0.25, p.h * 0.1, ROXO) } } });
  cubo(m, { nome: 'pata_td', grupo: pt, de: [3.0, 0, 7.4], ate: [6.4, 2.2, 11.2], cor: PRETO_ESC, faces: { north: { pintar: (p) => { for (let k = 1; k < 3; k++) p.ret(Math.round(p.w * k / 3), 0, 1, p.h, '#18171a'); } } } });
  // espelha as patas (cópias em −X)
  espelharGrupo(m, 'perna_fd', 'perna_fe');
  espelharGrupo(m, 'perna_td', 'perna_te');

  // Cauda: haste preta curta e barbatana larga de peixe — faixa azul-marinho no alto (igual em todas as formas)
  // e membrana larga na cor da Memória (branca na forma normal), com a borda de baixo/de trás em lóbulos.
  const cd = 'cauda';
  F.tubo(m, { nome: 'cauda_haste', grupo: cd, pts: [[0, 17, 15, 2.6], [0, 18.2, 18.4, 2.1], [0, 19.4, 21, 1.6]], cor: PRETO });
  const Z0 = 18.6, Z1 = 36.0, PASSO = 1.2;
  const topo = (z) => 20.6 + (z - Z0) * 0.48;
  const pintaLobulo = (p) => { p.ret(0, p.h - 2, p.w, 2, CINZA_PONTA); p.ret(0, p.h - 3, p.w, 1, pal.crista_esc); };
  for (let z = Z0, k = 0; z < Z1 - 0.01; z += PASSO, k++) {
    const t = (z - Z0) / (Z1 - Z0);
    const base = 18.0 - t * 5.4 - (k % 2 ? 0 : 0.9) * Math.min(1, t * 3); // lóbulos alternados na borda de baixo
    const alto = topo(z + PASSO / 2) - 2.2;
    cubo(m, { nome: 'barbatana_' + k, grupo: cd, de: [-0.4, base, z], ate: [0.4, alto, z + PASSO], cor: pal.crista,
      faces: { east: { pintar: pintaLobulo }, west: { pintar: pintaLobulo } } });
  }
  // borda de trás azul-marinho (a faixa marinho contorna o alto e o fim da barbatana)
  cubo(m, { nome: 'barbatana_borda', grupo: cd, de: [-0.5, 14.6, Z1 - 0.8], ate: [0.5, topo(Z1) - 0.6, Z1 + 0.2], cor: MARINHO });
  // borda de trás em lóbulos (três dedos arredondados)
  [[0.15, 1.6], [0.5, 2.2], [0.82, 1.6]].forEach(([f, c], i) => {
    const y0 = 13.4 + f * (topo(Z1) - 2.4 - 13.4);
    cubo(m, { nome: 'leque_' + i, grupo: cd, de: [-0.35, y0 - 1.1, Z1 - 0.2], ate: [0.35, y0 + 1.1, Z1 + c], cor: i === 1 ? BRANCO_SOMBRA : CINZA_PONTA });
  });
  // faixa azul-marinho do alto da barbatana (um único bloco inclinado cobre os degraus)
  const ang = Math.atan2(topo(Z1) - topo(Z0), Z1 - Z0) * 180 / Math.PI;
  const L = Math.hypot(topo(Z1) - topo(Z0), Z1 - Z0);
  cubo(m, { nome: 'barbatana_faixa', grupo: cd, de: [-0.6, topo(Z0) - 3.0, Z0 - 0.6], ate: [0.6, topo(Z0) + 0.4, Z0 + L + 0.4], cor: MARINHO, rot: [-ang, 0, 0], origem: [0, topo(Z0), Z0],
    faces: { east: { pintar: (p) => p.ret(0, 0, p.w, 1, MARINHO_ESC) }, west: { pintar: (p) => p.ret(0, 0, p.w, 1, MARINHO_ESC) } } });
  for (let k = 0; k < 4; k++) { const z = Z0 + 2.5 + k * 3.6, y = topo(z) + 0.2; cubo(m, { nome: 'espinho_cauda_' + k, grupo: cd, de: [-0.3, y, z - 0.4], ate: [0.3, y + 1.3, z + 0.4], cor: PRATA, rot: [-40, 0, 0], origem: [0, y, z] }); }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['crista'],
    pernas: [['perna_fd', 1], ['perna_te', 1], ['perna_fe', -1], ['perna_td', -1]], andar: 'pernas', passo: 24,
  });
  return m;
}

// Cópia espelhada de todos os cubos de um grupo para outro.
function espelharGrupo(m, de, para) {
  const lista = m.cubos.filter(c => c.grupo === de);
  for (const c of lista) {
    const faces = m._faces.filter(f => f.registro === c);
    const reg = { nome: c.nome.replace(/_fd|_td/, (s) => s.replace('d', 'e')).replace(/_d$/, '_e'), grupo: para, from: [-c.to[0], c.from[1], c.from[2]], to: [-c.from[0], c.to[1], c.to[2]],
      rotacao: [c.rotacao[0], -c.rotacao[1], -c.rotacao[2]], origem: c.origem ? [-c.origem[0], c.origem[1], c.origem[2]] : null, inflar: c.inflar, faces: {} };
    m.cubos.push(reg);
    const troca = { east: 'west', west: 'east' };
    for (const f of faces) m._faces.push({ ...f, registro: reg, face: troca[f.face] || f.face, espelhado: !f.espelhado });
    for (const k of Object.keys(c.faces)) if (c.faces[k] === null) reg.faces[troca[k] || k] = null;
  }
}

module.exports = { montar, PALETAS };
