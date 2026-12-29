'use strict';
// Silvally (#773) com a Memória de tipo water (frente MODELOS-D): geometria de silvally.js via lib/d_silvally.js —
// capuz branco, penas da crista e leque da cauda azul-céu, barbatana azul-marinho, olhos azul-céu, marcas vermelhas.
// Cores conferidas no render HOME da forma (refs/silvally_water_home.png, só olhado).
const D = require('./lib/d_silvally');

const PALETA = { crista: '#7ad4fc', crista_esc: '#48aee8', olho: '#80d0ff' };

module.exports = { montar: () => D.montar('silvally_water', PALETA) };
