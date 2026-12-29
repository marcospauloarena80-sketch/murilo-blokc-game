'use strict';
// Silvally (#773) com a Memória de tipo flying: mesma geometria de silvally.js; muda crista, barbatana da
// cauda e olhos (PALETAS.flying).
module.exports = { montar: () => require('./silvally').montar({ tipo: 'flying', nome: 'silvally_flying' }) };
