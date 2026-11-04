extends GutTest
## Ver docs/01-GDD.md §9 ("Stats... Crescem por nível") e docs/07-DECISOES.md
## ADR-040: fórmula oficial com IV fixo (15) e sem EV.

const STATS: Array[String] = ["hp", "atk", "def", "spa", "spd", "spe"]


func test_stats_seguem_a_formula_oficial() -> void:
	## Geodude (base Atq 80, PS 40) nv50: Atq = floor((160+15)*50/100)+5 = 92;
	## PS = floor((80+15)*50/100)+50+10 = 107.
	var instancia := CreatureInstance.new("geodude", 50)
	assert_eq(instancia.stat("atk"), 92)
	assert_eq(instancia.stat("hp"), 107)
	assert_eq(instancia.vida_maxima_efetiva(), 107)
	var def := CreatureRegistry.get_creature("geodude")
	for nome_stat: String in STATS:
		var esperado := CreatureInstance.calcular_stat(
			def.stat_base(nome_stat), 50, nome_stat == "hp"
		)
		assert_eq(instancia.stat(nome_stat), esperado, nome_stat)


func test_stats_crescem_com_o_nivel() -> void:
	var nivel_1 := CreatureInstance.new("geodude", 1)
	var nivel_11 := CreatureInstance.new("geodude", 11)
	for nome_stat: String in STATS:
		assert_gt(nivel_11.stat(nome_stat), nivel_1.stat(nome_stat), nome_stat)


func test_nivel_fica_entre_1_e_100() -> void:
	assert_eq(CreatureInstance.new("budew", 0).nivel, 1)
	assert_eq(CreatureInstance.new("budew", 250).nivel, CreatureInstance.NIVEL_MAXIMO)


func test_vida_e_pp_iniciam_no_maximo() -> void:
	var instancia := CreatureInstance.new("shinx", 5)
	assert_eq(instancia.vida_atual, instancia.vida_maxima_efetiva())
	assert_false(instancia.ataques_conhecidos.is_empty())
	for golpe_id: String in instancia.ataques_conhecidos:
		assert_eq(instancia.pp_de(golpe_id), AttackRegistry.get_ataque(golpe_id).pp, golpe_id)


func test_esta_desmaiado_reflete_vida_atual() -> void:
	var instancia := CreatureInstance.new("budew", 1)
	assert_false(instancia.esta_desmaiado())
	instancia.vida_atual = 0
	assert_true(instancia.esta_desmaiado())


func test_ataques_conhecidos_respeitam_o_nivel() -> void:
	var nivel_1 := CreatureInstance.new("geodude", 1)
	assert_eq(nivel_1.ataques_conhecidos, ["tackle", "harden"] as Array[String])

	var nivel_12 := CreatureInstance.new("geodude", 12)
	assert_true(nivel_12.ataques_conhecidos.has("rock_throw"))
	assert_false(nivel_1.ataques_conhecidos.has("rock_throw"))


func test_no_maximo_4_golpes_esquecendo_o_mais_antigo() -> void:
	## Geodude nv20 aprendeu 7 golpes: guarda os 4 mais recentes.
	var instancia := CreatureInstance.new("geodude", 20)
	assert_eq(instancia.ataques_conhecidos.size(), CreatureInstance.MAX_GOLPES)
	assert_false(instancia.ataques_conhecidos.has("tackle"))
	assert_true(instancia.ataques_conhecidos.has("bulldoze"))
	assert_eq(instancia.pp.size(), CreatureInstance.MAX_GOLPES, "PP só dos golpes conhecidos")


## Lucario nv23 com os golpes da partida do QA (g36).
func _lucario_23(golpes: Array[String]) -> CreatureInstance:
	var lucario := CreatureInstance.new("lucario", 23)
	lucario.ataques_conhecidos.assign(golpes)
	lucario.pp.clear()
	for golpe_id: String in golpes:
		lucario.pp[golpe_id] = AttackRegistry.get_ataque(golpe_id).pp
	return lucario


func test_golpe_novo_substitui_o_mais_fraco_no_mesmo_lugar() -> void:
	## Auditoria QA-012: no Nv24 o Lucario aprende Brick Break. Antes perdia
	## Aura Sphere (o mais antigo, e o melhor) e os botões mudavam de ordem.
	var lucario := _lucario_23(["aura_sphere", "force_palm", "swords_dance", "bullet_punch"])

	lucario.ganhar_xp(lucario.xp_para_proximo_nivel())

	assert_eq(lucario.nivel, 24)
	assert_eq(
		lucario.ataques_conhecidos,
		["aura_sphere", "force_palm", "brick_break", "bullet_punch"] as Array[String]
	)
	assert_false(lucario.pp.has("swords_dance"), "PP do esquecido sai")
	assert_eq(lucario.pp_de("brick_break"), AttackRegistry.get_ataque("brick_break").pp)
	assert_eq(lucario.golpes_novos, ["brick_break"] as Array[String])
	assert_eq(lucario.golpes_esquecidos, {"brick_break": "swords_dance"})


func test_empate_de_poder_esquece_o_aprendido_mais_cedo() -> void:
	## Bullet Punch (Nv20) e Quick Attack (Nv1) têm poder 40: sai o Quick Attack,
	## mesmo estando depois na lista.
	var lucario := _lucario_23(["bullet_punch", "quick_attack", "force_palm", "aura_sphere"])

	lucario.ganhar_xp(lucario.xp_para_proximo_nivel())

	assert_eq(
		lucario.ataques_conhecidos,
		["bullet_punch", "brick_break", "force_palm", "aura_sphere"] as Array[String]
	)


func test_serializar_e_carregar_ida_e_volta() -> void:
	var original := CreatureInstance.new("rookidee", 7)
	original.xp = 123
	original.vida_atual = 3
	var golpe_id: String = original.ataques_conhecidos[0]
	original.pp[golpe_id] = 2
	original.status = "paralisado"
	original.amizade = 120

	var dados := original.serializar()
	var restaurado := CreatureInstance.carregar_serializado(dados)

	assert_eq(restaurado.especie_id, "rookidee")
	assert_eq(restaurado.nivel, 7)
	assert_eq(restaurado.xp, 123)
	assert_eq(restaurado.vida_atual, 3)
	assert_eq(restaurado.ataques_conhecidos, original.ataques_conhecidos)
	assert_eq(restaurado.pp_de(golpe_id), 2)
	assert_eq(restaurado.status, "paralisado")
	assert_eq(restaurado.amizade, 120)


func test_carregar_especie_inexistente_devolve_null() -> void:
	var dados: Dictionary = {"especie_id": "brotinho", "nivel": 3}
	assert_null(CreatureInstance.carregar_serializado(dados))
