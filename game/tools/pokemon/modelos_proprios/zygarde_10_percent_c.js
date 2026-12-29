'use strict';
// Zygarde (#718, forma 10% com a Habilidade Construção Total — "10% C"). A aparência oficial é idêntica à
// forma 10% comum (cão preto esguio, bocarra verde-limão, gola verde com núcleo vermelho, faixa verde em
// zigue-zague no dorso, cauda em três pontas); só a Habilidade mude. Por isso reusa a geometria e a paleta
// de zygarde_10_percent.js (sem alterá-lo) e só troca o nome do modelo, para ter GLB e entrada próprios.
// Referência: arte oficial da forma (PokeAPI 10118, só olhada) — igual à da 10%.
module.exports = {
  montar: () => {
    const m = require('./zygarde_10_percent').montar();
    m.nome = 'zygarde_10_percent_c';
    return m;
  },
};
