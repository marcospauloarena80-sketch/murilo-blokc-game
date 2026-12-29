'use strict';
// Arceus (#493), forma de Placa tipo fairy: mesma geometria do arceus.js, paleta do tipo (anel/cruz, cascos, olhos, listras).
module.exports = { montar: () => require('./arceus').montar({ tipo: 'fairy', nome: 'arceus_fairy' }) };
