// Consolidação 2, H-002 parte 2: dica de item na barra e "PS" na batalha.
// Uso: node jogar_h002b.mjs <porta_cdp> <url> <pasta_evidencias>
import { conectar, novoJogo } from './cdp_bench.mjs';

const [porta, url, pasta] = process.argv.slice(2);
const c = await conectar(porta);
const foto = n => c.foto(`${pasta}/H-002_${n}.png`).then(() => console.log('foto', n));
await novoJogo(c, url);
await c.esperar(2);
await c.js('window.muriloSpawnar(3); 1');
await c.esperar(6);
await c.js('window.muriloBatalhar(); 1');
await c.esperar(8);
await foto('05_batalha_ps');
await c.esperar(4);
await foto('05_batalha_ps_b');
c.fechar();
