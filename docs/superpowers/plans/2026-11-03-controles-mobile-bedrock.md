# Controles mobile estilo Bedrock + HUD moderno — plano

Missão do dono (03/11/2026, colada no chat): reconstruir controles touch e HUD; referência Minecraft Bedrock; não mexer em desktop sem necessidade; sem push/merge/publicação definitiva; link de teste (preview Vercel) permitido como na missão anterior.

Branch `pokemon/execucao-autonoma`, base `a33a073`. ADR-051.

## Diagnóstico (auditoria 03/11)

- Toque: joystick flutuante metade esquerda (sem zona morta), arrasto metade direita gira câmera (sensibilidade fixa 0,006, ignora Opcoes), grade 3×3 de botões grandes (Subir/Descer/»/Pular/Quebrar/Colocar/Usar/Bolsa) + pausa.
- Quebrar só por botão segurado; nenhum indicador de progresso (`player._progresso_quebra` vs `def.dureza`).
- **Bug provável em aparelho:** `emulate_mouse_from_touch` (padrão ligado) + `quebrar` ligado a botão esquerdo do mouse ⇒ arrastar na tela para olhar também segura `quebrar`. Corrigir removendo eventos de mouse de `quebrar`/`colocar` no InputMap quando há tela de toque.
- Hotbar: slots são Button sem `pressed` ligado (toque não seleciona); toque na metade esquerda da hotbar inicia joystick.
- Corrida só com Ctrl; voo Criativo só com F; no toque, voo por "Subir" 2x também na Aventura (gasta carga de Poderes).
- Nada trata perda de foco/aba oculta (ações presas). Sem gamepad, sem vibração.
- "Gerando mundo..." é label sobre o mundo; HUD e toque aparecem antes de `area_pronta`.
- Minimapa cinza (COR_NAO_CARREGADO) enquanto carrega; 160 px fixo.
- Equipe: não há tela de equipe (Laboratório só pelo NPC); Caderno = J; Ginásios = G; Mapa = M.

## Arquitetura

Reaproveitar Player (ações do InputMap), Poderes, ModoCriativo, telas existentes. TouchControls continua o único dono do toque; só traduz gestos em ações do InputMap (o Player não sabe de toque).

Novos arquivos (puros, testáveis):
- `core/input/controles_toque.gd` (`ControlesToque`, estático como `Opcoes`): preferências em `user://controles_toque.cfg` (separado do save e de `opcoes.cfg`): `modo` (flutuante|fixo|dpad), `sensibilidade` (0,002–0,012, padrão 0,006), `tamanho` (0,8–1,4), `opacidade` (0,3–1,0), `inverter_y`, `mao_esquerda`, `vibracao`, `auxiliares`. `restaurar_padrao()`.
- `core/input/gesto_mundo.gd` (`GestoMundo`): estado de um dedo na área de câmera → toque curto (≤ 250 ms, ≤ 12 px) = "tocar"; segurar ≥ 300 ms sem arrastar = "segurar" (quebra contínua enquanto segura, mesmo se depois arrastar); arrastar > 12 px antes de 300 ms = só câmera.
- `core/input/corrida_toque.gd` (`CorridaToque`): duplo empurrão para frente no joystick (< 0,35 s, pico ≥ 0,8 frente) liga corrida; desliga quando frente < 0,3.
- `VirtualJoystickMath.direcao_normalizada(offset, raio, zona_morta := 0.0)` + `para_dpad(dir)` (8 direções).

TouchControls (reescrito, mesmo nó/cena):
- Joystick: flutuante (metade do lado da mão), fixo (centro fixo inferior), D-pad (cruz desenhada, direção em 8 setores). Zona morta 0,15. Dedo identificado por índice; solto = centro e libera ações.
- Câmera: dedo na área de câmera → `girar_camera(dx, dy * (inverter ? -1 : 1), ControlesToque.sensibilidade)`.
- Gestos sobre controles (botões, hotbar, minimapa, objetivo, radial): ignorados — Controls no grupo `bloqueia_gesto` e todos os botões do toque.
- Botões permanentes: Pular, Ação contextual, Mochila, Menu (radial), Pausa. Descer aparece só voando. Estilo bloco (StyleBox escuro translúcido, borda clara em cima, pressionado mais escuro), opacidade e tamanho das preferências; mão esquerda espelha.
- Pular: toque = pulo (`pular` pressionado enquanto segura). Criativo: 2 toques < 0,35 s = `voar` (pulso). Voando: segurar = sobe, Descer segurado = `agachar`. Aventura: pulo nunca liga voo.
- Ação contextual: texto pelo alvo (`Player.acao_contextual()`): npc "Falar", criatura Pokémon "Batalhar", animal "Ver", companheiro "Ver", baú "Abrir", porta "Abrir/Fechar", cama "Dormir", enxada em grama/terra "Arar"; senão "Colocar" se item da hotbar é colocável; senão escondido. Toque no mundo = mesma ação (Colocar/Interagir); segurar no mundo = quebrar (ou atacar criatura).
- Menu radial: Equipe (painel compacto só leitura com a equipe), Caderno, Ginásios, Mapa (minimapa grande), Opções de toque; na Aventura também Voo (poder com carga) e Turbo — preserva Poderes sem pôr voo no pulo. Fecha ao escolher ou tocar fora; enquanto aberto não move nem gira.
- Indicador discreto "Voando" / "Correndo" acima do HUD.
- Perda de foco / aba oculta / rotação: solta tudo; com toque, abre a pausa se estava jogando.
- Vibração curta (`Input.vibrate_handheld`) ao quebrar bloco e ao tocar botões, se ligada.
- Mouse emulado: em aparelho com toque, remove eventos de mouse de `quebrar`/`colocar` (o toque cuida disso).

HUD:
- Overlay de carregamento opaco com "Gerando mundo..." até `area_pronta` (cobre o mundo; toque e HUD escondidos até lá).
- Anel de progresso de quebra na mira (`Player.fracao_quebra()`).
- Hotbar: slots tocáveis (`pressed` → `hotbar_selecionado`), grupo `bloqueia_gesto`.
- Com toque: corações/fome 18 px numa faixa fina, minimapa 112 px (toque abre/fecha o grande), objetivo recolhível por toque (só título), sem área cinza (minimapa escondido até pronto, não carregado transparente).
- Desktop sem toque: inalterado (exceto overlay de carregamento e anel de quebra, que valem para todos).

Layouts (toque): em pé — hotbar embaixo largura toda, faixa de vida acima, joystick e ações acima da faixa (esquerda/direita), centro livre; deitado — hotbar centralizada embaixo, joystick à esquerda e ações à direita ao lado dela; tablet — botões proporcionalmente menores (lado = clamp(min(w,h)·0,11, 48, 72)·tamanho).

Configurações: botão "Controles de toque" na tela de Opções abre `ControlesToqueScreen` (sliders/checks, Restaurar padrão).

## Passos

1. Puros + testes: ControlesToque, GestoMundo, CorridaToque, zona morta/D-pad.
2. Player: `acao_contextual()`, `fracao_quebra()` + testes.
3. TouchControls reescrito + estilo bloco + radial + equipe + testes (atualizar test_touch_controls para a nova interface).
4. HUD: overlay, anel, hotbar tocável, compacto no toque, objetivo recolhível, minimapa.
5. Tela de controles nas Opções + testes.
6. Foco/visibilidade/rotação; InputMap no toque.
7. Suíte, lint, build debug, Playwright toque real (Pixel 7 em pé/deitado, 375/390/430/768/1024/1280/1920), multitouch via CDP, fps headed.
8. ADR-051, commit local, preview Vercel, relatório `RELATORIO_CONTROLES_MOBILE_MURILO_BLOCKS_GAME.md` + evidências.
