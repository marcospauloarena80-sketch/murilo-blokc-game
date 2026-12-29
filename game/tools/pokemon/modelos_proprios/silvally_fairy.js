'use strict';
// Silvally (#773) com a Memória de tipo fairy (frente MODELOS-D): geometria de silvally.js via lib/d_silvally.js —
// capuz branco, penas da crista e leque da cauda rosa-pastel, barbatana azul-marinho, olhos rosa-pastel, marcas vermelhas.
// Cores conferidas no render HOME da forma (refs/silvally_fairy_home.png, só olhado).
const D = require('./lib/d_silvally');

const PALETA = { crista: '#fcd6e0', crista_esc: '#f0aec2', olho: '#f8b8cc' };

module.exports = { montar: () => D.montar('silvally_fairy', PALETA) };
