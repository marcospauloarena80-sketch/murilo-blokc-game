'use strict';
// Base dos modelos próprios de Pokémon (W10, plano §10.1): reusa a biblioteca dos personagens
// (tools/personagens/lib: cubos, atlas, pintor, Blockbench) sem alterá-la e acrescenta o que muda
// para Pokémon — uma textura só (sem cubo de rosto), caixa de repouso para escala e as animações
// mínimas com os nomes do Cobblemon (ground_idle, ground_walk, recoil, faint, cry; air_fly opcional).
//
// Convenções (iguais às do W3/NPCs): 16 unidades = 1 m no espaço de modelagem; frente em −Z; direita
// da criatura em +X; pivô no chão (y = 0). Cada espécie é modelada num "espaço de desenho" confortável
// (≈ 16–40 unidades de altura) e o gerador calcula base_scale para a altura de jogo (ver alturaJogo).
const path = require('path');
const LIB = path.resolve(__dirname, '..', '..', '..', 'personagens', 'lib');
const modelo = require(path.join(LIB, 'modelo'));
const atlas = require(path.join(LIB, 'atlas'));
const { Atlas, mult } = atlas;

const SOMBRA = { up: 1.0, north: 0.97, south: 0.93, east: 0.9, west: 0.9, down: 0.8 };

// Altura de jogo (m) a partir da altura oficial: a mesma curva dos 950 modelos Cobblemon do jogo
// (regressão log-log de altura_m × altura oficial ≤ 3 m: 1,47·a^0,71), para o modelo próprio não
// destoar dos vizinhos (Pikachu 0,4 m oficial aparece com 0,86 m). Acima de 3 m usa ×1,2.
function alturaJogo(oficial) {
  if (oficial > 3) return +(oficial * 1.2).toFixed(3);
  return +(1.47 * Math.pow(oficial, 0.71)).toFixed(3);
}

// Igual ao finalizar() dos personagens, mas com uma textura só (atlas) e sem rosto.
// O atlas cresce (256 → 512 → 1024 de largura/altura) até caber.
function finalizar(m) {
  const faces = [...m._faces].sort((a, b) => b.h - a.h || b.w - a.w);
  for (let lado = m.atlas.largura; ; lado *= 2) {
    try { m.atlas = new Atlas(lado, lado); for (const f of faces) m.atlas.alocar(f.w, f.h); break; } catch (e) { if (lado >= 1024) throw e; }
  }
  m.atlas = new Atlas(m.atlas.largura, m.atlas.altura);
  for (const f of faces) {
    const r = m.atlas.alocar(f.w, f.h);
    let p = m.atlas.pintor(r);
    if (f.espelhado) p = p.espelho();
    p.preencher(f.cor);
    if (f.pintar) f.pintar(p, f.face);
    p.sombrear(SOMBRA[f.face]);
    if (f.ruido > 0) p.ruido(f.ruido, m.semente + faces.indexOf(f));
    if (!f.semBorda && f.w >= 4 && f.h >= 4) {
      for (let x = 0; x < f.w; x++) { p.px(x, 0, mult(p.ler(x, 0), 0.92)); p.px(x, f.h - 1, mult(p.ler(x, f.h - 1), 0.88)); }
      for (let y = 1; y < f.h - 1; y++) { p.px(0, y, mult(p.ler(0, y), 0.92)); p.px(f.w - 1, y, mult(p.ler(f.w - 1, y), 0.92)); }
    }
    m.atlas.calha(r);
    f.registro.faces[f.face] = { uv: [r.x, r.y, r.x + f.w, r.y + f.h], textura: 0 };
  }
  const atlasPng = m.atlas.img.png();
  return {
    json: {
      nome: m.nome, textura_largura: m.atlas.largura, textura_altura: m.atlas.altura,
      texturas: [{ nome: m.nome + '.png', png_base64: atlasPng.toString('base64') }],
      grupos: m.grupos, cubos: m.cubos, animacoes: m.animacoes,
    },
    atlasPng,
  };
}

function criar(nome, o = {}) { return modelo.criar(nome, { largura: o.largura || 256, altura: o.altura || 256, semente: o.semente || 7 }); }

// Caixa de repouso (unidades) contando a rotação própria de cada cubo (os grupos não têm rotação de repouso).
function caixa(m) {
  const min = [Infinity, Infinity, Infinity], max = [-Infinity, -Infinity, -Infinity];
  for (const c of m.cubos) {
    const [rx, ry, rz] = (c.rotacao || [0, 0, 0]).map(g => g * Math.PI / 180);
    const o = c.origem || c.from;
    const inf = c.inflar || 0;
    for (let i = 0; i < 8; i++) {
      let p = [(i & 1 ? c.to[0] + inf : c.from[0] - inf) - o[0], (i & 2 ? c.to[1] + inf : c.from[1] - inf) - o[1], (i & 4 ? c.to[2] + inf : c.from[2] - inf) - o[2]];
      // ordem do Blockbench (ZYX): aplica X, depois Y, depois Z
      p = [p[0], p[1] * Math.cos(rx) - p[2] * Math.sin(rx), p[1] * Math.sin(rx) + p[2] * Math.cos(rx)];
      p = [p[0] * Math.cos(ry) + p[2] * Math.sin(ry), p[1], -p[0] * Math.sin(ry) + p[2] * Math.cos(ry)];
      p = [p[0] * Math.cos(rz) - p[1] * Math.sin(rz), p[0] * Math.sin(rz) + p[1] * Math.cos(rz), p[2]];
      for (let e = 0; e < 3; e++) { const v = p[e] + o[e]; min[e] = Math.min(min[e], v); max[e] = Math.max(max[e], v); }
    }
  }
  return { min, max };
}

// ---------- Animações mínimas ----------
// o = { corpo: 'corpo', cabeca?: 'cabeca', pernas?: [[grupo, fase ±1]], bracos?: [[grupo, fase]],
//       asas?: [[grupo, lado ±1 (+1 = asa em +X)]], cauda?: grupo, antenas?: [grupos],
//       andar: 'pernas' | 'pulo' | 'flutuar' | 'deslizar', passo?: graus, voa?: bool (gera air_fly),
//       extras?: { ground_idle: [canais], ... } (canais somados aos gerados) }
const rot = (g, chaves) => ({ grupo: g, canal: 'rotation', chaves, interpolacao: 'linear' });
const pos = (g, chaves) => ({ grupo: g, canal: 'position', chaves, interpolacao: 'linear' });
const esc = (g, chaves) => ({ grupo: g, canal: 'scale', chaves, interpolacao: 'linear' });

function animacoes(m, o) {
  const cx = caixa(m);
  const alt = cx.max[1] - Math.max(0, cx.min[1]);
  const larg = cx.max[0] - cx.min[0];
  const passo = o.passo || 28;
  const corpo = o.corpo || 'corpo';
  const ex = o.extras || {};
  const flutua = o.andar === 'flutuar';
  const a = (nome, dur, loop, canais) => modelo.animacao(m, nome, dur, loop, canais.concat(ex[nome] || []));

  // ground_idle: respiração (escala do corpo) + leve balanço da cabeça/braços/cauda/asas.
  const idle = [esc(corpo, [[0, 1, 1, 1], [1.2, 1.025, 1.04, 1.025], [2.4, 1, 1, 1]])];
  if (flutua) idle.push(pos('raiz', [[0, 0, 0, 0], [1.2, 0, alt * 0.06, 0], [2.4, 0, 0, 0]]));
  if (o.cabeca) idle.push(rot(o.cabeca, [[0, 0, 0, 0], [0.6, 2, 2, 0], [1.8, -1.5, -2, 0], [2.4, 0, 0, 0]]));
  for (const [g, f] of o.bracos || []) idle.push(rot(g, [[0, 0, 0, 0], [1.2, 3, 0, 3 * f], [2.4, 0, 0, 0]]));
  for (const [g, l] of o.asas || []) idle.push(rot(g, [[0, 0, 0, 0], [1.2, 0, 0, 6 * l], [2.4, 0, 0, 0]]));
  if (o.cauda) idle.push(rot(o.cauda, [[0, 0, 0, 0], [0.6, 0, 8, 0], [1.8, 0, -8, 0], [2.4, 0, 0, 0]]));
  for (const g of o.antenas || []) idle.push(rot(g, [[0, 0, 0, 0], [0.8, 6, 0, 0], [1.6, -3, 0, 0], [2.4, 0, 0, 0]]));
  a('ground_idle', 2.4, true, idle);

  // ground_walk
  const walk = [];
  if (o.andar === 'pernas') {
    for (const [g, f] of o.pernas || []) walk.push(rot(g, [[0, 0, 0, 0], [0.25, passo * f, 0, 0], [0.5, 0, 0, 0], [0.75, -passo * f, 0, 0], [1, 0, 0, 0]]));
    for (const [g, f] of o.bracos || []) walk.push(rot(g, [[0, 0, 0, 0], [0.25, -passo * 0.8 * f, 0, 0], [0.5, 0, 0, 0], [0.75, passo * 0.8 * f, 0, 0], [1, 0, 0, 0]]));
    walk.push(pos(corpo, [[0, 0, 0, 0], [0.25, 0, alt * 0.02, 0], [0.5, 0, 0, 0], [0.75, 0, alt * 0.02, 0], [1, 0, 0, 0]]));
  } else if (o.andar === 'pulo') {
    walk.push(pos('raiz', [[0, 0, 0, 0], [0.15, 0, 0, 0], [0.5, 0, alt * 0.18, 0], [0.85, 0, 0, 0], [1, 0, 0, 0]]));
    walk.push(esc(corpo, [[0, 1.08, 0.9, 1.08], [0.2, 0.95, 1.08, 0.95], [0.5, 1, 1, 1], [0.85, 1.08, 0.9, 1.08], [1, 1.08, 0.9, 1.08]]));
    for (const [g] of o.pernas || []) walk.push(rot(g, [[0, 0, 0, 0], [0.5, -passo * 0.6, 0, 0], [1, 0, 0, 0]]));
  } else if (o.andar === 'deslizar') {
    walk.push(esc(corpo, [[0, 1, 1, 1], [0.25, 1.05, 0.95, 0.94], [0.5, 1, 1, 1.06], [0.75, 1.05, 0.95, 0.94], [1, 1, 1, 1]]));
    walk.push(rot(corpo, [[0, 0, 0, 0], [0.25, 0, 0, 3], [0.5, 0, 0, 0], [0.75, 0, 0, -3], [1, 0, 0, 0]]));
  } else { // flutuar
    walk.push(pos('raiz', [[0, 0, alt * 0.06, 0], [0.5, 0, alt * 0.12, 0], [1, 0, alt * 0.06, 0]]));
    walk.push(rot(corpo, [[0, 6, 0, 0], [0.5, 8, 0, 0], [1, 6, 0, 0]]));
  }
  if (o.cabeca && o.andar !== 'flutuar') walk.push(rot(o.cabeca, [[0, 0, 0, 0], [0.25, 0, 0, 2], [0.5, 0, 0, 0], [0.75, 0, 0, -2], [1, 0, 0, 0]]));
  for (const [g, l] of o.asas || []) walk.push(rot(g, [[0, 0, 0, 0], [0.5, 0, 0, 10 * l], [1, 0, 0, 0]]));
  if (o.cauda) walk.push(rot(o.cauda, [[0, 0, 10, 0], [0.5, 0, -10, 0], [1, 0, 10, 0]]));
  a('ground_walk', 1.0, true, walk);

  // recoil: tranco para trás (+Z), tronco inclina para trás, volta.
  const rec = [pos('raiz', [[0, 0, 0, 0], [0.1, 0, 0, alt * 0.12], [0.5, 0, 0, 0]]), rot(corpo, [[0, 0, 0, 0], [0.1, 14, 0, 0], [0.5, 0, 0, 0]])];
  if (o.cabeca) rec.push(rot(o.cabeca, [[0, 0, 0, 0], [0.1, 12, 0, 0], [0.5, 0, 0, 0]]));
  for (const [g, f] of o.bracos || []) rec.push(rot(g, [[0, 0, 0, 0], [0.1, -20, 0, 18 * f], [0.5, 0, 0, 0]]));
  a('recoil', 0.5, false, rec);

  // faint: tomba de lado e fica (última chave = pose final).
  // Gira +Z (o alto vai para −X): o lado −X desce até o chão, então sobe raiz pelo quanto ele passa de x = 0.
  const ergue = Math.max(0, -cx.min[0]) * 0.9;
  const fnt = [rot('raiz', [[0, 0, 0, 0], [0.25, 0, 0, -10], [0.8, 0, 0, 88], [1.2, 0, 0, 86]]),
    pos('raiz', [[0, 0, flutua ? alt * 0.06 : 0, 0], [0.8, 0, ergue, 0], [1.2, 0, ergue * 0.97, 0]])];
  if (o.cabeca) fnt.push(rot(o.cabeca, [[0, 0, 0, 0], [0.8, -12, 0, 0], [1.2, -12, 0, 0]]));
  for (const [g, l] of o.asas || []) fnt.push(rot(g, [[0, 0, 0, 0], [0.8, 0, 0, -25 * l], [1.2, 0, 0, -25 * l]]));
  a('faint', 1.2, false, fnt);

  // cry (= feliz/grito): pulinho com cabeça erguida, braços para cima, asas abertas.
  const cry = [pos('raiz', [[0, 0, 0, 0], [0.15, 0, 0, 0], [0.35, 0, alt * 0.15, 0], [0.55, 0, 0, 0], [1.0, 0, 0, 0]]),
    esc(corpo, [[0, 1, 1, 1], [0.15, 1.06, 0.92, 1.06], [0.35, 0.97, 1.06, 0.97], [0.55, 1.06, 0.93, 1.06], [0.75, 1, 1, 1], [1, 1, 1, 1]])];
  if (o.cabeca) cry.push(rot(o.cabeca, [[0, 0, 0, 0], [0.3, 16, 0, 0], [0.8, 16, 0, 0], [1, 0, 0, 0]]));
  for (const [g, f] of o.bracos || []) cry.push(rot(g, [[0, 0, 0, 0], [0.3, 60, 0, 25 * f], [0.8, 60, 0, 25 * f], [1, 0, 0, 0]]));
  for (const [g, l] of o.asas || []) cry.push(rot(g, [[0, 0, 0, 0], [0.25, 0, 0, 40 * l], [0.45, 0, 0, -10 * l], [0.65, 0, 0, 40 * l], [1, 0, 0, 0]]));
  for (const g of o.antenas || []) cry.push(rot(g, [[0, 0, 0, 0], [0.3, 15, 0, 0], [0.8, 15, 0, 0], [1, 0, 0, 0]]));
  a('cry', 1.0, false, cry);

  if (o.voa && (o.asas || []).length) {
    const fly = [pos('raiz', [[0, 0, alt * 0.5, 0], [0.3, 0, alt * 0.58, 0], [0.6, 0, alt * 0.5, 0]]), rot(corpo, [[0, -10, 0, 0], [0.6, -10, 0, 0]])];
    for (const [g, l] of o.asas) fly.push(rot(g, [[0, 0, 0, 35 * l], [0.3, 0, 0, -30 * l], [0.6, 0, 0, 35 * l]]));
    for (const [g] of o.pernas || []) fly.push(rot(g, [[0, -30, 0, 0], [0.6, -30, 0, 0]]));
    a('air_fly', 0.6, true, fly);
  }
}

// ---------- Formas compostas ----------
// Elipsoide em fatias horizontais (voxel arredondado): e = { nome, grupo, centro:[x,y,z], raios:[rx,ry,rz],
// camadas (default 2·ry), chao? (corta abaixo deste y), cor, pintar?, faces?, escala? }. Devolve e com
// e.cubos (os registros) para referência. As fatias de cima/baixo escondem a face interna.
function elipsoide(m, e) {
  const [cx, cy, cz] = e.centro, [rx, ry, rz] = e.raios;
  const n = e.camadas || Math.max(3, Math.round(ry * 2 / (e.passo || 1.5)));
  const y0 = cy - ry, h = 2 * ry / n;
  e.cubos = []; e.fatias = [];
  for (let i = 0; i < n; i++) {
    let a = y0 + i * h, b = a + h;
    if (e.chao != null) { if (b <= e.chao) continue; a = Math.max(a, e.chao); }
    if (e.teto != null) { if (a >= e.teto) continue; b = Math.min(b, e.teto); }
    const t = ((a + b) / 2 - cy) / ry;
    const f = Math.sqrt(Math.max(0.04, 1 - t * t));
    const ocultar = [];
    if (i > 0 && !(e.chao != null && a === e.chao)) ocultar.push('down');
    // Cor da fatia: degradê opcional da base (e.cor) para o topo (e.cor_topo).
    const corF = e.cor_topo ? atlas.mistura(e.cor, e.cor_topo, Math.max(0, Math.min(1, (t + 1) / 2))) : e.cor;
    // Planta arredondada: três caixas por fatia (larga em x, larga em z, diagonal) em vez de um retângulo;
    // as menores ficam 0,02 abaixo/acima para não brigar no z com a de cima.
    const formas = e.redondo === false ? [[1, 1, 0]] : [[1, 0.62, 0], [0.62, 1, 0.02], [0.86, 0.86, 0.04]];
    e.fatias.push({ a, b, f, formas });
    formas.forEach(([fx, fz, d], k) => {
      const de = [cx - rx * f * fx, a + d, cz - rz * f * fz], ate = [cx + rx * f * fx, b - d, cz + rz * f * fz];
      const pintar = e.mundo ? pintarNoMundo(de, ate, e.pintar, e.mundo) : e.pintar;
      e.cubos.push(cubo(m, { nome: `${e.nome}_${i}${k ? '_' + k : ''}`, grupo: e.grupo, de, ate,
        cor: corF, pintar, faces: e.faces, escala: e.escala || 1, semBorda: e.semBorda !== false, ruido: e.ruido != null ? e.ruido : 0.012, ocultar: ocultar.concat(e.ocultar || []) }));
    });
  }
  return e;
}
const cubo = (m, c) => modelo.cubo(m, c);
// Pintura em coordenadas do mundo: para cada texel da face, calcula o ponto (x, y, z) na superfície do
// cubo (de/ate, sem rotação) e chama mundo(x, y, z, face) → cor ou null. Serve para padrões que
// atravessam várias fatias/caixas (losangos, manchas, faixas) sem emendas.
function pintarNoMundo(de, ate, pintarBase, mundo) {
  return (p, face) => {
    if (pintarBase) pintarBase(p, face);
    const [x0, y0, z0] = de, [x1, y1, z1] = ate;
    for (let v = 0; v < p.h; v++) for (let u = 0; u < p.w; u++) {
      const fu = (u + 0.5) / p.w, fv = (v + 0.5) / p.h;
      let pt;
      if (face === 'north') pt = [x1 - fu * (x1 - x0), y1 - fv * (y1 - y0), z0];
      else if (face === 'south') pt = [x0 + fu * (x1 - x0), y1 - fv * (y1 - y0), z1];
      else if (face === 'east') pt = [x1, y1 - fv * (y1 - y0), z1 - fu * (z1 - z0)];
      else if (face === 'west') pt = [x0, y1 - fv * (y1 - y0), z0 + fu * (z1 - z0)];
      else if (face === 'up') pt = [x0 + fu * (x1 - x0), y1, z0 + fv * (z1 - z0)];
      else pt = [x0 + fu * (x1 - x0), y0, z1 - fv * (z1 - z0)];
      const c = mundo(pt[0], pt[1], pt[2], face);
      if (c) p.px(u, v, c);
    }
  };
}
// Ângulo horizontal de um ponto em graus: 0 = frente (−Z), 90 = direita da criatura (+X), ±180 = costas.
function angulo(x, z) { return Math.atan2(x, -z) * 180 / Math.PI; }

// Meia-largura da superfície da fatia na altura y, na direção "eixo" (0 = x, 2 = z), a uma distância d do
// centro no outro eixo — já contando as três caixas arredondadas.
function _superficie(e, y, d, eixo) {
  const r = e.raios, rP = eixo === 0 ? r[0] : r[2], rO = eixo === 0 ? r[2] : r[0];
  const fat = e.fatias.find(q => y >= q.a && y <= q.b) || e.fatias.reduce((m, q) => (Math.abs((q.a + q.b) / 2 - y) < Math.abs((m.a + m.b) / 2 - y) ? q : m));
  let melhor = 0;
  for (const [fx, fz] of fat.formas) {
    const [fP, fO] = eixo === 0 ? [fx, fz] : [fz, fx];
    if (Math.abs(d) <= rO * fat.f * fO) melhor = Math.max(melhor, rP * fat.f * fP);
  }
  return melhor;
}
// z da superfície frontal (−Z) de um elipsoide no ponto (x, y) — para encostar decalques (olhos, boca).
function frente(e, x, y) { return e.centro[2] - _superficie(e, y, x - e.centro[0], 2); }
// x da superfície lateral (+X) do elipsoide no ponto (y, z).
function lado(e, y, z) { return e.centro[0] + _superficie(e, y, z - e.centro[2], 0); }

// ---------- Pinturas úteis ----------
// Elipse cheia em coordenadas de texel (centro cx, cy; raios rx, ry).
function elipse(p, cx, cy, rx, ry, c) {
  for (let y = Math.floor(cy - ry); y <= Math.ceil(cy + ry); y++) for (let x = Math.floor(cx - rx); x <= Math.ceil(cx + rx); x++) {
    const dx = (x + 0.5 - cx) / rx, dy = (y + 0.5 - cy) / ry;
    if (dx * dx + dy * dy <= 1) p.px(x, y, c);
  }
}
// Losango cheio.
function losango(p, cx, cy, rx, ry, c) {
  for (let y = Math.floor(cy - ry); y <= Math.ceil(cy + ry); y++) for (let x = Math.floor(cx - rx); x <= Math.ceil(cx + rx); x++) {
    if (Math.abs(x + 0.5 - cx) / rx + Math.abs(y + 0.5 - cy) / ry <= 1) p.px(x, y, c);
  }
}
// Linha (Bresenham) com espessura 1.
function linha(p, x0, y0, x1, y1, c) {
  const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1);
  for (let i = 0; i <= n; i++) p.px(Math.round(x0 + (x1 - x0) * i / n), Math.round(y0 + (y1 - y0) * i / n), c);
}
// Olho de anime: elipse escura, íris opcional e brilho branco no alto.
function olho(p, cx, cy, rx, ry, o = {}) {
  elipse(p, cx, cy, rx, ry, o.contorno || '#1a1a22');
  if (o.iris) elipse(p, cx, cy + ry * 0.15, rx * 0.7, ry * 0.7, o.iris);
  if (o.pupila) elipse(p, cx, cy + ry * 0.2, rx * 0.4, ry * 0.45, o.pupila);
  if (o.brilho !== false) p.ret(Math.round(cx - rx * 0.45), Math.round(cy - ry * 0.55), Math.max(1, Math.round(rx * 0.45)), Math.max(1, Math.round(ry * 0.4)), o.brilho || '#ffffff');
}
// Degradê vertical de a (topo) para b (base), por cima do que existe.
function degrade(p, a, b) { for (let y = 0; y < p.h; y++) p.ret(0, y, p.w, 1, atlas.mistura(a, b, p.h > 1 ? y / (p.h - 1) : 0)); }

module.exports = {
  criar, grupo: modelo.grupo, cubo, espelhar: modelo.espelhar, animacao: modelo.animacao,
  finalizar, caixa, animacoes, alturaJogo, rot, pos, esc, elipsoide, frente, lado, pintarNoMundo, angulo,
  elipse, losango, linha, olho, degrade, cor: atlas.cor, mult: atlas.mult, mistura: atlas.mistura, ruido: atlas.ruido, Atlas,
};
