'use strict';
// Silvally (#773) com a Memória de tipo fire (lote A6): geometria de silvally.js via lib/silvally_base.js;
// muda só a cor da crista (capuz + penas), da barbatana da cauda e dos olhos: vermelho vivo, conferido no
// sprite da forma (refs/silvally_fire.png, só olhado).
const B = require('./lib/silvally_base');

const PALETA = { crista: '#f41c30', crista_esc: '#8c1014', cauda: '#ee1a2c', cauda_esc: '#820f12', olho: '#ff4656' };

module.exports = { montar: () => B.montar('silvally_fire', PALETA) };
