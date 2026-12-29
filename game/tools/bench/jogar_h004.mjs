// Consolidação 2, H-004: captura no jogo do aviso do F e das batalhas (1280×673).
// Uso: node jogar_h004.mjs <porta_cdp> <url> <pasta_saida> <prefixo> [rodadas]
import { conectar, novoJogo } from './cdp_bench.mjs';

const [porta, url, pasta, pre, rodadas = '5'] = process.argv.slice(2);
const c = await conectar(porta);
const foto = n => c.foto(`${pasta}/${pre}_${n}.png`).then(() => console.log('foto', n));
const letra = async (k, code, vk) => {
  await c.tecla('keyDown', k, code, vk);
  await c.esperar(0.15);
  await c.tecla('keyUp', k, code, vk);
};
const estado = () => c.sonda('muriloEstado', [], 'muriloUltimoEstado');
const clicarTexto = t => c.sonda('muriloClicar', [t], 'muriloUltimosBotoes');

console.log('jogo', JSON.stringify(await novoJogo(c, url)));
await c.esperar(1);
await letra('f', 'KeyF', 70);
await c.esperar(0.6);
await foto('01_aviso_f');
await c.esperar(8);
await c.js('window.muriloSpawnar(12); 1');
await c.esperar(6);
for (let i = 0; i < Number(rodadas); i++) {
  await c.js('window.muriloSpawnar(4); 1');
  await c.esperar(2);
  await c.js('window.muriloBatalhar(); 1');
  await c.esperar(7);
  const e = await estado();
  const esp = await c.js('window.muriloUltimaBatalha');
  console.log('batalha', i, esp, e && e.estado);
  await foto(`02_batalha_${i}_${esp}`);
  console.log('fugir', JSON.stringify(await clicarTexto('Fugir')));
  await c.esperar(3);
  await clicarTexto('Fugir');
  await c.esperar(3);
  console.log('apos', (await estado()).estado);
}
c.fechar();
