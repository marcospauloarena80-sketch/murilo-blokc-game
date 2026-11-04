extends GutTest
## Ver docs/04-ROADMAP.md F7 (spawn por horário) e docs/07-DECISOES.md ADR-020/ADR-040
## (habitat e raridade das espécies).


func _jogador_falso(pos: Vector3) -> Node3D:
	var jogador := Node3D.new()
	jogador.add_to_group("player")
	add_child_autofree(jogador)
	jogador.global_position = pos
	return jogador


## Uma tentativa pode sortear um lugar proibido (lago, ginásio) e não gerar
## nada; repete até nascer, com limite pra não travar.
func _tentar_ate_nascer(spawner: CreatureSpawner) -> void:
	for _i in range(20):
		spawner._tentar_spawnar()
		if spawner.get_child_count() > 0:
			return


func test_altura_da_superficie_encontra_chao_dentro_do_mundo() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 50
	add_child_autofree(cm)
	## Geração de chunk é time-sliced (ADR-026) — precisa existir antes de
	## medir a altura da superfície.
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	spawner._chunk_manager = cm

	assert_gt(spawner._altura_da_superficie(64, 64), -1)


func test_altura_da_superficie_fora_do_mundo_retorna_menos_1() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 51
	add_child_autofree(cm)
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	spawner._chunk_manager = cm

	assert_eq(spawner._altura_da_superficie(99999, 99999), -1)


func test_nao_spawna_alem_do_limite_de_populacao() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 52
	add_child_autofree(cm)
	_jogador_falso(Vector3(64, 45, 64))
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)

	for i in range(CreatureSpawner.MAX_CRIATURAS):
		var falsa := Node3D.new()
		falsa.add_to_group("creature")
		add_child_autofree(falsa)

	spawner._tentar_spawnar()

	assert_eq(spawner.get_child_count(), 0, "não deveria spawnar acima do limite")


func test_spawn_de_dia_so_gera_especies_do_dia() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 53
	add_child_autofree(cm)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	_jogador_falso(Vector3(64, 45, 64))
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)

	GameState.ciclo_dia_noite_seg = GameState.DURACAO_CICLO_SEG * 0.1  # meio do dia

	_tentar_ate_nascer(spawner)

	assert_gt(spawner.get_child_count(), 0, "deveria nascer ao menos uma criatura")
	for filho: Node in spawner.get_children():
		assert_eq((filho as Creature).especie.periodo_spawn, "dia")


func test_spawn_de_noite_so_gera_especies_da_noite() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 54
	add_child_autofree(cm)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	_jogador_falso(Vector3(64, 45, 64))
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)

	GameState.ciclo_dia_noite_seg = GameState.DURACAO_CICLO_SEG * 0.9  # meio da noite

	_tentar_ate_nascer(spawner)

	assert_gt(spawner.get_child_count(), 0, "deveria nascer ao menos uma criatura")
	for filho: Node in spawner.get_children():
		assert_eq((filho as Creature).especie.periodo_spawn, "noite")


func _ids(candidatas: Array[CreatureDef]) -> Array[String]:
	var ids: Array[String] = []
	for def: CreatureDef in candidatas:
		ids.append(def.especie_id)
	return ids


func test_campos_dourados_de_dia_usa_o_habitat_da_especie() -> void:
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)

	var candidatas := spawner._especies_do_periodo_e_bioma("dia", "campos_dourados")

	var ids := _ids(candidatas)
	assert_true(ids.has("rookidee"))
	assert_true(ids.has("starly"))
	assert_false(ids.has("shinx"), "Shinx só aparece à noite")
	assert_false(ids.has("budew"), "Budew é da Floresta Cúbica, não dos Campos Dourados")
	assert_false(ids.has("buizel"), "Buizel é da Floresta Cúbica, não dos Campos Dourados")
	assert_false(ids.has("graveler"), "forma evoluída nunca nasce selvagem")
	for def: CreatureDef in candidatas:
		assert_true(def.habitat.has("campos_dourados"), def.especie_id)
		assert_eq(def.periodo_spawn, "dia", def.especie_id)


func test_cavernas_ficam_disponiveis_a_noite_em_qualquer_bioma() -> void:
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	var de_caverna: Array[String] = []
	for id: String in CreatureRegistry.ids_selvagens():
		var def := CreatureRegistry.get_creature(id)
		if def.habitat.has(CreatureSpawner.HABITAT_CAVERNA) and def.periodo_spawn == "noite":
			de_caverna.append(id)
	assert_true(de_caverna.has("gastly"), "pré-condição: Gastly é de caverna e da noite")

	for bioma: String in NivelPorRegiao.FAIXAS:
		var ids := _ids(spawner._especies_do_periodo_e_bioma("noite", bioma))
		for id: String in de_caverna:
			assert_true(ids.has(id), "%s é onipresente à noite (camada de Cavernas)" % id)


func test_caverna_de_dia_exige_o_bioma_certo() -> void:
	## Gible (caverna + Deserto de Âmbar, de dia) não aparece de dia nos Picos.
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	var nos_picos := _ids(spawner._especies_do_periodo_e_bioma("dia", "picos_gelados"))
	var no_deserto := _ids(spawner._especies_do_periodo_e_bioma("dia", "deserto_de_ambar"))
	assert_false(nos_picos.has("gible"))
	assert_true(no_deserto.has("gible"))


func test_deserto_de_ambar_de_noite_nao_inclui_tipo_agua() -> void:
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)

	var candidatas := spawner._especies_do_periodo_e_bioma("noite", "deserto_de_ambar")

	assert_false(candidatas.is_empty())
	for def: CreatureDef in candidatas:
		assert_false(def.tipos.has("water"), "Deserto de Âmbar não tem tipo Água: " + def.nome)


func test_especies_comuns_pesam_mais_que_raras_no_sorteio() -> void:
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)

	var candidatas := spawner._especies_do_periodo_e_bioma("dia", "campos_dourados")

	var ids := _ids(candidatas)
	assert_eq(CreatureRegistry.get_creature("rookidee").raridade, "comum")
	assert_eq(CreatureRegistry.get_creature("torchic").raridade, "rara")
	assert_eq(ids.count("rookidee"), CreatureSpawner.PESO_POR_RARIDADE["comum"])
	assert_eq(ids.count("torchic"), CreatureSpawner.PESO_POR_RARIDADE["rara"])
	assert_gt(ids.count("rookidee"), ids.count("torchic"))


func test_despawna_criatura_muito_distante() -> void:
	var jogador := _jogador_falso(Vector3.ZERO)
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	spawner._jogador = jogador

	var criatura_longe := Node3D.new()
	criatura_longe.add_to_group("creature")
	add_child_autofree(criatura_longe)
	criatura_longe.global_position = Vector3(200, 0, 200)

	spawner._despawnar_distantes()

	assert_true(criatura_longe.is_queued_for_deletion())


func test_nao_despawna_criatura_perto() -> void:
	var jogador := _jogador_falso(Vector3.ZERO)
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	spawner._jogador = jogador

	var criatura_perto := Node3D.new()
	criatura_perto.add_to_group("creature")
	add_child_autofree(criatura_perto)
	criatura_perto.global_position = Vector3(5, 0, 5)

	spawner._despawnar_distantes()

	assert_false(criatura_perto.is_queued_for_deletion())


func test_perto_do_vilarejo_a_noite_so_as_ameacas_leves() -> void:
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	var colinas := _ids(spawner._especies_do_periodo_e_bioma("noite", "colinas_de_pedra", true))
	assert_true(colinas.has("geodude"), "Geodude é a ameaça noturna leve (missão 5)")
	assert_false(colinas.has("pawniard"), "agressivo forte não nasce perto do vilarejo")
	var longe := _ids(spawner._especies_do_periodo_e_bioma("noite", "colinas_de_pedra"))
	assert_true(longe.has("pawniard"))
