extends GutTest
## Consolidação 08/nov: marcadores de missão (MissoesMapa) e PokéRadar
## (PokeRadar) no minimapa, e o toque que mostra a ficha (Minimapa/CamadaMapa).

const NpcScene := preload("res://entities/npcs/npc.tscn")
const CreatureScene := preload("res://entities/creatures/creature.tscn")
const ENTRADAS := {"normal": Vector3(60, 46, 90), "rock": Vector3(64, 46, 20)}


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.BOOT)


func _npc(id: String, pos: Vector3) -> Npc:
	var npc := NpcScene.instantiate() as Npc
	npc.name = "Npc_" + id
	add_child_autofree(npc)
	npc.configurar(NpcRegistry.get_npc(id))
	npc.global_position = pos
	return npc


func _selvagem(id: String, pos: Vector3) -> Creature:
	var criatura := CreatureScene.instantiate() as Creature
	criatura.configurar(CreatureRegistry.get_creature(id))
	add_child_autofree(criatura)
	criatura.set_physics_process(false)
	criatura.global_position = pos
	return criatura


func _achar(lista: Array[Dictionary], id: String) -> Dictionary:
	for m: Dictionary in lista:
		if m["id"] == id:
			return m
	return {}


func test_estados_e_so_um_principal() -> void:
	var lina := _npc("lina", Vector3(70, 46, 70))
	var tico := _npc("treinador_tico", Vector3(90, 46, 80))
	var lista := MissoesMapa.coletar([lina, tico], ENTRADAS)
	var m_lina := _achar(lista, lina.name)
	assert_eq(m_lina["estado"], MissoesMapa.DISPONIVEL, "Lina tem missão (o mesmo '!')")
	assert_eq(m_lina["x"], 70.0, "posição do NPC")
	assert_true(_achar(lista, tico.name).is_empty(), "missão do Tico ainda trancada")
	assert_eq(_achar(lista, "ginasio_normal")["estado"], MissoesMapa.DISPONIVEL)
	assert_true(_achar(lista, "ginasio_rock").is_empty(), "ginásio trancado não aparece")
	var principal := MissoesMapa.principal(lista)
	assert_eq(lista[principal]["id"], "ginasio_normal", "ginásio da vez vence missão a oferecer")
	## Aceitou a missão: vira ativa e passa a ser a principal.
	GameState.iniciar_quest("quest_01_boas_vindas")
	GameState.progresso_quest_atual = 2
	lista = MissoesMapa.coletar([lina, tico], ENTRADAS)
	m_lina = _achar(lista, lina.name)
	assert_eq(m_lina["estado"], MissoesMapa.ATIVA)
	assert_string_contains(m_lina["detalhe"], "(2/5)", "atualiza ao cumprir etapa")
	assert_eq(lista[MissoesMapa.principal(lista)]["id"], lina.name)
	var ativas := 0
	for m: Dictionary in lista:
		ativas += 1 if m["prioridade"] == MissoesMapa.PRIORIDADE_ATIVA else 0
	assert_eq(ativas, 1)


func test_missao_de_treinador_aponta_o_treinador_e_concluidas_sao_discretas() -> void:
	var lina := _npc("lina", Vector3(70, 46, 70))
	var tico := _npc("treinador_tico", Vector3(90, 46, 80))
	GameState.quests_concluidas = ["quest_01_boas_vindas", "quest_r1_coleta_diaria"]
	var lista := MissoesMapa.coletar([lina, tico], ENTRADAS)
	assert_eq(_achar(lista, lina.name)["estado"], MissoesMapa.CONCLUIDA)
	assert_eq(_achar(lista, tico.name)["estado"], MissoesMapa.DISPONIVEL, "liberou")
	GameState.iniciar_quest("quest_07_primeiro_treinador")
	lista = MissoesMapa.coletar([lina, tico], ENTRADAS)
	var ativa := _achar(lista, tico.name)
	assert_eq(ativa["estado"], MissoesMapa.ATIVA)
	assert_eq(ativa["x"], 90.0, "no treinador a vencer")
	GameState.campanha.ginasios_vencidos.append("normal")
	GameState.insignias_conquistadas.append("ginasio_normal")
	lista = MissoesMapa.coletar([lina, tico], ENTRADAS)
	assert_eq(_achar(lista, "ginasio_normal")["estado"], MissoesMapa.CONCLUIDA)
	assert_eq(_achar(lista, "ginasio_normal")["prioridade"], MissoesMapa.PRIORIDADE_CONCLUIDA)
	assert_eq(_achar(lista, "ginasio_rock")["estado"], MissoesMapa.DISPONIVEL, "próximo abre")


func test_radar_mostra_so_selvagens_perto_e_da_zona_aberta() -> void:
	var origem := Vector3(64, 46, 60)
	var perto := _selvagem("rattata", Vector3(74, 46, 60))
	var raro := _selvagem("dratini", Vector3(64, 46, 70))
	_selvagem("rattata", Vector3(64 + PokeRadar.RAIO_BLOCOS + 2.0, 46, 60))
	_selvagem("rattata", Vector3(50, 46, float(Zonas.z_divisa()) - 3.0))
	var lista := PokeRadar.detectar(origem, get_tree().get_nodes_in_group("creature"))
	assert_eq(lista.size(), 2, "fora do raio e atrás do muro fechado não aparecem")
	var achados := {}
	for a: Dictionary in lista:
		achados[a["especie_id"]] = a
	assert_false(achados["rattata"]["raro"])
	assert_true(achados["dratini"]["raro"])
	assert_eq(achados["rattata"]["direcao"], "leste")
	assert_eq(achados["dratini"]["direcao"], "sul")
	assert_false(achados["rattata"]["conhecido"])
	assert_string_contains(PokeRadar.texto_ficha(achados["rattata"]), "?")
	assert_false(PokeRadar.texto_ficha(achados["rattata"]).contains("Rattata"), "não revela")
	GameState.especies_vistas.append("rattata")
	lista = PokeRadar.detectar(origem, [perto, raro])
	for a: Dictionary in lista:
		if a["especie_id"] == "rattata":
			assert_string_contains(PokeRadar.texto_ficha(a), "Rattata")
	## Muro aberto: o do outro lado aparece.
	GameState.campanha.ginasios_vencidos.append("normal")
	lista = PokeRadar.detectar(origem, get_tree().get_nodes_in_group("creature"))
	assert_eq(lista.size(), 3)


func test_radar_ignora_companheiro() -> void:
	var comp := CreatureScene.instantiate() as Creature
	comp.configurar_companheiro(CreatureInstance.new("charmander", 5))
	add_child_autofree(comp)
	comp.global_position = Vector3(66, 46, 60)
	var lista := PokeRadar.detectar(Vector3(64, 46, 60), [comp])
	assert_eq(lista.size(), 0)


func test_toque_no_mapa_mostra_ficha_do_radar() -> void:
	var jogador := Node3D.new()
	jogador.add_to_group("player")
	add_child_autofree(jogador)
	jogador.global_position = Vector3(64, 46, 60)
	_selvagem("rattata", Vector3(74, 46, 60))
	var mapa := Minimapa.new()
	mapa.centro_forcado = Vector2i(64, 60)
	add_child_autofree(mapa)
	mapa.configurar(256.0, 320.0, 0.0)
	mapa.size = Vector2(256, 256)
	mapa.atualizar_completo()
	mapa.camada.size = mapa.size
	mapa.camada.atualizar_listas()
	assert_eq(mapa.camada.radar.size(), 1)
	var ponto := mapa.camada.ponto_local(74, 60)
	assert_almost_eq(ponto.x, 128.0 + 10.0 * 2.0, 0.01, "2 px por bloco em 256 px")
	assert_true(mapa.tocar(mapa.global_position + ponto))
	assert_true(mapa.ficha.visible)
	assert_string_contains(mapa.ficha.text, "PokéRadar")
	assert_false(mapa.tocar(mapa.global_position + Vector2(5, 250)), "longe: o Hud alterna")
