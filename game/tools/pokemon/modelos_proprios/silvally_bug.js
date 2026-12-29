'use strict';
// Silvally (#773) com a Memória de tipo bug (frente MODELOS-D): geometria de silvally.js via lib/d_silvally.js —
// capuz branco, penas da crista e leque da cauda verde-limão, barbatana azul-marinho, olhos verde-limão, marcas vermelhas.
// Cores conferidas no render HOME da forma (refs/silvally_bug_home.png, só olhado).
const D = require('./lib/d_silvally');

const PALETA = { crista: '#a6e03c', crista_esc: '#78b424', olho: '#b8ec50' };

module.exports = { montar: () => D.montar('silvally_bug', PALETA) };
