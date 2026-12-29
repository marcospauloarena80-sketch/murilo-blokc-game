// Consolidação 2, H-002: captura no jogo dos textos PT-BR novos (1280×673).
// Uso: node jogar_h002.mjs <porta_cdp> <url> <pasta_evidencias>
import { conectar, novoJogo } from './cdp_bench.mjs';

const [porta, url, pasta] = process.argv.slice(2);
const c = await conectar(porta);
const foto = n => c.foto(`${pasta}/H-002_${n}.png`).then(() => console.log('foto', n));
const letra = async (k, code, vk) => {
  await c.tecla('keyDown', k, code, vk);
  await c.esperar(0.15);
  await c.tecla('keyUp', k, code, vk);
};
await novoJogo(c, url);
await c.esperar(2);
await c.js('window.muriloDar("compartilhador_xp", 1); window.muriloDar("gema_aco", 1); window.muriloDar("bola_citrina", 3); 1');
await c.esperar(1);
await c.js('window.muriloDarCubelin("rotom_heat", 20); window.muriloDarCubelin("deoxys_attack", 20); 1');
await c.esperar(3);
for (const [k, vk] of [['1', 49], ['2', 50], ['3', 51]]) {
  await letra(k, 'Digit' + k, vk);
  await c.esperar(1.2);
  await foto('01_barra_' + k);
}
await letra('j', 'KeyJ', 74);
await c.esperar(2.5);
for (const nome of ['rotom', 'deoxys']) {
  await c.clicar(167, 180);
  await c.esperar(0.3);
  for (const ch of nome) await letra(ch, 'Key' + ch.toUpperCase(), ch.toUpperCase().charCodeAt(0));
  await c.esperar(1.5);
  await foto('02_busca_' + nome);
  await c.clicar(101, 320);
  await c.esperar(2.5);
  await foto('03_ficha_' + nome);
  await c.clicar(105, 137);
  await c.esperar(1.2);
  await c.clicar(367, 180);
  await c.esperar(0.3);
}
c.fechar();
