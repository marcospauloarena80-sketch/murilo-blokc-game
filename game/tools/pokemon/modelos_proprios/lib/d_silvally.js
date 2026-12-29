'use strict';
// Formas de Silvally (#773) por Memória da frente MODELOS-D (bug, fairy, ghost, poison, water).
// Desde a C-008 a pintura das formas (capuz branco; penas, membrana da cauda, olhos e disco na cor do tipo;
// faixa da cauda azul-marinho; máscara vermelha) está na própria silvally.js, igual para todas as formas;
// este módulo só repassa a paleta para lib/silvally_base.js.
//   montar(slug, { crista, crista_esc, olho }) — crista = penas e membrana da cauda (claro), crista_esc = sombra.
const B = require('./silvally_base');

function montar(slug, pal) { return B.montar(slug, pal); }

module.exports = { montar };
