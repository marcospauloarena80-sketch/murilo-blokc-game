extends GutTest
## Ciclo 9, 9A: nível por região e placa com nível.

const CreatureScene := preload("res://entities/creatures/creature.tscn")


func test_sortear_respeita_a_faixa_de_cada_bioma() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for bioma: String in NivelPorRegiao.FAIXAS:
		var faixa: Vector2i = NivelPorRegiao.faixa(bioma)
		for i in range(50):
			var nivel: int = NivelPorRegiao.sortear(bioma, rng)
			assert_between(nivel, faixa.x, faixa.y, bioma)


func test_faixas_dos_aneis() -> void:
	assert_eq(NivelPorRegiao.faixa("campos_dourados"), Vector2i(3, 5))
	assert_eq(NivelPorRegiao.faixa("floresta_cubica"), Vector2i(5, 8))
	assert_eq(NivelPorRegiao.faixa("colinas_de_pedra"), Vector2i(8, 12))
	assert_eq(NivelPorRegiao.faixa("deserto_de_ambar"), Vector2i(12, 16))
	assert_eq(NivelPorRegiao.faixa("picos_gelados"), Vector2i(16, 20))


func test_bioma_desconhecido_usa_faixa_dos_campos() -> void:
	assert_eq(NivelPorRegiao.faixa("nao_existe"), Vector2i(3, 5))


func test_definir_nivel_escala_vida_e_mostra_na_placa() -> void:
	var criatura := CreatureScene.instantiate() as Creature
	add_child_autofree(criatura)
	var def: CreatureDef = CreatureRegistry.get_creature("budew")
	criatura.configurar(def)

	criatura.definir_nivel(4)

	## Vida no mundo (contato) é separada da vida de batalha (ADR-040): base
	## da espécie + 10% por nível acima do 1.
	var base: int = def.vida_maxima
	var esperado: int = base + int(floor(base * Creature.CRESCIMENTO_VIDA_POR_NIVEL * 3))
	assert_eq(criatura.nivel, 4)
	assert_eq(criatura.vida_atual, esperado)
	assert_gt(criatura.vida_atual, base, "o nível aumenta a vida")
	assert_eq((criatura.get_node("Placa") as Label3D).text, "%s Nv.4" % def.nome)


func test_sem_nivel_mantem_vida_base() -> void:
	var criatura := CreatureScene.instantiate() as Creature
	add_child_autofree(criatura)
	var def: CreatureDef = CreatureRegistry.get_creature("budew")
	criatura.configurar(def)

	assert_eq(criatura.nivel, 0)
	assert_eq(criatura.vida_atual, def.vida_maxima)


func _ids(defs: Array[CreatureDef]) -> Array[String]:
	var ids: Array[String] = []
	for def: CreatureDef in defs:
		ids.append(def.especie_id)
	return ids


func test_perto_do_vilarejo_so_agressivos_liberados_nascem() -> void:
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	for periodo: String in ["dia", "noite"]:
		for bioma: String in ["campos_dourados", "colinas_de_pedra", "floresta_cubica"]:
			for def: CreatureDef in spawner._especies_do_periodo_e_bioma(periodo, bioma, true):
				assert_false(
					(
						def.eh_agressivo
						and not CreatureSpawner.AGRESSIVOS_PERTO_DO_VILAREJO.has(def.especie_id)
					),
					"%s agressivo perto do vilarejo" % def.especie_id
				)
	## Nidoran macho (agressivo, noite, Campos Dourados) só nasce longe.
	var perto := _ids(spawner._especies_do_periodo_e_bioma("noite", "campos_dourados", true))
	var longe := _ids(spawner._especies_do_periodo_e_bioma("noite", "campos_dourados", false))
	assert_true(CreatureRegistry.get_creature("nidoran_m").eh_agressivo)
	assert_false(perto.has("nidoran_m"))
	assert_true(longe.has("nidoran_m"))
	assert_true(perto.has("nidoran_f"), "passivos continuam nascendo perto")


func test_longe_do_vilarejo_agressivos_fortes_podem_nascer() -> void:
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	var ids := _ids(spawner._especies_do_periodo_e_bioma("dia", "deserto_de_ambar", false))
	assert_true(ids.has("rhyhorn"), "Rhyhorn agressivo fora do anel central")
	assert_true(ids.has("gible"), "Gible agressivo fora do anel central")


## Playtest 08/nov: o inicial é Nv.4 e um Buneary Nv.8 nascido do lado do
## vilarejo tirava 15 de 17 de vida num golpe. Perto do vilarejo: Nv.2–5.
func test_perto_do_vilarejo_o_nivel_nao_passa_de_5() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in range(80):
		var nivel := NivelPorRegiao.sortear("floresta_cubica", rng, true)
		assert_between(nivel, 2, NivelPorRegiao.NIVEL_MAX_PERTO_DO_VILAREJO)
