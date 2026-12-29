// Consolidação 2, D-006: roteiro jogado das dicas e controles (1280×673).
// Uso: node jogar_d006.mjs <porta_cdp> <url> <pasta_evidencias>
import { conectar, novoJogo } from './cdp_bench.mjs';

const [porta, url, pasta] = process.argv.slice(2);
const c = await conectar(porta);
const foto = n => c.foto(`${pasta}/D-006_${n}.png`).then(() => console.log('foto', n));
const letra = async (k, code, vk) => {
  await c.tecla('keyDown', k, code, vk);
  await c.esperar(0.15);
  await c.tecla('keyUp', k, code, vk);
};
const estado = () => c.sonda('muriloEstado', [], 'muriloUltimoEstado');
const clicarTexto = t => c.sonda('muriloClicar', [t], 'muriloUltimosBotoes');

const jogo = await novoJogo(c, url);
console.log('jogo', JSON.stringify(jogo));
await c.esperar(1);
await foto('01_dicas_hud');
await letra('f', 'KeyF', 70);
await c.esperar(0.6);
const e = await estado();
console.log('apos F', JSON.stringify({ modo: e.modo, voando: e.voando, estado: e.estado }));
await foto('02_aviso_f_aventura');
await c.esperar(9);
// Mapa grande (M) mostra a ficha da missão principal embaixo do mapa.
await letra('m', 'KeyM', 77);
await c.esperar(1.5);
await foto('03_ficha_minimapa_e_faixa');
await letra('m', 'KeyM', 77);
await c.esperar(1);
// Pausa → Opções → rótulos de volume → Controles.
await c.tecla('keyDown', 'Escape', 'Escape', 27);
await c.tecla('keyUp', 'Escape', 'Escape', 27);
await c.esperar(1.5);
console.log('pausa', JSON.stringify(await clicarTexto('Opções')));
await c.esperar(1.5);
await foto('04_opcoes_rotulos_volume');
console.log('controles', JSON.stringify(await clicarTexto('Controles')));
await c.esperar(1.5);
await foto('05_painel_controles');
console.log('fechar', JSON.stringify(await clicarTexto('Fechar')));
await c.esperar(1);
await foto('06_painel_fechado');
c.fechar();
