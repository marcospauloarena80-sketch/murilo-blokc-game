extends GutTest
## Consolidação 2, B-004 (decisão C2): status nunca ocupa a vaga do super.
## "B com queda para A": sem golpe de dano na faixa de super, o melhor golpe de
## dano que não é o rápido equipado vira o super (paga a energia da faixa de
## super do poder dele); sem nenhum outro golpe de dano, o super fica vazio e o
## botão mostra "aprende no Nv. X". Nenhuma fórmula nova: o dano continua
## sendo o de CalculoDano, com a efetividade aplicada na hora do golpe.

const NIVEIS: Array[int] = [4, 10, 20, 30, 50]
const INICIAIS: Array[String] = ["bulbasaur", "charmander", "squirtle"]


func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	return rng


## Golpes de dano disponíveis que não são o rápido equipado.
func _ofensivos_fora_do_rapido(inst: CreatureInstance) -> Array[String]:
	var lista: Array[String] = []
	for golpe_id: String in inst.golpes_disponiveis():
		if golpe_id != inst.golpe_rapido and AttackRegistry.get_ataque(golpe_id).eh_dano():
			lista.append(golpe_id)
	return lista


func test_catalogo_inteiro_super_nunca_e_status_e_sempre_ofensivo_quando_ha() -> void:
	var status_no_super := 0
	var sem_super_com_ofensivo := 0
	var super_igual_rapido := 0
	var dano_zero := 0
	var exemplos: Array[String] = []
	var total := 0
	for especie: String in CatalogoPokemon.especies():
		for nivel: int in NIVEIS:
			var inst := CreatureInstance.new(especie, nivel)
			total += 1
			var sup := AttackRegistry.get_ataque(inst.golpe_super)
			var outros := _ofensivos_fora_do_rapido(inst)
			if sup != null and not sup.eh_dano():
				status_no_super += 1
				if exemplos.size() < 6:
					exemplos.append("%s Nv.%d status %s" % [especie, nivel, sup.ataque_id])
			if sup == null and not outros.is_empty():
				sem_super_com_ofensivo += 1
				if exemplos.size() < 6:
					exemplos.append("%s Nv.%d sem super, há %s" % [especie, nivel, outros[0]])
			if sup != null and inst.golpe_super == inst.golpe_rapido:
				super_igual_rapido += 1
			if sup != null and DanoEstimado.contra_alvo_neutro(inst, sup.ataque_id) <= 0.0:
				dano_zero += 1
	var detalhe := " | ".join(exemplos)
	assert_gt(total, 5000)
	assert_eq(status_no_super, 0, "super de status: %s" % detalhe)
	assert_eq(sem_super_com_ofensivo, 0, "sem super apesar de haver ofensivo: %s" % detalhe)
	assert_eq(super_igual_rapido, 0, "super igual ao rápido")
	assert_eq(dano_zero, 0, "super de dano zero (dano silencioso)")


func test_tres_iniciais_nv4_tem_super_de_dano() -> void:
	for especie: String in INICIAIS:
		var inst := CreatureInstance.new(especie, 4)
		var sup := AttackRegistry.get_ataque(inst.golpe_super)
		assert_not_null(sup, "%s Nv.4 tem super" % especie)
		if sup == null:
			continue
		assert_true(sup.eh_dano(), "%s Nv.4: super %s é de dano" % [especie, sup.ataque_id])
		assert_ne(inst.golpe_super, inst.golpe_rapido, especie)


func test_inicial_nv4_usa_o_super_em_batalha_e_tira_vida() -> void:
	for especie: String in INICIAIS:
		var jogador := CreatureInstance.new(especie, 4)
		var alvo := CreatureInstance.new("rattata", 12)
		var equipe: Array[CreatureInstance] = [jogador]
		var batalha := BattleService.new(equipe, alvo, _rng())
		batalha.somar_energia(jogador, BattleService.ENERGIA_MAXIMA)
		assert_true(batalha.pode_usar_super(0), "%s: super habilitado com energia" % especie)
		var vida_antes := alvo.vida_atual
		batalha.executar_turno({"tipo": "super"}, {"tipo": "nada"})
		assert_lt(alvo.vida_atual, vida_antes, "%s: o super tirou vida" % especie)


func test_reserva_paga_a_energia_da_faixa_de_super_e_nunca_a_de_rapido() -> void:
	var inst := CreatureInstance.new("charmander", 4)
	var sup := AttackRegistry.get_ataque(inst.golpe_super)
	assert_true(sup.eh_rapido(), "no Nv.4 o super de reserva vem da faixa de rápido")
	assert_eq(sup.custo_como_super(), 35, "faixa de super de poder <= 80")
	var jogador := inst
	var alvo := CreatureInstance.new("rattata", 12)
	var equipe: Array[CreatureInstance] = [jogador]
	var batalha := BattleService.new(equipe, alvo, _rng())
	assert_eq(batalha.custo_do_super(0), 35)
	batalha.somar_energia(jogador, 34)
	assert_false(batalha.pode_usar_super(0), "34 < 35")
	batalha.somar_energia(jogador, 1)
	assert_true(batalha.pode_usar_super(0))
	batalha.executar_turno({"tipo": "super"}, {"tipo": "nada"})
	assert_eq(batalha.energia_do_lado(0), 0, "gastou 35 e não ganhou do rápido")


func test_sem_golpe_de_dano_alem_do_rapido_super_vazio_e_aprende_no_nivel() -> void:
	var sem_super := 0
	var com_nivel := 0
	var sem_nivel := 0
	for especie: String in CatalogoPokemon.especies():
		for nivel: int in NIVEIS:
			var inst := CreatureInstance.new(especie, nivel)
			if inst.golpe_super != "":
				continue
			sem_super += 1
			assert_true(_ofensivos_fora_do_rapido(inst).is_empty(), "%s Nv.%d" % [especie, nivel])
			var aprende := inst.nivel_do_proximo_golpe_ofensivo()
			if nivel == 4 and sem_super <= 400:
				print("B004|desabilitado Nv.4: %s aprende no Nv. %d" % [especie, aprende])
			if aprende > 0:
				com_nivel += 1
				assert_gt(aprende, nivel, especie)
				assert_eq(
					HudBatalha.texto_sem_super(aprende),
					"Super ataque:\naprende no Nv. %d" % aprende
				)
			else:
				sem_nivel += 1
				assert_eq(HudBatalha.texto_sem_super(0), "Super ataque:\nsem super ataque")
			var alvo := CreatureInstance.new("rattata", 12)
			var equipe: Array[CreatureInstance] = [inst]
			var batalha := BattleService.new(equipe, alvo, _rng())
			batalha.somar_energia(inst, BattleService.ENERGIA_MAXIMA)
			assert_false(batalha.pode_usar_super(0), "%s Nv.%d desabilitado" % [especie, nivel])
	print("B004|sem super: %d (com nível: %d, sem nível: %d)" % [sem_super, com_nivel, sem_nivel])
	assert_gt(sem_super, 0, "existe ao menos um caso desabilitado para capturar")


func test_na_queda_o_super_nunca_bate_mais_fraco_que_o_rapido() -> void:
	var casos := 0
	var fracos := 0
	var exemplos: Array[String] = []
	for especie: String in CatalogoPokemon.especies():
		for nivel: int in NIVEIS:
			var inst := CreatureInstance.new(especie, nivel)
			if inst.golpe_super == "" or inst.golpe_rapido == "":
				continue
			if not inst.golpes_super_ofensivos().is_empty():
				continue
			casos += 1
			var d_super := DanoEstimado.contra_alvo_neutro(inst, inst.golpe_super)
			var d_rapido := DanoEstimado.contra_alvo_neutro(inst, inst.golpe_rapido)
			if d_super < d_rapido - 0.0001:
				fracos += 1
				if exemplos.size() < 6:
					exemplos.append(
						(
							"%s Nv.%d: super %s %.1f < rápido %s %.1f"
							% [
								especie,
								nivel,
								inst.golpe_super,
								d_super,
								inst.golpe_rapido,
								d_rapido
							]
						)
					)
	print("B004|casos de queda com os dois golpes: %d, super mais fraco: %d" % [casos, fracos])
	assert_gt(casos, 100)
	assert_eq(fracos, 0, " | ".join(exemplos))


func test_charmander_nv4_super_ember_rapido_scratch() -> void:
	var inst := CreatureInstance.new("charmander", 4)
	assert_eq(inst.golpe_super, "ember")
	assert_eq(inst.golpe_rapido, "scratch")


func test_atualizar_e_idempotente_na_queda() -> void:
	var inst := CreatureInstance.new("charmander", 4)
	var antes := [inst.golpe_rapido, inst.golpe_super]
	inst.atualizar_golpes_equipados()
	assert_eq([inst.golpe_rapido, inst.golpe_super], antes)
