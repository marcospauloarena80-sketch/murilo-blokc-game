'use strict';
// Pinturas reutilizáveis sobre um Pintor (cabelo, costuras, cadarços, tricô, fivela).
const { mult, mistura, ruido } = require('./atlas');

// Fios verticais: linhas mais escuras a cada 3 texels, brilho no alto, pontas mais claras.
function cabelo(p, base, opcoes = {}) {
  const escuro = opcoes.escuro || mult(base, 0.72);
  const claro = opcoes.claro || mistura(base, '#ffffff', 0.18);
  const pontas = opcoes.pontas || null;
  for (let x = 0; x < p.w; x++) {
    const fase = (x + (opcoes.fase || 0)) % 3;
    for (let y = 0; y < p.h; y++) {
      const r = ruido(p.x0 + x, p.y0 + y, 31);
      if (fase === 0 && r < 0.85) p.px(x, y, escuro);
      else if (fase === 2 && y < Math.max(2, p.h * 0.3) && r < 0.5) p.px(x, y, claro);
      if (pontas && y >= p.h - 2) p.px(x, y, pontas);
    }
  }
  if (opcoes.ondas) { // cabelo ondulado: traços diagonais claros
    for (let y = 0; y < p.h; y += 4) for (let x = 0; x < p.w; x++) if ((x + y) % 6 < 2) p.px(x, y + (x % 3), claro);
  }
}

function costura(p, x0, y0, x1, y1, c) {
  const dx = x1 - x0, dy = y1 - y0;
  const n = Math.max(Math.abs(dx), Math.abs(dy));
  for (let i = 0; i <= n; i += 2) p.px(Math.round(x0 + dx * i / n), Math.round(y0 + dy * i / n), c);
}

function cadarcos(p, cx, y0, n, c) { for (let i = 0; i < n; i++) { p.ret(cx - 2, y0 + i * 2, 2, 1, c); p.ret(cx + 1, y0 + i * 2, 2, 1, c); } }

function trico(p, base) {
  const escuro = mult(base, 0.8), claro = mistura(base, '#ffffff', 0.12);
  for (let y = 0; y < p.h; y++) for (let x = 0; x < p.w; x++) {
    if ((x + (y % 2)) % 2 === 0) p.px(x, y, y % 2 === 0 ? claro : escuro);
  }
}

function fivela(p, cx, cy, ouro) { p.ret(cx - 2, cy - 1, 4, 3, ouro); p.ret(cx - 1, cy, 2, 1, mult(ouro, 0.6)); }

module.exports = { cabelo, costura, cadarcos, trico, fivela };
