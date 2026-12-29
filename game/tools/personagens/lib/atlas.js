'use strict';
// Atlas de textura (empacotador em prateleiras) e Pintor de faces. As coordenadas do Pintor
// são "do observador": x cresce para a direita e y para baixo, como quem olha a face por fora
// (conferido na sonda de orientação: a textura aparece sem espelhar em todas as faces).
const { Imagem } = require('./png');

function cor(c) {
  if (Array.isArray(c)) return c;
  const n = parseInt(c.slice(1), 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
}
function limitar(v) { return Math.max(0, Math.min(255, Math.round(v))); }
function mult(c, f) { return cor(c).map(v => limitar(v * f)); }
function mistura(a, b, t) { a = cor(a); b = cor(b); return a.map((v, i) => limitar(v * (1 - t) + b[i] * t)); }
function ruido(x, y, semente) {
  let h = (x * 374761393 + y * 668265263 + semente * 1274126177) | 0;
  h = Math.imul(h ^ (h >>> 13), 1274126177);
  return ((h ^ (h >>> 16)) >>> 0) / 4294967296;
}

class Pintor {
  constructor(img, x0, y0, w, h, espelhado = false) {
    this.img = img; this.x0 = x0; this.y0 = y0; this.w = w; this.h = h; this.espelhado = espelhado;
  }
  _x(x) { return this.espelhado ? this.w - 1 - x : x; }
  px(x, y, c) {
    x = Math.round(x); y = Math.round(y);
    if (x < 0 || y < 0 || x >= this.w || y >= this.h) return;
    const [r, g, b] = cor(c);
    this.img.por(this.x0 + this._x(x), this.y0 + y, r, g, b, 255);
  }
  ler(x, y) { return this.img.ler(this.x0 + this._x(x), this.y0 + y).slice(0, 3); }
  preencher(c) { this.ret(0, 0, this.w, this.h, c); }
  ret(x, y, w, h, c) { for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) this.px(x + i, y + j, c); }
  // Retângulo em frações da face (0..1), útil pra desenhar sem saber o tamanho em texels.
  retf(fx, fy, fw, fh, c) { this.ret(Math.round(fx * this.w), Math.round(fy * this.h), Math.max(1, Math.round(fw * this.w)), Math.max(1, Math.round(fh * this.h)), c); }
  linhaH(x0, x1, y, c) { for (let x = x0; x <= x1; x++) this.px(x, y, c); }
  linhaV(x, y0, y1, c) { for (let y = y0; y <= y1; y++) this.px(x, y, c); }
  moldura(c) { this.linhaH(0, this.w - 1, 0, c); this.linhaH(0, this.w - 1, this.h - 1, c); this.linhaV(0, 0, this.h - 1, c); this.linhaV(this.w - 1, 0, this.h - 1, c); }
  disco(cx, cy, r, c) { for (let y = -r; y <= r; y++) for (let x = -r; x <= r; x++) if (x * x + y * y <= r * r + r * 0.5) this.px(cx + x, cy + y, c); }
  // Símbolo de Poké Bola: metade de cima vermelha, de baixo branca, linha e botão.
  pokebola(cx, cy, r, vermelho = '#d8262c', branco = '#f4f4f4', escuro = '#1a1a1a') {
    this.disco(cx, cy, r, escuro);
    for (let y = -r; y <= r; y++) for (let x = -r; x <= r; x++) {
      if (x * x + y * y <= (r - 1) * (r - 1) + (r - 1) * 0.5) this.px(cx + x, cy + y, y < 0 ? vermelho : branco);
    }
    this.linhaH(cx - r + 1, cx + r - 1, cy, escuro);
    if (r >= 3) { this.disco(cx, cy, Math.max(1, Math.round(r / 3)), escuro); this.px(cx, cy, branco); }
  }
  cada(fn) { for (let y = 0; y < this.h; y++) for (let x = 0; x < this.w; x++) this.px(x, y, fn(x, y, this.ler(x, y))); }
  sombrear(f) { this.cada((x, y, c) => mult(c, f)); }
  ruido(amp, semente) { this.cada((x, y, c) => mult(c, 1 + (ruido(this.x0 + x, this.y0 + y, semente) - 0.5) * 2 * amp)); }
  // Vista espelhada (x invertido) sobre a mesma região: pra pintar a peça da esquerda a partir da direita.
  espelho() { return new Pintor(this.img, this.x0, this.y0, this.w, this.h, !this.espelhado); }
}

class Atlas {
  constructor(largura = 256, altura = 256) {
    this.img = new Imagem(largura, altura); this.largura = largura; this.altura = altura;
    this.x = 0; this.y = 0; this.alturaLinha = 0;
    // Fundo escuro neutro: se a amostragem de uma face rotacionada pegar a calha, vira uma linha de sombra, não magenta.
    for (let y = 0; y < altura; y++) for (let x = 0; x < largura; x++) this.img.por(x, y, 48, 48, 48, 255);
  }
  alocar(w, h) {
    // calha de 2 texels entre faces (1 de cada lado), começando em (1, 1)
    if (this.x === 0 && this.y === 0) { this.x = 1; this.y = 1; }
    if (this.x + w + 1 > this.largura) { this.x = 1; this.y += this.alturaLinha + 2; this.alturaLinha = 0; }
    if (this.y + h + 1 > this.altura) throw new Error(`atlas ${this.largura}x${this.altura} cheio ao alocar ${w}x${h}`);
    const r = { x: this.x, y: this.y, w, h };
    this.x += w + 2; this.alturaLinha = Math.max(this.alturaLinha, h);
    return r;
  }
  pintor(r) { return new Pintor(this.img, r.x, r.y, r.w, r.h); }
  // Estende a borda da face 1 texel pra fora (calha): a amostragem nearest nas bordas de cubos
  // rotacionados não pega o fundo.
  calha(r) {
    const img = this.img;
    const copia = (sx, sy, dx, dy) => { if (dx < 0 || dy < 0 || dx >= this.largura || dy >= this.altura) return; const [a, b, c] = img.ler(sx, sy); img.por(dx, dy, a, b, c, 255); };
    for (let x = r.x; x < r.x + r.w; x++) { copia(x, r.y, x, r.y - 1); copia(x, r.y + r.h - 1, x, r.y + r.h); }
    for (let y = r.y; y < r.y + r.h; y++) { copia(r.x, y, r.x - 1, y); copia(r.x + r.w - 1, y, r.x + r.w, y); }
    copia(r.x, r.y, r.x - 1, r.y - 1); copia(r.x + r.w - 1, r.y, r.x + r.w, r.y - 1); copia(r.x, r.y + r.h - 1, r.x - 1, r.y + r.h); copia(r.x + r.w - 1, r.y + r.h - 1, r.x + r.w, r.y + r.h);
  }
}
module.exports = { Atlas, Pintor, cor, mult, mistura, ruido };
