extends GutTest
## Ver docs/01-GDD.md §10 (captura) e docs/07-DECISOES.md ADR-040 (D16):
## fórmula oficial com taxa de captura da espécie, bônus da bola e de status.


func test_chance_maior_com_vida_baixa() -> void:
	var alvo := CreatureInstance.new("budew", 5)
	var chance_hp_cheio := CaptureService.chance_de_captura(alvo, 1.0)
	alvo.vida_atual = 1
	var chance_hp_baixo := CaptureService.chance_de_captura(alvo, 1.0)
	assert_gt(chance_hp_baixo, chance_hp_cheio)


func test_chance_com_vida_cheia_segue_a_formula_oficial() -> void:
	## Vida cheia: a = taxa / 3 = 255 / 3 = 85; chance = (85 / 255) ^ 0,75.
	var alvo := CreatureInstance.new("budew", 5)
	assert_eq(alvo.especie_def().taxa_captura, 255)
	assert_almost_eq(CaptureService.valor_modificado(alvo, 1.0), 85.0, 0.001)
	assert_almost_eq(CaptureService.chance_de_captura(alvo, 1.0), pow(1.0 / 3.0, 0.75), 0.0001)


func test_chance_fica_entre_zero_e_um_para_toda_especie() -> void:
	for especie_id: String in CreatureRegistry.todos_os_ids():
		var alvo := CreatureInstance.new(especie_id, 50)
		var cheio := CaptureService.chance_de_captura(alvo, 1.0)
		alvo.vida_atual = 0  ## a fórmula trata vida 0 como 1 (nunca passa de 100%)
		var vazio := CaptureService.chance_de_captura(alvo, 1.0)
		assert_gt(cheio, 0.0, especie_id)
		assert_lte(vazio, 1.0, especie_id)
		assert_gte(vazio, cheio, especie_id)


func test_especie_rara_e_mais_dificil_de_capturar() -> void:
	## Charmander (taxa 45) contra Budew (taxa 255), mesmo nível e vida cheia.
	var raro := CreatureInstance.new("charmander", 5)
	var comum := CreatureInstance.new("budew", 5)
	assert_lt(
		CaptureService.chance_de_captura(raro, 1.0), CaptureService.chance_de_captura(comum, 1.0)
	)


func test_bola_melhor_aumenta_a_chance() -> void:
	var alvo := CreatureInstance.new("charmander", 10)
	var poke := CaptureService.chance_de_captura(alvo, CaptureService.bonus_da_bola("poke_bola"))
	var grande := CaptureService.chance_de_captura(
		alvo, CaptureService.bonus_da_bola("grande_bola")
	)
	var ultra := CaptureService.chance_de_captura(alvo, CaptureService.bonus_da_bola("ultra_bola"))
	assert_gt(grande, poke)
	assert_gt(ultra, grande)


func test_bola_mestra_nunca_falha() -> void:
	var lendario := CreatureInstance.new("zapdos", 70)  ## taxa de captura 3
	var bonus := CaptureService.bonus_da_bola("bola_mestra")
	assert_eq(CaptureService.chance_de_captura(lendario, bonus), 1.0)
	assert_true(CaptureService.tentar_capturar(lendario, bonus, 0.999))


func test_status_aumenta_a_chance() -> void:
	var alvo := CreatureInstance.new("charmander", 10)
	var normal := CaptureService.chance_de_captura(alvo, 1.0)
	alvo.status = "paralisado"
	var paralisado := CaptureService.chance_de_captura(alvo, 1.0)
	alvo.status = "dormindo"
	var dormindo := CaptureService.chance_de_captura(alvo, 1.0)
	assert_gt(paralisado, normal)
	assert_gt(dormindo, paralisado)


func test_bonus_e_identificacao_das_bolas() -> void:
	assert_true(CaptureService.eh_bola("poke_bola"))
	assert_true(CaptureService.eh_bola("grande_bola"))
	assert_false(CaptureService.eh_bola("pocao_cura"))
	assert_eq(CaptureService.bonus_da_bola("poke_bola"), 1.0)
	assert_eq(CaptureService.bonus_da_bola("grande_bola"), 1.5)
	assert_eq(CaptureService.bonus_da_bola("item_que_nao_existe"), 1.0)


func test_tentar_capturar_usa_hp_atual_da_instancia() -> void:
	var alvo := CreatureInstance.new("budew", 5)
	alvo.vida_atual = 1  # quase desmaiado -> chance alta
	assert_gt(CaptureService.chance_de_captura(alvo, 1.0), 0.9)
	assert_true(CaptureService.tentar_capturar(alvo, 1.0, 0.05))


func test_tentar_capturar_compara_o_sorteio_com_a_chance() -> void:
	var alvo := CreatureInstance.new("budew", 5)
	# vida cheia -> chance ~0,44
	var chance := CaptureService.chance_de_captura(alvo, 1.0)
	assert_true(CaptureService.tentar_capturar(alvo, 1.0, chance - 0.001))
	assert_false(CaptureService.tentar_capturar(alvo, 1.0, chance + 0.001))
	assert_false(CaptureService.tentar_capturar(alvo, 1.0, 0.99))
