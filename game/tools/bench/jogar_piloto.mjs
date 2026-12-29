// Consolidação 2: revisão jogada de um piloto de ginásio no mundo de teste.
// Uso: node jogar_piloto.mjs <porta_cdp> <url> <pasta> <prefixo> [x,y,z;x,y,z...]
import { conectar, novoJogo } from './cdp_bench.mjs';
const [porta, url, pasta, pre, pontos] = process.argv.slice(2);
const c = await conectar(porta);
const jogo = await novoJogo(c, url);
console.log('jogo', JSON.stringify(jogo));
await c.esperar(6);
const est = async () => c.sonda('muriloEstado', [], 'muriloUltimoEstado');
console.log('estado', JSON.stringify(await est()));
await c.foto(`${pasta}/${pre}_00_inicio.png`);
let i = 1;
for (const p of (pontos || '').split(';').filter(Boolean)) {
  const [x, y, z] = p.split(',').map(Number);
  await c.js(`window.muriloTeleportar(${x}, ${y}, ${z})`);
  await c.esperar(5);
  const e = await est();
  console.log('ponto', p, JSON.stringify({ pos: e.pos, estado: e.estado }));
  await c.foto(`${pasta}/${pre}_${String(i++).padStart(2, '0')}.png`);
}
c.fechar();
