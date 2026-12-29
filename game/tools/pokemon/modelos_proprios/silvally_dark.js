'use strict';
// Silvally (#773) com a Memória de tipo dark: mesma geometria de silvally.js; muda crista, barbatana da
// cauda e olhos (PALETAS.dark).
module.exports = { montar: () => require('./silvally').montar({ tipo: 'dark', nome: 'silvally_dark' }) };
