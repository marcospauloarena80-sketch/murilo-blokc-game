'use strict';
// Silvally (#773) com a Memória de tipo poison (frente MODELOS-D): geometria de silvally.js via lib/d_silvally.js —
// capuz branco, penas da crista e leque da cauda violeta, barbatana azul-marinho, olhos violeta, marcas vermelhas.
// Cores conferidas no render HOME da forma (refs/silvally_poison_home.png, só olhado).
const D = require('./lib/d_silvally');

const PALETA = { crista: '#9a62e0', crista_esc: '#7040b4', olho: '#b088f0' };

module.exports = { montar: () => D.montar('silvally_poison', PALETA) };
