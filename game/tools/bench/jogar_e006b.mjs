// Consolidação 2, E-006 (parte 2): equipe -> depósito -> soltar, salvar e sair ao menu.
// Continua a mesma página de jogar_e006.mjs. Uso: node jogar_e006b.mjs <porta_cdp> <pasta_evidencias>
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
const doces = async () => (await est()).campanha.doces;
const ok = (cond, msg) => { console.log(cond ? 'OK  ' : 'FALHA', msg); if (!cond) process.exitCode = 1; };

await c.cmd('Input.dispatchMouseEvent', { type: 'mouseWheel', x: 400, y: 330, deltaX: 0, deltaY: -2000 });
await c.esperar(0.7);
await c.clicar(300, 349); // 2º da equipe (o capturado) vai para o depósito
await c.esperar(1);
await foto('E-006_06_equipe_para_deposito');
ok((await est()).equipe === 5, 'o capturado saiu da equipe (5/6)');
await clk('Soltar');
await c.esperar(0.8);
await foto('E-006_07_confirma_soltar_depois_do_deposito');
await clk('Sim, soltar');
await c.esperar(1);
await foto('E-006_08_depois_de_soltar');
const d = await doces();
console.log('saldo', JSON.stringify(d.saldo));
ok(Object.values(d.saldo)[0] === 1, 'saldo 1 depois de soltar (0 + 1)');
await clk('Fechar');
await c.esperar(1);
await letra('Escape', 'Escape', 27);
await c.esperar(1.5);
await clk('Salvar');
await c.esperar(2);
await foto('E-006_09_salvo');
await clk('Sair para o Menu');
await c.esperar(1.5);
await clk('Sair');
await c.esperar(3);
await foto('E-006_10_menu');
c.fechar();
