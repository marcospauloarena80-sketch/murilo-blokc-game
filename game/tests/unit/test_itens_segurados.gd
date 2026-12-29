extends GutTest
## Itens segurados em batalha (consolidação 08/nov/2026, frente MOTOR): uma
## amostra de cada família de ItensSegurados (core/battle/itens_segurados.gd).

const NADA: Dictionary = {"tipo": "nada"}


func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	return rng


func _batalha(jogador: CreatureInstance, oponente: CreatureInstance) -> BattleService:
	var equipe: Array[CreatureInstance] = [jogador]
	return BattleService.new(equipe, oponente, _rng())


func _com_item(especie: String, nivel: int, item_id: String) -> CreatureInstance:
	var p := CreatureInstance.new(especie, nivel)
	p.item_segurado = item_id
	return p


func _golpe(id: String) -> Dictionary:
	return {"tipo": "golpe", "golpe": id}


## Dano do golpe lido no log ("... perdeu N de vida."), sem o dano de status.
func _perda_no_log(batalha: BattleService) -> int:
	for linha: String in batalha.mensagens:
		if linha.contains(" perdeu ") and linha.ends_with(" de vida."):
			return int(linha.get_slice(" perdeu ", 1).get_slice(" ", 0))
	return -1


func _dano(atacante: CreatureInstance, alvo: CreatureInstance, golpe_id: String) -> int:
	return BattleService.calcular_dano(atacante, alvo, AttackRegistry.get_ataque(golpe_id))


func test_reforco_de_tipo_e_de_categoria() -> void:
	var alvo := CreatureInstance.new("snorlax", 50)
	var sem := _dano(CreatureInstance.new("charmander", 50), alvo, "ember")
	var carvao := _dano(_com_item("charmander", 50, "bastao_carvao"), alvo, "ember")
	assert_almost_eq(float(carvao), sem * 1.2, 1.0)
	assert_eq(
		_dano(_com_item("charmander", 50, "bastao_carvao"), alvo, "scratch"),
		_dano(CreatureInstance.new("charmander", 50), alvo, "scratch"),
		"só Fogo"
	)
	var oculos := _dano(_com_item("charmander", 50, "oculos_sabios"), alvo, "ember")
	assert_almost_eq(float(oculos), sem * 1.1, 1.0)
	var gema := _dano(_com_item("charmander", 50, "gema_fogo"), alvo, "ember")
	assert_almost_eq(float(gema), sem * 1.3, 1.0)


func test_gema_e_gasta_no_primeiro_golpe_do_tipo() -> void:
	var p := _com_item("charmander", 50, "gema_fogo")
	assert_eq(p.golpe_rapido, "ember")
	var batalha := _batalha(p, CreatureInstance.new("snorlax", 80))
	batalha.executar_turno({"tipo": "rapido"}, NADA)
	assert_eq(p.item_segurado, "")


func test_escolha_sobe_o_ataque_e_prende_no_primeiro_golpe() -> void:
	var alvo := CreatureInstance.new("snorlax", 50)
	var sem := _dano(CreatureInstance.new("charmander", 50), alvo, "scratch")
	var com := _dano(_com_item("charmander", 50, "faixa_escolha"), alvo, "scratch")
	assert_almost_eq(float(com), sem * 1.5, 2.0)
	var p := _com_item("charmander", 20, "faixa_escolha")
	var batalha := _batalha(p, CreatureInstance.new("snorlax", 80))
	batalha.executar_turno(_golpe(p.ataques_conhecidos[0]), NADA)
	var primeiro := AttackRegistry.get_ataque(p.ataques_conhecidos[0]).nome
	batalha.executar_turno(_golpe(p.ataques_conhecidos[1]), NADA)
	assert_true(batalha.mensagens.has("Charmander usou %s!" % primeiro))


func test_orbe_da_vida_fortalece_e_cobra_vida() -> void:
	var p := _com_item("charmander", 50, "orbe_vida")
	var alvo := CreatureInstance.new("snorlax", 80)
	assert_almost_eq(
		float(_dano(p, alvo, "ember")),
		_dano(CreatureInstance.new("charmander", 50), alvo, "ember") * 1.3,
		1.0
	)
	var batalha := _batalha(p, alvo)
	batalha.executar_turno({"tipo": "rapido"}, NADA)
	assert_eq(p.vida_atual, p.vida_maxima_efetiva() - int(p.vida_maxima_efetiva() / 10.0))


func test_sobras_cura_e_lodo_negro_fere_quem_nao_e_venenoso() -> void:
	var p := _com_item("charmander", 50, "sobras")
	p.vida_atual = 20
	var batalha := _batalha(p, CreatureInstance.new("snorlax", 50))
	batalha.executar_turno(NADA, NADA)
	assert_eq(p.vida_atual, 20 + int(p.vida_maxima_efetiva() / 16.0))
	var q := _com_item("charmander", 50, "lodo_negro")
	var b2 := _batalha(q, CreatureInstance.new("snorlax", 50))
	b2.executar_turno(NADA, NADA)
	assert_eq(q.vida_atual, q.vida_maxima_efetiva() - int(q.vida_maxima_efetiva() / 8.0))


func test_echarpe_do_foco_aguenta_um_golpe_com_vida_cheia() -> void:
	var p := _com_item("charmander", 5, "echarpe_foco")
	var forte := CreatureInstance.new("rattata", 100)
	var batalha := _batalha(p, forte)
	batalha.executar_turno(NADA, {"tipo": "rapido"})
	assert_eq(p.vida_atual, 1)
	assert_eq(p.item_segurado, "")
	batalha.executar_turno(NADA, {"tipo": "rapido"})
	assert_true(p.esta_desmaiado(), "só funciona uma vez")


func test_fruta_de_cura_e_comida_sozinha_com_vida_baixa() -> void:
	var p := _com_item("charmander", 50, "fruta_sitrus")
	var limite := int(p.vida_maxima_efetiva() * 0.4)
	p.vida_atual = limite
	var batalha := _batalha(p, CreatureInstance.new("snorlax", 50))
	batalha.executar_turno(NADA, NADA)
	assert_eq(p.vida_atual, limite + int(p.vida_maxima_efetiva() * 0.25))
	assert_eq(p.item_segurado, "")


func test_fruta_de_status_cura_na_hora() -> void:
	var p := _com_item("charmander", 20, "fruta_cheri")
	var batalha := _batalha(p, CreatureInstance.new("pikachu", 20))
	assert_true(batalha.aplicar_status(0, "paralisado"))
	assert_eq(p.status, "")
	assert_eq(p.item_segurado, "")


func test_fruta_de_resistencia_corta_o_super_efetivo_pela_metade() -> void:
	var sem := CreatureInstance.new("bulbasaur", 50)
	var com := _com_item("bulbasaur", 50, "fruta_occa")
	var b1 := _batalha(CreatureInstance.new("charmander", 50), sem)
	var b2 := _batalha(CreatureInstance.new("charmander", 50), com)
	b1.executar_turno({"tipo": "rapido"}, NADA)
	b2.executar_turno({"tipo": "rapido"}, NADA)
	var perda_sem := _perda_no_log(b1)
	var perda_com := _perda_no_log(b2)
	assert_gt(perda_sem, 0)
	assert_eq(perda_com, int(floor(perda_sem * 0.5)))
	assert_eq(com.item_segurado, "")


func test_fruta_de_aperto_sobe_atributo_com_vida_baixa() -> void:
	var p := _com_item("charmander", 50, "fruta_liechi")
	p.vida_atual = 5
	var batalha := _batalha(p, CreatureInstance.new("snorlax", 50))
	batalha.executar_turno(NADA, NADA)
	assert_eq(batalha.estagio(0, "atk"), 1)


func test_velocidade_e_ordem() -> void:
	var lento := CreatureInstance.new("charmander", 50)
	var batalha := _batalha(lento, CreatureInstance.new("snorlax", 50))
	var normal := batalha.velocidade_efetiva(0)
	lento.item_segurado = "cachecol_escolha"
	assert_almost_eq(batalha.velocidade_efetiva(0), normal * 1.5, 0.01)
	lento.item_segurado = "esfera_ferro"
	assert_almost_eq(batalha.velocidade_efetiva(0), normal * 0.5, 0.01)
	lento.item_segurado = "bracadeira_poder"
	assert_almost_eq(batalha.velocidade_efetiva(0), normal * 0.5, 0.01)


func test_balao_da_imunidade_a_terrestre_e_estoura() -> void:
	var p := _com_item("pikachu", 30, "balao")
	var terra := AttackRegistry.get_ataque("mud_slap")
	assert_eq(BattleService.multiplicador_tipo(terra, p), 0.0)
	var batalha := _batalha(p, CreatureInstance.new("charmander", 30))
	batalha.executar_turno(NADA, {"tipo": "rapido"})
	assert_eq(p.item_segurado, "", "estourou ao levar golpe")


func test_amuleto_claro_e_erva_branca() -> void:
	var p := _com_item("charmander", 20, "amuleto_claro")
	var batalha := _batalha(p, CreatureInstance.new("bulbasaur", 3))
	batalha.executar_turno(NADA, _golpe("growl"))
	assert_eq(batalha.estagio(0, "atk"), 0)
	p.item_segurado = "erva_branca"
	batalha.executar_turno(NADA, _golpe("growl"))
	assert_eq(batalha.estagio(0, "atk"), 0, "a erva desfez a queda")
	assert_eq(p.item_segurado, "")


func test_orbe_da_chama_queima_o_dono_no_fim_do_turno() -> void:
	var p := _com_item("bulbasaur", 20, "orbe_chama")
	var batalha := _batalha(p, CreatureInstance.new("snorlax", 50))
	batalha.executar_turno(NADA, NADA)
	assert_eq(p.status, "queimado")


func test_rocha_estende_o_clima() -> void:
	var p := _com_item("squirtle", 30, "rocha_umida")
	p.ataques_conhecidos.append("rain_dance")
	p.pp["rain_dance"] = 5
	var batalha := _batalha(p, CreatureInstance.new("snorlax", 50))
	batalha.executar_turno(_golpe("rain_dance"), NADA)
	assert_eq(batalha.clima, "chuva")
	assert_eq(batalha.turnos_clima, ItensSegurados.TURNOS_CLIMA_ROCHA - 1)


func test_fora_da_batalha_pedra_eterna_ovo_e_sino() -> void:
	var p := _com_item("charmander", 15, "pedra_eterna")
	p.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS
	p.ganhar_xp(p.xp_para_proximo_nivel())
	assert_eq(p.especie_id, "charmander", "Pedra Eterna segura a evolução")
	assert_eq(p.evolucao_pendente(), "", "Pedra Eterna: nem pergunta")
	var q := _com_item("charmander", 10, "sino_calmante")
	var amizade := q.amizade
	q.ganhar_xp(q.xp_para_proximo_nivel())
	assert_eq(q.amizade, amizade + 4)


func test_ovo_da_sorte_e_compartilhador() -> void:
	var com := _com_item("charmander", 30, "ovo_sorte")
	var reserva := _com_item("bulbasaur", 10, "compartilhador_xp")
	var alvo := CreatureInstance.new("caterpie", 2)
	var equipe: Array[CreatureInstance] = [com, reserva]
	var batalha := BattleService.new(equipe, alvo, _rng())
	var base := alvo.xp_ao_ser_derrotado(false)
	var nivel_reserva := reserva.nivel
	var xp_reserva := reserva.xp
	batalha.executar_turno({"tipo": "rapido"}, NADA)
	assert_eq(batalha.xp_ganho, roundi(base * 1.5))
	assert_true(reserva.xp > xp_reserva or reserva.nivel > nivel_reserva)


func test_item_segurado_sem_efeito_nao_muda_nada() -> void:
	var alvo := CreatureInstance.new("snorlax", 50)
	var sem := _dano(CreatureInstance.new("charmander", 50), alvo, "ember")
	assert_eq(_dano(_com_item("charmander", 50, "escudo_habilidade"), alvo, "ember"), sem)
	assert_eq(ItensSegurados.efeito(_com_item("charmander", 50, "escudo_habilidade")), "")
