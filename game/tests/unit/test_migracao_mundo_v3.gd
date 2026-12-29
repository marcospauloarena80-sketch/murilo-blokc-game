extends GutTest
## F-016/F-018 (Proposta A): save v2 -> v3 (zonas de 368) e a volta v3 -> v2.
## Nada se perde por construção; qualquer item sem mapa ABORTA e o original
## fica como estava. Usa o recorte do save real do dono (F-015, só posições de
## blocos, baús, jogador e respawn) e saves sintéticos em cada zona.

const FIXTURE: String = "res://tests/fixtures/save_f015_mundo.json"
const EXT: int = 208
const BAU: int = 8


func before_each() -> void:
	Zonas.usar_geometria(0)


func after_each() -> void:
	Zonas.usar_geometria(0)


func _real() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))


func _z_antigo(n: int) -> int:
	return -48 - 160 * (n - 2)


## Meio da zona n (geometria antiga), longe de muros e de prédios.
func _z_meio(n: int) -> int:
	if n == 1:
		return 120
	if n == 2:
		return -20
	return _z_antigo(n) + 100


func _sintetico(zona: int) -> Dictionary:
	var z := _z_meio(zona)
	return {
		"seed": 2194927493,
		"schema_version": 2,
		"delta_blocos": {"10,30,%d" % z: 0, "11,30,%d" % z: 7, "12,31,%d" % (z + 1): BAU},
		"baus":
		{
			"12,31,%d" % (z + 1): [{"item_id": "tabua", "quantidade": 51}, {}, {}],
			"20,31,%d" % z: [{}, {}],
		},
		"jogador_posicao": [10.5, 31.0, float(z) + 0.5],
		"ponto_respawn": [64.0, 45.0, 64.0],
		"campanha": {"sequencia": Campanha.gerar_sequencia(2194927493), "doces": {"charmander": 7}},
	}


func _sem_meta(d: Dictionary) -> Dictionary:
	var c := d.duplicate(true)
	c.erase("migracao_v3")
	c.erase("schema_version")
	return c


func _migrar(d: Dictionary) -> Dictionary:
	return MigracaoSave.v2_para_v3(d)


# --- save real do dono (F-015) -------------------------------------------------


func test_save_real_contagens_por_zona_antes_e_depois_sem_perda() -> void:
	var real := _real()
	var r := _migrar(real)
	assert_true(r["ok"], str(r["erros"]))
	var antes: Dictionary = r["antes"]
	var depois: Dictionary = r["depois"]
	assert_eq(antes["total_edicoes"], 450)
	assert_eq(depois["total_edicoes"], 450, "o relatório separa o que a migração acrescentou")
	assert_eq(
		depois["adicionadas_pela_migracao"],
		(r["dados"]["migracao_v3"]["adicionados"] as Array).size()
	)
	for n: int in [1, 2, 3, 4]:
		assert_eq(
			depois["zonas"][n]["edicoes"], antes["zonas"][n]["edicoes"], "edições zona %d" % n
		)
		assert_eq(depois["zonas"][n]["baus"], antes["zonas"][n]["baus"], "baús zona %d" % n)
		assert_eq(depois["zonas"][n]["itens"], antes["zonas"][n]["itens"], "itens zona %d" % n)
	assert_eq(antes["zonas"][1]["edicoes"], 262 + 0)
	assert_eq(antes["zonas"][2]["edicoes"], 61)
	assert_eq(antes["zonas"][3]["edicoes"], 78)
	assert_eq(antes["zonas"][4]["edicoes"], 49)
	assert_eq(antes["total_baus"], 13)
	assert_eq(depois["total_baus"], 13)
	assert_eq(antes["total_itens"], 108)
	assert_eq(depois["total_itens"], 108)
	assert_eq(r["perdas"], 0)


func test_save_real_bau_dos_108_itens_mantem_os_itens_no_lugar_deslocado() -> void:
	var real := _real()
	var r := _migrar(real)
	var dados: Dictionary = r["dados"]
	assert_true(dados["baus"].has("69,31,%d" % (-190 - EXT)), "baú deslocado 208 ao norte")
	assert_false(dados["baus"].has("69,31,-190"))
	var itens := 0
	for slot: Dictionary in dados["baus"]["69,31,%d" % (-190 - EXT)]:
		itens += int(slot.get("quantidade", 0))
	assert_eq(itens, 108)
	assert_eq(dados["baus"]["69,31,%d" % (-190 - EXT)], real["baus"]["69,31,-190"])
	assert_eq(int(dados["delta_blocos"]["69,31,%d" % (-190 - EXT)]), BAU, "bloco do baú reposto")


func test_save_real_zona_4_desloca_416() -> void:
	var real := _real()
	var dados: Dictionary = _migrar(real)["dados"]
	for chave: String in real["baus"]:
		var p := chave.split(",")
		var z := int(p[2])
		if z <= -209 and z >= -368:
			var novo := "%s,%s,%d" % [p[0], p[1], z - 2 * EXT]
			assert_true(dados["baus"].has(novo), "baú da zona 4 %s -> %s" % [chave, novo])


func test_save_real_posicoes_do_jogador_intactas_na_zona_2_e_1() -> void:
	var real := _real()
	var dados: Dictionary = _migrar(real)["dados"]
	assert_eq(dados["jogador_posicao"], real["jogador_posicao"], "zona 2 não se move")
	assert_eq(dados["ponto_respawn"], real["ponto_respawn"], "zona 1 não se move")


func test_save_real_ida_e_volta_devolve_o_original_exato() -> void:
	var real := _real()
	var ida := _migrar(real)
	assert_true(ida["ok"])
	assert_eq(int(ida["dados"]["schema_version"]), 3)
	var volta := MigracaoSave.v3_para_v2(ida["dados"])
	assert_true(volta["ok"], str(volta["erros"]))
	assert_eq(int(volta["dados"]["schema_version"]), 2)
	assert_eq(_sem_meta(volta["dados"]), _sem_meta(real), "v2 -> v3 -> v2 idêntico")
	assert_false(volta["dados"].has("migracao_v3"))


func test_original_nao_e_alterado() -> void:
	var real := _real()
	var copia := real.duplicate(true)
	_migrar(real)
	assert_eq(real, copia)


# --- saves sintéticos em cada zona ---------------------------------------------


func test_ida_e_volta_com_edicao_bau_e_jogador_em_cada_zona() -> void:
	for n in range(1, Zonas.ULTIMA_ZONA + 1):
		var original := _sintetico(n)
		var ida := _migrar(original)
		assert_true(ida["ok"], "zona %d: %s" % [n, ida["erros"]])
		var z := _z_meio(n)
		var desloc := Zonas.deslocamento_da_zona(n)
		var d: Dictionary = ida["dados"]
		assert_true(d["delta_blocos"].has("10,30,%d" % (z - desloc)), "zona %d: edição" % n)
		assert_eq(int(d["delta_blocos"]["11,30,%d" % (z - desloc)]), 7)
		assert_true(d["baus"].has("12,31,%d" % (z + 1 - desloc)), "zona %d: baú" % n)
		assert_true(d["baus"].has("20,31,%d" % (z - desloc)), "zona %d: baú vazio" % n)
		assert_almost_eq(float(d["jogador_posicao"][2]), float(z) + 0.5 - desloc, 0.001)
		assert_eq(d["campanha"]["doces"], {"charmander": 7}, "zona %d: doces intactos" % n)
		var volta := MigracaoSave.v3_para_v2(d)
		assert_true(volta["ok"], "volta zona %d: %s" % [n, volta["erros"]])
		assert_eq(_sem_meta(volta["dados"]), _sem_meta(original), "zona %d: ida e volta" % n)
		assert_eq(ida["perdas"], 0)


func test_pontos_de_uma_zona_nao_vazam_para_outra() -> void:
	for n in range(3, Zonas.ULTIMA_ZONA + 1):
		var d: Dictionary = _migrar(_sintetico(n))["dados"]
		var rel := MigracaoSave.relatorio(d, 3)
		assert_eq(rel["zonas"][n]["edicoes"], 3)
		assert_eq(rel["pontos"]["jogador"], n)


# --- abortar, nunca perder -----------------------------------------------------


func test_chave_malformada_aborta_e_deixa_o_original() -> void:
	var d := _sintetico(3)
	d["delta_blocos"]["x,y"] = 1
	var copia := d.duplicate(true)
	var r := _migrar(d)
	assert_false(r["ok"])
	assert_false((r["erros"] as Array).is_empty())
	assert_eq(d, copia, "original intacto")
	assert_eq(r["dados"], {}, "nada migrado devolvido")


func test_edicao_fora_do_mundo_aborta() -> void:
	var d := _sintetico(3)
	d["delta_blocos"]["10,30,%d" % (Zonas.z_minimo() - 1000)] = 0
	assert_false(_migrar(d)["ok"])


func test_bau_com_itens_sobre_bloco_quebrado_aborta() -> void:
	## Baú com itens cujo bloco está registrado como ar: inconsistência que o
	## deslocamento não resolve sozinho.
	var d := _sintetico(4)
	var z := _z_meio(4) + 1
	d["delta_blocos"]["12,31,%d" % z] = 0
	assert_false(_migrar(d)["ok"])


func test_posicao_do_jogador_invalida_aborta() -> void:
	var d := _sintetico(3)
	d["jogador_posicao"] = [1.0, "a", 3.0]
	assert_false(_migrar(d)["ok"])


func test_save_ja_v3_nao_e_migrado_de_novo() -> void:
	var ida := _migrar(_sintetico(3))
	assert_false(_migrar(ida["dados"])["ok"], "v3 não passa pelo passo v2 -> v3")


# --- baús dentro de prédio removido; relatório ---------------------------------


func test_bau_com_itens_dentro_do_ginasio_antigo_ganha_bloco_e_apoio() -> void:
	## Pedra antigo: x 51..77, z 6..41 (zona 2, sem deslocamento).
	var d := _sintetico(2)
	d["baus"]["60,34,20"] = [{"item_id": "pedra", "quantidade": 9}]
	var r := _migrar(d)
	assert_true(r["ok"], str(r["erros"]))
	assert_eq(int(r["dados"]["delta_blocos"]["60,34,20"]), BAU)
	assert_true((r["dados"]["migracao_v3"]["adicionados"] as Array).has("60,34,20"))
	var volta := MigracaoSave.v3_para_v2(r["dados"])
	assert_true(volta["ok"])
	assert_false(volta["dados"]["delta_blocos"].has("60,34,20"), "a volta tira o bloco reposto")
	assert_eq(_sem_meta(volta["dados"]), _sem_meta(d))


func test_bau_vazio_sem_bloco_apenas_acompanha_o_deslocamento() -> void:
	var d := _sintetico(3)
	d["baus"]["46,31,%d" % (_z_meio(3) + 5)] = [{}, {}]
	var r := _migrar(d)
	assert_true(r["ok"])
	assert_true(r["dados"]["baus"].has("46,31,%d" % (_z_meio(3) + 5 - EXT)))
	assert_false(r["dados"]["delta_blocos"].has("46,31,%d" % (_z_meio(3) + 5 - EXT)))


func test_edicao_na_pegada_do_predio_antigo_e_mantida_e_listada() -> void:
	var d := _sintetico(3)
	var z := _z_antigo(3) + 40  ## zona 3: prédio antigo em z (-192 .. -122)
	d["delta_blocos"]["50,40,%d" % z] = 12
	var r := _migrar(d)
	assert_true(r["ok"])
	assert_eq(int(r["dados"]["delta_blocos"]["50,40,%d" % (z - EXT)]), 12)
	assert_true((r["relatorio_predios"]["edicoes"] as Array).has("50,40,%d" % z))


# --- volta com conteúdo da faixa nova ------------------------------------------


func test_volta_recusa_perder_construcao_feita_na_faixa_nova() -> void:
	var ida := _migrar(_sintetico(3))
	var d: Dictionary = ida["dados"]
	d["delta_blocos"]["30,31,%d" % (Zonas.z_da_divisa(3) + 20)] = 7  ## faixa nova da zona 3
	var volta := MigracaoSave.v3_para_v2(d)
	assert_false(volta["ok"], "sem lugar no mundo antigo: não descarta calado")
	assert_eq(volta["dados"], {})
	var forcada := MigracaoSave.v3_para_v2(d, true)
	assert_true(forcada["ok"])
	assert_eq(forcada["perdas"], 1, "descarte explícito e contado")
