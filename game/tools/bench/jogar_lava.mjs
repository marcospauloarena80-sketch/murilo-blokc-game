// Revisão jogada do retorno da lava e da animação (piloto Fogo, mundo de teste).
import { conectar, novoJogo } from './cdp_bench.mjs';
const [porta, url, pasta] = process.argv.slice(2);
const c = await conectar(porta);
await novoJogo(c, url);
await c.esperar(6);
const pos = async () => (await c.sonda('muriloEstado', [], 'muriloUltimoEstado')).pos;
// largada da 2ª etapa: mundo (44.5, ~36, 225.5)
await c.js('window.muriloTeleportar(44.5, 40, 225.5)'); await c.esperar(5);
console.log('na largada', JSON.stringify(await pos()));
await c.foto(`${pasta}/fogo_lava_00_largada.png`);
await c.js('window.muriloTeleportar(60, 37.2, 200)'); await c.esperar(1.5);
await c.foto(`${pasta}/fogo_lava_01_caindo.png`);
await c.esperar(5);
console.log('apos cair na lava', JSON.stringify(await pos()));
await c.foto(`${pasta}/fogo_lava_02_voltou.png`);
await c.js('window.muriloTeleportar(56, 40, 160)'); await c.esperar(3);
await c.foto(`${pasta}/fogo_lava_03_anim_a.png`);
await c.esperar(2);
await c.foto(`${pasta}/fogo_lava_04_anim_b.png`);
c.fechar();
