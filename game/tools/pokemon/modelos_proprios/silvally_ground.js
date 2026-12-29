'use strict';
// Silvally (#773) com a Memória de tipo ground (lote A6): geometria de silvally.js via lib/silvally_base.js;
// muda só a cor da crista (capuz + penas), da barbatana da cauda e dos olhos: laranja-terra, conferido no
// sprite da forma (refs/silvally_ground.png, só olhado).
const B = require('./lib/silvally_base');

const PALETA = { crista: '#d6620e', crista_esc: '#7c300c', cauda: '#cf5c07', cauda_esc: '#792d09', olho: '#f07a22' };

module.exports = { montar: () => B.montar('silvally_ground', PALETA) };
