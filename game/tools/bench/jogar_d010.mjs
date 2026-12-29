// Consolidação 2, D-010: roteiro jogado de correr, montar, nadar e voar (1280×673).
// Só joga: andar, apertar teclas, falar com NPC, batalhar. As sondas (muriloDarCubelin,
// muriloTeleportar, muriloMirar, muriloClicar, muriloEstado) só dão criaturas, levam o jogador
// a um ponto do mapa e leem estado. Insígnias: ganhas de verdade nas arenas de Renato (Pedra),
// Diego (Brasa) e dois guardiões do vilarejo.
// Uso: node jogar_d010.mjs <porta_cdp> <url> <pasta_evidencias> <etapa>
//   etapa "preparo": jogo novo, missão da Lina, criaturas, 3 arenas (insígnias).
//   etapa "casos":   correr + os casos de montaria (roda sobre o jogo do preparo, mesma página).
//   etapa "salvar":  salvar pelo menu de pausa, recarregar a página, Continuar, tentar montar.
import { conectar, novoJogo } from './cdp_bench.mjs';

const [porta, url, pasta, etapa = 'preparo'] = process.argv.slice(2);
let PLANO;
let LAGO;
let Y0 = 30; // altura dos pés no vilarejo (muda com a semente; vem da Lina)
const irPista = () => teleportar(PLANO[0], PLANO[1], PLANO[2], [PLANO[0] + 100, PLANO[1] - 1, PLANO[2]]);
const irLago = () => teleportar(LAGO[0] + 0.5, LAGO[1] + 2, LAGO[2] + 0.5, [LAGO[0] + 30, LAGO[1], LAGO[2]]);
const c = await conectar(porta);
const CTRL = 2;
const foto = n => c.foto(`${pasta}/D-010_${n}.png`).then(() => console.log('foto', n));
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

// Volta da zona 2 ao vilarejo em saltos curtos (a sonda recusa áreas não carregadas).
async function voltarAoVilarejo() {
  const sx = 63;
  for (const z of [38, 42, 46, 50, 56, 64, 70]) {
    const t = await c.js(`(() => { const v = b => ['air','0',''].includes(String(b)); for (let y = 60; y >= 15; y--) { window.muriloBloco(${sx}, y, ${z}); if (!v(window.muriloUltimoBloco)) return y; } return -1; })()`);
    await teleportar(sx + 0.5, t > 0 ? t + 1 : Y0, z + 0.5);
  }
}

// ---- Laboratório: equipe mínima e companheiro --------------------------------------------
const DEX = { venusaur: 3, charmander: 4, blastoise: 9, gyarados: 130, lapras: 131, articuno: 144, dratini: 147, mantine: 226 };
const NOME = { venusaur: 'Venusaur', charmander: 'Charmander', gyarados: 'Gyarados', lapras: 'Lapras', articuno: 'Articuno', dratini: 'Dratini', mantine: 'Mantine' };
async function abrirLab() {
  if (!(await falarCom(64.5, 72.5))) throw new Error('não achei a Lina');
  if (!(await ate('Laboratório'))) throw new Error('sem botão Laboratório');
  await c.esperar(1.5);
}
// Deixa a equipe como [especie, Charmander] (ou só [Charmander] se especie = null) e a especie como companheiro.
async function equipeCom(especie) {
  await abrirLab();
  let e = await estado();
  const atual = e.especies_equipe.map(s => s.split(' ')[0]);
  for (const s of atual) if (s !== 'charmander' && s !== especie) await clicarTexto(NOME[s] + '  Nv.'); // guarda no depósito
  await c.esperar(0.5);
  if (especie && !atual.includes(especie)) await clicarTexto(NOME[especie] + '  Nv.'); // tira do depósito
  await c.esperar(0.8);
  if (especie) {
    // A lista "Equipe" segue a ordem da equipe: a linha do Ver é a posição da espécie.
    const linha = (await estado()).especies_equipe.findIndex(t => t.startsWith(especie + ' '));
    await c.clicar(617, 244 + 105 * linha); // Ver
    await c.esperar(1);
    await clicarTexto('Tornar companheiro');
    await c.esperar(1);
  }
  await foto(`lab_equipe_${especie || 'so_charmander'}`);
  await clicarTexto('Fechar');
  await c.esperar(1.2);
  e = await estado();
  console.log('equipe agora', JSON.stringify(e.especies_equipe));
  return e.especies_equipe;
}

// ---- Montar -----------------------------------------------------------------------------
// Aperta B, espera, fotografa (o aviso dura ~4 s) e anda 1 s para ver se carrega.
async function tentarMontar(nome, { andar = true, seg = 0.5 } = {}) {
  const antes = await estado();
  await letra('b', 'KeyB', 66);
  await c.esperar(seg);
  await foto(`${nome}`);
  const depois = await estado();
  const r = { nome, y_antes: antes.pos[1], y_depois: depois.pos[1], pos: depois.pos };
  if (andar) {
    await c.tecla('rawKeyDown', 'w', 'KeyW', 87);
    await c.esperar(0.4);
    const a = (await estado()).pos;
    await c.esperar(1);
    const b = (await estado()).pos;
    await c.tecla('keyUp', 'w', 'KeyW', 87);
    r.m_por_s = +dist(a, b).toFixed(2);
  }
  console.log('RESULTADO', JSON.stringify(r));
  return r;
}
// Voando alto o B só avisa "Pouse antes de descer": segura Shift (agachar) até pousar.
async function pousar() {
  await c.tecla('rawKeyDown', 'Shift', 'ShiftLeft', 16, 8);
  for (let i = 0; i < 40; i++) {
    await c.esperar(0.5);
    if ((await estado()).no_chao) break;
  }
  await c.tecla('keyUp', 'Shift', 'ShiftLeft', 16);
  await c.esperar(0.5);
}
async function desmontar(nome) {
  await c.esperar(0.3);
  await letra('b', 'KeyB', 66);
  await c.esperar(1.2);
  if (nome) await foto(nome);
}

// O terreno muda a cada save novo (semente da campanha): acha, no mundo carregado, uma pista reta e
// plana de 16 blocos livres (para correr) e uma célula de água cercada de água (para nadar).
async function prospectar() {
  const r = await c.js(`(() => {
    const vazio = b => ['air', '0', ''].includes(String(b));
    const B = (x, y, z) => { window.muriloBloco(x, y, z); return String(window.muriloUltimoBloco); };
    const topo = (x, z) => { for (let y = 45; y >= 20; y--) if (!vazio(B(x, y, z))) return y; return -1; };
    let pista = null;
    for (let z = 86; z <= 92 && !pista; z++) {
      let run = 0, ini = 0, h0 = -9;
      for (let x = 42; x <= 105; x++) {
        const t = topo(x, z);
        const livre = vazio(B(x, t + 1, z)) && vazio(B(x, t + 2, z)) && B(x, t, z) !== '16';
        if (livre && (run === 0 || t === h0)) { if (run === 0) { ini = x; h0 = t; } run++; }
        else { if (run >= 20 && !pista) pista = [ini + 2, h0 + 1, z]; run = livre ? 1 : 0; ini = x; h0 = t; }
      }
      if (run >= 20 && !pista) pista = [ini + 2, h0 + 1, z];
    }
    let agua = null;
    for (const R of [2, 1, 0]) for (let x = 31; x <= 109 && !agua; x++) for (let z = 45; z <= 109 && !agua; z++) {
      const t = topo(x, z);
      if (t < 0 || B(x, t, z) !== '16') continue;
      let ok = true;
      for (let dx = -R; dx <= R && ok; dx++) for (let dz = -R; dz <= R && ok; dz++) {
        const u = topo(x + dx, z + dz);
        ok = u === t && B(x + dx, u, z + dz) === '16';
      }
      if (ok) agua = [x, t, z];
    }
    return JSON.stringify({ pista, agua });
  })()`);
  console.log('PROSPECCAO', r);
  return JSON.parse(r);
}

if (etapa === 'preparo') {
  const jogo = await novoJogo(c, url);
  console.log('jogo', JSON.stringify(jogo));
  await c.esperar(2);
  Y0 = (await estado()).npcs.find(n => n.id === 'lina').pos[1];
  console.log('Y0', Y0);
  for (const s of ['venusaur', 'articuno', 'mantine', 'lapras', 'dratini', 'gyarados']) await c.js(`window.muriloDarCubelin("${s}",30)`);
  await c.esperar(1);
  // Missão da Lina (precisa aceitar para o botão do Laboratório aparecer).
  await falarCom(64.5, 72.5);
  await ate('Aceitar');
  await c.esperar(1);
  // Laboratório: Venusaur à frente da equipe para lutar (Charmander nv4 não aguenta).
  await equipeCom('venusaur');
  // Arenas do vilarejo: Renato (Pedra) e os guardiões.
  for (const [nx, nz] of [[74.5, 74.5], [54.5, 74.5], [54.5, 54.5], [74.5, 54.5]]) {
    const ok = await falarCom(nx, nz);
    if (!ok) { console.log('sem NPC em', nx, nz); continue; }
    if (!(await ate('Desafiar'))) { console.log('sem Desafiar em', nx, nz); continue; }
    console.log('batalha', nx, nz, await batalhar());
  }
  await letra('f', 'KeyF', 70); // o aviso do F conta as insígnias
  await c.esperar(0.7);
  await foto('00_insignias_aviso_f');
}

const secoes = new Set((process.argv[6] || 'correr,dratini,lapras,mantine,articuno,gyarados,venusaur,zona2').split(','));
const quer = n => secoes.has(n);

if (etapa === 'casos') {
  Y0 = (await estado()).npcs.find(n => n.id === 'lina').pos[1];
  const mapa = await prospectar();
  PLANO = mapa.pista;
  LAGO = mapa.agua;
  if (!PLANO || !LAGO) throw new Error('sem pista ou sem água: ' + JSON.stringify(mapa));

  if (quer('correr')) {
    // 1. Correr: andar (5 m/s) contra Ctrl+W (8 m/s) na rua plana.
    await irPista();
    await c.tecla('rawKeyDown', 'w', 'KeyW', 87);
    await c.esperar(0.4);
    const a0 = await estado();
    await c.esperar(1);
    const a1 = await estado();
    console.log('ANDAR m/s', +dist(a0.pos, a1.pos).toFixed(2), 'vel', JSON.stringify(a1.velocidade));
    await foto('01_andando');
    await c.tecla('keyUp', 'w', 'KeyW', 87);
    await irPista();
    await c.tecla('rawKeyDown', 'Control', 'ControlLeft', 17, CTRL);
    await c.tecla('rawKeyDown', 'w', 'KeyW', 87, CTRL);
    await c.esperar(0.4);
    const b0 = await estado();
    await c.esperar(1);
    const b1 = await estado();
    console.log('CORRER m/s', +dist(b0.pos, b1.pos).toFixed(2), 'vel', JSON.stringify(b1.velocidade), 'acoes', JSON.stringify(b1.acoes));
    await foto('02_correndo');
    await c.tecla('keyUp', 'w', 'KeyW', 87, CTRL);
    await c.tecla('keyUp', 'Control', 'ControlLeft', 17);
  }
  if (quer('dratini')) {
    await equipeCom('dratini');
    await irPista();
    await tentarMontar('05_dratini_recusa', { andar: false });
  }
  if (quer('lapras')) {
    await equipeCom('lapras');
    await irPista();
    await tentarMontar('06_lapras_terra_recusa', { andar: false });
    await irLago();
    await tentarMontar('07_lapras_agua_montado');
    await desmontar('07b_lapras_desmontado');
  }
  if (quer('mantine')) {
    await equipeCom('mantine');
    await irPista();
    await tentarMontar('08_mantine_terra_recusa', { andar: false });
    await irLago();
    await tentarMontar('09_mantine_agua_montado');
    await desmontar('09b_mantine_desmontado');
  }
  if (quer('articuno')) {
    await equipeCom('articuno');
    await irPista();
    await tentarMontar('10_articuno_montado');
    const y0 = (await estado()).pos[1];
    await c.tecla('rawKeyDown', ' ', 'Space', 32);
    await c.esperar(2.5);
    const voo = await estado();
    await foto('11_articuno_voando');
    await c.tecla('keyUp', ' ', 'Space', 32);
    console.log('VOO y', y0, '->', voo.pos[1], 'no_chao', voo.no_chao);
    await c.esperar(0.5);
    await letra('b', 'KeyB', 66); // B no alto: deve avisar
    await c.esperar(0.5);
    await foto('12_articuno_b_no_alto');
    await pousar();
    await desmontar('13_articuno_desmontou');
    const e = await estado();
    console.log('apos desmontar', JSON.stringify({ pos: e.pos, no_chao: e.no_chao, criaturas: e.criaturas.slice(0, 3) }));
    await c.esperar(2);
    await foto('13b_articuno_segue');
  }
  if (quer('gyarados')) {
    await equipeCom('gyarados');
    await irPista();
    await tentarMontar('14_gyarados_terra');
    await desmontar();
    await irLago();
    await tentarMontar('15_gyarados_agua');
    await desmontar();
  }
  if (quer('volta')) await voltarAoVilarejo();
  if (quer('venusaur')) {
    await equipeCom('venusaur');
    await irPista();
    await tentarMontar('03_venusaur_zona1', { andar: false });
  }
  if (quer('zona2')) {
    // Venusaur na zona 2: abre o Muro das Colinas (sonda: vence os ginásios) e anda até lá.
    await c.js('window.muriloConcluirCampanha()');
    await c.esperar(1);
    const sx = 63;
    let y = Y0;
    for (const z of [54, 49, 46, 42, 38, 34]) {
      const t = await c.js(`(() => { const v = b => ['air','0',''].includes(String(b)); for (let y = 60; y >= 15; y--) { window.muriloBloco(${sx}, y, ${z}); if (!v(window.muriloUltimoBloco)) return y; } return -1; })()`);
      if (t > 0) y = t + 1;
      const e = await teleportar(sx + 0.5, y, z + 0.5, [sx, y, z - 20]);
      await c.esperar(1.5);
      console.log('zona2 salto', z, 'ok', await c.js('window.muriloUltimoTeleporte'), JSON.stringify(e.pos));
    }
    await tentarMontar('04_venusaur_zona2_montado');
    await desmontar('04b_venusaur_zona2_desmontado');
  }
}

if (etapa === 'salvar') {
  // Montado, salva (Pausa > Salvar), volta ao menu, Continuar e tenta montar de novo.
  Y0 = (await estado()).npcs.find(n => n.id === 'lina').pos[1];
  const mapa = await prospectar();
  PLANO = mapa.pista;
  await equipeCom('articuno');
  await irPista();
  await letra('b', 'KeyB', 66);
  await c.esperar(1);
  await foto('20_antes_de_salvar');
  await c.tecla('keyDown', 'Escape', 'Escape', 27);
  await c.tecla('keyUp', 'Escape', 'Escape', 27);
  await c.esperar(1.2);
  console.log('salvar', JSON.stringify((await clicarTexto('Salvar')).apertou));
  await c.esperar(1.5);
  await foto('21_salvo');
  console.log('sair', JSON.stringify((await clicarTexto('Sair para o Menu')).apertou));
  await c.esperar(3);
  await foto('22_menu');
}

if (etapa === 'continuar') {
  // Menu inicial > Continuar; espera o mundo e a sonda; tenta montar de novo.
  await c.clicar(865, 335);
  let pronto = false;
  for (let i = 0; i < 60 && !pronto; i++) {
    await c.esperar(1);
    pronto = (await c.js('typeof window.muriloEstado')) === 'function';
  }
  await c.esperar(3);
  const e = await estado();
  console.log('depois de Continuar', JSON.stringify({ estado: e.estado, pos: e.pos, equipe: e.especies_equipe, no_chao: e.no_chao, area_pronta: e.area_pronta }));
  await foto('23_continuou');
  await letra('b', 'KeyB', 66);
  await c.esperar(1);
  await foto('24_b_depois_de_continuar');
  await c.tecla('rawKeyDown', 'w', 'KeyW', 87);
  await c.esperar(0.5);
  const a = (await estado()).pos;
  await c.esperar(1);
  const b = (await estado()).pos;
  await c.tecla('keyUp', 'w', 'KeyW', 87);
  console.log('andou depois de Continuar, m/s', +dist(a, b).toFixed(2));
  await desmontar('25_desmontou_depois_de_continuar');
}

c.fechar();
