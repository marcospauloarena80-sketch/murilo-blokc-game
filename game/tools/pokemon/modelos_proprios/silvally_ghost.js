'use strict';
// Silvally (#773) com a Memória de tipo ghost (frente MODELOS-D): geometria de silvally.js via lib/d_silvally.js —
// capuz branco, penas da crista e leque da cauda malva-arroxeado, barbatana azul-marinho, olhos malva-arroxeado, marcas vermelhas.
// Cores conferidas no render HOME da forma (refs/silvally_ghost_home.png, só olhado).
const D = require('./lib/d_silvally');

const PALETA = { crista: '#b884b4', crista_esc: '#8e5e8c', olho: '#c8a0d0' };

module.exports = { montar: () => D.montar('silvally_ghost', PALETA) };
