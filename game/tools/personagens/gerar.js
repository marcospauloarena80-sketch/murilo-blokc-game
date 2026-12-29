#!/usr/bin/env node
'use strict';
// Gera um personagem: node gerar.js <nome> [--saida <pasta dos glb>] [--fontes <pasta>] [--sem-blockbench]
// Grava <nome>.glb (jogo), <nome>.bbmodel, <nome>_atlas.png, <nome>_rosto.png, <nome>_modelo.json e
// <nome>_registro.json (fontes, pasta com .gdignore).
const fs = require('fs');
const path = require('path');
const { finalizar } = require('./lib/modelo');
const { construir, resumirGlb } = require('./lib/blockbench');

const args = process.argv.slice(2);
const nome = args[0];
if (!nome) { console.error('uso: node gerar.js <nome> [--saida pasta] [--fontes pasta] [--sem-blockbench]'); process.exit(2); }
const opt = (k, d) => { const i = args.indexOf(k); return i >= 0 ? args[i + 1] : d; };
const raiz = path.resolve(__dirname, '..', '..');
const saida = path.resolve(opt('--saida', path.join(raiz, 'assets', 'models', 'personagens')));
const fontes = path.resolve(opt('--fontes', path.join(saida, 'fontes')));
const semBlockbench = args.includes('--sem-blockbench');

(async () => {
  const spec = require('./personagens/' + nome);
  const { modelo, rosto } = spec.montar();
  const { json, atlasPng, rostoPng } = finalizar(modelo, rosto);
  fs.mkdirSync(fontes, { recursive: true });
  fs.mkdirSync(saida, { recursive: true });
  fs.writeFileSync(path.join(fontes, nome + '_atlas.png'), atlasPng);
  fs.writeFileSync(path.join(fontes, nome + '_rosto.png'), rostoPng);
  fs.writeFileSync(path.join(fontes, nome + '_modelo.json'), JSON.stringify({ ...json, texturas: json.texturas.map(t => ({ nome: t.nome })) }, null, 1));
  const registro = { personagem: nome, data: new Date().toISOString(), cubos: json.cubos.length, grupos: json.grupos.length, animacoes: json.animacoes.map(a => a.nome), atlas: `${json.textura_largura}x${json.textura_altura}` };
  if (!semBlockbench) {
    const r = await construir(json, fontes, { captura: true });
    registro.blockbench = r;
    fs.copyFileSync(path.join(fontes, nome + '.glb'), path.join(saida, nome + '.glb'));
    fs.unlinkSync(path.join(fontes, nome + '.glb'));
    registro.glb = resumirGlb(path.join(saida, nome + '.glb'));
  }
  fs.writeFileSync(path.join(fontes, nome + '_registro.json'), JSON.stringify(registro, null, 1));
  console.log(JSON.stringify(registro, null, 1));
})().catch(e => { console.error('ERRO', e); process.exit(1); });
