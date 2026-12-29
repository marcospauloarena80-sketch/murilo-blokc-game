// Consolidação 2, H-004: revisão jogada das telas alteradas (1280×673): HUD, Laboratório,
// Pokédex, batalhas (selvagem, treinador, líder), Controles. Reaproveita os auxiliares do D-010.
// Uso: node jogar_h004b.mjs <porta_cdp> <url> <pasta> <prefixo>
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
await foto('01_hud_inicio');
await letra('f', 'KeyF', 70);
await c.esperar(0.6);
await foto('02_aviso_f_0_insignias');
await c.esperar(6);
for (const s of ['venusaur', 'rattata', 'igglybuff', 'zigzagoon']) await c.js(`window.muriloDarCubelin("${s}",30)`);
await c.esperar(1);
await falarCom(64.5, 72.5);
await foto('03_dialogo_lina');
await ate('Aceitar');
await c.esperar(1.5);
await foto('04_hud_missao');
// Laboratório
await falarCom(64.5, 72.5);
if (await ate('Laboratório')) {
  await c.esperar(1.5);
  await foto('05_laboratorio');
  const e = await estado();
  console.log('equipe', JSON.stringify(e.especies_equipe));
  await c.clicar(617, 244);
  await c.esperar(1);
  await foto('06_laboratorio_ver');
  await clicarTexto('Fechar');
  await c.esperar(1);
  await clicarTexto('Fechar');
  await c.esperar(1);
}
// Pokédex
await letra('j', 'KeyJ', 74);
await c.esperar(2.5);
await foto('07_pokedex_lista');
await c.clicar(167, 180);
await c.esperar(0.3);
for (const ch of 'venu') await letra(ch, 'Key' + ch.toUpperCase(), ch.toUpperCase().charCodeAt(0));
await c.esperar(1.5);
await foto('08_pokedex_busca');
await c.clicar(101, 320);
await c.esperar(2.5);
await foto('09_pokedex_ficha');
await letra('Escape', 'Escape', 27);
await c.esperar(1);
await letra('Escape', 'Escape', 27);
await c.esperar(1);
console.log('estado apos dex', (await estado()).estado);
// Batalhas de treinador/guardião
let n = 0;
for (const [nx, nz] of [[74.5, 74.5], [54.5, 74.5]]) {
  const ok = await falarCom(nx, nz);
  if (!ok) { console.log('sem NPC em', nx, nz); continue; }
  await foto(`10_npc_${n}_dialogo`);
  if (!(await ate('Desafiar'))) { console.log('sem Desafiar em', nx, nz); continue; }
  await c.esperar(3);
  await foto(`11_treinador_${n}_abertura`);
  await c.clicar(640, 330);
  // A entrada do líder (câmera colada que abre) roda em tempo de jogo, lento no Chrome sem GPU:
  // espera a câmera parar (duas leituras iguais) em vez de contar segundos.
  let anterior = '';
  for (let k = 0; k < 40; k++) {
    await c.esperar(1.5);
    const atual = JSON.stringify((await c.sonda('muriloArena', [], 'muriloUltimaArena')).camera);
    if (atual === anterior) break;
    anterior = atual;
  }
  await foto(`12_treinador_${n}_batalha`);
  await c.clicar(1020, 520);
  await c.esperar(2.5);
  await foto(`13_treinador_${n}_super`);
  console.log('batalha', nx, nz, await batalhar());
  await foto(`14_apos_batalha_${n}`);
  n++;
}
await c.esperar(2);
await foto('15_hud_insignias');
await letra('f', 'KeyF', 70);
await c.esperar(0.7);
await foto('16_aviso_f_com_insignias');
await c.esperar(6);
// Montar sem montaria
await letra('b', 'KeyB', 66);
await c.esperar(0.6);
await foto('17_montar_aviso');
await c.esperar(5);
// Selvagens
await c.js('window.muriloSpawnar(12); 1');
await c.esperar(5);
for (let i = 0; i < 3; i++) {
  await c.js('window.muriloSpawnar(4); 1');
  await c.esperar(2);
  await c.js('window.muriloBatalhar(); 1');
  await c.esperar(7);
  const esp = await c.js('window.muriloUltimaBatalha');
  console.log('selvagem', i, esp, (await estado()).estado);
  await foto(`20_selvagem_${i}_${esp}`);
  await clicarTexto('Fugir');
  await c.esperar(2.5);
  await clicarTexto('Fechar');
  await c.esperar(2);
}
// Controles
await letra('Escape', 'Escape', 27);
await c.esperar(1.5);
console.log('opcoes', JSON.stringify(await clicarTexto('Opções')));
await c.esperar(1.5);
await foto('30_opcoes');
await clicarTexto('Controles');
await c.esperar(1.5);
await foto('31_controles');
c.fechar();
