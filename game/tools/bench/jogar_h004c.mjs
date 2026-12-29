// Consolidação 2, H-004: revisão jogada das telas alteradas (1280×673): HUD, Laboratório,
// Pokédex, batalhas (selvagem, treinador, líder), Controles. Reaproveita os auxiliares do D-010.
// Uso: node jogar_h004c.mjs <porta_cdp> <url> <pasta> <prefixo>
import { conectar, novoJogo } from './cdp_bench.mjs';

const [porta, url, pasta, pre] = process.argv.slice(2);
let Y0 = 30;
const c = await conectar(porta);
const foto = n => c.foto(`${pasta}/${pre}_${n}.png`).then(() => console.log('foto', n));
const letra = async (k, code, vk, seg = 0.15) => {
  await c.tecla('keyDown', k, code, vk);
  await c.esperar(seg);
  await c.tecla('keyUp', k, code, vk);
};
const estado = () => c.sonda('muriloEstado', [], 'muriloUltimoEstado');
const clicarTexto = async t => JSON.parse(await c.js(`(window.muriloClicar(${JSON.stringify(t)}), window.muriloUltimosBotoes)`));
const teleportar = async (x, y, z, olhar) => {
  await c.js(`window.muriloTeleportar(${x},${y},${z})`);
  await c.esperar(1.6);
  if (olhar) await c.js(`window.muriloMirar(${olhar[0]},${olhar[1]},${olhar[2]})`);
  await c.esperar(0.4);
  return estado();
};
const dist = (a, b) => Math.hypot(a[0] - b[0], a[2] - b[2]);

// Fala com o NPC em (nx, nz): tenta os 4 lados até a mira pegar o NPC; aperta E.
async function falarCom(nx, nz) {
  for (const [dx, dz] of [[0, -1.3], [0, 1.3], [-1.3, 0], [1.3, 0], [1.1, 0], [-1.1, 0]]) {
    await c.js(`window.muriloTeleportar(${nx + dx},${Y0},${nz + dz})`);
    await c.esperar(1.3);
    await c.js(`window.muriloMirar(${Math.floor(nx)},${Y0},${Math.floor(nz)})`);
    await c.esperar(0.4);
    const e = await estado();
    if (e.mira && e.mira.grupo === 'npc') {
      await letra('e', 'KeyE', 69);
      await c.esperar(1.2);
      return true;
    }
  }
  return false;
}
// Avança as falas até aparecer o botão pedido; true se apertou.
async function ate(botao, avancar = 'Avançar', max = 10) {
  for (let i = 0; i < max; i++) {
    const b = await clicarTexto(botao);
    if (b.apertou === botao) return true;
    await clicarTexto(avancar);
    await c.esperar(0.7);
  }
  return false;
}
async function batalhar() {
  await c.esperar(3);
  await c.clicar(640, 330); // cartão de abertura
  await c.esperar(1.5);
  for (let i = 0; i < 30; i++) {
    await c.clicar(1020, 520); // Super golpe
    await c.esperar(1.2);
    await c.clicar(690, 520); // Rápido
    await c.esperar(1.5);
    const b = await clicarTexto('zz');
    if (b.visiveis.includes('Continuar')) {
      await clicarTexto('Continuar');
      await c.esperar(2);
      return true;
    }
  }
  return false;
}



const jogo = await novoJogo(c, url);
console.log('jogo', JSON.stringify(jogo));
await c.esperar(2);
Y0 = (await estado()).npcs.find(n => n.id === 'lina').pos[1];
for (const s of ['venusaur', 'rattata', 'igglybuff', 'zigzagoon']) await c.js(`window.muriloDarCubelin("${s}",30)`);
await c.esperar(1);
// Treinador/líder: os quatro guardiões do vilarejo (mesmos pontos em toda execução).
let n = 0;
for (const [nx, nz] of [[74.5, 74.5], [54.5, 74.5], [54.5, 54.5], [74.5, 54.5]]) {
  const ok = await falarCom(nx, nz);
  if (!ok) { console.log('sem NPC em', nx, nz); continue; }
  if (!(await ate('Desafiar'))) { console.log('sem Desafiar em', nx, nz); continue; }
  await c.esperar(3);
  await c.clicar(640, 330);
  await c.esperar(1);
  await foto(`11_treinador_${n}_entrada`);
  // A entrada do líder (câmera colada que abre) roda em tempo de jogo, que no Chrome sem GPU é lento:
  // espera a câmera parar (duas leituras iguais) em vez de contar segundos.
  let anterior = '';
  for (let k = 0; k < 40; k++) {
    await c.esperar(1.5);
    const atual = JSON.stringify((await c.sonda('muriloArena', [], 'muriloUltimaArena')).camera);
    if (atual === anterior) break;
    anterior = atual;
  }
  await foto(`12_treinador_${n}_batalha`);
  console.log('arena', JSON.stringify(await c.sonda('muriloArena', [], 'muriloUltimaArena')));
  console.log('batalha', nx, nz, await batalhar());
  n++;
}
// Selvagens: batalha, foto, fugir, fechar.
await c.js('window.muriloSpawnar(12); 1');
await c.esperar(5);
for (let i = 0; i < Number(process.env.SELVAGENS || 6); i++) {
  await c.js('window.muriloSpawnar(4); 1');
  await c.esperar(2);
  await c.js('window.muriloBatalhar(); 1');
  await c.esperar(7);
  const esp = await c.js('window.muriloUltimaBatalha');
  console.log('selvagem', i, esp, (await estado()).estado);
  await foto(`20_selvagem_${i}_${esp}`);
  console.log('arena', JSON.stringify(await c.sonda('muriloArena', [], 'muriloUltimaArena')));
  await clicarTexto('Fugir');
  await c.esperar(2.5);
  await clicarTexto('Fechar');
  await c.esperar(2);
  const t = Math.floor(i / 2);
  await c.js(`window.muriloTeleportar(${[64.5, 60.5, 70.5][t]}, ${Y0}, ${[66.5, 66.5, 62.5][t]})`);
  await c.esperar(2);
}
if (process.env.SO_BATALHAS) { c.fechar(); process.exit(0); }
// Pokédex: ficha de um visto
await letra('j', 'KeyJ', 74);
await c.esperar(2.5);
await c.clicar(338, 320);
await c.esperar(2.5);
await foto('40_pokedex_ficha');
await letra('Escape', 'Escape', 27);
await c.esperar(1);
await letra('Escape', 'Escape', 27);
await c.esperar(1);
// Controles
console.log('estado antes do menu', (await estado()).estado);
await letra('Escape', 'Escape', 27);
await c.esperar(1.5);
console.log('opcoes', JSON.stringify(await clicarTexto('Opções')));
await c.esperar(1.5);
await foto('30_opcoes');
await clicarTexto('Controles');
await c.esperar(1.5);
await foto('31_controles');
c.fechar();
