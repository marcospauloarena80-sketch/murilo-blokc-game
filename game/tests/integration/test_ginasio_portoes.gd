extends GutTest
## Portões, baú reposto, resgate e Ginásio Pedra (ADR-044): o prédio segura a
## ordem dos desafios mesmo sem depender só do botão Desafiar.

const DialogueScreenScene := preload("res://ui/dialogue_screen/dialogue_screen.tscn")
const NpcScene := preload("res://entities/npcs/npc.tscn")


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.mudar_estado(GameState.State.PLAYING)
	GameState.equipe_cubelins = [CreatureInstance.new("graveler", 20)]


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()


func _bau(bau_id: String) -> Dictionary:
	for bau: Dictionary in PlantaGinasio.config("normal")["baus"]:
		if bau["id"] == bau_id:
			return bau
	return {}


func _tela(arena_id: String) -> DialogueScreen:
	var def := NpcDef.new()
	def.linhas_dialogo = []
	def.abre_arena = arena_id
	var npc := NpcScene.instantiate() as Npc
	add_child_autofree(npc)
	npc.configurar(def)
	var tela := DialogueScreenScene.instantiate() as DialogueScreen
	add_child_autofree(tela)
	tela._abrir(npc)
	return tela


## Mundo de mentira: só guarda blocos num dicionário (sem gerar terreno). A
## área inicial já está pronta; `pendentes` simula o resto do raio ainda gerando.
class MundoFalso:
	extends ChunkManager
	var blocos: Dictionary = {}
	var pendentes: bool = false

	func _ready() -> void:
		add_to_group("chunk_manager")
		area_pronta = true

	func _process(_delta: float) -> void:
		pass

	func chunk_carregado(_pos: Vector3i) -> bool:
		return true

	func tem_chunks_pendentes() -> bool:
		return pendentes

	func get_block(pos: Vector3i) -> int:
		return int(blocos.get(pos, BlockRegistry.AR_ID))

	func trocar_estado_do_bloco(pos: Vector3i, id: int) -> void:
		blocos[pos] = id


func _mundo_com_ginasio(ginasio: GinasioFisico) -> MundoFalso:
	var mundo := MundoFalso.new()
	for tipo: String in PlantaGinasio.FISICOS:
		for bloco: Dictionary in PlantaGinasio.blocos(tipo):
			mundo.blocos[ginasio.celula_no_mundo(tipo, bloco["pos"])] = bloco["id"]
	add_child_autofree(mundo)
	return mundo


func _portao(tipo: String, abre: String) -> Dictionary:
	for portao: Dictionary in PlantaGinasio.portoes(tipo):
		if portao["abre"] == abre:
			return portao
	return {}


func test_portoes_do_normal_abrem_na_ordem() -> void:
	assert_false(GinasioFisico.portao_aberto("normal", "intermediario_theo"))
	GameState.campanha.intermediarios_vencidos.assign(["theo"])
	assert_true(GinasioFisico.portao_aberto("normal", "intermediario_theo"))
	assert_false(GinasioFisico.portao_aberto("normal", "intermediario_marina"))


func test_ginasio_pedra_fechado_ate_o_anterior() -> void:
	var campanha := GameState.campanha
	var pos := campanha.posicao("rock")
	assert_gt(pos, 0, "Normal é sempre o 1º")
	assert_false(GinasioFisico.ginasio_liberado("rock"))
	assert_false(GinasioFisico.portao_aberto("rock", "ginasio"))
	campanha.ginasios_vencidos.append(campanha.sequencia[pos - 1])
	assert_true(GinasioFisico.portao_aberto("rock", "ginasio"))
	assert_false(GinasioFisico.portao_aberto("rock", "intermediario_rock_mineira"))


func test_criativo_abre_todos_os_portoes() -> void:
	GameState.modo = GameState.MODO_CRIATIVO
	assert_true(GinasioFisico.portao_aberto("rock", "intermediario_rock_alpinista"))
	GameState.modo = GameState.MODO_AVENTURA


func test_recepcionista_da_pedra_explica_a_ordem() -> void:
	var cfg: Dictionary = {}
	for npc: Dictionary in PlantaGinasio.config("rock")["npcs"]:
		if npc["id"] == "rock_recepcao":
			cfg = npc
	var linhas := GinasioFisico.falas(cfg, "rock")
	var pos := GameState.campanha.posicao("rock")
	assert_string_contains(linhas[0], "nº %d" % (pos + 1))
	assert_string_contains(linhas[1], TabelaTipos.nome(GameState.campanha.sequencia[pos - 1]))
	assert_false(linhas[1].contains("{"))


func test_sincronizar_abre_o_portao_do_theo_no_mundo() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	var mundo := _mundo_com_ginasio(ginasio)
	var celula := ginasio.celula_no_mundo(
		"normal", _portao("normal", "intermediario_theo")["celulas"][0]
	)
	ginasio._sincronizar_blocos()
	assert_eq(mundo.get_block(celula), PlantaGinasio.id_portao("normal"), "fechado no início")
	GameState.campanha.intermediarios_vencidos.assign(["theo"])
	ginasio._sincronizar_blocos()
	assert_eq(mundo.get_block(celula), BlockRegistry.AR_ID, "aberto depois do Theo")


func test_bau_sumido_sem_abrir_volta_e_aberto_nao_volta() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	var mundo := _mundo_com_ginasio(ginasio)
	var pos := ginasio.posicao_do_bau("normal", _bau("normal_recepcao"))
	mundo.blocos[pos] = BlockRegistry.AR_ID
	ginasio._sincronizar_blocos()
	assert_eq(mundo.get_block(pos), PlantaGinasio.BAU_ID, "prêmio não se perde")
	var chave := GameState.chave_posicao(pos)
	EventBus.chest_requested.emit(chave)
	assert_has(GameState.campanha.recompensas_recebidas, "bau_normal_recepcao")
	mundo.blocos[pos] = BlockRegistry.AR_ID
	ginasio._sincronizar_blocos()
	assert_eq(mundo.get_block(pos), BlockRegistry.AR_ID, "já entregue: não reaparece")
	GameState.baus.erase(chave)


func test_jogador_preso_atras_de_portao_volta_a_entrada() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	_mundo_com_ginasio(ginasio)
	var jogador := Node3D.new()
	jogador.add_to_group("player")
	add_child_autofree(jogador)
	jogador.global_position = PlantaGinasio.no_mundo("normal", [20, 140], 2, ginasio.nivel_piso())
	ginasio._sincronizar_blocos()
	assert_almost_eq(
		jogador.global_position, ginasio.posicao_de_entrada("normal"), Vector3.ONE * 0.01
	)


func test_jogador_na_recepcao_nao_e_movido() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	_mundo_com_ginasio(ginasio)
	var jogador := Node3D.new()
	jogador.add_to_group("player")
	add_child_autofree(jogador)
	var na_recepcao := PlantaGinasio.no_mundo("normal", [59, 60], 2, ginasio.nivel_piso())
	jogador.global_position = na_recepcao
	ginasio._sincronizar_blocos()
	assert_eq(jogador.global_position, na_recepcao)


func test_niveis_dos_treinadores_da_pedra_seguem_o_lider() -> void:
	for dificuldade: String in Campanha.DIFICULDADES:
		GameState.reiniciar_para_novo_jogo(dificuldade)
		var campanha := GameState.campanha
		var minimo_lider: int = Campanha.niveis_equipe(campanha.posicao("rock"), dificuldade).min()
		var mineira := campanha.construir_arena("intermediario_rock_mineira")
		var alpinista := campanha.construir_arena("intermediario_rock_alpinista")
		assert_eq(int(mineira.equipe[0]["nivel"]), minimo_lider - 3, dificuldade)
		assert_eq(int(alpinista.equipe[2]["nivel"]), minimo_lider, dificuldade)
		assert_lt(int(mineira.equipe[1]["nivel"]), int(alpinista.equipe[2]["nivel"]))


func test_mineira_bloqueada_explica_o_ginasio_anterior() -> void:
	var campanha := GameState.campanha
	var anterior := campanha.sequencia[campanha.posicao("rock") - 1]
	var tela := _tela("intermediario_rock_mineira")
	assert_false(tela._botao_desafiar.visible)
	assert_string_contains(tela._label_texto.text, TabelaTipos.nome(anterior))
	campanha.ginasios_vencidos.append(anterior)
	assert_true(_tela("intermediario_rock_mineira")._botao_desafiar.visible)
	assert_false(_tela("intermediario_rock_alpinista")._botao_desafiar.visible)


func test_npcs_da_pedra_no_predio_da_pedra() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	var achados := 0
	for npc: Npc in ginasio.npcs():
		if npc.def.npc_id.begins_with("rock_"):
			achados += 1
			var p := npc.global_position
			assert_eq(PlantaGinasio.tipo_em(floori(p.x), floori(p.z)), "rock", npc.def.nome)
	assert_eq(achados, 7, "6 da planta + o laboratório do Pedra monumental (F-036)")
