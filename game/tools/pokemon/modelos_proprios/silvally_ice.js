'use strict';
// Silvally (#773) com a Memória de tipo ice: mesma geometria de silvally.js; muda crista, barbatana da
// cauda e olhos (PALETAS.ice).
module.exports = { montar: () => require('./silvally').montar({ tipo: 'ice', nome: 'silvally_ice' }) };
