extends GutTest
## UsoItem (W5, D10): remédios, frutas e doces usados num Pokémon. O Doce Raro
## sobe o nível mas não pula as 10 batalhas selvagens da evolução.


func _item(id: String) -> ItemDef:
	var def := ItemRegistry.get_item(id)
	assert_not_null(def, "item %s existe" % id)
	return def


func _ferido(especie: String = "charmander", nivel: int = 20) -> CreatureInstance:
	var p := CreatureInstance.new(especie, nivel)
	p.vida_atual = 1
	return p


func test_hiper_pocao_cura_ate_o_maximo() -> void:
	var p := _ferido()
	var r := UsoItem.usar(_item("hiper_pocao"), p)
	assert_true(r["ok"], r["texto"])
	assert_eq(p.vida_atual, mini(p.vida_maxima_efetiva(), 121))


func test_pocao_maxima_e_fruta_sitrus_curam_por_fracao() -> void:
	var p := _ferido()
	assert_true(UsoItem.usar(_item("pocao_maxima"), p)["ok"])
	assert_eq(p.vida_atual, p.vida_maxima_efetiva())
	var q := _ferido()
	assert_true(UsoItem.usar(_item("fruta_sitrus"), q)["ok"])
	assert_eq(q.vida_atual, 1 + ceili(0.25 * q.vida_maxima_efetiva()))


func test_vida_cheia_nao_gasta_pocao() -> void:
	var p := CreatureInstance.new("charmander", 20)
	var r := UsoItem.usar(_item("hiper_pocao"), p)
	assert_false(r["ok"])
	assert_string_contains(r["texto"], "Não teria efeito")


func test_antidoto_cura_envenenamento_grave_mas_nao_queimadura() -> void:
	var p := CreatureInstance.new("charmander", 20)
	p.status = "envenenado_grave"
	assert_true(UsoItem.usar(_item("antidoto"), p)["ok"])
	assert_eq(p.status, "")
	p.status = "queimado"
	assert_false(UsoItem.usar(_item("antidoto"), p)["ok"])
	assert_eq(p.status, "queimado")
	assert_true(UsoItem.usar(_item("fruta_lum"), p)["ok"], "Lum cura qualquer status")
	assert_eq(p.status, "")


func test_restauracao_total_cura_vida_e_status() -> void:
	var p := _ferido()
	p.status = "paralisado"
	assert_true(UsoItem.usar(_item("restauracao_total"), p)["ok"])
	assert_eq(p.vida_atual, p.vida_maxima_efetiva())
	assert_eq(p.status, "")


func test_reviver_so_em_desmaiado_e_remedio_comum_nao_reanima() -> void:
	var p := CreatureInstance.new("charmander", 20)
	assert_false(UsoItem.usar(_item("reviver"), p)["ok"], "não reanima quem está de pé")
	p.vida_atual = 0
	assert_false(UsoItem.usar(_item("hiper_pocao"), p)["ok"], "poção não reanima")
	assert_eq(p.vida_atual, 0)
	assert_true(UsoItem.usar(_item("reviver"), p)["ok"])
	assert_eq(p.vida_atual, ceili(0.5 * p.vida_maxima_efetiva()))
	p.vida_atual = 0
	assert_true(UsoItem.usar(_item("reviver_maximo"), p)["ok"])
	assert_eq(p.vida_atual, p.vida_maxima_efetiva())


func test_erva_revitalizante_reanima_e_baixa_amizade() -> void:
	var p := CreatureInstance.new("charmander", 20)
	p.vida_atual = 0
	var antes := p.amizade
	assert_true(UsoItem.usar(_item("erva_revitalizante"), p)["ok"])
	assert_eq(p.amizade, antes - 15)


func test_eter_devolve_pp_ao_golpe_que_mais_perdeu_e_elixir_a_todos() -> void:
	var p := CreatureInstance.new("charmander", 20)
	assert_gt(p.ataques_conhecidos.size(), 1)
	var a: String = p.ataques_conhecidos[0]
	var b: String = p.ataques_conhecidos[1]
	var max_a := AttackRegistry.get_ataque(a).pp
	var max_b := AttackRegistry.get_ataque(b).pp
	p.pp[a] = 0
	p.pp[b] = max_b - 1
	assert_true(UsoItem.usar(_item("eter"), p)["ok"])
	assert_eq(p.pp_de(a), mini(max_a, 10))
	assert_eq(p.pp_de(b), max_b - 1)
	p.pp[a] = 0
	assert_true(UsoItem.usar(_item("elixir_maximo"), p)["ok"])
	assert_eq(p.pp_de(a), max_a)
	assert_eq(p.pp_de(b), max_b)


func test_doce_de_experiencia_soma_xp() -> void:
	var p := CreatureInstance.new("charmander", 5)
	var antes := p.xp
	assert_true(UsoItem.usar(_item("doce_xp_xs"), p)["ok"])
	assert_true(p.nivel > 5 or p.xp == antes + 100)


func test_doce_raro_sobe_um_nivel_sem_pular_as_10_batalhas() -> void:
	var p := CreatureInstance.new("charmander", 15)
	p.batalhas_selvagens = 0
	assert_true(UsoItem.usar(_item("doce_raro"), p)["ok"])
	assert_eq(p.nivel, 16)
	assert_eq(p.especie_id, "charmander", "sem as 10 batalhas não evolui")
	var q := CreatureInstance.new("charmander", 15)
	q.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS
	var r := UsoItem.usar(_item("doce_raro"), q)
	assert_eq(q.nivel, 16)
	assert_eq(q.especie_id, "charmander", "o doce não evolui sozinho: o jogador aceita")
	assert_eq(q.evolucao_pendente(), "charmeleon")
	assert_string_contains(r["texto"], "já pode evoluir para Charmeleon")


func test_doce_raro_no_nivel_maximo_nao_e_gasto() -> void:
	var p := CreatureInstance.new("charmander", CreatureInstance.NIVEL_MAXIMO)
	assert_false(UsoItem.usar(_item("doce_raro"), p)["ok"])


func test_item_sem_efeito_implementado_nao_e_usavel() -> void:
	## Consolidação MOTOR (08/nov/2026): menta, escolha, gema, occa e proteína
	## ganharam efeito; estes continuam sem sistema no jogo.
	for id: String in ["doce_vida", "escudo_habilidade", "fossil_domo", "fruta_bluk", "mais_pp"]:
		var def := _item(id)
		assert_false(def.efeito_implementado, id)
		assert_false(UsoItem.usavel_em_pokemon(def), id)
		assert_string_contains(def.descricao_completa(), "ainda não implementado", id)
	assert_false(UsoItem.usar(_item("doce_vida"), _ferido())["ok"])


func test_comida_cobblemon_cura_status_e_mata_a_fome() -> void:
	var def := _item("malassada_grande")
	assert_true(def.eh_comida)
	assert_gt(def.restaura_fome, 0)
	var p := CreatureInstance.new("charmander", 20)
	p.status = "dormindo"
	assert_true(UsoItem.usar(def, p)["ok"])
	assert_eq(p.status, "")
