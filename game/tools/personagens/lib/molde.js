'use strict';
// Molde de NPC (NPCS-ACABAMENTO, 08/nov): monta o corpo no padrão dos NPCs de apoio aprovados
// (ADR-059: cabeça 8 u, rosto num cubo próprio, tronco 8 × 12 × 4, braços com manga, pernas com
// calçado e sola) a partir de uma ficha curta. O que dá identidade a cada um (chapéu, colete,
// ferramenta, emblema) vem em `extras(m, k)`, com os mesmos helpers dos scripts feitos à mão.
// Ficha:
//   nome, semente, passo, pele, iris, sobrancelha, labio, bochecha, barba (cor | null)
//   cabelo: { cor, escuro, claro, estilo: curto|espetado|rabo|longo|coque|chiquinhas|tranca|ralo, franja: bool }
//   camisa: { cor, sombra, frente(p), costas(p), lado(p) }   manga: 'curta' | 'longa' | 'sem'
//   corManga (padrão = camisa.cor), luva (cor | null), punho (cor | null)
//   calca: { cor, escura, tipo: longa|bermuda|saia, meia (cor | null) }
//   calcado: { tipo: tenis|bota, cor, sola, detalhe }
//   expressoes: lista no formato de lib/rosto, extras(m, k)
const { criar, cubo, espelhar } = require('./modelo');
const { grupos, animacoes } = require('./esqueleto');
const { gerarRosto } = require('./rosto');
const { mult, mistura } = require('./atlas');
const { cabelo, cadarcos } = require('./pinturas');

function montarMolde(f) {
  const m = criar(f.nome, { semente: f.semente || 1 });
  grupos(m);
  animacoes(m, { passo: f.passo || 30, balanco: f.balanco || 0.3 });
  const C = f.cabelo;
  const escuro = C.escuro || mult(C.cor, 0.72);
  const claro = C.claro || mistura(C.cor, '#ffffff', 0.18);
  const pintaCabelo = (o = {}) => (p) => cabelo(p, C.cor, { escuro, claro, ...o });
  const k = { cubo: (c) => cubo(m, c), par: (c, nomeEsq, grupoEsq) => { cubo(m, c); cubo(m, espelhar(c, nomeEsq, grupoEsq)); }, pintaCabelo, mult, mistura, cadarcos, f };

  // ---- cabeça
  const longo = ['longo', 'chiquinhas'].includes(C.estilo);
  // 'ralo' (veterano): topo de pele com coroa de cabelo baixa nas laterais e na nuca
  const ralo = C.estilo === 'ralo';
  const ladoCabeca = (p) => { if (ralo) { p.ret(0, 2, p.w, 5, C.cor); p.ret(0, 0, p.w, 2, f.pele); return; } p.ret(0, 0, p.w, longo ? p.h : 4, C.cor); };
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, 4], cor: f.pele, ocultar: ['north'],
    faces: {
      up: ralo ? { cor: f.pele, pintar: (p) => { p.moldura(C.cor); p.ret(0, p.h - 3, p.w, 3, C.cor); } } : { cor: C.cor, pintar: pintaCabelo() },
      south: { cor: C.cor, pintar: (p) => { pintaCabelo({ fase: 1 })(p); if (!longo && C.estilo !== 'tranca' && C.estilo !== 'rabo') p.ret(0, p.h - 4, p.w, 4, f.pele); } },
      east: { pintar: ladoCabeca }, west: { pintar: ladoCabeca },
    } });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, -3], rosto: true });
  if (ralo) {
    const tufo = { nome: 'tufo_dir', grupo: 'cabeca', de: [4, 26.6, -2.2], ate: [4.7, 30.6, 4.2], cor: C.cor, pintar: pintaCabelo() };
    k.par(tufo, 'tufo_esq');
    cubo(m, { nome: 'cabelo_nuca', grupo: 'cabeca', de: [-4.4, 26.6, 4], ate: [4.4, 30.6, 4.7], cor: C.cor, pintar: pintaCabelo({ fase: 1 }) });
  } else {
    cubo(m, { nome: 'cabelo_topo', grupo: 'cabeca', de: [-4.4, 30.5, -4.4], ate: [4.4, 32.5, 4.4], cor: C.cor, pintar: pintaCabelo(), ocultar: ['down'] });
    cubo(m, { nome: 'cabelo_domo', grupo: 'cabeca', de: [-3.6, 32.4, -3.6], ate: [3.6, 33.2, 3.6], cor: C.cor, pintar: pintaCabelo({ fase: 2 }), ocultar: ['down'] });
    cubo(m, { nome: 'cabelo_nuca', grupo: 'cabeca', de: [-4.4, 27.2, 4], ate: [4.4, 31.0, 4.9], cor: C.cor, pintar: pintaCabelo({ fase: 1 }) });
  }
  if (C.franja !== false && !ralo) {
    const franja = { nome: 'franja_dir', grupo: 'cabeca', de: [0.4, 29.9, -4.7], ate: [4.5, 31.0, -3.6], cor: C.cor, pintar: pintaCabelo({ pontas: claro }), rot: [0, 0, -5], origem: [4.5, 30.5, -4] };
    k.par(franja, 'franja_esq');
  }
  switch (C.estilo) {
    case 'espetado':
      for (const [i, s] of [[-2.6, -14], [0, 0], [2.6, 14], [-1.3, -8], [1.3, 8]].entries()) {
        cubo(m, { nome: 'espeto_' + i, grupo: 'cabeca', de: [s[0] - 1.1, 32.6, -2.2 + (i % 2) * 2.4], ate: [s[0] + 1.1, 35.2 - (i % 2) * 0.6, -0.2 + (i % 2) * 2.4], cor: C.cor, pintar: pintaCabelo({ pontas: claro }), rot: [-10 + (i % 2) * 18, 0, s[1]], origem: [s[0], 32.6, -1.2] });
      }
      break;
    case 'rabo':
      cubo(m, { nome: 'rabo_presilha', grupo: 'cabeca', de: [-1.2, 29.6, 4.3], ate: [1.2, 31.4, 5.6], cor: C.presilha || mult(C.cor, 0.6) });
      cubo(m, { nome: 'rabo', grupo: 'cabeca', de: [-1.5, 20.5, 4.6], ate: [1.5, 30.2, 7.0], cor: C.cor, pintar: pintaCabelo({ pontas: claro }), rot: [14, 0, 0], origem: [0, 30.2, 5.6] });
      break;
    case 'longo': {
      const lateral = { nome: 'lateral_dir', grupo: 'cabeca', de: [4, 20.5, -3.2], ate: [5.6, 31, 4.6], cor: C.cor, pintar: pintaCabelo({ pontas: claro }) };
      k.par(lateral, 'lateral_esq');
      cubo(m, { nome: 'costas_cabelo', grupo: 'cabeca', de: [-4.5, 17.5, 4], ate: [4.5, 31, 6.4], cor: C.cor, pintar: pintaCabelo({ pontas: claro, fase: 2 }), rot: [6, 0, 0], origem: [0, 31, 5] });
      break;
    }
    case 'coque':
      cubo(m, { nome: 'coque_base', grupo: 'cabeca', de: [-3.2, 28.2, 3.8], ate: [3.2, 31.4, 5.0], cor: C.cor, pintar: pintaCabelo() });
      cubo(m, { nome: 'coque', grupo: 'cabeca', de: [-2.6, 28.6, 4.6], ate: [2.6, 33.0, 7.4], cor: C.cor, pintar: pintaCabelo({ fase: 1 }) });
      break;
    case 'chiquinhas': {
      const presa = { nome: 'presilha_dir', grupo: 'cabeca', de: [4.1, 28.6, 0.4], ate: [5.4, 30.4, 2.2], cor: C.presilha || '#e8e8e8' };
      k.par(presa, 'presilha_esq');
      const chiquinha = { nome: 'chiquinha_dir', grupo: 'cabeca', de: [4.6, 21.0, 0], ate: [7.2, 29.4, 2.6], cor: C.cor, pintar: pintaCabelo({ pontas: claro }), rot: [0, 0, 7], origem: [5, 29.4, 1.3] };
      k.par(chiquinha, 'chiquinha_esq');
      break;
    }
    case 'tranca':
      for (let i = 0; i < 4; i++) {
        const y1 = 29.5 - i * 2.6;
        cubo(m, { nome: 'tranca_' + i, grupo: 'cabeca', de: [-1.3 + i * 0.1, y1 - 2.8, 4.4], ate: [1.3 - i * 0.1, y1, 6.6], cor: C.cor, pintar: pintaCabelo({ fase: i, pontas: i % 2 ? claro : null }), rot: [10, 0, 0], origem: [0, 31, 5] });
      }
      cubo(m, { nome: 'tranca_laco', grupo: 'cabeca', de: [-1.1, 18.0, 5.6], ate: [1.1, 19.0, 7.8], cor: C.presilha || '#c0392b', rot: [10, 0, 0], origem: [0, 31, 5] });
      break;
    default:
      break;
  }

  // ---- tronco
  const cam = f.camisa;
  const sombra = cam.sombra || mult(cam.cor, 0.82);
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: cam.cor, ocultar: ['up'],
    faces: {
      north: { pintar: (p) => { p.ret(7, 0, 2, 2, f.pele); p.ret(7, 2, 2, 1, sombra); if (cam.frente) cam.frente(p); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 1, sombra); if (cam.costas) cam.costas(p); } },
      east: { pintar: (p) => { if (cam.lado) cam.lado(p); } }, west: { pintar: (p) => { if (cam.lado) cam.lado(p); } },
    } });
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-4.4, 23.3, -2.5], ate: [4.4, 24.8, 2.5], cor: cam.gola || cam.cor, ocultar: ['down'],
    faces: { up: { cor: sombra }, north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, f.pele); } } } });

  // ---- braços
  const corManga = f.corManga || cam.cor;
  const manga = f.manga || 'curta';
  const corBraco = manga === 'longa' ? corManga : f.pele;
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, manga === 'sem' ? 24 : 19.2, 2], cor: corBraco, ocultar: ['up'],
    pintar: (p, face) => {
      if (face === 'down') { if (f.luva) p.preencher(f.luva); return; }
      if (f.luva) { p.ret(0, p.h - 5, p.w, 5, f.luva); if (f.punho) p.ret(0, p.h - 6, p.w, 1, f.punho); }
      else if (manga === 'longa') { p.ret(0, p.h - 2, p.w, 2, f.pele); if (f.punho) p.ret(0, p.h - 3, p.w, 1, f.punho); }
    } };
  k.par(braco, 'braco_esq', 'braco_esq');
  if (manga !== 'sem') {
    const mg = { nome: 'manga_dir', grupo: 'braco_dir', de: [3.7, 18.6, -2.3], ate: [8.3, 24.2, 2.3], cor: corManga, ocultar: ['up'],
      pintar: (p, face) => { if (face === 'down') return; p.ret(0, p.h - 1, p.w, 1, mult(corManga, 0.8)); if (f.listraManga) p.ret(0, p.h - 3, p.w, 1, f.listraManga); } };
    k.par(mg, 'manga_esq', 'braco_esq');
  }

  // ---- pernas
  const cal = f.calca;
  const calEsc = cal.escura || mult(cal.cor, 0.75);
  const costuraCalca = (p, face) => { if (face === 'north' || face === 'south') p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, calEsc); };
  if (cal.tipo === 'saia') {
    cubo(m, { nome: 'saia', grupo: 'corpo', de: [-4.6, 7.6, -2.6], ate: [4.6, 12.6, 2.6], cor: cal.cor, ocultar: ['up'],
      pintar: (p, face) => { if (face === 'down') return; p.ret(0, 0, p.w, 1, calEsc); p.ret(0, p.h - 1, p.w, 1, calEsc); if (cal.detalhe) cal.detalhe(p, face); } });
    const perna = { nome: 'perna_dir', grupo: 'perna_dir', de: [0.2, 2.6, -1.8], ate: [3.8, 8.0, 1.8], cor: cal.meia || f.pele, ocultar: ['up'] };
    k.par(perna, 'perna_esq', 'perna_esq');
  } else if (cal.tipo === 'bermuda') {
    const coxa = { nome: 'coxa_dir', grupo: 'perna_dir', de: [0, 7.2, -2], ate: [4, 12.2, 2], cor: cal.cor, ocultar: ['up'], pintar: (p, face) => { costuraCalca(p, face); if (face !== 'up' && face !== 'down') p.ret(0, p.h - 1, p.w, 1, calEsc); } };
    k.par(coxa, 'coxa_esq', 'perna_esq');
    const perna = { nome: 'perna_dir', grupo: 'perna_dir', de: [0.2, 2.6, -1.8], ate: [3.8, 7.3, 1.8], cor: cal.meia || f.pele, ocultar: ['up'] };
    k.par(perna, 'perna_esq', 'perna_esq');
  } else {
    const calca = { nome: 'calca_dir', grupo: 'perna_dir', de: [0, 2.8, -2], ate: [4, 12.2, 2], cor: cal.cor, ocultar: ['up'], pintar: (p, face) => { costuraCalca(p, face); if (cal.detalhe) cal.detalhe(p, face); } };
    k.par(calca, 'calca_esq', 'perna_esq');
  }
  cubo(m, { nome: 'cinto', grupo: 'corpo', de: [-4.3, 11.4, -2.3], ate: [4.3, 12.8, 2.3], cor: f.cinto || mult(cal.cor, 0.6), ocultar: ['up', 'down'],
    faces: { north: { pintar: (p) => { if (f.fivela) p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, f.fivela); } } } });

  // ---- calçados
  const cd = f.calcado;
  const sola = cd.sola || '#2a2420';
  if (cd.tipo === 'bota') {
    const bota = { nome: 'bota_dir', grupo: 'perna_dir', de: [-0.3, 0.9, -2.9], ate: [4.3, cd.altura || 5.6, 2.3], cor: cd.cor, ocultar: ['down'], escala: 4,
      pintar: (p, face) => { if (face === 'up') return; p.ret(0, 0, p.w, 2, cd.detalhe || mult(cd.cor, 0.75)); if (face === 'north') cadarcos(p, Math.round(p.w / 2), 4, 3, mult(cd.cor, 0.6)); } };
    k.par(bota, 'bota_esq', 'perna_esq');
  } else {
    const tenis = { nome: 'tenis_dir', grupo: 'perna_dir', de: [-0.3, 0.9, -2.9], ate: [4.3, 3.0, 2.3], cor: cd.cor, ocultar: ['down'], escala: 4,
      faces: {
        up: { pintar: (p) => { p.ret(2, 0, p.w - 4, 7, cd.detalhe || '#f2f0ee'); cadarcos(p, Math.round(p.w / 2), 8, 3, mult(cd.cor, 0.7)); } },
        east: { pintar: (p) => { p.ret(2, 3, p.w - 6, 2, cd.detalhe || '#f2f0ee'); } },
        west: { pintar: (p) => { p.ret(4, 3, p.w - 6, 2, cd.detalhe || '#f2f0ee'); } },
      } };
    k.par(tenis, 'tenis_esq', 'perna_esq');
  }
  const s = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.4, 0, -3.1], ate: [4.4, 1, 2.5], cor: sola, ruido: 0.01 };
  k.par(s, 'sola_esq', 'perna_esq');

  if (f.extras) f.extras(m, k);

  const rosto = gerarRosto({ pele: f.pele, iris: f.iris || '#2a1a10', sobrancelha: f.sobrancelha || escuro, labio: f.labio || mult(f.pele, 0.62), bochecha: f.bochecha === undefined ? null : f.bochecha, barba: f.barba || null, contorno: f.contorno }, f.expressoes);
  if (f.pintarRosto) f.pintarRosto(rosto);
  return { modelo: m, rosto, expressoes: f.expressoes.map(e => e.nome) };
}
module.exports = { montarMolde };
