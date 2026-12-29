extends GutTest
## Consolidação 2, B-003 (R2.4-2): entre os supers OFENSIVOS, o melhor é o de
## maior dano efetivo pela fórmula existente (CalculoDano via DanoEstimado,
## alvo neutro de mesmo nível); empate = menor energia, depois menor recarga,
## depois o id. Status continua por último e, sem super ofensivo, nada muda
## (B-004 aguarda decisão). Nenhuma proporção fixa entre super e rápido: a
## faixa de cada golpe (AttackDef.regra_go) não muda.

const NIVEIS: Array[int] = [4, 20, 50]


func _dano(inst: CreatureInstance, golpe_id: String) -> float:
	return DanoEstimado.contra_alvo_neutro(inst, golpe_id)


func _em_ordem(inst: CreatureInstance, a: String, b: String) -> bool:
	var da := _dano(inst, a)
	var db := _dano(inst, b)
	if da != db:
		return da > db
	var ga := AttackRegistry.get_ataque(a)
	var gb := AttackRegistry.get_ataque(b)
	if ga.energia != gb.energia:
		return ga.energia < gb.energia
	if ga.recarga != gb.recarga:
		return ga.recarga < gb.recarga
	return a < b


func test_fisico_forte_vence_especial_de_mais_poder_pelo_dano_efetivo() -> void:
	## Lilligant de Hisui: Ataque alto. Energy Ball (90, especial) tinha mais
	## "poder com STAB"; Leaf Blade (90, físico) causa mais dano de verdade.
	var lilligant := CreatureInstance.new("lilligant_hisui", 4)
	assert_true(lilligant.golpes_super_possiveis().has("energy_ball"))
	assert_gt(_dano(lilligant, "leaf_blade"), _dano(lilligant, "energy_ball"))
	assert_eq(lilligant.golpe_super, "leaf_blade")


func test_lista_de_supers_segue_dano_energia_recarga_e_id() -> void:
	var especies := CatalogoPokemon.especies().keys()
	especies.sort()
	var conferidos := 0
	for nivel: int in NIVEIS:
		for i in range(0, especies.size(), 7):
			var inst := CreatureInstance.new(String(especies[i]), nivel)
			var lista := inst.golpes_super_possiveis()
			for j in range(lista.size() - 1):
				assert_true(
					_em_ordem(inst, lista[j], lista[j + 1]),
					"%s Nv.%d: %s antes de %s" % [especies[i], nivel, lista[j], lista[j + 1]]
				)
				conferidos += 1
	assert_gt(conferidos, 100)


func test_super_equipado_e_o_ofensivo_de_maior_dano_em_todo_o_catalogo() -> void:
	var fora := 0
	var exemplos: Array[String] = []
	for especie: String in CatalogoPokemon.especies():
		for nivel: int in [20, 50]:
			var inst := CreatureInstance.new(especie, nivel)
			var sup := AttackRegistry.get_ataque(inst.golpe_super)
			if sup == null or not sup.eh_dano():
				continue
			for golpe_id: String in inst.golpes_super_possiveis():
				if _dano(inst, golpe_id) > _dano(inst, inst.golpe_super):
					fora += 1
					if exemplos.size() < 5:
						exemplos.append("%s Nv.%d %s" % [especie, nivel, golpe_id])
					break
	assert_eq(fora, 0, "fora de ordem: %s" % ", ".join(exemplos))


func test_status_fica_depois_dos_ofensivos_e_sozinho_nao_muda() -> void:
	var charmander := CreatureInstance.new("charmander", 5)
	assert_ne(charmander.golpe_super, "growl", "status nunca ocupa a vaga do super (C2)")
	assert_true(AttackRegistry.get_ataque(charmander.golpe_super).eh_dano(), "reserva ofensiva")
	charmander.ganhar_xp(50000)
	var lista := charmander.golpes_super_possiveis()
	var viu_status := false
	for golpe_id: String in lista:
		var dano := AttackRegistry.get_ataque(golpe_id).eh_dano()
		if not dano:
			viu_status = true
		assert_false(dano and viu_status, "%s depois de um status" % golpe_id)
	assert_true(AttackRegistry.get_ataque(charmander.golpe_super).eh_dano())


func test_faixas_rapido_e_super_nao_mudam() -> void:
	for especie: String in ["charmander", "pikachu", "lilligant_hisui", "dugtrio", "ampharos"]:
		var inst := CreatureInstance.new(especie, 30)
		for golpe_id: String in inst.golpes_super_possiveis():
			assert_true(AttackRegistry.get_ataque(golpe_id).eh_super(), golpe_id)
		for golpe_id: String in inst.golpes_rapidos_possiveis():
			assert_true(AttackRegistry.get_ataque(golpe_id).eh_rapido(), golpe_id)


func test_estimativa_usa_a_formula_existente_sem_sorteio() -> void:
	var charmander := CreatureInstance.new("charmander", 20)
	var golpe := AttackRegistry.get_ataque("fire_fang")
	var alvo := DanoEstimado.AlvoNeutro.new(charmander)
	assert_eq(alvo.tipos(), [] as Array[String], "alvo sem tipo: efetividade 1,0")
	assert_eq(alvo.stat("def"), alvo.stat("spd"), "defesas iguais")
	var esperado := CalculoDano.calcular(charmander, alvo, golpe, 1.0, 1.0, "", false, 1.0, 1.0)
	assert_almost_eq(_dano(charmander, "fire_fang"), esperado * golpe.precisao / 100.0, 0.001)
	charmander.status = "queimado"
	assert_almost_eq(
		_dano(charmander, "fire_fang"), esperado * golpe.precisao / 100.0, 0.001, "sem queimadura"
	)
	assert_eq(charmander.status, "queimado", "estado devolvido")
	assert_eq(_dano(charmander, "growl"), 0.0, "status não causa dano")
