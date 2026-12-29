// Consolidação 2, E-006 (parte 3): Continuar do menu e conferir o saldo de doces (ida e volta do save).
// Uso: node jogar_e006c.mjs <porta_cdp> <pasta_evidencias>
import { conectar } from './cdp_bench.mjs';

const [porta, pasta] = process.argv.slice(2);
const c = await conectar(porta);
await c.cmd('Emulation.setDeviceMetricsOverride', { width: 1280, height: 673, deviceScaleFactor: 1, mobile: false });
await c.esperar(1.5);
const est = () => c.sonda('muriloEstado', [], 'muriloUltimoEstado');
const clk = t => c.sonda('muriloClicar', [t], 'muriloUltimosBotoes');
const foto = n => c.foto(`${pasta}/${n}.png`).then(() => console.log('foto', n));
const letra = async (k, code, vk) => {
  await c.tecla('keyDown', k, code, vk);
  await c.esperar(0.15);
  await c.tecla('keyUp', k, code, vk);
};
const ok = (cond, msg) => { console.log(cond ? 'OK  ' : 'FALHA', msg); if (!cond) process.exitCode = 1; };

for (let i = 0; i < 40; i++) {
  await c.clicar(865, 335); // Continuar
  await c.esperar(3);
  if ((await c.js('typeof window.muriloClicar')) === 'function') break;
}
await c.esperar(5);
const e = await est();
console.log('estado', e.estado, 'equipe', e.equipe, JSON.stringify(e.campanha.doces));
ok(e.estado === 'PLAYING', 'o mundo voltou a jogar');
ok(Object.values(e.campanha.doces.saldo || {})[0] === 1, 'saldo de 1 doce intacto depois de Continuar');
ok((e.campanha.doces.registro || []).length === 8, 'registro com 8 entradas intacto');
const Y0 = e.npcs.find(n => n.id === 'lina').pos[1];
for (let t = 0; t < 3; t++) {
  for (const [dx, dz] of [[0, -1.3], [0, 1.3], [-1.3, 0], [1.3, 0]]) {
    await c.js(`window.muriloTeleportar(${64.5 + dx},${Y0},${72.5 + dz})`);
    await c.esperar(1.3);
    await c.js(`window.muriloMirar(64,${Y0},72)`);
    await c.esperar(0.4);
    if ((await est()).mira?.grupo === 'npc') break;
  }
  await letra('e', 'KeyE', 69);
  await c.esperar(1.2);
  for (let i = 0; i < 14; i++) {
    if ((await clk('Laborat')).apertou) break;
    await clk('Avançar');
    await c.esperar(0.7);
  }
  await c.esperar(2);
  if ((await clk('zzz')).visiveis.includes('Guarda-roupa')) break;
}
await clk('Ver');
await c.esperar(1);
await foto('E-006_11_ficha_depois_de_continuar');
await clk('Fechar');
c.fechar();
