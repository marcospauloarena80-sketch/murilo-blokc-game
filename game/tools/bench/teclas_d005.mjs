// Consolidação 2, D-005: Ctrl+W/S/D/A (correr andando) e Ctrl+clique no Chrome
// headless (1280×673). Registra o que a página recebe (keydown/contextmenu e se
// alguém chamou preventDefault) e o que o jogo vê (ações e velocidade da sonda).
// Uso: node teclas_d005.mjs <porta_cdp> <url> <saida.json>
import fs from 'node:fs';
import { conectar, novoJogo } from './cdp_bench.mjs';

const [porta, url, saida] = process.argv.slice(2);
const c = await conectar(porta);
const CTRL = 2;
const estado = () => c.sonda('muriloEstado', [], 'muriloUltimoEstado');
const alvos = async () => (await (await fetch(`http://127.0.0.1:${porta}/json`)).json()).filter(t => t.type === 'page').map(t => t.url);

const jogo = await novoJogo(c, url);
await c.esperar(2);
// Ouvintes na janela (fase de bolha, depois do Godot): o evento chegou e se foi cancelado.
await c.js(`(() => { window.__ev = []; for (const tipo of ['keydown', 'keyup', 'mousedown', 'mouseup', 'contextmenu', 'beforeunload']) {
  window.addEventListener(tipo, e => setTimeout(() => window.__ev.push({ tipo, key: e.key, code: e.code, ctrl: e.ctrlKey, botao: e.button, cancelado: e.defaultPrevented }), 0)); } })()`);
const ler = () => c.js('(() => { const v = window.__ev; window.__ev = []; return v; })()');

const resultado = { url, jogo: { estado: jogo.estado }, alvos_antes: await alvos(), teclas: [], clique: null };
const letras = { w: ['KeyW', 87], s: ['KeyS', 83], d: ['KeyD', 68], a: ['KeyA', 65] };
for (const [k, [code, vk]] of Object.entries(letras)) {
  const p0 = (await estado()).pos;
  await c.tecla('rawKeyDown', 'Control', 'ControlLeft', 17, CTRL);
  await c.tecla('rawKeyDown', k, code, vk, CTRL);
  await c.esperar(0.8);
  const durante = await estado();
  await c.tecla('keyUp', k, code, vk, CTRL);
  await c.tecla('keyUp', 'Control', 'ControlLeft', 17, 0);
  await c.esperar(0.5);
  const depois = await estado();
  resultado.teclas.push({
    combinacao: `Ctrl+${k.toUpperCase()}`,
    eventos_na_pagina: await ler(),
    jogo_durante: { acoes: durante.acoes, velocidade: durante.velocidade, estado: durante.estado, telas: durante.telas },
    deslocou: +Math.hypot(depois.pos[0] - p0[0], depois.pos[2] - p0[2]).toFixed(2),
    estado_depois: depois.estado,
    pagina_viva: (await alvos()).length,
    url_depois: await c.js('location.href'),
  });
  console.log(JSON.stringify(resultado.teclas.at(-1)).slice(0, 400));
}
// Ctrl+clique (no macOS o sistema costuma tratar como clique direito).
await c.cmd('Input.dispatchMouseEvent', { type: 'mouseMoved', x: 640, y: 336 });
await c.tecla('rawKeyDown', 'Control', 'ControlLeft', 17, CTRL);
await c.cmd('Input.dispatchMouseEvent', { type: 'mousePressed', x: 640, y: 336, button: 'left', clickCount: 1, modifiers: CTRL });
await c.esperar(0.4);
const durante = await estado();
await c.cmd('Input.dispatchMouseEvent', { type: 'mouseReleased', x: 640, y: 336, button: 'left', clickCount: 1, modifiers: CTRL });
await c.tecla('keyUp', 'Control', 'ControlLeft', 17, 0);
await c.esperar(0.5);
resultado.clique = { eventos_na_pagina: await ler(), jogo_durante: { acoes: durante.acoes, mira: durante.mira, telas: durante.telas }, estado_depois: (await estado()).estado };
console.log(JSON.stringify(resultado.clique).slice(0, 600));
resultado.alvos_depois = await alvos();
await c.foto(saida.replace(/\.json$/, '.png'));
fs.writeFileSync(saida, JSON.stringify(resultado, null, 1));
c.fechar();
