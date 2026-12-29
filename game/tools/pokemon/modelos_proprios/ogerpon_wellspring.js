'use strict';
// Ogerpon (#1017) Máscara Nascente (Wellspring) — corpo comum em lib/ogerpon_base.js. Aqui: mangas azuis
// com faixa azul-clara e a máscara em gota: capuz azul de pétalas sobrepostas (lóbulos laterais mais
// claros), ponta curvada no alto e a placa branca do rosto embaixo com olhos fechados em arco, bochechas
// rosadas furta-cor e boquinha. Referência: arte oficial da forma (só olhada).
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const B = require('./lib/ogerpon_base');
const { elipsoide } = P;

const AZUL = '#2f78c8';
const AZUL_ESC = '#1f5096';
const AZUL_CL = '#79c2ee';
const BRANCO = '#f2f4fa';

function mascara(m, g, C) {
  const [x, y, z] = C;
  const gota = elipsoide(m, { nome: 'masc_gota', grupo: g, centro: [x, y, z + 0.2], raios: [3.6, 4.4, 2.4], passo: 0.6, cor: AZUL_ESC, cor_topo: AZUL,
    mundo: (px, py, pz) => (Math.abs(px - x) < 0.25 && py > y && pz < z ? AZUL_ESC : null) });
  A.ponta(m, { nome: 'masc_ponta', grupo: g, a: [x, y + 3.6, z + 0.2], b: [x - 1.2, y + 6.6, z + 0.6], r0: 2.0, r1: 0.4, n: 3, curva: [-0.8, 0, 0], cor: AZUL });
  for (const s of [1, -1]) elipsoide(m, { nome: 'masc_lobulo_' + (s > 0 ? 'dir' : 'esq'), grupo: g, centro: [x + s * 3.0, y - 2.4, z + 0.4], raios: [1.6, 2.6, 1.8], camadas: 4, cor: AZUL_CL });
  A.decal(m, gota, { nome: 'masc_rosto', grupo: g, x: [x - 2.4, x + 2.4], y: [y - 3.8, y + 0.4], cor: BRANCO, saliencia: 0.3, escala: 6, pintar: (p) => {
    P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, BRANCO);
    for (const cx of [0.3, 0.7]) {
      for (let u = -3; u <= 3; u++) p.px(Math.round(p.w * cx + u), Math.round(p.h * 0.32 + (u * u) * 0.12), '#2a2a3a');
      P.elipse(p, p.w * cx, p.h * 0.6, p.w * 0.1, p.h * 0.1, '#f2b6d0'); p.px(Math.round(p.w * cx), Math.round(p.h * 0.6), '#a6e0b0');
    }
    p.ret(Math.round(p.w * 0.45), Math.round(p.h * 0.72), Math.round(p.w * 0.1), 1, '#2a2a3a');
  } });
}

function montar() {
  return B.montar('ogerpon_wellspring', { semente: 1022, manga: { cor: '#2a70c4', faixa: '#7cc8f0', faixa_de: 4.6, faixa_ate: 7.4 }, mascara });
}
module.exports = { montar };
