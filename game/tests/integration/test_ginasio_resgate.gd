extends GutTest
## Resgate do jogador ao carregar um save dentro do ginásio (ADR-055): na
## Aventura vale o ponto de pouso, não só a coluna; o resgate roda assim que a
## área em volta do jogador fica pronta. O mundo de mentira vem dos portões.

const Portoes := preload("res://tests/integration/test_ginasio_portoes.gd")


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.mudar_estado(GameState.State.PLAYING)
	GameState.equipe_cubelins = [CreatureInstance.new("graveler", 20)]


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()


func _mundo_com_ginasio(ginasio: GinasioFisico) -> Portoes.MundoFalso:
	var mundo := Portoes.MundoFalso.new()
	for tipo: String in PlantaGinasio.FISICOS:
		for bloco: Dictionary in PlantaGinasio.blocos(tipo):
			mundo.blocos[ginasio.celula_no_mundo(tipo, bloco["pos"])] = bloco["id"]
	add_child_autofree(mundo)
	return mundo


## Jogador como no jogo: o nó fica 0,95 acima dos pés.
func _jogador_em(ginasio: GinasioFisico, rel: Array, altura: int) -> Node3D:
	_mundo_com_ginasio(ginasio)
	var jogador := Node3D.new()
	jogador.add_to_group("player")
	add_child_autofree(jogador)
	var pes := PlantaGinasio.no_mundo("normal", rel, altura, ginasio.nivel_piso())
	jogador.global_position = pes + Vector3(0, 0.95, 0)
	return jogador


func _vencer_os_quatro() -> void:
	GameState.campanha.intermediarios_vencidos.assign(["theo", "marina", "rafael_normal", "helena"])


## Validação do ADR-054, P1: save antigo parado onde hoje é o fuste oco da torre
## monumental oeste (mundo 34,5; 98,5). A coluna tem o topo da torre por cima,
## mas o ponto de pouso (o oco) não tem saída: volta para a entrada.
func test_jogador_dentro_da_torre_monumental_volta_a_entrada() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	var jogador := _jogador_em(ginasio, [29, 13], 2)
	ginasio._sincronizar_blocos()
	assert_almost_eq(
		jogador.global_position, ginasio.posicao_de_entrada("normal"), Vector3.ONE * 0.01
	)


## O mesmo save, como no navegador, com o resto do raio de visão ainda gerando.
## O resgate vale assim que a área em volta do jogador fica pronta; antes,
## esperava a fila inteira (88 s no build Web, jogador preso e andando no oco).
func test_torre_resgata_com_a_area_pronta_sem_esperar_o_mundo_todo() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	var jogador := _jogador_em(ginasio, [29, 13], 2)
	var mundo := get_tree().get_first_node_in_group("chunk_manager") as Portoes.MundoFalso
	mundo.pendentes = true
	mundo.area_pronta = false
	mundo._fila_ordenada = true
	ginasio._sincronizar_blocos()
	assert_ne(
		jogador.global_position, ginasio.posicao_de_entrada("normal"), "área ainda carregando"
	)
	mundo.area_pronta = true
	ginasio._sincronizar_blocos()
	assert_almost_eq(
		jogador.global_position, ginasio.posicao_de_entrada("normal"), Vector3.ONE * 0.01
	)
	assert_false(mundo._fila_ordenada, "o resto do mundo passa a carregar a partir da entrada")


## Save do build anterior parado na antiga reserva, onde hoje é a arena, sem a
## Helena vencida: a arena fica atrás do portão dela, volta para a entrada.
func test_jogador_na_arena_sem_a_helena_volta_a_entrada() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	GameState.campanha.intermediarios_vencidos.assign(["theo", "marina", "rafael_normal"])
	var jogador := _jogador_em(ginasio, [91, 165], 2)
	ginasio._sincronizar_blocos()
	assert_almost_eq(
		jogador.global_position, ginasio.posicao_de_entrada("normal"), Vector3.ONE * 0.01
	)


func test_jogador_no_campo_da_arena_liberada_nao_e_movido() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	_vencer_os_quatro()
	var jogador := _jogador_em(ginasio, [91, 165], 2)
	var antes := jogador.global_position
	ginasio._sincronizar_blocos()
	assert_eq(jogador.global_position, antes)


func test_jogador_no_alto_da_arquibancada_nao_e_movido() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	_vencer_os_quatro()
	var jogador := _jogador_em(ginasio, [67, 160], 12)
	var antes := jogador.global_position
	ginasio._sincronizar_blocos()
	assert_eq(jogador.global_position, antes)


## Save antigo com o jogador onde hoje é o maciço cheio da arquibancada: o
## ponto de pouso é o degrau por cima (o Player.desencalhar() sobe até ele), que
## é alcançável, então o resgate não leva para a entrada.
func test_jogador_dentro_do_degrau_nao_vai_para_a_entrada() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	_vencer_os_quatro()
	var jogador := _jogador_em(ginasio, [70, 160], 2)
	var antes := jogador.global_position
	ginasio._sincronizar_blocos()
	assert_eq(jogador.global_position, antes)
	var degrau := PlantaGinasio.ponto_de_pouso("normal", [], Vector2i(70, 160), 2)
	assert_eq(degrau, 2 + 2 + 5, "pouso no degrau da fileira 5")


## No alto de uma lanterna grande pendurada sobre o campo (a coluna tem o piso
## do campo alcançável embaixo): só a regra da coluna deixaria o jogador lá em
## cima; o ponto de pouso não é alcançável, volta para a entrada.
func test_jogador_no_alto_da_lanterna_grande_volta_a_entrada() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	_vencer_os_quatro()
	var jogador := _jogador_em(ginasio, [83, 159], 2 + 21)
	ginasio._sincronizar_blocos()
	assert_almost_eq(
		jogador.global_position, ginasio.posicao_de_entrada("normal"), Vector3.ONE * 0.01
	)


func test_criativo_no_alto_da_lanterna_nao_e_movido() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	var modo_antes := GameState.modo
	GameState.modo = GameState.MODO_CRIATIVO
	var jogador := _jogador_em(ginasio, [83, 159], 2 + 21)
	var antes := jogador.global_position
	ginasio._sincronizar_blocos()
	GameState.modo = modo_antes
	assert_eq(jogador.global_position, antes, "no Criativo vale a coluna (ele voa)")
