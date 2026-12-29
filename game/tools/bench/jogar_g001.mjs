// G-001: NPCs com modelo nos ginásios (mundo de teste). Mira cada NPC de perto e fotografa.
import { conectar, novoJogo } from './cdp_bench.mjs';
const [porta, url, pasta] = process.argv.slice(2);
const c = await conectar(porta);
await novoJogo(c, url);
await c.esperar(6);
const alvos = JSON.parse(process.env.ALVOS);
await c.js('window.muriloTeleportar(64, 38, 150)'); await c.esperar(8);
for (const a of alvos) {
  await c.js(`window.muriloTeleportar(${a.via[0]}, ${a.via[1]}, ${a.via[2]})`); await c.esperar(6);
  await c.js(`window.muriloTeleportar(${a.de[0]}, ${a.de[1]}, ${a.de[2]})`); await c.esperar(4);
  await c.js(`window.muriloMirar(${a.mira[0]}, ${a.mira[1]}, ${a.mira[2]})`); await c.esperar(1.5);
  console.log(a.n, JSON.stringify(await c.js('window.muriloUltimoTeleporte')));
  await c.foto(`${pasta}/G-001_${a.n}.png`);
}
c.fechar();
