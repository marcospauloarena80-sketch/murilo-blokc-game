// node tools/personagens/testar_vagas.js — teste do semáforo de vagas sem abrir Blockbench: 5 "gerações" falsas com BLOCKBENCH_MAX=2;
// nunca mais de 2 ao mesmo tempo, todas terminam.
process.env.BLOCKBENCH_MAX = '2';
const bb = require(require('path').join(__dirname, 'lib', 'blockbench'));
let ativas = 0, pico = 0, feitas = 0;
const falsa = async (i) => { const v = await bb.ocuparVaga(() => {}); ativas++; pico = Math.max(pico, ativas); await new Promise(r => setTimeout(r, 1500)); ativas--; bb.liberarVaga(v); feitas++; };
(async () => { await Promise.all([0, 1, 2, 3, 4].map(falsa)); console.log(JSON.stringify({ max: bb.MAX_SIMULTANEAS, pico, feitas })); process.exit(pico <= 2 && feitas === 5 ? 0 : 1); })();
