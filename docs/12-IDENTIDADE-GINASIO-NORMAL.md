# 12 — Identidade arquitetônica do Ginásio Normal

Padrão oficial do interior do Ginásio Normal (Missão G1, ADR-052). A referência é a imagem "Detalhes Arquitetônicos do Ginásio Normal", enviada pelo dono em 03/nov/2026. Este documento vale para as salas que já existem e para qualquer sala nova deste ginásio. A fachada e o exterior seguem o ADR-046 e não mudam por causa dele.

O código fica em `game/core/campanha/padrao_normal.gd` (`PadraoNormal`). Ele é chamado por `GinasioMonumental` ao gerar cada ambiente. Nenhuma sala monta teto, coluna, pendente ou fonte à mão: usa as funções deste padrão.

## 1. Paleta de materiais

| Papel | Bloco | id | Uso |
|---|---|---|---|
| Parede e piso base | Pedra Clara | 32 | fustes de coluna, piso, bancadas e o miolo da fonte |
| Rodapé e base | Pedra Escura | 33 | primeira fiada das colunas e dos rodapés |
| Alvenaria | Tijolo de Pedra | 31 | paredes estruturais, torres |
| Madeira estrutural | Tábua | 23 | vigas do teto e moldura do caixotão |
| Madeira nobre | Madeira Escura | 38 | cruzamentos de vigas, pés de banco, floreiras, balcões |
| Acento | Bloco Vermelho | 34 | capitéis, assentos, tapete; é a cor da marca |
| Contraste | Bloco Branco / Preto | 35 / 36 | emblema; nunca em superfície grande |
| Vidro | Vidro | 24 | claraboias e a cobertura da arena |
| Telhado | Telha Vermelha | 45 | só no exterior |

O interior é claro e quente: pedra clara domina, madeira marca a estrutura e o vermelho aparece em pontos (capitel, assento, tapete). Preto só no emblema.

## 2. Iluminação

- **Orçamento.** No máximo 11 Tochas (id 9) no prédio inteiro. Cada Tocha vira um `OmniLight3D`, e um teste trava esse limite. A luz principal das salas vem de blocos que brilham sem custo de luz dinâmica.
- **Lanterna (37).** Luz pendurada e de apoio. À noite ela acende a grade de luz do `ChunkManager` (raio 4), como a Tocha.
- **Faixa Luminosa (46).** Brilho 0,9, sem custo. Usada em frisos de teto, em frisos de coluna e como luz embutida no piso.
- **Medalhão Luminoso (50).** Brilho 0,6. Só nas colunas que ladeiam o caminho principal (ver 7).
- **Temperatura.** Tudo é quente (âmbar e laranja). Não usar luz fria nem branca pura.
- **Dia e noite.** Toda sala tem pelo menos 3 fontes próprias (Lanterna, Tocha ou Faixa) entre o piso e o teto, e um teste confere isso. Assim nenhum ambiente fica escuro à noite.

## 3. Tetos

- **Caixotão de vigas** (`teto_de_vigas`). Fica uma fiada abaixo do forro (`Y_TETO - 1` = 9), com vigas a cada 4 blocos (`PASSO_VIGA`). A moldura do perímetro é de Tábua, com Faixa no meio de cada vão; as vigas internas são de Tábua e os cruzamentos são de Madeira Escura. Toda sala interna usa esse teto (há teste).
- **Claraboias.** Ficam no telhado, na lista `claraboias` do ambiente `telhado` no JSON. Hoje existem sobre o jardim, a recepção, a galeria e o Centro, e as vigas passam por baixo delas. A arena já tinha cobertura de vidro com vigas e foi mantida.
- **Pendentes** (`pendente`). Corrente (48) descendo do teto e uma Lanterna na ponta. O pendente grande (`grande = true`) é uma cruz de 5 Lanternas mais uma abaixo, e fica só no eixo de entrada da recepção. Toda Corrente segura outra Corrente ou uma luz logo abaixo (há teste).
- **Lustres.** O `_lustre` das Tochas existentes passou a usar Corrente em vez de cerca.

## 4. Colunas e paredes

- **Coluna** (`coluna`). Pedra Escura na base (y 1), fuste de Pedra Clara, friso de Faixa na penúltima fiada e capitel Vermelho no topo, encostando na viga. A Lanterna em y 6 e o Medalhão em y 4 são opcionais.
- **Paredes.** Pedra Clara com rodapé de Pedra Escura. Prateleiras e armários existentes ganham friso alternado (Faixa e Madeira na loja; Faixa e Pedra Clara no vestiário). O friso alterna para não virar uma tira contínua de luz.
- Colunas nunca ficam no vão de uma porta nem na linha de circulação. Ficam alinhadas às bordas do tapete ou encostadas na parede.

## 5. Elementos decorativos

- **Banco** (`banco`). Assentos de Bloco Vermelho com pés de Madeira Escura e uma Lanterna em cada ponta. Pode correr no eixo x ou z.
- **Fonte** (`fonte`), 3×3. Base de Pedra Clara. Água nas bordas, Lanternas nos cantos e, no centro, uma coluna de Pedra Clara com Cascata (43) e flores no topo.
- **Vasos e floreiras.** Vaso só nos cantos; floreira (Madeira Escura com Flores Vermelhas em cima) corre ao longo das paredes.
- Decoração nunca ocupa a fileira de células na frente de uma passagem, de um balcão ou de um NPC.

## 6. Vegetação

- **Trepadeira** (47). Bloco em cruz, não sólido e sem colisão, que desce do teto encostado na parede (`trepadeira`, 2 blocos por padrão). Não substitui bloco sólido.
- **Flores Vermelhas** (44) nas floreiras e no topo da fonte.
- Toda sala tem vegetação. A recepção tem pelo menos 6 trepadeiras e 6 floreiras (há teste).
- Vegetação densa fica no jardim interno. Nas outras salas ela fica nas bordas.

## 7. Estandartes e símbolos

- O **emblema** (círculo branco e vermelho com aro preto) aparece em três lugares: deitado no tapete da recepção (raio 3), no piso da arena e nos estandartes que já existiam.
- O **Medalhão Luminoso** fica só nas 4 colunas que ladeiam o tapete da recepção. Há teste que exige exatamente 4.
- Os **estandartes** da galeria são curtos (2 blocos), a cada 12 blocos e fora do meio da sala.
- Regra de uso: o símbolo marca o caminho principal e o destino (arena). Não é papel de parede. No máximo um destaque de emblema por sala.

## 8. Sinalização

- As placas ficam no JSON do ginásio, na lista `sinalizacao`: `texto`, `x`, `z` (faixa de células), `y` relativo ao piso e `face` (`+x`, `-x`, `+z`, `-z`).
- `GinasioMonumental.gerar` coloca os blocos de Placa (49). `GinasioFisico._criar_sinal` põe um `Label3D` na face indicada (fonte 32, `pixel_size` 0,01, contorno 8, cor creme). Com o ginásio espelhado, a face z se inverte.
- As placas ficam sobre as passagens, em y 5, acima da cabeça. A célula na frente do texto fica livre (há teste).
- Texto curto, em maiúsculas, com o nome do destino: LOJA, CENTRO POKÉMON, JARDIM · ARENA, GALERIA, PERCURSO, VESTIÁRIO, ARENA. Sem setas: a fonte padrão não tem esses glifos e eles virariam caixinhas.

## 9. Pisos

- O piso base é de Pedra Clara. O tapete Vermelho marca o eixo da recepção, com o emblema deitado perto da entrada.
- **Luz embutida** (`luz_no_piso`): Faixa no próprio nível do piso (y 0), em linha, a cada 2 a 4 blocos. Na recepção fica em meio ± 4, ladeando o tapete sem tocar o emblema. No jardim fica no eixo da fonte. Na galeria corre ao longo das paredes. Na arena fica nas colunas x0 + 4 e x1 − 4, fora do aro do emblema.
- Piso continua sólido e caminhável: a Faixa é um cubo sólido.

## 10. Regras de integração

1. Toda célula alcançável do prédio tem teto acima (teste `test_planta_ginasio`).
2. Todo ponto de circulação continua alcançável por BFS a partir da porta, com piso sólido e 2 células livres acima.
3. NPCs ficam em espaço livre e os atendentes continuam visíveis por cima do balcão (teste de raio).
4. Decoração não muda dimensão, função ou ligação de sala.
5. No máximo 11 Tochas. O resto da luz vem de Lanterna, Faixa ou Medalhão.
6. Blocos 47 a 50 não dropam item (`drop_id = ""`) e só existem na construção.
7. Nada de decoração sólida na frente de uma placa, de uma porta ou de um balcão.
8. Uma mudança no padrão vale para todas as salas: mudar a função em `PadraoNormal`, não copiar código para a sala.

## 11. Exemplos por sala (planta da G1, substituída)

Dimensões em blocos (largura × profundidade), relativas à planta antiga de 81 × 43. A planta atual está na seção 13.

| Sala | Tamanho | Aplicação |
|---|---|---|
| Recepção (`salao`) | 27 × 9 | Tapete com emblema raio 3. Luz no piso em meio ± 4. Teto de vigas. Colunas com capitel vermelho, 4 delas com Medalhão. Pendente grande na entrada e 2 pequenos. Lustres de Tocha mantidos. 2 bancos. Floreiras nos dois lados da porta. Vasos nos cantos do fundo. 6 trepadeiras. |
| Loja | 7 × 5 | Teto de vigas. Prateleiras com friso alternado Faixa/Madeira. Estandarte mantido. Placa LOJA. |
| Centro Pokémon | 7 × 9 | Teto de vigas. Lanterna sobre Madeira no canto. 3 trepadeiras. Placa CENTRO POKÉMON. |
| Jardim interno | 7 × 12 | Fonte 3×3 no lugar da sebe. Luz no piso no eixo. Banco ao longo de z. 4 trepadeiras. Teto de vigas. |
| Galeria (eixo z) | 7 × 7 | Teto de vigas. Vasos. 2 trepadeiras. Placa GALERIA. |
| Galeria (eixo x) | 43 × 4 | Lustres a cada 8. Luz no piso nas duas paredes. Estandartes curtos a cada 12. Lanternas e trepadeiras alternadas. |
| Percurso | 7 × 11 | Teto de vigas. 3 trepadeiras. Placa PERCURSO. |
| Vestiário | 7 × 4 | Teto de vigas. Armários com friso Faixa/Pedra Clara. Placa VESTIÁRIO. |
| Arena | 27 × 15 | Cobertura de vidro com vigas mantida. Luz no piso nas laterais. Trepadeiras nas paredes longas a cada 4. Placa ARENA. |

## 12. Regras para salas futuras

Valem para qualquer sala nova deste ginásio (a ampliação do Hall e da Recepção foi feita no ADR-053).

- **Dimensões.** Em sala nova, largura e profundidade devem ser, de preferência, múltiplos de 4 mais 1 (por exemplo 9, 13, 17, 21, 25 ou 29). Assim as vigas fecham nas duas paredes sem vão estreito na última. As salas atuais mantêm suas medidas, e nelas o último vão é só mais curto. O pé-direito é fixo: forro em y 10 e vigas em y 9. Sala de circulação (corredor) tem no mínimo 4 de largura útil, e sala de estar tem no mínimo 7.
- **Hall e Recepção ampliados.** O eixo central continua com tapete, emblema perto da porta e luz no piso dos dois lados. Colunas em pares a cada 4 blocos, com Medalhão só no par que ladeia o tapete. Um pendente grande por eixo de entrada. Bancos e floreiras nas laterais, fora do eixo. Balcões e atendentes continuam visíveis da porta.
- **Jardins.** Uma fonte por jardim, luz no piso no eixo dela, banco virado para a fonte e trepadeiras nas paredes. Teto de vigas com claraboia quando a sala tiver 9 de largura ou mais.
- **Corredores e galerias.** Luz no piso ao longo das paredes, estandartes curtos a cada 12, lustre ou pendente a cada 8 e placa em cada saída.
- **Percurso e desafios.** A geometria do desafio manda; a identidade fica nas bordas (teto, trepadeira, placa). Nunca pôr decoração no caminho do desafio.
- **Arena.** Cobertura de vidro com vigas, emblema no piso, luz no piso fora do aro, trepadeiras nas paredes longas e nada no campo de batalha.
- **Vestiários, Centro e Loja.** Teto de vigas, friso alternado sobre o mobiliário, pelo menos 3 luzes próprias, vegetação nos cantos e placa na entrada.
- **Toda sala nova** entra em `SALAS` de `tests/unit/test_ginasio_normal_identidade.gd` e passa pelos testes de planta (alcance, teto, NPC, Tochas ≤ 11).

## 13. Expansão monumental (ADR-053)

A planta passou a 119 × 182, com as salas montadas por `game/core/campanha/salas_normal.gd` (`SalasNormal`) e o padrão das seções 1 a 10 aplicado em todas. As referências são as 5 imagens do dono de 03/nov/2026: Loja, Sala de Desafios, Hall até a Recepção, Vestiário e Centro Pokémon.

| Sala | Interno | Pé-direito | Elementos da referência |
|---|---|---|---|
| Hall | 49 × 40 | 20 | Tapete vermelho com faixas, 10 colunas grandes com Medalhão, estandartes, sacadas laterais, sofás, pedestais de luz, arbustos, trepadeiras, claraboia longa e lustres de corrente |
| Recepção | 43 × 34 | 16 | Emblema grande no piso, balcão da Lia com tela, emblema e estandartes na parede do fundo, colunas grandes, lustre grande, arbustos e trepadeiras |
| Loja | 34 × 34 | 13 | Balcão com toldo listrado e placa LOJA DO GINÁSIO, estantes de Pokébolas, cabides, vitrines com cristal e âmbar, emblema no piso |
| Centro Pokémon | 34 × 34 | 13 | Balcão da Dora com Cruz e tela, 8 Máquinas de Cura, 4 Máquinas de Venda, sofás, emblema no piso |
| Corredor | 113 × 9 | 12 | Tapete, jardim central, bancos, lustre, placas das saídas |
| Percurso | 64 × 50 | 18 | Plataformas vermelhas e brancas sobre piscinas, correntes, guarda-corpo de vidro, sacadas, tapete de Setas na largada |
| Vestiário | 48 × 30 | 13 | Armários com emblema, bancos, pias com espelho, toalhas, tapete com emblema até a porta do Portal |
| Portal | 29 × 24 | 18 | Moldura de 19 × 17 com grade fechada, emblema no topo, pedestais de luz, reserva da arena atrás |

Regras novas:
- **Casca.** Toda sala usa `SalasNormal.casca`: piso Pedra Clara, parede com rodapé, janelas e friso, telhado em anéis com beiral só onde o vizinho não cobre, e teto de vigas.
- **Passagens.** Portas com batente de Madeira Escura. O arco do Hall para a Recepção tem batentes de Pedra Clara, Faixa e capitéis vermelhos.
- **Mobiliário.** Blocos 51 a 60, sem item, só na construção. Ficam fora da linha de circulação e da frente dos balcões.
- **Desafio.** Pulo de no máximo 2 blocos de vão ou subida de 1. Queda de mais de 3 sempre na água. Guarda-corpo de vidro com 2 de altura.
- **Luz.** O limite de 11 Tochas continua valendo. Pedestais e lustres usam Lanterna, e os frisos usam Faixa.

## 14. Identidade visual monumental (ADR-054)

Esta seção vale por cima da 13 onde as duas falam do mesmo elemento. A tabela da 13 fica como registro da expansão. O exterior passa a seguir as referências "Pôr do Sol", "Vista Lateral" e "Vista Superior". O código fica em `game/core/campanha/arquitetura_normal.gd` (exterior) e `game/core/campanha/interiores_normal.gd` (interiores).

**Silhueta.** O corpo central (ático com a Pokébola emoldurada) é o ponto mais forte da fachada. As duas torres monumentais com cúpula ficam mais altas que ele, e as torres de canto, mais baixas, têm pirâmide escalonada. Nenhuma construção nova passa da altura das torres monumentais.

**Telhados.** Usar telha em escada e em laje (61 a 65) para escalonar: em beirais onde o vizinho é mais baixo, em pirâmides de torre e em cúpulas. Telha cheia só no miolo de pirâmides e cúpulas.

**Cornijas e guarda-corpos.** Usar Pedra Clara em laje (66) para cornijas e frisos e Balaústre (67) para terraços e sacadas, com Pedra Clara a cada 4 blocos e nas pontas.

**Água.** Cascata sempre com espelho d'água embaixo, borda de Pedra Clara e lanternas nos pilares. Nada de partícula: a água e a cascata são blocos.

**Neblina.** Dentro da pegada do ginásio ela recua (`Neblina`). Qualquer construção nova tem que funcionar vista de 90 a 260 blocos.

**Um elemento marcante por sala.** Os elementos são estes:

| Sala | Elemento |
|---|---|
| Hall | Pokébola suspensa por correntes |
| Recepção | Núcleo Pokébola em volta da Lia: frente com 1 bloco de altura, para mirar a Lia por cima |
| Loja | Balcão-vitrine com prateleiras e cabeceiras com Medalhão, diferente do da Recepção |
| Centro Pokémon | Estação de cura atrás da Dora e cruz no piso |
| Vestiário | Parede de troféus |
| Portal | Pórtico em camadas |

Corredores e galerias ficam como na seção 13.

**Regra de interação.** Elemento novo perto de um NPC não pode ficar entre o NPC e o ponto onde o jogador para. Com alcance de 5,5, o balcão fica a no máximo 3,5 do NPC e com no máximo 1 bloco de altura na frente.

**Balsas.** Plataforma móvel só como caminho opcional, sem atalho: as plataformas perto da balsa ficam pelo menos 2 acima do tampo. O ciclo deve ser lento o bastante para que um pulo em qualquer ponto pouse de novo na balsa (teste em `test_plataforma_movel.gd`).

## 15. Arena monumental (ADR-055)

A arena do André segue a referência enviada pelo dono na missão ARENA-01: arena Pokémon em voxel, vista de uma ponta do campo para a parede principal. O interior fica em `game/core/campanha/arena_normal.gd` (`ArenaNormal`). A casca (paredes, janelas, forro e telhado) é a das salas (`SalasNormal.casca`).

**Planta.** Ambiente `arena_monumental` em x 66–116 e z 152–179 da planta, logo depois do Portal. São 49 × 26 de interior e 28 de pé-direito. Tudo é simétrico no eixo x 91, o meio do vão do Portal. O jogador entra pelo vão olhando para o André, que fica do lado oposto.

**Paleta da arena.**

| Uso | Bloco |
|---|---|
| Campo | Pedra Clara com juntas de Tijolo de Pedra a cada 4 |
| Linhas, contorno e anel da Pokébola do piso | Preto |
| Metade do líder da Pokébola, faixas e tapetes | Vermelho |
| Assentos | Vermelho e Branco alternados |
| Guarda-corpo do pódio, sacadas e claraboia | Vidro |
| Treliças, sacadas, molduras e caixilhos | Madeira escura |
| Luz | Lanterna, Friso aceso, Telão e Telão claro |

**Luz.** Na arena não entra Tocha, porque cada Tocha vira uma OmniLight3D e o orçamento da Web é de 11 no ginásio inteiro. O brilho vem de Lanterna, Friso aceso e dos dois blocos de telão (69 e 70). Para dar mais calor, use mais friso, não luz dinâmica.

**Elemento marcante.** A Pokébola monumental de raio 9 com aro aceso na parede do fundo, acima do túnel do líder. Nada na arena pode ficar na frente dela para quem entra pelo Portal.

**Telões.** Painel azul aceso com a Pokébola em traço claro e moldura de madeira. O texto do placar (`PlacarArena`, Label3D) ocupa as três linhas de baixo e mostra só dados reais do jogo. Não escrever nos telões nada que o jogo não faça.

**Circulação e quedas.** Do campo se chega ao alto das arquibancadas pelas escadarias dos corredores (z 153–154, 159, 165–166, 172 e 177–178). Fora dos corredores o pódio tem vidro. De qualquer ponto alcançável a pé a queda é de no máximo 3 blocos. Sacadas, telões e o túnel do líder são cenário e ficam fora do alcance (teste em `test_arena_normal.gd`).

**Saves.** Qualquer mudança futura dentro da arena precisa manter o resgate por ponto de pouso (`PlantaGinasio.ponto_de_pouso`). Quem estiver dentro de um maciço novo volta para a entrada, e quem estiver num lugar alcançável fica onde está.
