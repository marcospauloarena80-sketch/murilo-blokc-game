extends GutTest
## Ginásio Normal físico (ADR-043): NPCs da planta no mundo, falas pelo
## progresso, Desafiar na ordem da campanha e baús com prêmio único.

const DialogueScreenScene := preload("res://ui/dialogue_screen/dialogue_screen.tscn")
const NpcScene := preload("res://entities/npcs/npc.tscn")


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.mudar_estado(GameState.State.PLAYING)
	GameState.equipe_cubelins = [CreatureInstance.new("graveler", 20)]


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()


func _cfg(npc_id: String) -> Dictionary:
	for cfg: Dictionary in PlantaGinasio.config("normal")["npcs"]:
		if cfg["id"] == npc_id:
			return cfg
	return {}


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


func test_cria_os_npcs_da_planta_com_posicao_fixa() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	var npcs := ginasio.npcs()
	var esperado := 0
	for tipo: String in PlantaGinasio.FISICOS:
		## Com o laboratório (F-007), que os monumentais têm (F-036).
		esperado += GinasioFisico.npcs_da_planta(PlantaGinasio.config(tipo), tipo).size()
	assert_eq(npcs.size(), esperado)
	var nomes: Array[String] = []
	for npc: Npc in npcs:
		nomes.append(npc.def.nome)
		assert_true(npc.has_meta("posicao_fixa"))
		assert_true(
			PlantaGinasio.dentro_de_algum(
				floori(npc.global_position.x), floori(npc.global_position.z)
			)
		)
	for nome: String in ["Theo", "Marina", "Rafael", "Helena", "Líder André"]:
		assert_has(nomes, nome)


func test_theo_liberado_marina_bloqueada_no_inicio() -> void:
	assert_true(_tela("intermediario_theo")._botao_desafiar.visible)
	var marina := _tela("intermediario_marina")
	assert_false(marina._botao_desafiar.visible)
	assert_string_contains(marina._label_texto.text, "treinador anterior")


func test_andre_bloqueado_ate_os_quatro() -> void:
	var andre := _tela("ginasio_normal")
	assert_false(andre._botao_desafiar.visible)
	assert_string_contains(andre._label_texto.text, "treinadores")
	GameState.campanha.intermediarios_vencidos.assign(["theo", "marina", "rafael_normal", "helena"])
	assert_true(_tela("ginasio_normal")._botao_desafiar.visible)


func test_falas_mudam_com_o_progresso() -> void:
	var andre := _cfg("normal_andre")
	assert_eq(GinasioFisico.falas(andre)[0], andre["falas_bloqueado"][0])
	GameState.campanha.intermediarios_vencidos.assign(["theo", "marina", "rafael_normal", "helena"])
	assert_eq(GinasioFisico.falas(andre)[0], andre["falas"][0])
	GameState.campanha.ginasios_vencidos.append("normal")
	assert_eq(GinasioFisico.falas(andre)[0], andre["falas_vencido"][0])
	var theo := _cfg("normal_theo")
	GameState.campanha.intermediarios_vencidos.clear()
	assert_eq(GinasioFisico.falas(theo)[0], theo["falas"][0])
	GameState.campanha.intermediarios_vencidos.assign(["theo"])
	assert_eq(GinasioFisico.falas(theo)[0], theo["falas_vencido"][0])


func test_bau_entrega_uma_vez_so() -> void:
	var inventario := InventoryModel.new(24)
	var moedas := GinasioFisico.preencher_bau(
		_bau("normal_jardim_secreto"), inventario, GameState.campanha
	)
	assert_eq(moedas, 150)
	assert_eq(inventario.contar("grande_bola"), 3)
	var de_novo := InventoryModel.new(24)
	assert_eq(
		GinasioFisico.preencher_bau(_bau("normal_jardim_secreto"), de_novo, GameState.campanha), 0
	)
	assert_eq(de_novo.contar("grande_bola"), 0)
	assert_has(GameState.campanha.recompensas_recebidas, "bau_normal_jardim_secreto")


func test_sorteio_fixo_pela_semente() -> void:
	var bau := _bau("normal_plataforma")
	var a := InventoryModel.new(24)
	GinasioFisico.preencher_bau(bau, a, GameState.campanha)
	GameState.campanha.recompensas_recebidas.clear()
	var b := InventoryModel.new(24)
	GinasioFisico.preencher_bau(bau, b, GameState.campanha)
	assert_eq(a.serializar(), b.serializar())
	assert_false(a.get_item_id(0) == "")


func test_criativo_nao_ganha_premio_do_bau() -> void:
	GameState.modo = GameState.MODO_CRIATIVO
	var inventario := InventoryModel.new(24)
	assert_eq(GinasioFisico.preencher_bau(_bau("normal_arena"), inventario, GameState.campanha), 0)
	assert_eq(inventario.get_item_id(0), "")
	assert_does_not_have(GameState.campanha.recompensas_recebidas, "bau_normal_arena")
	GameState.modo = GameState.MODO_AVENTURA


func test_abrir_bau_no_mundo_credita_moedas() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	var chave := GameState.chave_posicao(ginasio.posicao_do_bau("normal", _bau("normal_arena")))
	var antes := GameState.moedas
	EventBus.chest_requested.emit(chave)
	assert_eq(GameState.moedas, antes + 300)
	assert_eq(GameState.obter_bau(chave).contar("pocao_maior"), 2)
	EventBus.chest_requested.emit(chave)
	assert_eq(GameState.moedas, antes + 300, "segunda abertura não paga de novo")
	GameState.baus.erase(chave)
