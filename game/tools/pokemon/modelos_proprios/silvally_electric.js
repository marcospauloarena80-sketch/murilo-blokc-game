'use strict';
// Silvally (#773) com a Memória de tipo electric: mesma geometria de silvally.js; muda crista, barbatana da
// cauda e olhos (PALETAS.electric).
module.exports = { montar: () => require('./silvally').montar({ tipo: 'electric', nome: 'silvally_electric' }) };
