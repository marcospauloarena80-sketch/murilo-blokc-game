# Matriz de cobertura da auditoria QA (03 e 04/nov/2026)

Build: export de depuração Web local (`scratchpad/build-qa`), servido em `localhost:8792`. Navegador: Chromium do Playwright (perfis isolados por sessão: d1 = jornada desktop 1280x720 desde o Novo Jogo; d2 = rota do Ginásio Normal 1920x1080; v375…v1024 = toque emulado). Nenhum save real do jogador foi usado.

**Status:** APROVADO, REPROVADO (falhou e segue aberto), CORRIGIDO (falhou, foi corrigido e retestado), PARCIAL, BLOQUEADO (ambiente), NÃO TESTADO, NÃO IMPLEMENTADO.
**Acelerado:** cenário que usou gancho da sonda (equipe dada, teleporte). Nunca foi usado para declarar vitória, prêmio ou conclusão.
**Responsável:** "auditoria" = corrigido nesta auditoria; "dono" = decisão de produto; "backlog" = registrado sem correção.
**Regressão:** teste automatizado que protege o comportamento (arquivo GUT) ou "manual".

Evidências em `docs/qa/auditoria_completa/evidencias/`.

## Menu, primeiro acesso e criador

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| MN-01 | Menu | Tela inicial desktop | perfil limpo, 1280x720 | abrir URL | menu sem erro de console | 2,6 s até sumir o status; console limpo | APROVADO | m01_menu_desktop | — | — | — | manual |
| MN-02 | Menu | Continuar sem save | perfil limpo | clicar Continuar | desabilitado | cinza, clique sem efeito | APROVADO | m02 | — | — | — | test_menu_fluxo_completo |
| MN-03 | Menu | Criativo sem campanha | perfil limpo | clicar Modo Criativo | explica e oferece começar | diálogo + Começar/Voltar | APROVADO | m03 | — | — | — | manual |
| MN-04 | Menu | Opções | — | abrir, mexer sensibilidade/música/efeitos, Voltar | ajustes e volta | ok | APROVADO | m04 | — | — | — | manual |
| MN-05 | Menu | Engrenagem e Esc | — | engrenagem; Esc | abre e fecha Opções | ok | APROVADO | m05, m05b | — | — | — | manual |
| MN-06 | Menu | Ajuda "?" | — | abrir | texto de ajuda | ok; cita "18 ginásios" (16 sem prédio) | APROVADO | m06 | — | — | — | manual |
| MN-07 | Dificuldade | Cartões | Novo Jogo | abrir tela | Fácil livre; Médio/Difícil trancados | cadeado em Médio/Difícil | APROVADO | m07 | — | — | — | test_tela_dificuldade, test_desbloqueio_dificuldade |
| MN-08 | Dificuldade | Aviso de tranca | — | clicar Médio | aviso legível | aviso cortado na borda de baixo em 1280x720; reteste: aviso cresce para cima e fica inteiro em 1280x720 | CORRIGIDO | m08, m09 → p3_02, p3_03 | P3 | auditoria | QA-001 (e7a9512) | test_tela_dificuldade |
| MN-09 | Menu | 1920x1080 | perfil d2 | menu, dificuldade, criador | layout ok | ok | APROVADO | g00-g02 | — | — | — | manual |
| NJ-01 | Criador | 4 paletas e Jogar | Novo Jogo→Fácil | escolher cores, Jogar | cores aplicadas | aplicadas; sem destaque da escolha; boneco atrás do painel; reteste: anel branco na cor escolhida; painel à direita do boneco em paisagem | CORRIGIDO | m10-m12 → p3_05, p3_06_cor_azul, t1_03 | P3 | auditoria | QA-004 (d84cc3a) | test_character_creator |
| NJ-02 | Spawn | Início | Jogar | observar HUD | pátio, objetivo Lina, 0 moedas | ok | APROVADO | m12 | — | — | — | test_menu_fluxo_completo |
| NJ-03 | Criador | Mundo atrás do painel | Novo Jogo | observar | cenário coerente | NPCs flutuando antes do mundo gerar; em paisagem o painel cobre o boneco; reteste: NPCs e placas só aparecem com o chunk pronto; boneco visível em 1024x768 deitado | CORRIGIDO | t_v1024_criador → p3_04_criador_cedo, p3_05, t1_03 | P3 | auditoria | QA-020 (2e48797) | test_npcs_esperam_o_chao, test_character_creator |

## Missões (13 no total: 01 a 08, Tico, r1 a r4)

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| MQ-01 | Missão 1 | Achar a Lina | d1 recém-criado | entrar na casa (porta E, pular soleira) | diálogo | ok; soleira exige pulo | APROVADO c/ ressalva | m14-m17 | — | — | — | manual |
| MQ-02 | Missão 1 | Recusar e aceitar | — | Recusar; falar de novo; Aceitar | sem missão; reoferta; HUD 0/5 | ok | APROVADO | m19-m21 | — | — | — | test_dialogue_screen_oferta |
| MQ-03 | Missão 1 | 5 troncos | missão 1 | quebrar árvores (Q) | conclui, +20 | ok | APROVADO | m22 | — | — | — | test_quest_tracker |
| MQ-04 | Missão 2 | Tábua | missão 2 | craftar | conclui, +20 | ok | APROVADO | m31 | — | — | — | test_quest_tracker |
| MQ-05 | Missão 3 | Picareta | missão 3 | bancada→picareta | conclui, +30, +2 Poké Bolas | ok; receita cinza sem dizer o motivo; reteste: receita cinza mostra o motivo acima do Fechar | CORRIGIDO | m32-m35 → p3_07, p3_08_motivo | P3 | auditoria | QA-006 (fe5a543) | test_craft_motivo, test_inventory_screen_motivo |
| MQ-06 | Missão 4 | 5 pedras | missão 4 | minerar | conclui, +30, Charmander nv4 | ok | APROVADO | m38, m41 | — | — | — | test_quest_tracker |
| MQ-07 | Missão 6 | Achar Budew | dia, floresta | 15 min reais procurando | Budew aparece | nenhum em ~1.000 s de jogo; limite cheio de outras espécies | CORRIGIDO | budew_espera.json | P1 | auditoria | QA-017 (24ad005) | test_creature_spawner_alvo_missao |
| MQ-07b | Missão 6 | Reteste | build com 24ad005 | esperar de dia na floresta; batalhar; Poké Bola | Budew nasce; captura conclui | Budew em 36 s; capturado na 1ª bola; +50 e +2 Poções | APROVADO | c01-c04 | — | — | — | idem |
| MQ-08 | Missão 5 | Achar Geodude | noite | 5 min de noite | Geodude aparece | nenhum (mesma raridade) | CORRIGIDO | geodude_espera.json | P2 | auditoria | QA-017b (0872b97) | test_creature_spawner_alvo_missao |
| MQ-08b | Missão 5 | Reteste | build com 0872b97 e 8b11d66 | esperar a noite; batalhar | Geodude nasce; vitória conclui | 1ª noite: Geodude Nv12 nasceu 95 s após anoitecer com o limite cheio. 2ª noite (build 8b11d66): Geodude Nv8; troquei pro Budew, 2 Absorb (super efetivo, 16 + 9); vitória; missão concluída, 150→200 moedas, próxima "Coleta Diária" | APROVADO | geodude2.json, q5_01-q5_05 | — | — | — | idem |
| MQ-09 | Missões 07, 08, r1-r4 | Jogar | — | — | — | — | NÃO TESTADO no navegador (cobertas por test_quest_tracker e test_quest_content) | — | — | — | — | GUT |

## Exploração, blocos, sobrevivência

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| BL-01 | Blocos | Pedra sem picareta | picareta na mochila, não na barra | Q na pedra | aviso | "Precisa de picareta melhor" (confunde quem já tem uma); reteste: "Selecione a picareta na barra" / "Coloque a picareta na barra"; picareta craftada já entra na barra | CORRIGIDO | m36 → p3_10, p3_11, p3_12 | P3 | auditoria | QA-007 (286956e, 99e00c3) | test_ferramentas_tier, test_ferramentas_quebrar, test_craft_duas_mochilas |
| BL-02 | Blocos | Picareta na barra | — | quebrar pedra | coleta, durabilidade cai | ok (26) | APROVADO | m37 | — | — | — | test_ferramentas_quebrar |
| BL-03 | Blocos | Colocar cama | cama na barra | C na grama | coloca, sai da barra | ok | APROVADO | m41 | — | — | — | test_player_hotbar_tools |
| EX-01 | Exploração | Cavar e sair do buraco | — | cavar 2 blocos | sair cavando degrau | ok; câmera atravessa o terreno; reteste: buraco 1x1 de 3 de fundo, câmera girada em 4 direções e para cima: só faces das paredes e o céu, sem atravessar | CORRIGIDO | m38, m39 → p3_21..p3_25 | P3 | auditoria | QA-008 (87e49a7) | test_player_camera_buraco |
| EX-02 | Movimento | Degrau de 1 bloco | — | andar contra degrau | exige pulo | exige pulo (não é defeito) | APROVADO | x.png | — | — | — | — |
| DN-01 | Dia/noite | Dormir | noite, cama | E na cama | amanhece | ok | APROVADO | m42, m43 | — | — | — | test_player_cama |
| DN-02 | Dormir | Dica na cama | noite | mirar na cama | "E dormir" | dizia "Q quebrar" | CORRIGIDO | m46, m47a, m47 | P3 | auditoria | QA-003 (71100a0) | test_hud_alvo |
| FO-01 | Fome | Fome zerada | — | esperar fome 0; comer maçã | vida cai até 1; comida recupera | ok | APROVADO | m44, m45 | — | — | — | test_player_survival |
| RS-01 | Morte | Morrer com respawn na cama | d1, noite, vida 1-2 (fome 0) | morrer jogando | reaparece em pé na cama e anda | reapareceu com metade do corpo dentro da cama (pos fixa 80,44/34,0/73,56, velocidade 0); W, Espaço e a rota sem efeito; amanheceu e seguiu preso; recarregar + Continuar carregou preso (autosave gravou) | CORRIGIDO | r01, r02, r03 | P0 | auditoria | QA-021 (418c33e) | test_respawn_na_cama (3 testes com física real) |
| RS-01d | Morte | Diagnóstico da causa (ACELERADO: teleporte 1,2 bloco acima da cama) | d1 preso | teleporte | — | caiu, parou em 34,95 (em pé) e voltou a andar: respawn em cama + 1,0 põe o centro da cápsula no topo do bloco | causa confirmada | — | — | — | — | — |
| RS-01b | Morte | Reteste no navegador | d1, build 8b11d66, vida 1 | queda durante a caminhada | reaparece na cama (80,33,73) e anda | mochila esvaziou, vida voltou cheia; o jogador saiu da cama e andou até (76,31,74) pela rota seguinte | APROVADO | rs_02_apos_morte | — | — | — | idem |
| RS-02 | Morte | Itens da mochila no local | d1, mochila com 7 itens | morrer | mochila cai no local; volta e recupera | mochila continuou cheia (o item nascia sobre o corpo e voltava no quadro seguinte) | CORRIGIDO | r02 | P2 | auditoria | QA-022 (8b11d66) | test_death_and_bed |
| RS-02b | Morte | Reteste no navegador | d2, build 8b11d66 | morte por queda (ver nota da d2 no relatório); voltar ao local (ACELERADO: teleporte de 1 bloco) | mochila vazia no respawn; itens no local; recupera | respawn no ponto inicial com mochila vazia; no telhado do local da queda recuperou 8 Poké Bolas, Poção Maior, Grande Bola e Poção | APROVADO | rs_d2_telhado | — | — | — | idem |

## Inventário e mochila

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| IV-01 | Mochila | Desktop 1280x720 e 1920x1080 | — | I | painel inteiro visível | passava da tela, Fechar e receitas invisíveis | CORRIGIDO | m23-m25 → m30 | P1 | auditoria | QA-005 (4a32035) | test_inventory_screen_toque |
| TQ-06 | Mochila | Toque 375x812 | — | botão Mochila | 4 colunas, rola, Fechar | ok | APROVADO | t_v375_mochila | — | — | — | idem |

## Pokémon, batalha e captura

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| BT-01 | Batalha | Abrir batalha selvagem | Charmander nv4 | E na criatura | arena, golpes, menus | ok | APROVADO | b01 | — | — | — | test_battle_screen |
| BT-02 | Batalha | Eficácia e PP | Ember vs Heracross | 3 turnos | super efetivo, PP cai | ok | APROVADO | b02_turno1-3 | — | — | — | test_battle_service |
| BT-03 | Derrota | Perder selvagem | — | perder | cura, Refúgio, moedas mantidas | ok | APROVADO | b05, b06 | — | — | — | test_battle_screen |
| BT-04 | Golpes | Aprender golpe no meio da batalha | Lucario nv24 | subir de nível | escolher golpe | substitui o mais antigo sem perguntar; botões mudam de ordem; reteste só automatizado: golpe novo entra no lugar do mais fraco (sem status; empate = mais antigo), log "X esqueceu A e aprendeu B!"; nível não alcançado no navegador | CORRIGIDO (teste) | g36 → — | P3 | auditoria | QA-012 (85cbe0b, ADR-040) | test_creature_instance, test_creature_xp_evolucao |
| BT-05 | Log | Mensagens de batalha | — | atacar | log legível | ~3 linhas, última cortada; reteste só automatizado: log com 3 linhas inteiras, rola e guarda 30; sem batalha no perfil p3; reteste 04/nov no navegador (p4, 375x812): 3 linhas inteiras e barra de rolagem | CORRIGIDO | b03, b05 → — → p4/v4_15_log | P3 | auditoria | QA-009 (2b0b53e) | test_battle_screen_visual |
| BT-06 | Item | Poção Maior em batalha | tem Poção Maior | botão Poção | usar | botão só usa Poção de Cura; reteste só automatizado: Poção abre lista das curas da mochila com os pontos de cada uma; sem poção no perfil p3; reteste 04/nov no navegador (p4): Poção abre "Poção de Cura (3)", "Poção Maior (2)" e Voltar | CORRIGIDO | g43 → — → p4/v4_14_pocao | P3 | auditoria | QA-015 (254f97b) | test_battle_screen_pocao, test_battle_screen |
| CP-01 | Captura | Bola falha | HP 6/29 | Poké Bola | bola gasta; pode escapar | escapou; 5→4 | APROVADO | b03-b05 | — | — | — | test_capture_service |
| CP-02 | Captura | Bola pega | Budew | Poké Bola | entra na equipe | Budew nv7 na equipe | APROVADO | c03, c04 | — | — | — | idem |
| PK-01 | Pokédex | Tela J | d2, 1920x1080 | J; filtro; busca; ficha; Fechar; J | lista vistas/capturadas | "20 vistos, 3 capturados, 0 evoluídos de 214"; filtro por tipo, busca, grade com ???, ficha, Fechar e J fecham; Esc não fecha; grade usa metade da largura; reteste: J abre, Esc fecha e é consumido (não abre a pausa); Esc seguinte abre a pausa | CORRIGIDO | k01 → estado da sonda p3 (telas caderno → [] → pausa) | P3 | auditoria | QA-023 (1c13129) | test_caderno |
| MP-01 | Minimapa | Ampliar | d2 | M | amplia no canto | ampliou (planta do ginásio visível); não abre sobre a Pokédex | APROVADO | k02 | — | — | — | manual |
| PK-02 | Evolução | Evoluir jogando | — | — | — | NÃO TESTADO no navegador (precisa de dezenas de vitórias; coberto por test_evolucao e test_creature_instance) | NÃO TESTADO | — | — | — | — | GUT |

## Ginásios (o mais importante)

Ginásio Normal com prédio, recepção, 4 intermediários, percurso e líder. Ginásio Pedra (Romeu) também tem prédio e NPCs (recepção, enfermeira, vendedor, mineira, alpinista, líder). Os outros 16 são desafiados pela tela G, sem prédio.

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| GN-01 | Recepção | Lia | d2 no hall (ACELERADO: teleporte) | falar | ordem e regras | 4 falas; última página vazia; teclado não fechava | CORRIGIDO | g05-g07 | P3 | auditoria | QA-010 (d45908b) | test_dialogue_screen_teclado |
| GN-02 | Theo | Batalha e prêmio | equipe dada (ACELERADO) | Desafiar, vencer | +100, +3 bolas, portão abre | ok | APROVADO | g08-g13 | — | — | — | test_ginasio_fisico |
| GN-03 | Percurso 1 | Saltos | portão do Theo aberto | 12 saltos reais | chegar à ilha | sem quedas; Theo no tapete bloqueia a passagem | APROVADO | g14, g15 | — | — | — | manual |
| GN-04 | Marina | Batalha e prêmio | Theo vencido | vencer | +200, +2 Poções, portão | ok | APROVADO | g16-g18 | — | — | — | test_ginasio_fisico |
| GN-05 | Queda | Água | — | cair da ilha | sem dano | ok | APROVADO | — | — | — | — | manual |
| GN-06 | Percurso 2 | Saltos | — | 14 saltos reais | plataforma do Rafael | sem quedas | APROVADO | g19 | — | — | — | manual |
| GN-07 | André trancado | Desafio antes da hora | 3 vencidos (ACELERADO: teleporte) | falar | sem Desafiar, diz quem falta | listava os 4 | CORRIGIDO | g24, g25 | P3 | auditoria | QA-011 (1dda90d, e89392f) | test_campanha, test_ginasio_fisico |
| GN-08 | Rafael | Batalha e prêmio | — | vencer | +300, Poção Maior, portão | ok | APROVADO | g20-g22 | — | — | — | test_ginasio_fisico |
| GN-09 | Helena | Batalha e prêmio | — | vencer | +400, portão | ok | APROVADO | g23, g26, g27 | — | — | — | test_ginasio_fisico |
| GN-10 | André | Líder Fácil | 4 vencidos | 6 Pokémon | insígnia, +500, Amuleto | ok; total 1.500 moedas | APROVADO | g28-g34 | — | — | — | test_campanha |
| GN-11 | Revanche | André de novo | líder vencido | revanche no mesmo dia | sem 2ª insígnia; 10% só no dia seguinte | ok; 10% no dia seguinte não testado | PARCIAL | g35, g37 | — | — | — | test_campanha |
| GN-12 | Tela G | 18 ginásios | — | G | estados e Info | ok; 8 líderes sem nome | APROVADO (placeholders) | g38, g39 | — | dono | — | test_ginasios_screen |
| GN-13 | Ginásio Inseto | Batalha pela tela G | Normal vencido | 6 Pokémon | troca forçada, status, poção | ok | APROVADO | g40-g43 | — | — | — | test_campanha |
| GN-14 | Derrota no ginásio | Perder | — | perder | volta ao Centro mais próximo | volta ao Refúgio do vilarejo, longe; reteste só automatizado: derrota dentro do prédio dos ginásios Normal e Pedra volta para a enfermeira | CORRIGIDO (teste) | g44, g45 → — | P3 | auditoria | QA-013 (7dd08c3) | test_battle_screen_derrota, test_planta_ginasio |
| GN-15 | Save | Portões após recarregar | 4 vencidos | salvar, recarregar | portões abertos | ok | APROVADO | d2_antes/depois.json | — | — | — | test_ginasio_portoes |
| GN-16 | Nome da insígnia | Texto | — | vencer André | mesmo nome em todo lugar | log "insígnia do André" × diálogo "Insígnia Normal"; reteste só automatizado: log e diálogo dizem "Insígnia Normal"; arenas antigas de guardião ainda dizem "insígnia de <guardião>" | CORRIGIDO (teste) | g33, g35 → — | P3 | auditoria | QA-014 (a61feb0) | test_campanha, test_battle_screen_guardiao |
| GN-17 | Médio/Difícil | Ginásio em outras dificuldades | — | — | — | trancados no menu (precisam do Fácil concluído); não jogados | BLOQUEADO (regra do jogo) | m08 | — | — | — | test_campanha |
| GN-18 | Ginásio Pedra | Prédio e Romeu | — | — | — | NPCs existem no mundo; não jogado | NÃO TESTADO | — | — | — | — | sem teste dedicado |

## Economia

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| LJ-01 | Loja | Comprar | 1.500 moedas | Loja do Comerciante | preço, tranca por insígnia, confirmação | ok; 1500→1440→1340 | APROVADO | g46-g49 | — | — | — | test_loja |
| LJ-02 | Troca | Texto da troca | Comerciante | falar | nomes dos itens | "5 pedra por 1 ferrite" (ids) | CORRIGIDO | g46 | P3 | auditoria | QA-016 (9515a13) | test_dialogue_screen_troca |

## Save e interrupções

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| SV-01 | Save | Recarregar página | d1 | Salvar, F5, Continuar | tudo igual, blocos editados mantidos | ok | APROVADO | m26-m29 | — | — | — | test_save_manager, test_save_serializacao |
| SV-02 | Save | Progresso de ginásio | d2 | idem | campanha idêntica | ok | APROVADO | d2_antes/depois.json | — | — | — | test_save_serializacao |
| SV-03 | Save | Trocar de build | d1 | salvar, novo export, Continuar | idêntico | ok; carregou em 5,3 s | APROVADO | p1, p3, d1_antes_build2.json | — | — | — | test_save_v_freeze |

## Diálogo e teclado

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| DL-01 | Diálogo | Enter/Espaço/Esc | NPC | teclado | avança, aceita, fecha | só clique | CORRIGIDO | m18 | P3 | auditoria | QA-002 (d45908b) | test_dialogue_screen_teclado |
| DL-02 | Diálogo | Reteste no navegador | d2, build 8b11d66, Lia e Comerciante | E; Enter ×4; Esc | Enter avança; última página com texto; Esc fecha; troca com nomes | Enter avança; última página repete a fala com "Fechar"; Enter e Esc fecham; "Troco Pedra ×5 por Ferrite ×1." com Trocar cinza sem pedras | APROVADO | v_lia_ultima, v_lia_fim2, v_comerciante_3_c | — | — | — | idem, test_dialogue_screen_troca |

## Toque e viewports (Chromium com toque emulado, dpr 2; não é aparelho real)

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| TQ-01 | 375x812 | Menu ao jogo por toque | perfil limpo | Novo Jogo→Fácil→Jogar | chega ao jogo | 6,6 s | APROVADO | t_v375_* | — | — | — | manual |
| TQ-02 | Joystick | Andar | — | arrastar 50 px por 1,2 s | anda | 3,3 blocos | APROVADO | — | — | — | — | test_touch_controls |
| TQ-03 | Câmera | Arrastar | — | 60 px | gira | yaw -0,36 | APROVADO | — | — | — | — | test_gesto_mundo |
| TQ-04 | Multitoque | Joystick + câmera | — | os dois | anda e gira | ok | APROVADO | — | — | — | — | manual |
| TQ-05 | Pular | Botão | — | tocar | pula | ok | APROVADO | — | — | — | — | manual |
| TQ-07 | 390x844, 412x839, 430x932 | Retrato | — | até o jogo | ok | ok | APROVADO | t_mont_retrato | — | — | — | manual |
| TQ-08 | 844x390, 863x360, 932x430 | Paisagem | — | até o jogo + controles | ok | ok | APROVADO | t_mont844, t_mont_paisagem | — | — | — | manual |
| TQ-09 | 768x1024, 1024x768 | Tablet | — | até o jogo; tranca Médio | ok | botões pequenos; joystick cortado em 1024x768; reteste 1024x768 e 768x1024: botões ~92 px (12% do lado menor); joystick tocado no canto fica inteiro e anda; em retrato o círculo cobre o 1º espaço da barra enquanto arrasta | CORRIGIDO | t_mont768, t_mont_paisagem → t1_04_hud, t1_05_joy_canto, t1_0x_retrato | P3 | auditoria | QA-019 (ff63da6) | test_layout_toque, test_touch_controls |
| TQ-10 | Arrasto de câmera | Quebra sem querer | jogo a 20 fps | arrastos | não quebra | quebrou porta, terra, tábua em 2 sessões; não repetiu com amostragem de 10 ms; reteste só automatizado: segurar medido pelo tempo do quadro anterior (independe do fps); 20 fps não reproduzível de forma controlada no navegador | CORRIGIDO (teste) | t_v375_mochila, t_v844_mochila → — | P3 | auditoria | QA-018 (99e6d1b) | test_touch_gestos |
| TQ-11 | Aparelho real | iPhone/Android | — | — | — | sem aparelho no ambiente | BLOQUEADO (ambiente) | — | — | — | — | — |

## Modos

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| MD-01 | Criativo | Abrir sem campanha | perfil limpo | Modo Criativo | explica | ok (MN-03) | APROVADO | m03 | — | — | — | manual |
| MD-02 | Criativo | Jogar, voar, save separado | sessão c1 isolada, 1280x720 | Começar; F; Espaço; C; Q; Salvar; Sair; Continuar | voo, colocar sem gastar, quebrar na hora, save separado | mochila com 18 blocos ×64; F voa e Espaço sobe 4,2 blocos/s; F desliga e cai sem dano; C coloca e a barra fica em 64; Q quebra na hora; Continuar da Aventura segue cinza e o Criativo oferece continuar ou novo; edição mantida | APROVADO c/ ressalva | cr1, cr3, cr4, cr6, cr8, cr9 | P3 | backlog | objetivo "fale com a Professora Lina" aparece no HUD do Criativo | test_modo_criativo |

## Suíte automatizada

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| AU-01 | GUT | Suíte completa | HEAD 8b11d66 | rodar todos os testes | todos verdes | 1.222 de 1.223 passaram; test_pilha_de_telas (Coração Dourado) falhou uma vez e passou 6 de 6 isolado; test_pilha_de_telas com semente fixa | CORRIGIDO | suite_final_auditoria.log → suite_p3.log | P3 | auditoria | QA-024 (5622063) | test_pilha_de_telas |
| AU-02 | GUT | Asserção condicional | idem | — | todo teste verifica algo | test_spawn_de_noite_so_gera_especies_da_noite não verificou nada (o sorteio não criou criatura); teste de spawn sempre verifica a criatura nascida | CORRIGIDO | idem → suite_p3.log | P3 | auditoria | QA-025 (ae7b9d8) | test_creature_spawner |
| AU-03 | Lint | gdformat e gdlint | idem | rodar | limpo | 301 arquivos ok; nenhum problema | APROVADO | — | — | — | — | CI lint |

## Reteste das correções P3 (04/nov/2026, build com ff63da6, perfis p3 desktop 1280x720 e t1 toque 1024x768/768x1024)

Teste em celular e tablet suspenso por decisão do dono (15/nov/2026): a partir daqui só se monta a estrutura (código e testes automatizados) e se valida o desktop no navegador. As linhas RT-07 a RT-10 foram corrigidas assim.

Achados novos durante as correções e o reteste. Os marcados "agente" vieram dos agentes que fizeram as correções (medição em teste ou captura deles) e não foram repetidos por mim no navegador.

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| RT-01 | Batalha | Painel em 375 px | toque 375x812 | abrir batalha | painel cabe na largura | painel de 526 px passa da tela (já existia antes das correções); reteste 04/nov (p4, 375x812, ACELERADO: Charmander e poções dados pela sonda, batalha real com Flabébé): painel 359 px com margem, ações 2x2, botões ≥ 44 px | CORRIGIDO | agente (QA-009) → p4/v4_13_batalha_375 | P3 | auditoria | QA-026 (8940685) | test_battle_screen_visual |
| RT-02 | Criador | Retrato | toque 375x812 | Novo Jogo→Fácil | boneco visível | painel ainda cobre o boneco em retrato (paisagem corrigida); reteste: boneco acima do painel em 375x812, 375x667 e 360x640 (painel compacto nos baixos) | CORRIGIDO | agente (QA-004) → p4/v4_03_criador_812, v4_04_criador_667, v4_05_criador_640 | P3 | auditoria | QA-027 (f8c0e21, 7ab0b29) | test_character_creator |
| RT-03 | Dificuldade | Aviso em celular deitado | toque 844x390 | tocar Médio | aviso não cobre o cartão | aviso cobre a caixa "Bloqueado" por 3 s; reteste: aviso vai para a faixa sob os cartões, à direita do Voltar, em 844x390 e 1024x768; não cobre o texto da tranca | CORRIGIDO | agente (QA-001) → p4/w1_03_aviso_844, w1_05_aviso_1024 | P3 | auditoria | QA-028 (f759f74, b41d4d3) | test_tela_dificuldade |
| RT-04 | Insígnia | Arenas antigas de guardião | — | vencer guardião antigo | nome único | ainda "insígnia de <guardião>" (só os ginásios usam "Insígnia <Tipo>"); reteste: dica da receita "Precisa da Insígnia da Arena de Gota/Faísca"; log de vitória só por teste | CORRIGIDO | agente (QA-014) → p4/v4_20_motivo_pocao_maior, v4_21_motivo_grande_bola | P3 | auditoria | QA-029 (7a05454) | test_arena_registry, test_battle_screen_guardiao, test_craft_motivo |
| RT-05 | Toque | Joystick em retrato | t1 768x1024 | tocar no canto e arrastar | joystick não cobre a barra | o círculo cobre o 1º espaço da barra enquanto o dedo está no joystick; reteste: base do joystick fica acima da barra em 768x1024 e 375x812 e ao lado dela em 1024x768 | CORRIGIDO | t1_07_retrato_joy → p4/v4_06_joy_canto, v4_16_tablet_joy, v4_17_tablet_deitado_joy | P3 | auditoria | QA-030 (41d21bd) | test_touch_controls |
| RT-06 | GUT | Sessões em paralelo | duas sessões rodando a suíte | rodar | verdes | test_creditos_unicos e test_menu_fluxo_completo falham quando outra checkout roda testes ao mesmo tempo (pasta user:// compartilhada); cada execução do GUT grava em user://testes/<pid>/; reprodução do agente: test_creditos_unicos falhava 6 de 8 ao lado de test_menu_fluxo_completo, depois 0 de 11; o ciclo salvar/continuar também falhava em ~19% das sementes (posição salva dentro do terreno) e agora salva numa posição livre (8 de 8) | CORRIGIDO | agente → suite_p4.log | P3 | auditoria | QA-031 (92966ac, 6c1974a) | test_pasta_usuario, test_menu_fluxo_completo |
| RT-07 | Batalha | Celular deitado | 812x375 | abrir batalha | painel cabe na altura | painel de 468 px passa da altura de 375 px (já existia; a largura conta como tela larga); correção só por teste automatizado (build 01dacfc): em tela deitada com menos de 600 px de altura o painel ocupa a largura toda, em duas colunas (info e comandos), e cabe em 812x375, 844x390, 667x375 e 568x320 nos 6 estados; sonda de retângulos igual à do código anterior em 1280x720, 1920x1080, 1024x768, 768x1024 e 375x812. Teste no navegador em celular/tablet suspenso pelo dono (15/nov); desktop 1280x720 conferido no navegador (batalha, Poção, Fugir, Fechar) | CORRIGIDO (teste) | agente (QA-026) → p5/p5_06_batalha_desktop, p5_07_pocao_desktop, p5_08_fechar_desktop | P3 | auditoria | QA-032 (01dacfc) | test_battle_screen_visual |
| RT-08 | Dificuldade | Celular deitado bem pequeno | 568x320 | tocar Médio | aviso não cobre o cartão | na faixa, o aviso quebra em 2 linhas e cobre ~13 px do texto da tranca; correção só por teste automatizado: na faixa o aviso usa 4 px de margem e cabe numa linha em 568x320 (10,4 px abaixo do texto da tranca); 640x360 e 667x375 inalterados; 1280x720 igual ao e7a9512 (conferido no navegador desktop) | CORRIGIDO (teste) | agente (QA-028) → p5/p5_01_dificuldade_desktop, p5_02_aviso_desktop | P3 | auditoria | QA-033 (1ddcbcb) | test_tela_dificuldade |
| RT-09 | Criador | Retrato com menos de 640 px de altura | < 360x640 | Novo Jogo→Fácil | boneco visível | o painel compacto pode não deixar espaço para o boneco inteiro; correção só por teste automatizado: segundo passo de compactação do painel; boneco inteiro e Jogar na tela em 375x600, 360x600 e 320x568 com amostras de 36 px; todos os retângulos já testados ficam iguais; criador desktop conferido no navegador (painel à direita, boneco visível) | CORRIGIDO (teste) | agente (QA-027) → p5/p5_03_criador_desktop | P3 | auditoria | QA-034 (657736c) | test_character_creator |
| RT-10 | Toque | Joystick no celular em pé | 375x812 | tocar no canto e arrastar | joystick não cobre o HUD | a base erguida acima da barra cobre parte da faixa de corações e fome enquanto o dedo está nela; correção só por teste automatizado: a base do joystick evita barra, corações/fome e barras de poder/energia nos 6 tamanhos do teste; direção segue medida pelo dedo; no desktop não há controles de toque (HUD conferido no navegador) | CORRIGIDO (teste) | p4/v4_06_joy_canto → p5/p5_09_hud_desktop | P3 | auditoria | QA-035 (7af4efb) | test_touch_controls |
| RT-11 | Batalha | Tablet em pé, Guardião e falha de save | 768x1024 | abrir batalha com Guardião ou falha de save | painel cabe na largura | painel de 795 px passa dos 768 px (relato do agente do QA-032; o retângulo do tablet foi mantido idêntico de propósito) | NÃO TESTADO (suspenso) | agente (QA-032) | P3 | backlog | QA-036 | — |
| RT-12 | Layouts pequenos | Limites conhecidos do layout de celular | < 559 px de arte, < 320x568, 568x320 | dificuldade, criador, batalha | tudo cabe | aviso volta a quebrar em 2 linhas em telas deitadas com arte abaixo de ~559 px (ex.: 480x320); sem passo extra abaixo de 320x568; em 568x320 a arena fica com 16 a 39 px de altura | NÃO TESTADO (suspenso) | agentes (QA-032, 033, 034) | P3 | backlog | QA-037 | — |

## Desempenho (Chromium do Playwright no Mac com GPU; emulação, não aparelho real)

| ID | Sistema | Cenário | Pré-condições | Ações | Esperado | Real | Status | Evidência | Sev. | Resp. | Correção | Regressão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| PF-01 | Desempenho | Vilarejo 1280x720 | d1; d2 pausada; sem suíte | muriloMedir 240 quadros | registrar | fps 38-39; médio 26,6-27,0 ms; p95 30,6-32,6 ms; pior 34-127 ms; 733 chamadas de desenho; 310 MB | MEDIDO | qa_notas PF-01 | — | — | — | — |
| PF-02 | Desempenho | Ginásio Normal 1920x1080 | d2; d1 pausada; sem suíte | idem | registrar | fps 37-39; médio 25,9-26,7 ms; p95 30,0-30,3 ms; pior 46-133 ms; ~698 chamadas; 437,5 MB | MEDIDO | qa_notas PF-02 | — | — | — | — |
| PF-03 | Desempenho | Toque 375x812 com a suíte rodando junto | v375 | jogar | — | ~20 fps (CPU dividida; não representa o jogo sozinho) | MEDIDO (contaminado) | — | — | — | — | — |
| PF-04 | Desempenho | Aparelho real | — | — | — | sem aparelho | BLOQUEADO (ambiente) | — | — | — | — | — |
