'use strict';
// Silvally (#773) com a Memória de tipo grass: mesma geometria de silvally.js; muda crista, barbatana da
// cauda e olhos (PALETAS.grass).
module.exports = { montar: () => require('./silvally').montar({ tipo: 'grass', nome: 'silvally_grass' }) };
