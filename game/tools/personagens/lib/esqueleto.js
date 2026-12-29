'use strict';
// Esqueleto padrão (mesmos pivôs do Murilo: ombros em y 22, quadris em y 12, cabeça em y 24)
// e as cinco animações. Sinais conferidos na sonda: rotação x positiva leva a mão/pé pra frente
// (−Z); rotação x positiva na cabeça ergue o queixo; rotação z positiva no braço direito (+X)
// afasta a mão do corpo. Rotações sempre com interpolação linear: com catmullrom o exportador
// produz quaternions fora da norma nos giros grandes (o braço do "greet" saía 20x maior).
const { grupo, animacao } = require('./modelo');

function grupos(m) {
  grupo(m, 'raiz', [0, 0, 0], null);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 24, 0], 'corpo');
  grupo(m, 'braco_dir', [6, 22, 0], 'corpo');
  grupo(m, 'braco_esq', [-6, 22, 0], 'corpo');
  grupo(m, 'perna_dir', [2, 12, 0], 'raiz');
  grupo(m, 'perna_esq', [-2, 12, 0], 'raiz');
}

function animacoes(m, o = {}) {
  const passo = o.passo || 32;      // amplitude da caminhada em graus
  const balanco = o.balanco || 0.35; // respiração em unidades
  const rot = (g, chaves) => ({ grupo: g, canal: 'rotation', chaves, interpolacao: 'linear' });
  const pos = (g, chaves, interp) => ({ grupo: g, canal: 'position', chaves, interpolacao: interp || 'catmullrom' });
  animacao(m, 'idle', 2.4, true, [
    pos('corpo', [[0, 0, 0, 0], [1.2, 0, balanco, 0], [2.4, 0, 0, 0]]),
    rot('cabeca', [[0, 0, 0, 0], [0.6, 1.5, 2, 0], [1.8, -1, -2, 0], [2.4, 0, 0, 0]]),
    rot('braco_dir', [[0, 0, 0, 0], [1.2, 2, 0, 2.5], [2.4, 0, 0, 0]]),
    rot('braco_esq', [[0, 0, 0, 0], [1.2, 2, 0, -2.5], [2.4, 0, 0, 0]]),
  ]);
  animacao(m, 'walk', 1.0, true, [
    rot('braco_dir', [[0, 0, 0, 0], [0.25, passo, 0, 0], [0.5, 0, 0, 0], [0.75, -passo, 0, 0], [1, 0, 0, 0]]),
    rot('braco_esq', [[0, 0, 0, 0], [0.25, -passo, 0, 0], [0.5, 0, 0, 0], [0.75, passo, 0, 0], [1, 0, 0, 0]]),
    rot('perna_dir', [[0, 0, 0, 0], [0.25, -passo, 0, 0], [0.5, 0, 0, 0], [0.75, passo, 0, 0], [1, 0, 0, 0]]),
    rot('perna_esq', [[0, 0, 0, 0], [0.25, passo, 0, 0], [0.5, 0, 0, 0], [0.75, -passo, 0, 0], [1, 0, 0, 0]]),
    pos('corpo', [[0, 0, 0, 0], [0.25, 0, 0.3, 0], [0.5, 0, 0, 0], [0.75, 0, 0.3, 0], [1, 0, 0, 0]]),
  ]);
  animacao(m, 'greet', 1.6, false, [
    rot('braco_dir', [[0, 0, 0, 0], [0.3, 160, 0, 10], [0.55, 160, 0, 30], [0.8, 160, 0, -15], [1.05, 160, 0, 30], [1.3, 160, 0, 5], [1.6, 0, 0, 0]]),
    rot('cabeca', [[0, 0, 0, 0], [0.4, 0, 0, 8], [1.2, 0, 0, 8], [1.6, 0, 0, 0]]),
  ]);
  animacao(m, 'confident', 1.2, false, [
    rot('braco_dir', [[0, 0, 0, 0], [0.35, 40, 0, 28], [1.2, 40, 0, 28]]),
    rot('braco_esq', [[0, 0, 0, 0], [0.35, 40, 0, -28], [1.2, 40, 0, -28]]),
    rot('cabeca', [[0, 0, 0, 0], [0.35, 8, 0, 0], [1.2, 8, 0, 0]]),
    rot('corpo', [[0, 0, 0, 0], [0.35, -3, 0, 0], [1.2, -3, 0, 0]]),
  ]);
  animacao(m, 'surprised', 0.9, false, [
    rot('cabeca', [[0, 0, 0, 0], [0.12, 12, 0, 0], [0.7, 12, 0, 0], [0.9, 0, 0, 0]]),
    rot('braco_dir', [[0, 0, 0, 0], [0.12, 70, 0, 18], [0.7, 70, 0, 18], [0.9, 0, 0, 0]]),
    rot('braco_esq', [[0, 0, 0, 0], [0.12, 70, 0, -18], [0.7, 70, 0, -18], [0.9, 0, 0, 0]]),
    pos('corpo', [[0, 0, 0, 0], [0.12, 0, 0.6, 0], [0.3, 0, 0, 0]]),
  ]);
}
module.exports = { grupos, animacoes };
