'use strict';
// Zacian (#888) Espada Coroada — mesma base de zacian.js com elmo dourado de coroa e orelhas douradas,
// "asas" de lâminas douradas nos ombros, espada dourada gigante presa na boca e capa salmão larga
// terminando em ponta virada para cima. Referência: arte oficial e render HOME da forma (só olhados).
module.exports = { montar: () => require('./zacian').montar({ coroado: true, nome: 'zacian_crowned' }) };
