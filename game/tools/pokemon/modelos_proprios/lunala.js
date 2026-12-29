'use strict';
// Lunala (#792) — morcego lunar: corpo pequeno esquelético branco-lilás com orbe azul brilhante no peito,
// cabeça redonda com rosto azul-arroxeado e o "terceiro olho" vermelho no meio, coroada por uma lua
// crescente dourada; asas enormes roxo-escuras abertas, com veios lilases, emolduradas por um arco
// dourado em crescente que sobe acima da cabeça e desce até o chão; estrelas de quatro pontas douradas
// penduradas na borda de baixo; garras brancas finas no alto das asas; cauda em crescente dourado.
// Referência: arte oficial #792 (só olhada).
//
// montar({ nome, armadura, cores, semCabeca, extra(m) }) — cores sobrescreve a paleta; armadura: true = asas cobertas pelas placas pretas do Necrozma Asas da
// Alvorada (usado por necrozma_dawn_wings.js, que troca também a cabeça).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const ROXO = '#5038b0';
const ROXO_ESC = '#33237e';
const LILAS = '#b8a8e8';
const OSSO = '#e6e2f2';
const OURO = '#e2dc8a';
const OURO_ESC = '#b4ac58';
const AZUL_ROSTO = '#3a3c92';
const AZUL_ORBE = '#9cd4ff';
const VERMELHO = '#d03a5a';
const PRETO_ARM = '#26262e';
const PRETO_ARM_CLARO = '#3c3c48';

// Curvatura das asas (concha para a frente): z da membrana na distância |x| do corpo.
const zOf = (x) => -0.017 * Math.pow(Math.max(0, Math.abs(x) - 2.6), 2);

function montar(o = {}) {
  const K = { roxo: ROXO, roxo_esc: ROXO_ESC, lilas: LILAS, ouro: OURO, ouro_esc: OURO_ESC, osso: OSSO, ...(o.cores || {}) };
  const m = P.criar(o.nome || 'lunala', { semente: 792 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 22, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27, 0], 'corpo');
  grupo(m, 'asa_dir', [3, 26, 0], 'corpo');
  grupo(m, 'asa_esq', [-3, 26, 0], 'corpo');
  grupo(m, 'cauda', [0, 14, 0], 'corpo');

  // Corpo: tronco esquelético e orbe azul grande no peito/ventre.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 21.5, 0.2], raios: [2.6, 4.6, 2.2], passo: 1, cor: K.osso });
  for (let k = 0; k < 3; k++) cubo(m, { nome: 'costela_' + k, grupo: 'corpo', de: [-3.0 + k * 0.3, 21.6 + k * 1.4, -2.2], ate: [3.0 - k * 0.3, 22.2 + k * 1.4, 1.8], cor: K.osso });
  elipsoide(m, { nome: 'orbe', grupo: 'corpo', centro: [0, 19.6, -1.4], raios: [2.5, 2.6, 1.7], camadas: 5, cor: AZUL_ORBE, cor_topo: '#e8f6ff' });
  elipsoide(m, { nome: 'orbe_halo', grupo: 'corpo', centro: [0, 19.6, -0.6], raios: [3.0, 3.0, 1.4], camadas: 5, cor: '#6a78d8', cor_topo: '#8a9ce8' });
  F.tubo(m, { nome: 'espinha', grupo: 'corpo', pts: [[0, 17.5, 0.2, 1.2], [0, 15, 0.4, 0.9]], cor: K.osso });

  if (!o.semCabeca) {
    // Cabeça redonda com rosto azul e olho vermelho; lua crescente (branco-lilás com aro dourado) por cima.
    cubo(m, { nome: 'pescoco', grupo: 'cabeca', de: [-0.7, 25, -0.7], ate: [0.7, 27.4, 0.7], cor: K.ouro });
    const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 30, -0.4], raios: [3.0, 3.0, 2.6], passo: 0.7, cor: K.osso });
    const zf = P.frente(cab, 0, 30);
    cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-2.4, 27.6, zf - 0.3], ate: [2.4, 32.2, zf + 1.0], cor: K.osso, escala: 7, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
      P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, AZUL_ROSTO);
      P.elipse(p, p.w * 0.5, p.h * 0.62, p.w * 0.2, p.h * 0.16, '#5c3a8a');
      P.elipse(p, p.w * 0.5, p.h * 0.62, p.w * 0.12, p.h * 0.1, VERMELHO);
      P.elipse(p, p.w * 0.5, p.h * 0.62, p.w * 0.05, p.h * 0.05, '#ffd0d8');
    } } } });
    const lua = [], aro = [];
    for (let i = 0; i <= 10; i++) {
      const a = (-118 + i * 23.6) * Math.PI / 180, l = 2.4 - Math.abs(i - 5) * 0.38;
      lua.push([Math.sin(a) * 3.9, 30.2 + Math.cos(a) * 3.9, -0.4, Math.max(0.5, l)]);
      aro.push([Math.sin(a) * (4.2 + l * 0.5), 30.2 + Math.cos(a) * (4.2 + l * 0.5), -0.4, 0.6]);
    }
    F.tubo(m, { nome: 'lua', grupo: 'cabeca', pts: lua, cor: K.osso, esp: 1.4 });
    F.tubo(m, { nome: 'lua_aro', grupo: 'cabeca', pts: aro, cor: (i) => (i % 2 ? K.ouro : K.ouro_esc), esp: 2.6 });
  }

  // Asas de morcego: membrana grossa em colunas, encurvada para a frente (concha), com dedos-osso em
  // relevo, borda de baixo recortada; crescente dourado no bordo externo que sobe acima da cabeça e
  // termina em gancho para dentro (sem fechar em anel); estrelas douradas penduradas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    const arcoY = (x, sinal) => 27 + sinal * 20 * Math.sqrt(Math.max(0, 1 - Math.pow((x - 12) / 10, 2)));
    // borda de baixo em festões: três pontas descendo até as estrelas penduradas
    const PONTAS = [6.0, 10.2, 15.6];
    const fundoDe = (x) => { const u = (x - 2.6) / 19; let d = 0; for (const xp of PONTAS) d = Math.max(d, 1 - Math.abs(u - (xp - 2.6) / 19) / 0.1);
      return Math.max(x > 12 ? arcoY(x, -1) + 0.8 : 0, 14.2 - 3 * u - 4.6 * Math.max(0, d)); };
    const n = 22;
    for (let i = 0; i < n; i++) {
      const u0 = i / n, u1 = (i + 1) / n, u = (u0 + u1) / 2;
      const x0 = 2.6 + u0 * 19.0, x1 = 2.6 + u1 * 19.0, x = (x0 + x1) / 2;
      const topo = Math.min(arcoY(x, 1) - 0.6, 26.5 + (x - 2.6) * 0.62);
      const fundo = fundoDe(x);
      const z = zOf(x);
      const pint = (p) => { P.degrade(p, K.roxo, K.roxo_esc); if (o.armadura && x < 13) p.ret(0, 0, p.w, Math.floor(p.h * 0.5), PRETO_ARM); };
      cubo(m, { nome: `${g}_membrana_${i}`, grupo: g, de: [Math.min(s * x0, s * x1), fundo, z - 0.7], ate: [Math.max(s * x0, s * x1), topo, z + 0.7], cor: K.roxo_esc, escala: 2,
        faces: { north: { pintar: pint }, south: { pintar: pint } } });
    }
    const frame = [];
    for (let k = 0; k <= 22; k++) { const th = (122 - k * 8.4) * Math.PI / 180; const x = 12 + 10.4 * Math.cos(th); frame.push([s * x, 27 + 20.6 * Math.sin(th), zOf(x), 0.5 + 2.0 * Math.sin(Math.PI * k / 22)]); }
    F.tubo(m, { nome: g + '_moldura', grupo: g, pts: frame, cor: (i) => (i < 11 ? K.ouro : K.ouro_esc), esp: 1.6, sobra: 0.6 });
    // braço (osso) até o pulso no alto da asa, garras finas, e três dedos-osso em relevo na membrana
    const pulso = [s * 8.0, 28.4, zOf(8.0) - 1.0];
    F.tubo(m, { nome: g + '_braco', grupo: g, pts: [[s * 2.4, 24.5, -0.8, 1.0], [s * 6.2, 26.4, zOf(6.2) - 1.0, 0.9], [...pulso, 0.8]], cor: K.osso });
    [[7.0, 31.2], [8.4, 31.8], [9.8, 30.6]].forEach(([x, y], k) => F.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: pulso, b: [s * x, y, zOf(x) - 1.4], r0: 0.55, r1: 0.15, n: 2, cor: K.osso }));
    [[5.0, 12.0], [10.0, 11.6], [15.6, 14.2]].forEach(([x, y], k) => F.ponta(m, { nome: `${g}_dedo_${k}`, grupo: g, a: pulso, b: [s * x, y + 1.0, zOf(x) - 0.8], r0: 0.75, r1: 0.3, n: 3, cor: K.lilas }));
    // estrelas de quatro pontas penduradas na borda de baixo
    for (const x of PONTAS) {
      const z = zOf(x), y = fundoDe(x) - 3.0;
      cubo(m, { nome: `${g}_fio_${x}`, grupo: g, de: [s * x - 0.25, y + 1.6, z - 0.25], ate: [s * x + 0.25, y + 3.2, z + 0.25], cor: K.ouro_esc });
      cubo(m, { nome: `${g}_estrela_v_${x}`, grupo: g, de: [s * x - 0.45, y - 1.9, z - 0.45], ate: [s * x + 0.45, y + 1.9, z + 0.45], cor: K.ouro });
      cubo(m, { nome: `${g}_estrela_h_${x}`, grupo: g, de: [s * x - 1.9, y - 0.45, z - 0.45], ate: [s * x + 1.9, y + 0.45, z + 0.45], cor: K.ouro });
    }
  }

  // Cauda: crescente dourado pequeno embaixo do corpo (aberto para cima).
  const cauda = [];
  for (let i = 0; i <= 8; i++) { const a = (200 + i * 17.5) * Math.PI / 180; cauda.push([Math.cos(a) * 3.6, 11.4 + Math.sin(a) * 3.6, 0, i === 0 || i === 8 ? 0.4 : 1.5 - Math.abs(i - 4) * 0.15]); }
  F.tubo(m, { nome: 'cauda_haste', grupo: 'cauda', pts: [[0, 15.5, 0.4, 0.8], [0, 8.4, 0.4, 0.8]], cor: K.ouro_esc });
  F.tubo(m, { nome: 'cauda_lua', grupo: 'cauda', pts: cauda, cor: K.ouro, esp: 1.4 });

  if (o.extra) o.extra(m);
  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', asas: [['asa_dir', 1], ['asa_esq', -1]], andar: 'flutuar', voa: true });
  // Desmaio próprio: cai de costas (asas em concha deitadas, viradas para cima) em vez de tombar de lado
  // e ficar em pé apoiado na ponta de uma asa.
  m.animacoes = m.animacoes.filter(x => x.nome !== 'faint');
  const zmax = P.caixa(m).max[2];
  P.animacao(m, 'faint', 1.2, false, [
    P.rot('raiz', [[0, 0, 0, 0], [0.25, -8, 0, 0], [0.8, 86, 0, 0], [1.2, 84, 0, 0]]),
    P.pos('raiz', [[0, 0, 0, 0], [0.25, 0, 0, 0], [0.8, 0, zmax, 0], [1.2, 0, zmax * 0.98, 0]]),
    P.rot('cabeca', [[0, 0, 0, 0], [0.8, -10, 0, 0], [1.2, -10, 0, 0]]),
  ]);
  return m;
}
module.exports = { montar, zOf };
