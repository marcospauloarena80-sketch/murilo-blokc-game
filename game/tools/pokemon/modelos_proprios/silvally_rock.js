'use strict';
// Silvally (#773) com a Memória de tipo rock (lote A6): geometria de silvally.js via lib/silvally_base.js;
// muda só a cor da crista (capuz + penas), da barbatana da cauda e dos olhos: bege-areia, conferido no
// sprite da forma (refs/silvally_rock.png, só olhado).
const B = require('./lib/silvally_base');

const PALETA = { crista: '#dccab6', crista_esc: '#9a7060', cauda: '#d6c4b1', cauda_esc: '#916759', olho: '#e8d6c2' };

module.exports = { montar: () => B.montar('silvally_rock', PALETA) };
