'use strict';
// Arceus (#493), forma de Placa tipo bug: mesma geometria do arceus.js, paleta do tipo (anel/cruz, cascos, olhos, listras).
module.exports = { montar: () => require('./arceus').montar({ tipo: 'bug', nome: 'arceus_bug' }) };
