// Consolidação 2, E-006: doces no jogo (captura -> ficha -> depósito -> soltar -> usos) em 1280×673.
// Uso: node jogar_e006.mjs <porta_cdp> <url> <pasta_evidencias>
// Só a primeira parte (até os usos); salvar, sair ao menu e Continuar estão em jogar_e006b.mjs.
import { conectar, novoJogo } from './cdp_bench.mjs';

const [porta, url, pasta] = process.argv.slice(2);
const c = await conectar(porta);
const est = () => c.sonda('muriloEstado', [], 'muriloUltimoEstado');
const clk = t => c.sonda('muriloClicar', [t], 'muriloUltimosBotoes');
const foto = n => c.foto(`${pasta}/${n}.png`).then(() => console.log('foto', n));
const letra = async (k, code, vk) => {
  await c.tecla('keyDown', k, code, vk);
  await c.esperar(0.15);
  await c.tecla('keyUp', k, code, vk);
};
const doces = async () => (await est()).campanha.doces;
const saldo = async () => Object.values((await doces()).saldo || {})[0] || 0;
const ok = (cond, msg) => { console.log(cond ? 'OK  ' : 'FALHA', msg); if (!cond) process.exitCode = 1; };

console.log('jogo', JSON.stringify(await novoJogo(c, url)));
await c.esperar(1);
await c.js('window.muriloDar("poke_bola", 30); 1');
await c.js('window.muriloSpawnar(12); 1');
await c.esperar(5);

// 1. Captura de verdade: 3 doces da linha.
const ACEITAS = ['lillipup', 'rookidee', 'glameow', 'abra', 'flabebe', 'solosis', 'pidgey', 'rattata'];
let especie = '';
for (let r = 0; r < 12 && !especie; r++) {
  await c.js('window.muriloSpawnar(4); 1');
  await c.esperar(2);
  let alvo = '';
  for (const a of ACEITAS) {
    await c.js(`window.muriloBatalhar("${a}"); 1`);
    await c.esperar(1);
    alvo = await c.js('window.muriloUltimaBatalha');
    if (alvo) break;
  }
  if (!alvo) continue;
  await c.esperar(5);
  for (let i = 0; i < 16; i++) {
    const e = await est();
    if (e.equipe > 1) { especie = alvo; break; }
    if (e.estado === 'PLAYING') break;
    await clk('Poké Bola');
    await c.esperar(0.8);
    await clk('Poké Bola (');
    await c.esperar(0.5 + Math.random() * 1.5);
    await clk('Lançar!');
    await c.esperar(6);
  }
  if (!especie) { await clk('Fugir'); await c.esperar(2); await clk('Fugir'); await c.esperar(3); }
}
await c.esperar(2);
await foto('E-006_01_captura');
const d0 = await doces();
console.log('capturou', especie, JSON.stringify(d0));
ok(especie !== '' && (await saldo()) === 3, 'captura deu 3 doces da linha');
ok((d0.registro || []).some(t => t.startsWith('Captura de')), 'registro da captura');
await clk('Fechar');
await c.esperar(2);

// 2. Extras da mesma espécie (só para ter o que soltar): 4 enchem a equipe, 5 vão ao depósito.
for (let i = 0; i < 9; i++) await c.js(`window.muriloDarCubelin("${especie}", 2); 1`);
let e = await est();
const Y0 = e.npcs.find(n => n.id === 'lina').pos[1];
const falarCom = async (nx, nz) => {
  for (const [dx, dz] of [[0, -1.3], [0, 1.3], [-1.3, 0], [1.3, 0], [1.1, 0], [-1.1, 0]]) {
    await c.js(`window.muriloTeleportar(${nx + dx},${Y0},${nz + dz})`);
    await c.esperar(1.3);
    await c.js(`window.muriloMirar(${Math.floor(nx)},${Y0},${Math.floor(nz)})`);
    await c.esperar(0.4);
    if ((await est()).mira?.grupo === 'npc') { await letra('e', 'KeyE', 69); await c.esperar(1.2); return true; }
  }
  return false;
};
// A 1ª conversa aceita a missão e fecha; o botão Laboratório vem na conversa seguinte.
for (let t = 0; t < 4; t++) {
  ok(await falarCom(64.5, 72.5), 'falou com a Lina');
  for (let i = 0; i < 14; i++) {
    if ((await clk('Laborat')).apertou) break;
    await clk('Aceitar');
    await clk('Avançar');
    await c.esperar(0.7);
  }
  await c.esperar(2);
  const v = await c.sonda('muriloClicar', ['zzz'], 'muriloUltimosBotoes');
  if (v.visiveis.includes('Guarda-roupa')) break;
}
await foto('E-005_lab_01_equipe');

// 3. Soltar do depósito (confirmação mostra o que recebe); equipe não tem botão Soltar.
let antes = await saldo();
await clk('Soltar');
await c.esperar(1);
await foto('E-005_lab_02_confirmar_soltar');
await clk('Sim, soltar');
await c.esperar(1);
const ganho1 = (await saldo()) - antes;
ok(ganho1 >= 1 && ganho1 <= 3, `soltar deu ${ganho1} (1 a 3 pelo estágio)`);
await foto('E-005_lab_03_depois_de_soltar');
for (let i = 0; i < 3; i++) { await clk('Soltar'); await c.esperar(0.5); await clk('Sim, soltar'); await c.esperar(0.7); }
console.log('saldo depois de soltar 4:', await saldo());
ok((await saldo()) === 3 + 4 * ganho1, 'saldo = 3 + 4 liberações');

// 4. Ficha: saldo, +1 nível e +1 batalha pelos funis.
await clk('Ver');
await c.esperar(1);
await foto('E-005_lab_04_ficha_saldo');
await c.cmd('Input.dispatchMouseEvent', { type: 'mouseWheel', x: 1000, y: 420, deltaX: 0, deltaY: 800 });
await c.esperar(0.7);
await foto('E-005_lab_05_ficha_botoes');
antes = await saldo();
await clk('Subir 1 nível');
await c.esperar(0.8);
await foto('E-006_02_confirma_nivel');
await clk('Confirmar');
await c.esperar(1);
ok(antes - (await saldo()) === 2, 'subir nível custou 2 (Nv.2 -> 3)');
await foto('E-006_03_depois_do_nivel');
await c.cmd('Input.dispatchMouseEvent', { type: 'mouseWheel', x: 1000, y: 420, deltaX: 0, deltaY: 800 });
antes = await saldo();
await clk('+1 batalha');
await c.esperar(0.8);
await foto('E-006_04_confirma_contador');
await clk('Confirmar');
await c.esperar(1);
ok(antes - (await saldo()) === 5, '+1 batalha custou 5');
await foto('E-006_05_depois_do_contador');
console.log('saldo final da etapa:', await saldo(), JSON.stringify((await doces()).registro));
c.fechar();
