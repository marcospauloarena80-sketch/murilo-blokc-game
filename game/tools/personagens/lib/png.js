'use strict';
// PNG RGBA 8 bits sem dependências (zlib do Node). Também lê PNG simples (RGBA/RGB, sem entrelaçamento).
const zlib = require('zlib');
const crcTab = new Int32Array(256);
for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = (c & 1) ? (0xedb88320 ^ (c >>> 1)) : (c >>> 1); crcTab[n] = c; }
function crc32(buf) { let c = -1; for (let i = 0; i < buf.length; i++) c = crcTab[(c ^ buf[i]) & 0xff] ^ (c >>> 8); return (c ^ -1) >>> 0; }
function chunk(tipo, dados) {
  const len = Buffer.alloc(4); len.writeUInt32BE(dados.length);
  const td = Buffer.concat([Buffer.from(tipo, 'ascii'), dados]);
  const crc = Buffer.alloc(4); crc.writeUInt32BE(crc32(td));
  return Buffer.concat([len, td, crc]);
}
class Imagem {
  constructor(largura, altura) { this.largura = largura; this.altura = altura; this.dados = Buffer.alloc(largura * altura * 4); }
  por(x, y, r, g, b, a = 255) {
    if (x < 0 || y < 0 || x >= this.largura || y >= this.altura) return;
    const i = (y * this.largura + x) * 4; this.dados[i] = r; this.dados[i + 1] = g; this.dados[i + 2] = b; this.dados[i + 3] = a;
  }
  ler(x, y) { const i = (y * this.largura + x) * 4; return [this.dados[i], this.dados[i + 1], this.dados[i + 2], this.dados[i + 3]]; }
  png() {
    const linha = this.largura * 4 + 1;
    const bruto = Buffer.alloc(linha * this.altura);
    for (let y = 0; y < this.altura; y++) { bruto[y * linha] = 0; this.dados.copy(bruto, y * linha + 1, y * this.largura * 4, (y + 1) * this.largura * 4); }
    const ihdr = Buffer.alloc(13); ihdr.writeUInt32BE(this.largura, 0); ihdr.writeUInt32BE(this.altura, 4); ihdr[8] = 8; ihdr[9] = 6; ihdr[10] = 0; ihdr[11] = 0; ihdr[12] = 0;
    return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', ihdr), chunk('IDAT', zlib.deflateSync(bruto, { level: 9 })), chunk('IEND', Buffer.alloc(0))]);
  }
}
module.exports = { Imagem };
