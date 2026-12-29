// Consolidação 2, Bloco D (D-001, D-003, D-005, D-006): cliente CDP mínimo para
// medir o build de depuração no Chrome headless isolado. Não é exportado pelo
// Godot (não é recurso). Uso como módulo: import { conectar } from './cdp_bench.mjs'.
export async function conectar(porta) {
  const lista = await (await fetch(`http://127.0.0.1:${porta}/json`)).json();
  const alvo = lista.find(t => t.type === 'page');
  const ws = new WebSocket(alvo.webSocketDebuggerUrl);
  await new Promise(r => (ws.onopen = r));
  let id = 0;
  const pend = new Map();
  const ouvintes = [];
  ws.onmessage = e => {
    const m = JSON.parse(e.data);
    if (m.id && pend.has(m.id)) {
      pend.get(m.id)(m);
      pend.delete(m.id);
    } else if (m.method) for (const f of ouvintes) f(m);
  };
  const cmd = (method, params = {}) =>
    new Promise(r => {
      const i = ++id;
      pend.set(i, r);
      ws.send(JSON.stringify({ id: i, method, params }));
    });
  const js = async expr => {
    const r = await cmd('Runtime.evaluate', { expression: expr, awaitPromise: true, returnByValue: true });
    return r.result && r.result.result ? r.result.result.value : undefined;
  };
  const esperar = s => new Promise(r => setTimeout(r, s * 1000));
  const sonda = async (fn, args, saida) => {
    const a = (args || []).map(v => JSON.stringify(v)).join(',');
    const t = await js(`(window.${fn}(${a}), window.${saida})`);
    try { return JSON.parse(t); } catch { return t; }
  };
  const foto = async caminho => {
    const fs = await import('node:fs');
    const r = await cmd('Page.captureScreenshot', { format: 'png' });
    fs.writeFileSync(caminho, Buffer.from(r.result.data, 'base64'));
  };
  const tecla = async (tipo, key, code, vk, modificadores = 0) =>
    cmd('Input.dispatchKeyEvent', { type: tipo, key, code, windowsVirtualKeyCode: vk, modifiers: modificadores });
  const clicar = async (x, y, modificadores = 0) => {
    for (const type of ['mousePressed', 'mouseReleased'])
      await cmd('Input.dispatchMouseEvent', { type, x, y, button: 'left', clickCount: 1, modifiers: modificadores });
  };
  return { ws, cmd, js, esperar, sonda, foto, tecla, clicar, ouvintes, fechar: () => ws.close() };
}

// Novo jogo (save limpo, Fácil, Charmander) em 1280×673; a sonda só existe no mundo.
export async function novoJogo(c, url) {
  await c.cmd('Emulation.setDeviceMetricsOverride', { width: 1280, height: 673, deviceScaleFactor: 1, mobile: false });
  await c.cmd('Network.setCacheDisabled', { cacheDisabled: true });
  // Save novo a cada execução: apaga o IndexedDB do jogo antes de carregar.
  await c.cmd('Page.navigate', { url: 'about:blank' });
  await c.esperar(1);
  await c.cmd('Storage.clearDataForOrigin', { origin: new URL(url).origin, storageTypes: 'all' });
  const t0 = Date.now();
  await c.cmd('Page.navigate', { url });
  // O menu não tem a sonda (ela vive em main.tscn): espera o canvas e o menu desenhar.
  let ok = false;
  for (let i = 0; i < 300 && !ok; i++) {
    await c.esperar(0.5);
    ok = (await c.js('!!document.querySelector("canvas") && performance.getEntriesByType("resource").some(e => e.name.endsWith("index.pck") && e.responseEnd > 0)')) === true;
  }
  const pck_ms = Date.now() - t0;
  // Sem sonda no menu: tenta Novo Jogo (865,258) e Fácil (453,557), em 1280×673, até o mundo
  // (main.tscn, com a sonda) existir. Fora de hora os cliques caem em área vazia.
  for (let i = 0; i < 60; i++) {
    await c.clicar(865, 258);
    await c.esperar(1.5);
    await c.clicar(453, 557);
    await c.esperar(2.5);
    if ((await c.js('typeof window.muriloClicar')) === 'function') break;
  }
  const mundo_ms = Date.now() - t0;
  const menu_ms = pck_ms;
  await c.esperar(2);
  await c.sonda('muriloClicar', ['Jogar'], 'muriloUltimosBotoes');
  // Card do Charmander (639,320) até aparecer "Escolher Charmander"; depois "Sim!" até PLAYING.
  for (let i = 0; i < 20; i++) {
    await c.esperar(1.5);
    await c.clicar(639, 320);
    await c.esperar(1.5);
    const b = await c.sonda('muriloClicar', ['Escolher'], 'muriloUltimosBotoes');
    if (b && b.apertou) break;
  }
  let e = {};
  for (let i = 0; i < 20 && e.estado !== 'PLAYING'; i++) {
    await c.esperar(1.5);
    await c.sonda('muriloClicar', ['Sim!'], 'muriloUltimosBotoes');
    await c.esperar(0.5);
    e = await c.sonda('muriloEstado', [], 'muriloUltimoEstado');
  }
  const t_jogando = Date.now();
  return { menu_ms, mundo_ms, estado: e.estado, pos: e.pos, t_jogando };
}
