'use strict';
// Silvally (#773) com a Memória de tipo psychic: mesma geometria de silvally.js; muda crista, barbatana da
// cauda e olhos (PALETAS.psychic).
module.exports = { montar: () => require('./silvally').montar({ tipo: 'psychic', nome: 'silvally_psychic' }) };
