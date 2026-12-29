'use strict';
// Especificação de personagem → JSON que lib/blockbench.js constrói na web app.
// Unidades: 16 por metro (Blockbench). Frente em −Z, direita do personagem em +X.
// Cubo: { nome, grupo, de:[x,y,z], ate:[x,y,z], cor, faces?: { north: { cor?, pintar?(p) } ... },
//         rot?:[x,y,z], origem?:[x,y,z], inflar?, escala? (texels por unidade, 2), ocultar?: ['down'],
//         rosto?: true (face norte com a textura do rosto; as outras faces não existem) }
const { Atlas, mult } = require('./atlas');

const FACES = ['north', 'east', 'south', 'west', 'up', 'down'];
const SOMBRA = { up: 1.0, north: 0.97, south: 0.93, east: 0.9, west: 0.9, down: 0.8 };

function criar(nome, opcoes = {}) {
  return { nome, grupos: [], cubos: [], animacoes: [], _faces: [], atlas: new Atlas(opcoes.largura || 256, opcoes.altura || 256), semente: opcoes.semente || 1 };
}
function grupo(m, nome, origem, pai) { m.grupos.push({ nome, origem, pai: pai || null }); }
function animacao(m, nome, duracao, loop, canais) { m.animacoes.push({ nome, duracao, loop, canais }); }

function dims(c) { return [c.ate[0] - c.de[0], c.ate[1] - c.de[1], c.ate[2] - c.de[2]]; }
function tamanhoFace(c, face) {
  const [dx, dy, dz] = dims(c);
  if (face === 'north' || face === 'south') return [dx, dy];
  if (face === 'east' || face === 'west') return [dz, dy];
  return [dx, dz];
}

function cubo(m, c) {
  const escala = c.escala || 2;
  const registro = { nome: c.nome, grupo: c.grupo, from: c.de, to: c.ate, rotacao: c.rot || [0, 0, 0], origem: c.origem || null, inflar: c.inflar || 0, faces: {} };
  m.cubos.push(registro);
  if (c.rosto) {
    for (const f of FACES) registro.faces[f] = null;
    registro.faces.north = { uv: [0, 0, 32, 32], textura: 1 };
    return registro;
  }
  for (const f of FACES) {
    if (c.ocultar && c.ocultar.includes(f)) { registro.faces[f] = null; continue; }
    const [w, h] = tamanhoFace(c, f);
    const def = (c.faces && c.faces[f]) || {};
    m._faces.push({ registro, face: f, w: Math.max(1, Math.round(w * escala)), h: Math.max(1, Math.round(h * escala)), cor: def.cor || c.cor, pintar: def.pintar || c.pintar || null, espelhado: !!c._espelhado, semBorda: c.semBorda || def.semBorda, ruido: c.ruido != null ? c.ruido : 0.03 });
  }
  return registro;
}

// Cópia espelhada em X (peça da esquerda a partir da direita): troca east/west e espelha a pintura.
function espelhar(c, nome, grupoNovo) {
  const e = JSON.parse(JSON.stringify({ ...c, faces: undefined, pintar: undefined }));
  e.faces = {};
  e.nome = nome; e.grupo = grupoNovo || c.grupo;
  e.de = [-c.ate[0], c.de[1], c.de[2]]; e.ate = [-c.de[0], c.ate[1], c.ate[2]];
  if (c.rot) e.rot = [c.rot[0], -c.rot[1], -c.rot[2]];
  if (c.origem) e.origem = [-c.origem[0], c.origem[1], c.origem[2]];
  const troca = { east: 'west', west: 'east' };
  for (const f of FACES) { const o = troca[f] || f; if (c.faces && c.faces[o]) e.faces[f] = c.faces[o]; }
  if (c.ocultar) e.ocultar = c.ocultar.map(f => troca[f] || f);
  e.pintar = c.pintar; e._espelhado = !c._espelhado;
  return e;
}

// Aloca e pinta todas as faces; devolve o JSON pro Blockbench e os PNG.
function finalizar(m, rostoImg) {
  const faces = [...m._faces].sort((a, b) => b.h - a.h || b.w - a.w);
  for (const f of faces) {
    const r = m.atlas.alocar(f.w, f.h);
    let p = m.atlas.pintor(r);
    if (f.espelhado) p = p.espelho();
    p.preencher(f.cor);
    if (f.pintar) f.pintar(p, f.face);
    p.sombrear(SOMBRA[f.face]);
    if (f.ruido > 0) p.ruido(f.ruido, m.semente + faces.indexOf(f));
    if (!f.semBorda && f.w >= 4 && f.h >= 4) {
      for (let x = 0; x < f.w; x++) { p.px(x, 0, mult(p.ler(x, 0), 0.9)); p.px(x, f.h - 1, mult(p.ler(x, f.h - 1), 0.86)); }
      for (let y = 1; y < f.h - 1; y++) { p.px(0, y, mult(p.ler(0, y), 0.9)); p.px(f.w - 1, y, mult(p.ler(f.w - 1, y), 0.9)); }
    }
    m.atlas.calha(r);
    f.registro.faces[f.face] = { uv: [r.x, r.y, r.x + f.w, r.y + f.h], textura: 0 };
  }
  const atlasPng = m.atlas.img.png();
  const rostoPng = rostoImg.png();
  return {
    json: {
      nome: m.nome, textura_largura: m.atlas.largura, textura_altura: m.atlas.altura,
      texturas: [{ nome: m.nome + '_atlas.png', png_base64: atlasPng.toString('base64') }, { nome: m.nome + '_rosto.png', png_base64: rostoPng.toString('base64') }],
      grupos: m.grupos, cubos: m.cubos, animacoes: m.animacoes,
    },
    atlasPng, rostoPng,
  };
}
module.exports = { criar, grupo, cubo, espelhar, animacao, finalizar, FACES };
