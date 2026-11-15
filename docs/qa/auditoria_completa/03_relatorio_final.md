# Relatório final da auditoria QA (Murilo Blocks Game)

Datas: 03 e 04/nov/2026. Godot 4.7.1, export Web de depuração (Compatibility/WebGL2), servido em `localhost:8792`. Navegador: Chromium do Playwright no Mac, com perfis isolados. Nenhum save real do jogador foi usado. Nada foi publicado.

Documentos desta pasta:
- `01_mapa_estrutural.md`: sistemas, ginásios e dados.
- `02_matriz_cobertura.md`: 93 cenários com as 13 colunas pedidas, mais 6 do reteste das correções P3.
- `03_relatorio_final.md`: este relatório.
- `evidencias/`: 148 arquivos entre capturas e JSONs da sonda.

## A. Resumo executivo

**Não dá para afirmar que o jogo está 100% funcional.** O que foi jogado funciona, mas parte do escopo não foi jogada no navegador.

O que foi jogado de verdade:
- A jornada do Novo Jogo até a missão 6.
- A rota inteira do Ginásio Normal no Fácil (Theo, Marina, Rafael, Helena e André).
- Um ginásio pela tela G (Inseto).
- O Modo Criativo.
- Save e Continuar, inclusive depois de trocar o build.
- Toque emulado em 11 resoluções.
- Medição de desempenho.

**Problemas graves encontrados e corrigidos (3):**
- **P0 (QA-021):** depois de morrer com respawn na cama, o jogador reaparecia dentro do bloco e não andava mais. O autosave gravava essa posição e travava o save.
- **P1 (QA-005):** a mochila não cabia na tela do desktop.
- **P1 (QA-017):** a missão 6 podia passar 15 minutos sem o Budew aparecer.

Ao todo, 10 cenários foram corrigidos e retestados. Seguem abertos 14 achados P3 de usabilidade e acabamento (um deles, QA-012, depende de decisão do dono), 1 observação e 2 testes automatizados aleatórios. Não há nenhum P0, P1 ou P2 aberto.

**Suíte completa no fim:** 1.222 de 1.223 testes passaram. Um falhou de forma intermitente (QA-024; passa sozinho e não foi causado pela auditoria) e um não verificou nada (QA-025). O lint está limpo.

**Atualização de 04/nov (seção K):** os 14 P3, a parte (b) do QA-007 e os dois testes aleatórios foram corrigidos. Depois disso, a suíte passou 1.270 de 1.270 testes, nenhum REPROVADO segue aberto entre os 93 cenários, e o reteste abriu 6 achados P3 novos (QA-026 a QA-031). Depois, QA-026 a QA-031 também foram corrigidos (seção L), com a suíte em 1.283 de 1.283; QA-032 a QA-035 foram corrigidos em 15/nov (seção M), com a suíte em 1.285 de 1.285; seguem abertos QA-036 e QA-037, todos P3 e de celular e tablet. O jogo continua sem poder ser declarado 100% funcional, pelas pendências da seção H.

**Cobertura real (antes das correções P3; números novos na seção K):**

| Medida | Valor |
|---|---|
| Cenários da matriz executados (todos menos NÃO TESTADO e BLOQUEADO) | 87 de 93 (94%) |
| Cenários aprovados, ou corrigidos e retestados | 73 de 93 (78%) |
| Missões jogadas no navegador | 6 de 13 (46%); as outras 7 só por teste automatizado |
| Ginásios jogados | 2 de 18 (Normal completo, Inseto); o Pedra tem prédio e não foi jogado |
| Dificuldades jogadas | 1 de 3 (Fácil); Médio e Difícil exigem concluir o Fácil |
| Escopo da missão (14 áreas; área inteira = 1, parcial = 0,5) | cerca de 71% |
| Aparelho real (toque, fps) | 0%; não há aparelho no ambiente |

Status dos 93 cenários: 63 APROVADO (incluindo "com ressalva"), 10 CORRIGIDO, 9 REPROVADO (todos P3, 2 deles testes aleatórios), 1 PARCIAL, 3 NÃO TESTADO, 3 BLOQUEADO, 3 MEDIDO e 1 diagnóstico.

## B. Por sistema

| Sistema | Cenários | Resultado | Situação |
|---|---|---|---|
| Menu, primeiro acesso, criador | 12 | 10 aprovados, 2 reprovados P3 | ok; aviso cortado (QA-001), NPCs flutuando no criador (QA-020) |
| Missões | 11 | 8 aprovados, 2 corrigidos, 1 não testado | 01 a 06 jogadas; 07, 08, Tico e r1 a r4 só por teste |
| Exploração, blocos, sobrevivência, morte | 13 | 9 aprovados, 3 corrigidos, 1 diagnóstico | morte e respawn corrigidos (QA-021, QA-022) |
| Inventário e mochila | 2 | 1 aprovado, 1 corrigido | barra de 8 espaços usada (seleção, ferramenta, bloco, cama); baús não abertos no navegador |
| Pokémon, batalha, captura, Pokédex, minimapa | 12 | 8 aprovados, 3 reprovados P3, 1 não testado | evolução não jogada (PK-02) |
| Ginásios | 18 | 12 aprovados, 2 corrigidos, 1 parcial, 1 reprovado P3, 1 bloqueado, 1 não testado | rota do Normal completa no Fácil |
| Economia (loja, troca) | 2 | 1 aprovado, 1 corrigido | preço, tranca por insígnia e confirmação ok |
| Save e interrupções | 3 | 3 aprovados | recarregar, progresso de ginásio, troca de build |
| Diálogo e teclado | 2 | 1 corrigido, 1 aprovado | retestado no build final |
| Toque e viewports | 10 | 8 aprovados, 1 reprovado P3, 1 bloqueado | 11 resoluções com toque emulado |
| Modos (Aventura e Criativo) | 2 | 2 aprovados | save do Criativo separado |
| Desempenho | 4 | 3 medidos, 1 bloqueado | ver seção E |
| Suíte automatizada e lint | 3 | 1 aprovado, 2 reprovados P3 | 1.222 de 1.223; QA-024 intermitente; QA-025 sem asserção |

## C. Jornadas

1. **Desktop 1280x720 desde o Novo Jogo (sessão d1).**
   - Etapas: menu, Fácil, criador e spawn no vilarejo.
   - Missão 1: porta com E, Lina, Recusar e depois Aceitar, 5 troncos.
   - Missão 2: Tábua. Missão 3: bancada e picareta. Missão 4: 5 pedras, ganha Charmander Nv4.
   - Cama colocada, dormir à noite. Batalha selvagem perdida e volta ao Refúgio.
   - Missão 6: Budew capturado depois da correção QA-017. Missão 5: Geodude vencido à noite com o Budew.
   - Morte por fome e queda nas duas versões do build. Salvar, recarregar e Continuar várias vezes.
   - Resultado: **aprovada até a missão 6** (agora em "Coleta Diária").
2. **Rota do Ginásio Normal 1920x1080 (sessão d2), parcialmente ACELERADA.**
   - O que foi acelerado: equipe dada pela sonda e teleporte até o hall. Nenhuma vitória, prêmio ou portão foi alterado por código. Todas as batalhas foram jogadas, e os 26 saltos dos percursos foram feitos de verdade.
   - Etapas: Lia, Theo, percurso 1, Marina, percurso 2, Rafael, Helena e André.
   - Resultado: **aprovada.** Insígnia, +500 e Amuleto; total de 1.500 moedas. Revanche sem segunda insígnia. Loja e Ginásio Inseto pela tela G.
3. **Criativo (sessão c1):** voo, colocar sem gastar, quebrar na hora, save separado. **Aprovada.**
4. **Toque emulado (v375 a v1024):** do menu ao jogo, joystick, câmera, pulo e mochila em retrato, paisagem e tablet. **Aprovada com ressalvas** (QA-018 e QA-019).
5. **Troca de build com o save:** d1 e d2 salvas no build antigo, recarregadas no build 8b11d66 e retomadas com Continuar em 4,6 a 5,3 s, tudo igual. **Aprovada.**

## D. Ginásios e balanceamento

### Classificação

| Ginásio | Estrutura | Estado |
|---|---|---|
| Normal (André, 1º) | Prédio com recepção (Lia), Centro (Dora), loja (Bento), 4 intermediários, 2 percursos de salto e sala do líder | Jogado inteiro no Fácil (GN-01 a GN-16) |
| Pedra (Romeu) | Prédio com recepção, enfermeira, vendedor, mineira, alpinista e líder | NPCs no mundo; **não jogado** (GN-18) |
| Inseto | Sem prédio; desafio pela tela G | Jogado: equipe de lutadores Nv18-25 perdeu (desvantagem de tipo) |
| Os outros 15 | Sem prédio; tela G | Não jogados. 8 dos 18 líderes têm o nome vazio (placeholder, decisão do dono) |

### Rota do Normal (Fácil)

| Treinador | Níveis | Prêmio | Resultado no navegador |
|---|---|---|---|
| Theo | 3-4 | +100, 3 Poké Bolas, abre portão | aprovado |
| Marina | 5-7 | +200, 2 Poções, abre portão | aprovado |
| Rafael | 8-10 | +300, Poção Maior, abre portão | aprovado |
| Helena | 10-12 | +400, abre portão | aprovado |
| André (líder) | 5, 7, 10, 12, 14, 16 | Insígnia, +500, Amuleto do Treinador (+10% XP) | aprovado; revanche paga 10% das moedas a partir do dia seguinte (não testado) |

### Balanceamento (valores do código; só o Fácil foi jogado)

| Item | Fácil | Médio | Difícil |
|---|---|---|---|
| Intermediários do Normal | 3-12 | +4 níveis | +9 níveis |
| André | 5-16 | 10-25 | 15-38 |
| Líder na posição 2 (o seguinte ao Normal) | 14-19 | 24-29 | 32-42 |
| Líder na posição 6 | 27-32 | 33-43 | 46-56 |
| Último líder (posição 18) | 55-70 | 70-85 | 80-100 |
| Moedas do 1º líder (sobe 25% por posição) | 500 | 1.000 | 2.000 |
| Troféu do André | Amuleto (+10% XP) | Medalhão (+15%) | Cristal (+20%) |
| IA dos adversários | golpe aleatório | maior dano, com 25% de acaso | finaliza, explora tipo e troca |

Selvagens por região:
- Campos Dourados: 3-5.
- Floresta Cúbica: 5-8.
- Colinas de Pedra: 8-12.
- Deserto de Âmbar: 12-16.
- Picos Gelados: 16-20.

Observações de balanceamento (OBS-BAL), nenhuma corrigida:
- **Selvagem forte perto do spawn:** Heracross Nv7 aparece à noite perto do spawn e venceu o inicial Nv4 em 4 turnos.
- **Missão 5 com adversário acima da equipe:** a missão "tutorial de combate" pede um Geodude das colinas, que nasce entre Nv8 e Nv12. Ele é Pedra/Terrestre, e o inicial é Fogo Nv4. A vitória só veio trocando para o Budew (Planta, 4 vezes mais efetivo).
- **Salto de dificuldade entre ginásios:** o André (até Nv16) é bem mais fácil que o ginásio seguinte (14-19 com seis membros). O Inseto pela tela G derrotou uma equipe Nv18-25 de tipo desfavorável.

## E. Desempenho

Medido com a função `muriloMedir` da sonda ao longo de 240 quadros, com a outra sessão pausada e sem a suíte rodando. É emulação: Chromium do Playwright no Mac com GPU. **Não representa celular.**

| Cena | fps | quadro médio | p95 | pior | chamadas de desenho | primitivas | memória | vídeo | nós |
|---|---|---|---|---|---|---|---|---|---|
| Vilarejo 1280x720 | 38-39 | 26,6-27,0 ms | 30,6-32,6 ms | 34-127 ms | 733 | 536-540 mil | 310 MB | 169,5 MB | 2.530 |
| Ginásio Normal 1920x1080 | 37-39 | 25,9-26,7 ms | 30,0-30,3 ms | 46-133 ms | ~698 | 768-776 mil | 437,5 MB | 191,3 MB | 2.428 |

- Tempo de quadro no vilarejo: process 24-27 ms, física 4,6-23 ms e remontagem de chunk 93-102 ms. No ginásio: process 28 ms e física 1,5 ms.
- Com a suíte rodando junto (CPU dividida), o toque em 375x812 ficou em cerca de 20 fps.
- Carregamento: menu em 2,6 s; Novo Jogo até o mundo em 6,6 s (toque); Continuar em 4,6 a 7,9 s.
- Aparelho real: BLOQUEADO. O jogo não chega a 60 fps nem no Mac. Medir em celular é o próximo passo.

## F. Problemas encontrados

| ID | Sev. | Problema | Situação |
|---|---|---|---|
| QA-021 | P0 | Respawn na cama punha o jogador dentro do bloco: sem andar nem pular, e o autosave travava o save | CORRIGIDO |
| QA-005 | P1 | Mochila passava da tela no desktop (Fechar e receitas invisíveis) | CORRIGIDO |
| QA-017 | P1 | Missão 6: Budew raro e limite de criaturas cheio; 15 min sem aparecer | CORRIGIDO |
| QA-017b | P2 | Missão 5: Geodude com a mesma raridade, só à noite | CORRIGIDO |
| QA-022 | P2 | Morte não deixava a mochila no local; os itens voltavam na hora | CORRIGIDO |
| QA-002 | P3 | Diálogo sem foco: teclado não avançava | CORRIGIDO |
| QA-003 | P3 | Cama, baú, porta e terra mostravam "Q quebrar" | CORRIGIDO |
| QA-010 | P3 | Última página do diálogo vazia; Esc não fechava | CORRIGIDO |
| QA-011 | P3 | Tranca do André listava os 4 treinadores mesmo com 3 vencidos | CORRIGIDO |
| QA-016 | P3 | Troca mostrava ids ("5 pedra por 1 ferrite") | CORRIGIDO |
| QA-001 | P3 | Aviso de tranca cortado em 1280x720 | CORRIGIDO em 04/nov (seção K) |
| QA-004 | P3 | Criador sem destaque da cor; boneco atrás do painel | CORRIGIDO em 04/nov (seção K) |
| QA-006 | P3 | Receita cinza sem dizer o motivo | CORRIGIDO em 04/nov (seção K) |
| QA-007 | P3 | Ferramenta na mochila não vai pra barra; aviso "picareta melhor" confunde | CORRIGIDO em 04/nov (seção K) |
| QA-008 | P3 | Câmera atravessa o terreno em buraco estreito | CORRIGIDO em 04/nov (seção K) |
| QA-009 | P3 | Log da batalha corta a última linha | CORRIGIDO em 04/nov (seção K); só teste automatizado |
| QA-012 | P3 | Golpe novo substitui o mais antigo sem perguntar; botões mudam de ordem (decisão de design documentada) | CORRIGIDO em 04/nov (seção K); só teste automatizado |
| QA-013 | P3 | Derrota no ginásio manda pro Refúgio do vilarejo, longe | CORRIGIDO em 04/nov (seção K); só teste automatizado |
| QA-014 | P3 | Nome da insígnia inconsistente | CORRIGIDO em 04/nov (seção K); só teste automatizado |
| QA-015 | P3 | Poção Maior não pode ser usada em batalha | CORRIGIDO em 04/nov (seção K); só teste automatizado |
| QA-018 | P3 | Toque: arrasto de câmera quebrou blocos com o jogo lento | CORRIGIDO em 04/nov (seção K); só teste automatizado |
| QA-019 | P3 | Tablet: botões pequenos; joystick cortado em 1024x768 | CORRIGIDO em 04/nov (seção K) |
| QA-020 | P3 | Criador: NPCs flutuando antes do mundo gerar | CORRIGIDO em 04/nov (seção K) |
| QA-023 | P3 | Pokédex não fecha com Esc | CORRIGIDO em 04/nov (seção K) |
| OBS-IP | — | Logo "COBBLEMON", Pikachu, Charizard e Mewtwo nos cartões e nomes de Pokémon: risco de marca em jogo publicado | dono |
| OBS-CRI | P3 | HUD do Criativo mostra "fale com a Professora Lina" | aberto |
| QA-024 | P3 | Teste do Coração Dourado (`test_pilha_de_telas`) falha de vez em quando na suíte completa e passa sozinho | CORRIGIDO em 04/nov (seção K) |
| QA-025 | P3 | `test_spawn_de_noite/dia_so_gera_especies_*` só verificam algo se o sorteio criar uma criatura; na suíte final um deles não verificou nada | CORRIGIDO em 04/nov (seção K) |

## G. Correções feitas (commits locais, TDD, suíte e lint)

| Commit | Achado | O que mudou | Teste |
|---|---|---|---|
| 4a32035 | QA-005 | Mochila com rolagem também no desktop | test_inventory_screen_toque |
| 71100a0 | QA-003 | Dica "E dormir/abrir/arar" em cama, baú, porta e terra | test_hud_alvo |
| 1dda90d, e89392f | QA-011 | Tranca do líder: "Falta: Helena." | test_campanha, test_ginasio_fisico |
| 9515a13 | QA-016 | Troca com o nome dos itens | test_dialogue_screen_troca |
| d45908b | QA-002, QA-010 | Foco no botão principal (nunca em Desafiar); Esc fecha; a última página repete a fala | test_dialogue_screen_teclado |
| 24ad005, 0872b97 | QA-017, QA-017b | O alvo da missão de capturar ou derrotar nasce no seu habitat mesmo com o limite cheio (no máximo 1 a mais) | test_creature_spawner_alvo_missao |
| 418c33e | QA-021 | `Player.desencalhar()` no respawn por morte, na queda pela borda e ao carregar o save | test_respawn_na_cama (3 testes com física real) |
| 8b11d66 | QA-022 | Itens da morte só são coletados depois de 0,5 s | test_death_and_bed |

**Retestes no navegador, no build 8b11d66:**
- Missão 5 vencida.
- Morte na d1: reapareceu na cama e andou.
- Morte na d2: a mochila ficou no local da queda e foi recuperada.
- Lia: Enter, Esc e a última página com texto.
- Comerciante: "Troco Pedra ×5 por Ferrite ×1.".

**Não retestados no navegador** (só por teste automatizado): o texto "Falta: Helena" (a d2 já tinha vencido os quatro) e a dica da cama.

## H. Pendências

1. **Golden Path no build publicado.** Não feito, porque publicar estava proibido. Pela definição de pronto do projeto, nada aqui conta como "pronto em produção".
2. **Aparelho real.** Toque, fps e áudio em iPhone e Android não foram testados (TQ-11, PF-04).
3. **Médio e Difícil.** Não jogados, porque exigem concluir o Fácil (GN-17). Os níveis da tabela da seção D saem do código.
4. **Ginásio Pedra.** O prédio e o Romeu não foram jogados (GN-18), e o ginásio não tem teste dedicado. Os outros 15 ginásios da tela G também não foram jogados.
5. **Conteúdo sem jogar no navegador:**
   - Missões 07, 08, Tico e r1 a r4 (MQ-09).
   - Evolução (PK-02).
   - Revanche paga no dia seguinte (GN-11).
   - Baús.
6. **Correções de usabilidade e balanceamento:**
   - Os 14 achados P3 e os dois testes aleatórios foram corrigidos em 04/nov (seção K). QA-026 a QA-031 foram corrigidos em seguida (seção L). Seguem abertos OBS-CRI e QA-032 a QA-035.
   - Observações de balanceamento (seção D).
   - QA-012 e o risco de marca (OBS-IP) dependem de decisão do dono.
7. **Incidentes de teste, nos perfis isolados de teste:**
   - Na d2, um teleporte de diagnóstico (ACELERADO) a 25 blocos de altura matou o jogador, que estava com pouca vida. O jogador reapareceu no ponto inicial, e os itens foram recuperados no local (isso virou o reteste RS-02b).
   - Na d1, o jogador ficou numa cavidade do terreno, com fome 0, por causa do meu roteador de caminho.
   - Nenhum save real foi tocado.
8. **Segurança.** A chave da API Gemini está em `~/.nano-banana/.env`. **Revogue e gere outra.**

## I. Evidências

`docs/qa/auditoria_completa/evidencias/` tem 148 arquivos e cerca de 105 MB. Eles ficam fora do Git por causa do tamanho. Os prefixos são:
- `m*`: menu e jornada d1.
- `b*`: batalha. `c*`: captura.
- `g*`: Ginásio Normal e loja.
- `t_*`: toque.
- `k*`: Pokédex e minimapa.
- `cr*`: Criativo.
- `r*` e `rs_*`: morte e respawn.
- `q5_*`: missão 5.
- `v_*`: retestes de diálogo.
- `*.json`: estado da sonda.

## J. Estado do Git

| Item | Valor |
|---|---|
| Branch | `pokemon/execucao-autonoma` |
| HEAD inicial | `ec97aa9` |
| HEAD final | ver o último commit da branch (a auditoria termina com o commit dos documentos `docs(qa)`) |
| Commits da auditoria | 4a32035, 71100a0, 1dda90d, e89392f, 9515a13, d45908b, 24ad005, 0872b97, 418c33e, 8b11d66 e o commit de documentos |
| Arquivos de código e teste | 20 arquivos, +512 e −30 linhas (ec97aa9..8b11d66) |
| Suíte completa (HEAD 8b11d66) | 1.223 testes: 1.222 passaram, 1 falhou (intermitente, QA-024) e 1 sem asserção (QA-025). Antes da auditoria eram 1.208 |
| Lint | gdformat: 301 arquivos sem mudança; gdlint: nenhum problema |
| Push | não |
| Merge na main | não |
| Produção | não publicado |
| Sem commit (por regra) | `relatorio.md`, `game/tests/integration/test_premio_bolsa_cheia.gd.uid`, `game/tools/bench/test_bench_minimapa.gd.uid` |

**Sobre a falha da suíte.** O teste `test_pilha_de_telas::test_vencer_o_coracao_dourado_abre_os_creditos_com_o_jogo_pausado` falhou na suíte completa e passou 6 de 6 rodando sozinho. Nenhum commit da auditoria toca batalha nem esse teste, e o comentário do próprio teste já cita oscilação. Por isso foi registrado como intermitente (QA-024), não como regressão. A suíte **não está 100% verde**. A investigação ficou numa tarefa separada.

## K. Correções P3 (04/nov/2026)

O dono pediu para corrigir os 14 achados P3 abertos e a parte (b) do QA-007: a ferramenta craftada vai direto para a barra. Cada correção foi feita com TDD por um agente em worktree e depois aplicada na branch por cherry-pick. QA-024 e QA-025 foram corrigidos por outra sessão, numa tarefa separada aberta pelo dono.

O reteste no navegador usou um build de depuração com tudo até `ff63da6`. Foram dois perfis de teste novos: p3 (desktop 1280x720, desde o Novo Jogo) e t1 (toque emulado, 1024x768 e 768x1024). Nenhum save real foi usado. O único atalho foi um teleporte (ACELERADO) para cima de um trecho plano no QA-008. O buraco foi cavado jogando, com a picareta.

| Commit | Achado | O que mudou | Teste | Reteste no navegador |
|---|---|---|---|---|
| e7a9512 | QA-001 | O aviso do cartão trancado cresce para cima e fica inteiro na janela | test_tela_dificuldade | sim: p3_02, p3_03 (1280x720) |
| d84cc3a | QA-004 | Anel branco na cor escolhida; em paisagem o painel fica à direita do boneco | test_character_creator | sim: p3_05, p3_06_cor_azul, t1_03 |
| 2e48797 | QA-020 | NPCs e placas só aparecem quando o chunk deles está pronto; amostras de cor menores em paisagem | test_npcs_esperam_o_chao, test_character_creator | sim: p3_04_criador_cedo, p3_05 |
| fe5a543 | QA-006 | A receita cinza mostra o motivo (o que falta) numa linha acima do Fechar | test_craft_motivo, test_inventory_screen_motivo | sim: p3_07, p3_08_motivo |
| 286956e | QA-007 (a) | Aviso "Selecione a picareta na barra" ou "Coloque a picareta na barra", em vez de "Precisa de picareta melhor" | test_ferramentas_tier, test_ferramentas_quebrar | sim: p3_11, p3_12 |
| 99e00c3 | QA-007 (b) | A ferramenta craftada vai para o primeiro espaço livre da barra | test_craft_duas_mochilas, test_inventory_screen_insignia_gate | sim: p3_10 (picareta na barra logo após o craft) |
| 87e49a7 | QA-008 | O braço da câmera começa num ponto traçado da cabeça ao ombro, com esfera de 0,2 | test_player_camera_buraco | sim: poço de 1 bloco de largura e 3 de fundo; câmera girada em 4 direções e para cima, só paredes e céu (p3_21 a p3_25) |
| 2b0b53e | QA-009 | O log da batalha tem exatamente 3 linhas inteiras, rola sozinho e guarda as últimas 30 | test_battle_screen_visual | não: o perfil p3 não tem criatura nem poção |
| 85cbe0b | QA-012 | No level-up ou na evolução, o golpe novo entra no lugar do mais fraco (sem efeito de status; no empate, o mais antigo). Os botões não mudam de ordem. Log "X esqueceu A e aprendeu B!" | test_creature_instance, test_creature_xp_evolucao | não |
| 7dd08c3 | QA-013 | Quem perde dentro do prédio dos ginásios Normal e Pedra volta para a enfermeira do prédio | test_battle_screen_derrota, test_planta_ginasio | não |
| a61feb0 | QA-014 | A insígnia tem um nome só, o do ginásio ("Insígnia Normal") | test_campanha, test_battle_screen_guardiao | não |
| 254f97b | QA-015 | O botão Poção lista as curas da mochila, com os pontos de cada uma | test_battle_screen_pocao, test_battle_screen | não: sem poção no perfil p3 |
| 99e6d1b | QA-018 | O toque segurado é medido pelo tempo do quadro anterior, então não depende do fps | test_touch_gestos | não: 20 fps não dá para reproduzir de forma controlada |
| ff63da6 | QA-019 | No tablet os botões têm 12% do lado menor (80 a 112 px), e o joystick flutuante fica sempre inteiro na tela | test_layout_toque, test_touch_controls | sim: botões com cerca de 92 px; joystick tocado no canto inteiro e andando, em 1024x768 e 768x1024 (t1_04, t1_05, t1_0x) |
| 1c13129 | QA-023 | Esc fecha a Pokédex e é consumido, então não abre a pausa junto | test_caderno | sim: estado da sonda `caderno` → `[]` → `pausa` |
| 5622063 | QA-024 | Semente fixa no teste da vitória do Coração Dourado | test_pilha_de_telas | suíte |
| ae7b9d8 | QA-025 | Os testes de spawn de dia e de noite sempre verificam a criatura nascida | test_creature_spawner | suíte |

**Decisão de design no QA-012.** O QA-012 estava marcado "dono". O pedido de corrigir os 14 incluiu esse achado, então a correção escolheu uma regra: substituir o golpe mais fraco, no mesmo lugar. Ela está registrada no ADR-040 (`docs/07-DECISOES.md`), e o dono pode trocá-la.

**Achados novos (P3; corrigidos depois, na seção L).** Todos estão na matriz, seção "Reteste das correções P3":
- **QA-026.** Em 375 px, o painel de batalha (526 px) passa da largura da tela. O problema já existia antes.
- **QA-027.** No criador em retrato, o painel ainda cobre o boneco. A paisagem foi corrigida.
- **QA-028.** Em 844x390, o aviso do cartão trancado cobre a caixa "Bloqueado" por 3 s.
- **QA-029.** As arenas antigas de guardião ainda dizem "insígnia de <guardião>".
- **QA-030.** Em retrato, o joystick cobre o 1º espaço da barra enquanto o dedo está nele.
- **QA-031.** `test_creditos_unicos` e `test_menu_fluxo_completo` falham quando duas checkouts rodam testes ao mesmo tempo, porque a pasta `user://` é compartilhada.

QA-026 a QA-029 e QA-031 foram relatados pelos agentes e não foram repetidos por mim no navegador. QA-030 foi visto por mim (t1_07_retrato_joy).

**Incidente de teste.** Os perfis d1 e d2 do navegador foram perdidos: a página fechou e o perfil se foi junto. Eram perfis de teste; nenhum save real foi tocado.

**Suíte completa (HEAD `ff63da6`, 2.755 s):** 181 arquivos e 1.270 testes, todos passaram. Nenhum ficou sem asserção (risky) nem pendente. Antes das correções eram 1.223. A suíte rodou sozinha, sem outra sessão rodando testes ao mesmo tempo.

**Lint (mesmo comando do CI, sem `addons/`):** gdformat e gdlint não acham nenhum problema no código versionado. Os únicos avisos são de 3 scripts locais em `game/.perfil/`, que estão no `.gitignore` e não entram no CI.

**Status dos 93 cenários depois das correções:**
- 56 APROVADO (incluindo "com ressalva").
- 26 CORRIGIDO: 20 retestados no navegador e 6 só por teste automatizado.
- 0 REPROVADO.
- 1 PARCIAL, 3 NÃO TESTADO, 3 BLOQUEADO, 3 MEDIDO e 1 diagnóstico.

Aprovados, ou corrigidos e retestados no navegador: 76 de 93 (82%). Contando os corrigidos só por teste, 82 de 93 (88%). Os 6 cenários novos do reteste (RT-01 a RT-06) estão REPROVADO, todos P3.

| Item | Valor |
|---|---|
| HEAD antes das correções | `703ce37` |
| Commits de código e teste | fe5a543, 286956e, 5622063, ae7b9d8, e7a9512, d84cc3a, 2e48797, 1c13129, 99e00c3, 2b0b53e, 85cbe0b, 7dd08c3, a61feb0, 254f97b, 87e49a7, 99e6d1b, ff63da6 (17) |
| Diferença `703ce37..ff63da6` | 52 arquivos, +1.523 e −57 linhas |
| HEAD final | o commit de documentos `docs(qa)` logo depois de `ff63da6` |
| Push, merge na main, produção | não |

## L. Correções QA-026 a QA-031 (04/nov/2026)

O dono pediu para corrigir os 6 achados P3 abertos no reteste da seção K. Foram 4 agentes em worktree, com TDD. Os commits foram aplicados na branch por cherry-pick. Um agente voltou ao QA-027 e ao QA-028 para cobrir tamanhos que a primeira correção não pegava: tablet deitado e celulares baixos.

O reteste usou o build de depuração com tudo até `6c1974a` e dois perfis de teste novos:
- **v4:** toque, desde o Novo Jogo, em 375x812 e depois em 375x667, 360x640, 768x1024, 1024x768 e 1280x720.
- **w1:** toque em 844x390 e 1024x768.

O único atalho, marcado ACELERADO, foi na v4: a sonda deu um Charmander Nv.12, 3 Poções de Cura, 2 Poções Maiores e 5 Poké Bolas, gerou criaturas e teleportou o jogador para ter linha de visão até uma delas. A batalha em si foi jogada pelos botões. Nada foi declarado vencido. Nenhum save real foi usado.

| Commit | Achado | O que mudou | Teste | Reteste no navegador |
|---|---|---|---|---|
| 8940685 | QA-026 | Em telas com menos de 600 px de largura, o painel de batalha ocupa a largura menos 8 px de cada lado. Os textos quebram linha, a fonte cai para 16, as 4 ações viram uma grade 2x2 e todo botão tem 44 px ou mais. O desktop fica idêntico. | test_battle_screen_visual | sim: 375x812, painel inteiro (v4_13) |
| f8c0e21, 7ab0b29 | QA-027 | No criador em pé, a imagem da câmera desce, sem mover a câmera, e o boneco inteiro fica no meio do espaço livre acima do painel. Em telas baixas o painel fica compacto: 424 px em vez de 460, com amostras de 36 px. A paisagem e o desktop não mudam. | test_character_creator | sim: 375x812, 375x667 e 360x640 (v4_03, v4_04, v4_05) |
| f759f74, b41d4d3 | QA-028 | Quando o aviso, no lugar normal, encostaria no texto da tranca do cartão tocado (por mais de 1 px), ele passa para uma faixa sob os cartões, à direita do Voltar. Em 1280x720 o lugar é o mesmo do e7a9512. | test_tela_dificuldade | sim: 844x390 e 1024x768 (w1_03, w1_05) |
| 7a05454 | QA-029 | Nova função `ArenaRegistry.nome_da_insignia`. As arenas antigas passam a dizer "Insígnia da Arena de Pedra/Brasa/Gota/Faísca", no log de vitória e na dica da receita. "Insígnia Pedra" não serve porque já é o nome da insígnia do ginásio Pedra. Ids e chaves de save não mudam. | test_arena_registry, test_battle_screen_guardiao, test_craft_motivo | sim, pela dica: "Poção Maior: Precisa da Insígnia da Arena de Gota" (v4_20, v4_21). O log de vitória foi conferido só por teste |
| 41d21bd | QA-030 | Depois de ser mantida inteira na tela (QA-019), a base do joystick sobe para cima da barra se fosse ficar sobre ela. A direção continua medida a partir do dedo. | test_touch_controls (6 tamanhos) | sim: 768x1024, 375x812 e 1024x768 (v4_16, v4_06, v4_17) |
| 92966ac | QA-031 | Cada execução do GUT grava em `user://testes/<pid>/`, configurado pelos ganchos `pre_run_script` e `post_run_script` do `.gutconfig.json`, que o CI também lê. Os caminhos viraram propriedades sobre `PastaUsuario.raiz`, que no jogo é sempre `user://`, então as strings ficam idênticas. | test_pasta_usuario (2 testes) | não se aplica (só testes). Reprodução do agente: `test_creditos_unicos` falhava 6 de 8 vezes rodando ao lado de `test_menu_fluxo_completo`; depois, 0 de 11 |
| 6c1974a | QA-031 (b) | `test_ciclo_completo_novo_jogo_salvar_sair_continuar` salvava o jogador em (70, 35, 70) fixo. Em cerca de 19% das sementes o ponto fica dentro do terreno, e o `desencalhar()` do QA-021 sobe o jogador. Agora o teste salva na primeira posição livre, pela mesma regra do `desencalhar()`, e a asserção exata não mudou. | test_menu_fluxo_completo | 8 de 8 execuções verdes |

**Validados também no navegador, nesta rodada, e antes só por teste:**
- **QA-009:** o log da batalha mostra 3 linhas inteiras e a barra de rolagem (v4_15).
- **QA-015:** o botão Poção lista "Poção de Cura (3)", "Poção Maior (2)" e Voltar (v4_14).

**Decisão para o dono (QA-029).** O nome escolhido foi "Insígnia da Arena de Pedra", porque o próprio guardião se apresenta como "Guardião da Arena de Pedra". Ele é definido num lugar só, em `game/core/arenas/arena_registry.gd`, e pode ser trocado ali.

**Achados novos (P3; corrigidos depois, na seção M).** Estão na matriz, de RT-07 a RT-10:
- **QA-032:** no celular deitado (812x375), o painel de batalha, com 468 px, passa da altura da tela. Isso já acontecia antes.
- **QA-033:** em 568x320, o aviso na faixa quebra em 2 linhas e cobre cerca de 13 px do texto da tranca.
- **QA-034:** no criador em pé, em telas com menos de 640 px de altura, pode não caber o boneco inteiro. Não foi testado.
- **QA-035:** no celular em pé (375x812), a base erguida do joystick cobre parte da faixa de corações e fome enquanto o dedo está nela. É cosmético.

QA-032, QA-033 e QA-034 foram relatados pelos agentes. QA-035 também foi visto por mim (v4_06).

**Suíte completa (HEAD `6c1974a`, 2.114 s):** 182 arquivos e 1.283 testes, todos verdes. Nenhum teste ficou sem asserção nem pendente. A pasta `user://testes/` ficou vazia no fim.

**Lint (comando do CI, sem `addons/` e sem a pasta local `.perfil/`):** gdformat e gdlint passam nos 311 arquivos, sem nenhum problema.

| Item | Valor |
|---|---|
| HEAD antes | `662fe21` |
| Commits | 7a05454, 41d21bd, 8940685, f8c0e21, f759f74, b41d4d3, 7ab0b29, 92966ac, 6c1974a (9) |
| Diferença `662fe21..6c1974a` | 42 arquivos, +746 e −77 linhas |
| HEAD final | o commit de documentos `docs(qa)` logo depois de `6c1974a` |
| Push, merge na main, produção | não |

## M. Correções QA-032 a QA-035 (15/nov/2026)

O dono pediu para corrigir os 4 achados P3 da seção L. Ele também lembrou que o **teste em celular e tablet está suspenso**: dá para montar a estrutura, mas a validação no navegador é só no desktop. Por isso, nesta rodada, as quatro correções foram validadas **só por teste automatizado** (com sonda de retângulos e tamanhos de tela simulados dentro do GUT) e o navegador foi usado **apenas no desktop**. Não abri nenhuma sessão de toque, celular ou tablet.

Três agentes em worktree fizeram as correções com TDD, e os commits foram aplicados na branch por cherry-pick. Um retomou o QA-032, outro o QA-033 e o QA-034, e outro o QA-035.

Antes de pedir o lembrete, eu ainda tinha retestado QA-026 a QA-031 em 375x812, 1024x768 e tamanhos parecidos (seção L). Essas evidências ficam como estão, mas não serão ampliadas.

O build de depuração foi exportado de um worktree limpo do `01dacfc`, porque o checkout principal tem mudanças sem commit de outra sessão (Consolidação 2), que não toquei.

| Commit | Achado | O que mudou | Teste | Navegador |
|---|---|---|---|---|
| 01dacfc | QA-032 | Em tela deitada com menos de 600 px de altura, o painel de batalha ocupa a largura toda e se divide em duas colunas: informações (1/3) e comandos (2/3). A arena encolhe para a faixa acima do painel. Golpes um por linha, as 4 ações numa linha, escolhas de troca e de poção em duas por linha, e botões de 44 px (40 px em 568x320). Depois da batalha, só Fechar (ou os botões de falha de save) aparece. A estrutura virou um `BoxContainer` com `Info` e `Comandos`; empilhado na vertical, dá a ordem antiga. | test_battle_screen_visual: painel e botões dentro da tela em 812x375, 844x390, 667x375 e 568x320, nos 6 estados, mais a rotação no meio da batalha. A sonda de retângulos, antes e depois, é idêntica em 1280x720, 1920x1080, 1024x768, 768x1024 e 375x812 (482 linhas, 0 diferenças) | desktop 1280x720: painel, Poção, Fugir e Fechar (p5_06 a p5_08) |
| 1ddcbcb | QA-033 | Na faixa sob os cartões o aviso usa 4 px de margem nos quatro lados e cabe numa linha em 568x320 (10,4 px abaixo do texto da tranca). Os outros tamanhos ficam iguais. | test_tela_dificuldade: 568x320 e 640x360 entram em `test_aviso_nao_cobre_o_texto_do_cartao_tocado` | desktop: aviso no lugar de sempre (p5_02) |
| 657736c | QA-034 | Segundo passo de compactação do painel do criador em pé, que só entra quando o boneco ainda não cabe: tira o recuo lateral, usa 4 px de recuo interno e 2 px entre linhas (6 amostras por linha a partir de 360 px). O enquadramento passou a centrar cada parte do corpo, em vez de uma caixa única que subia o boneco uns 7 px. As amostras ficam com 36 px. | test_character_creator: 375x600, 360x600 e 320x568 (boneco inteiro, Jogar na tela, amostras de 36 px ou mais); todos os retângulos de painel já testados continuam iguais | desktop: painel à direita e boneco visível (p5_03) |
| 7af4efb | QA-035 | A base do joystick passa a evitar também a faixa de corações e fome e as barras de poder e energia, além da barra de itens. Os retângulos vêm do layout real (`LayoutToque.calcular`), sem valor fixo. A direção continua medida a partir do dedo. | test_touch_controls: 6 tamanhos, 4 posições do dedo, sem sobreposição, inteiro na tela, não anda ao tocar no canto e anda ao arrastar. Antes da correção falhava em 75 de 1.171 asserções | desktop: sem controles de toque, HUD normal (p5_09) |

**Compromisso do QA-035.** No celular em pé a base do joystick fica uns 2,5 raios acima do dedo (168 px em 375x812). Isso foi medido pelo agente, não visto por mim, e a direção continua certa porque é medida pelo dedo.

**Achados novos (P3, abertos, sem reteste por causa da suspensão).** Estão na matriz, linhas RT-11 e RT-12:
- **QA-036:** em 768x1024, o painel de batalha com Guardião ou falha de save mede 795 px e passa dos 768 px. O retângulo do tablet foi mantido idêntico de propósito.
- **QA-037:** limites conhecidos do layout de celular.
  - Telas deitadas com arte abaixo de ~559 px (ex.: 480x320) voltam a quebrar o aviso em duas linhas.
  - Não há passo extra abaixo de 320x568.
  - Em 568x320 a arena fica com 16 a 39 px de altura.

**Suíte completa (HEAD `01dacfc`, worktree limpo, 9.644 s):** 182 arquivos e 1.285 testes, todos verdes, sem teste sem asserção nem pendente. Foi lenta porque outras sessões usavam a máquina ao mesmo tempo. Como cada execução do GUT grava em `user://testes/<pid>/`, elas não se atrapalharam.

**Lint (comando do CI, sem `addons/`):** gdformat e gdlint passam nos 311 arquivos, sem nenhum problema.

| Item | Valor |
|---|---|
| HEAD antes | `f094542` |
| Commits | 7af4efb, 1ddcbcb, 657736c, 01dacfc (4) |
| Diferença `f094542..01dacfc` | 9 arquivos, +308 e −101 linhas |
| HEAD final | o commit de documentos `docs(qa)` logo depois de `01dacfc` |
| Push, merge na main, produção | não |
