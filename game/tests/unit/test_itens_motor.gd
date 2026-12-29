extends GutTest
## Itens da consolidação (08/nov/2026, frente MOTOR): Discos de troca de golpe,
## vitaminas/penas/mochis (treino com teto), Mentas (natureza), dar/tirar item
## segurado, itens de batalha (X Ataque, Golpe Certeiro, Guarda Especial) e as
## listas de uso (item sem efeito nunca aparece como utilizável).


func _item(id: String) -> ItemDef:
	return ItemRegistry.get_item(id)


func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	return rng


func _batalha(jogador: CreatureInstance, oponente: CreatureInstance) -> BattleService:
	var equipe: Array[CreatureInstance] = [jogador]
	return BattleService.new(equipe, oponente, _rng())


func test_discos_existem_com_icone_loja_e_recompensa() -> void:
	for id: String in ["disco_golpe_rapido", "disco_super_golpe"]:
		assert_not_null(_item(id), id)
		assert_true(IconesItens.NOMES.has(id), id)
		assert_true(UsoItem.eh_disco(_item(id)), id)
		var na_loja := false
		for produto: Dictionary in Loja.produtos():
			na_loja = na_loja or String(produto["item"]) == id
		assert_true(na_loja, "%s na loja" % id)
	var premios := ""
	for marco: Dictionary in RecompensasPokedex.MARCOS:
		premios += str(marco["itens"])
	assert_string_contains(premios, "disco_golpe_rapido")
	assert_string_contains(premios, "disco_super_golpe")


func test_disco_rapido_lista_e_troca_pelo_learnset() -> void:
	var charmander := CreatureInstance.new("charmander", 20)
	var disco := _item("disco_golpe_rapido")
	var opcoes := UsoItem.golpes_para_troca(disco, charmander)
	assert_false(opcoes.has("ember"), "não oferece o golpe atual")
	assert_true(opcoes.has("scratch"))
	assert_false(opcoes.has("fire_fang"), "super não entra no disco rápido")
	var r := UsoItem.trocar_golpe(disco, charmander, "scratch")
	assert_true(r["ok"])
	assert_eq(charmander.golpe_rapido, "scratch")


func test_disco_super_troca_o_super() -> void:
	var charmander := CreatureInstance.new("charmander", 20)
	var disco := _item("disco_super_golpe")
	assert_true(UsoItem.golpes_para_troca(disco, charmander).has("slash"))
	assert_true(UsoItem.trocar_golpe(disco, charmander, "slash")["ok"])
	assert_eq(charmander.golpe_super, "slash")


func test_disco_sem_troca_valida_nao_e_gasto() -> void:
	var charmander := CreatureInstance.new("charmander", 1)
	var disco := _item("disco_golpe_rapido")
	assert_eq(UsoItem.golpes_para_troca(disco, charmander), [] as Array[String])
	assert_false(UsoItem.trocar_golpe(disco, charmander, "scratch")["ok"], "já é o equipado")
	var maior := CreatureInstance.new("charmander", 20)
	assert_false(UsoItem.trocar_golpe(disco, maior, "hydro_pump")["ok"], "fora do learnset")
	assert_false(UsoItem.trocar_golpe(disco, maior, "fire_fang")["ok"], "categoria errada")
	assert_eq(maior.golpe_rapido, "ember")


func test_vitamina_soma_treino_com_teto_de_100() -> void:
	var p := CreatureInstance.new("charmander", 100)
	var ataque := p.stat("atk")
	for _i in range(10):
		assert_true(UsoItem.usar(_item("proteina"), p)["ok"])
	assert_eq(p.treino_de("atk"), 100)
	assert_eq(p.stat("atk"), ataque + 25, "cada 4 pontos = +1 no nível 100")
	assert_false(UsoItem.usar(_item("proteina"), p)["ok"], "teto das vitaminas")
	assert_true(UsoItem.usar(_item("mochi_musculo"), p)["ok"], "mochi passa do 100")
	assert_eq(p.treino_de("atk"), 110)


func test_treino_respeita_teto_por_atributo_e_total() -> void:
	var p := CreatureInstance.new("charmander", 50)
	assert_eq(p.somar_treino("atk", 400), CreatureInstance.TREINO_TETO_STAT)
	assert_eq(p.somar_treino("def", 400), CreatureInstance.TREINO_TETO_STAT)
	assert_eq(p.somar_treino("spe", 400), CreatureInstance.TREINO_TETO_TOTAL - 504)
	assert_eq(p.treino_total(), CreatureInstance.TREINO_TETO_TOTAL)
	assert_false(UsoItem.usar(_item("pena_veloz"), p)["ok"], "sem espaço no total")
	assert_true(UsoItem.usar(_item("fruta_kelpsy"), p)["ok"], "fruta tira treino")
	assert_eq(p.treino_de("atk"), CreatureInstance.TREINO_TETO_STAT - 10)
	assert_true(UsoItem.usar(_item("mochi_recomeco"), p)["ok"])
	assert_eq(p.treino_total(), 0)
	assert_false(UsoItem.usar(_item("mochi_recomeco"), p)["ok"], "nada para zerar")


func test_vitamina_de_vida_sobe_a_vida_atual_junto() -> void:
	var p := CreatureInstance.new("charmander", 100)
	var maxima := p.vida_maxima_efetiva()
	for _i in range(4):
		UsoItem.usar(_item("vitamina_vida"), p)
	assert_eq(p.vida_maxima_efetiva(), maxima + 10)
	assert_eq(p.vida_atual, p.vida_maxima_efetiva())


func test_menta_muda_a_natureza_em_mais_e_menos_10_por_cento() -> void:
	var p := CreatureInstance.new("charmander", 50)
	var atk := p.stat("atk")
	var spa := p.stat("spa")
	assert_true(UsoItem.usar(_item("menta_firme"), p)["ok"])
	assert_eq(p.natureza, "firme")
	assert_eq(p.stat("atk"), int(floor(atk * 1.1)))
	assert_eq(p.stat("spa"), int(floor(spa * 0.9)))
	assert_false(UsoItem.usar(_item("menta_firme"), p)["ok"], "já tem esse jeito")
	assert_true(UsoItem.usar(_item("menta_seria"), p)["ok"], "volta a neutra")
	assert_eq(p.stat("atk"), atk)
	var neutro := CreatureInstance.new("bulbasaur", 10)
	assert_false(UsoItem.usar(_item("menta_seria"), neutro)["ok"], "neutra já é neutra")


func test_dar_e_tirar_item_segurado() -> void:
	var p := CreatureInstance.new("charmander", 20)
	var r := UsoItem.dar_para_segurar(_item("sobras"), p)
	assert_true(r["ok"])
	assert_eq(String(r["devolvido"]), "")
	assert_false(UsoItem.dar_para_segurar(_item("sobras"), p)["ok"], "já segura")
	r = UsoItem.dar_para_segurar(_item("bastao_carvao"), p)
	assert_eq(String(r["devolvido"]), "sobras", "o antigo volta para a mochila")
	r = UsoItem.tirar_item_segurado(p)
	assert_eq(String(r["devolvido"]), "bastao_carvao")
	assert_eq(p.item_segurado, "")
	assert_false(UsoItem.dar_para_segurar(_item("escudo_habilidade"), p)["ok"], "sem efeito")
	assert_false(UsoItem.dar_para_segurar(_item("pocao_cura"), p)["ok"], "não é segurável")


func test_item_sem_efeito_nao_aparece_em_nenhuma_lista_de_uso() -> void:
	for id: String in ItemRegistry.todos_os_ids():
		var def := _item(id)
		if def.efeito_implementado:
			continue
		assert_false(UsoItem.usavel_em_pokemon(def), id)
		assert_false(UsoItem.usavel_em_batalha(def), id)
		assert_false(UsoItem.pode_segurar(def), id)
		assert_false(UsoItem.eh_disco(def), id)
		assert_false(def.eh_item_de_batalha(), id)


func test_listas_de_batalha_e_laboratorio() -> void:
	assert_true(UsoItem.usavel_em_batalha(_item("x_ataque")))
	assert_true(UsoItem.usavel_em_batalha(_item("hiper_pocao")))
	assert_false(UsoItem.usavel_em_batalha(_item("proteina")), "vitamina só no Laboratório")
	assert_false(UsoItem.usavel_em_batalha(_item("menta_firme")))
	assert_true(UsoItem.usavel_em_pokemon(_item("proteina")))
	assert_false(UsoItem.usavel_em_pokemon(_item("x_ataque")), "X Ataque só em batalha")
	assert_false(UsoItem.usar(_item("x_ataque"), CreatureInstance.new("charmander", 5))["ok"])
	assert_true(UsoItem.usar(_item("leite_moomoo"), _ferido())["ok"], "Leite cura 100")


func _ferido() -> CreatureInstance:
	var p := CreatureInstance.new("charmander", 50)
	p.vida_atual = 10
	return p


func test_x_ataque_sobe_estagio_e_para_no_maximo() -> void:
	var batalha := _batalha(
		CreatureInstance.new("charmander", 20), CreatureInstance.new("snorlax", 50)
	)
	assert_true(batalha.pode_usar_item_batalha(0, "x_ataque"))
	batalha.executar_turno({"tipo": "item_batalha", "item": "x_ataque"}, {"tipo": "nada"})
	assert_eq(batalha.estagio(0, "atk"), 1)
	batalha.executar_turno({"tipo": "item_batalha", "item": "x_precisao"}, {"tipo": "nada"})
	assert_eq(batalha.estagio(0, "precisao"), 1)
	for _i in range(5):
		batalha.usar_item_batalha(0, "x_ataque")
	assert_false(batalha.pode_usar_item_batalha(0, "x_ataque"), "já está em +6")
	assert_false(batalha.pode_usar_item_batalha(0, "hiper_pocao"), "não é item de batalha")


func test_guarda_especial_bloqueia_quedas_do_oponente() -> void:
	var batalha := _batalha(
		CreatureInstance.new("charmander", 20), CreatureInstance.new("bulbasaur", 3)
	)
	batalha.executar_turno(
		{"tipo": "item_batalha", "item": "guarda_especial"}, {"tipo": "golpe", "golpe": "growl"}
	)
	assert_eq(batalha.estagio(0, "atk"), 0)
	assert_true(batalha.mensagens.has("Os atributos de Charmander estão protegidos!"))


func test_golpe_certeiro_aumenta_o_estagio_de_critico() -> void:
	var batalha := _batalha(
		CreatureInstance.new("charmander", 20), CreatureInstance.new("snorlax", 50)
	)
	assert_true(batalha.usar_item_batalha(0, "golpe_certeiro"))
	assert_false(batalha.pode_usar_item_batalha(0, "golpe_certeiro"), "já concentrado")
