# Relatório final da auditoria QA (Murilo Blocks Game)

Datas: 03 e 04/nov/2026. Godot 4.7.1, export Web de depuração (Compatibility/WebGL2), servido em `localhost:8792`. Navegador: Chromium do Playwright no Mac, com perfis isolados. Nenhum save real do jogador foi usado. Nada foi publicado.

Documentos desta pasta:
- `01_mapa_estrutural.md`: sistemas, ginásios e dados.
- `02_matriz_cobertura.md`: 93 cenários com as 13 colunas pedidas.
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

**Cobertura real:**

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
| QA-001 | P3 | Aviso de tranca cortado em 1280x720 | aberto |
| QA-004 | P3 | Criador sem destaque da cor; boneco atrás do painel | aberto |
| QA-006 | P3 | Receita cinza sem dizer o motivo | aberto |
| QA-007 | P3 | Ferramenta na mochila não vai pra barra; aviso "picareta melhor" confunde | aberto |
| QA-008 | P3 | Câmera atravessa o terreno em buraco estreito | aberto |
| QA-009 | P3 | Log da batalha corta a última linha | aberto |
| QA-012 | P3 | Golpe novo substitui o mais antigo sem perguntar; botões mudam de ordem (decisão de design documentada) | dono |
| QA-013 | P3 | Derrota no ginásio manda pro Refúgio do vilarejo, longe | aberto |
| QA-014 | P3 | Nome da insígnia inconsistente | aberto |
| QA-015 | P3 | Poção Maior não pode ser usada em batalha | aberto |
| QA-018 | P3 | Toque: arrasto de câmera quebrou blocos com o jogo lento | aberto (risco) |
| QA-019 | P3 | Tablet: botões pequenos; joystick cortado em 1024x768 | aberto |
| QA-020 | P3 | Criador: NPCs flutuando antes do mundo gerar | aberto |
| QA-023 | P3 | Pokédex não fecha com Esc | aberto |
| OBS-IP | — | Logo "COBBLEMON", Pikachu, Charizard e Mewtwo nos cartões e nomes de Pokémon: risco de marca em jogo publicado | dono |
| OBS-CRI | P3 | HUD do Criativo mostra "fale com a Professora Lina" | aberto |
| QA-024 | P3 | Teste do Coração Dourado (`test_pilha_de_telas`) falha de vez em quando na suíte completa e passa sozinho | aberto (tarefa separada) |
| QA-025 | P3 | `test_spawn_de_noite/dia_so_gera_especies_*` só verificam algo se o sorteio criar uma criatura; na suíte final um deles não verificou nada | aberto (tarefa separada) |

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
   - 14 achados P3 abertos e a observação OBS-CRI (seção F).
   - Dois testes aleatórios (QA-024 e QA-025) a tornar determinísticos, sem afrouxar as asserções.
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
