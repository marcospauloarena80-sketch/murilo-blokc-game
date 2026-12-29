'use strict';
// Silvally (#773) com a Memória de tipo fighting: mesma geometria de silvally.js; muda crista, barbatana da
// cauda e olhos (PALETAS.fighting).
module.exports = { montar: () => require('./silvally').montar({ tipo: 'fighting', nome: 'silvally_fighting' }) };
