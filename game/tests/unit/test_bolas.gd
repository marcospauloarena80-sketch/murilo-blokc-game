extends GutTest
## As 48 Poké Bolas do Cobblemon e suas regras (ADR-060).


func _alvo(especie: String, nivel: int = 10) -> CreatureInstance:
	return CreatureInstance.new(especie, nivel)


func test_48_bolas_todas_com_item_e_icone() -> void:
	assert_eq(Bolas.ids().size(), 48)
	for id: String in Bolas.ids():
		var def := ItemRegistry.get_item(id)
		assert_not_null(def, id)
		if def != null:
			assert_true(def.eh_bola, id)
		assert_true(IconesItens.NOMES.has(id), id)


func test_bolas_fixas_mantem_os_valores_antigos() -> void:
	assert_eq(CaptureService.bonus_da_bola("poke_bola"), 1.0)
	assert_eq(CaptureService.bonus_da_bola("grande_bola"), 1.5)
	assert_eq(CaptureService.bonus_da_bola("ultra_bola"), 2.0)
	assert_eq(CaptureService.bonus_da_bola("bola_mestra"), 255.0)
	assert_eq(CaptureService.bonus_da_bola("bola_antiga_origem"), 255.0)


func test_regras_condicionais() -> void:
	var alvo := _alvo("pikachu", 10)
	assert_eq(Bolas.multiplicador("bola_rapida", alvo, {"turno": 0}), 5.0)
	assert_eq(Bolas.multiplicador("bola_rapida", alvo, {"turno": 2}), 1.0)
	assert_almost_eq(Bolas.multiplicador("bola_cronometro", alvo, {"turno": 5}), 2.5, 0.001)
	assert_eq(Bolas.multiplicador("bola_cronometro", alvo, {"turno": 50}), 4.0)
	assert_eq(Bolas.multiplicador("bola_crepusculo", alvo, {"noite": true}), 3.0)
	assert_eq(Bolas.multiplicador("bola_crepusculo", alvo, {"noite": true, "caverna": true}), 3.5)
	assert_eq(Bolas.multiplicador("bola_crepusculo", alvo, {}), 1.0)
	assert_eq(Bolas.multiplicador("bola_repeticao", alvo, {"ja_capturada": true}), 3.5)
	assert_almost_eq(Bolas.multiplicador("bola_ninho", alvo, {}), 3.1, 0.001)
	assert_eq(Bolas.multiplicador("bola_nivel", alvo, {"maior_nivel_equipe": 45}), 4.0)
	assert_eq(Bolas.multiplicador("bola_nivel", alvo, {"maior_nivel_equipe": 25}), 3.0)
	assert_eq(Bolas.multiplicador("bola_nivel", alvo, {"maior_nivel_equipe": 11}), 2.0)
	assert_eq(Bolas.multiplicador("bola_pesada", alvo, {"peso_hg": 3500.0}), 4.0)
	assert_eq(Bolas.multiplicador("bola_parque", alvo, {"habitat": "floresta_cubica"}), 2.5)
	assert_eq(Bolas.multiplicador("bola_safari", alvo, {"fora_de_batalha": true}), 1.5)
	assert_eq(Bolas.multiplicador("bola_mergulho", alvo, {"na_agua": true}), 3.5)


func test_bola_rede_em_agua_e_sonho_em_quem_dorme() -> void:
	var magikarp := _alvo("magikarp", 5)
	assert_eq(Bolas.multiplicador("bola_rede", magikarp, {}), 3.0)
	assert_eq(Bolas.multiplicador("bola_rede", _alvo("pikachu"), {}), 1.0)
	var dormindo := _alvo("pikachu")
	dormindo.status = "dormindo"
	assert_eq(Bolas.multiplicador("bola_sonho", dormindo, {}), 4.0)


func test_efeitos_depois_da_captura() -> void:
	var a := _alvo("pikachu")
	a.amizade = 70
	Bolas.aplicar_pos_captura("bola_amiga", a)
	assert_eq(a.amizade, 150)
	assert_eq(a.bola_captura, "bola_amiga")
	var b := _alvo("pikachu")
	b.vida_atual = 1
	Bolas.aplicar_pos_captura("bola_cura", b)
	assert_eq(b.vida_atual, b.vida_maxima_efetiva())
	assert_eq(CreatureInstance.carregar_serializado(b.serializar()).bola_captura, "bola_cura")


func test_superficie_tem_faixa_e_botao() -> void:
	var topo := Bolas.cor_da_superficie("poke_bola", Vector3.UP)
	var baixo := Bolas.cor_da_superficie("poke_bola", Vector3.DOWN)
	assert_ne(topo, baixo)
	assert_eq(
		Bolas.cor_da_superficie("poke_bola", Vector3(0, 0.05, 0.999).normalized()),
		Color.html("f4f4f4")
	)
	assert_gt(PokebolaVoxel.malha("ultra_bola").get_surface_count(), 0)
