'use strict';
// Silvally (#773) com a Memória de tipo steel: mesma geometria de silvally.js; muda crista, barbatana da
// cauda e olhos (PALETAS.steel).
module.exports = { montar: () => require('./silvally').montar({ tipo: 'steel', nome: 'silvally_steel' }) };
