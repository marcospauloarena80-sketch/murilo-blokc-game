extends GutTest
## Jornada dos 18 ginásios (ADR-061): zonas encadeadas ao norte na ordem da
## campanha, muro com portão entre cada par, cada zona só alcançável depois
## da anterior, prédio com líder e palco em cada uma, terreno do tema e fauna
## da zona. Tudo em 3 sementes.

const SEMENTES: Array[int] = [1234, 777, 20261108]


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)


func after_each() -> void:
	Zonas.fixar_semente(-1)
	GameState.modo = GameState.MODO_AVENTURA
	GameState.reiniciar_para_novo_jogo()


func _usar(semente: int) -> void:
	GameState.seed_atual = semente
	GameState.campanha.iniciar(Campanha.FACIL, semente)


func test_ordem_do_mundo_e_a_sequencia_da_campanha() -> void:
	for semente: int in SEMENTES:
		_usar(semente)
		var ordem := Zonas.ordem_do_mundo()
		assert_eq(ordem, GameState.campanha.sequencia, "semente %d" % semente)
		assert_eq(ordem.size(), Zonas.ULTIMA_ZONA)
		assert_eq(Zonas.tipo_da_zona(1), "normal")
		assert_eq(Zonas.tipo_da_zona(2), "rock")


func test_zonas_em_faixas_encadeadas_para_o_norte() -> void:
	for semente: int in SEMENTES:
		_usar(semente)
		for n in range(1, Zonas.ULTIMA_ZONA):
			var z := Zonas.z_da_divisa(n)
			assert_eq(Zonas.zona_de(64.0, float(z)), n, "muro %d fica na zona %d" % [n, n])
			assert_eq(Zonas.zona_de(64.0, float(z - 1)), n + 1, "ao norte do muro %d" % n)
			assert_lt(Zonas.z_da_divisa(n + 1), z, "muro %d ao norte do %d" % [n + 1, n])
		## Os muros da jornada caem em borda de chunk: chunk inteiro numa zona.
		for n in range(2, Zonas.ULTIMA_ZONA + 1):
			assert_eq(posmod(Zonas.z_da_divisa(n), ChunkData.SIZE_H), 0, "muro %d" % n)


func test_cada_zona_so_abre_depois_da_anterior() -> void:
	for semente: int in SEMENTES:
		_usar(semente)
		var vencidos := GameState.campanha.ginasios_vencidos
		assert_eq(Zonas.zona_maxima_aberta(), 1, "início: só a zona 1")
		## Vencer o líder de uma zona mais adiante não abre nada.
		vencidos.append(Zonas.tipo_da_zona(5))
		assert_eq(Zonas.zona_maxima_aberta(), 1, "fora de ordem não abre")
		vencidos.clear()
		for k in range(1, Zonas.ULTIMA_ZONA):
			assert_false(Zonas.divisa_aberta(k), "muro %d fechado" % k)
			vencidos.append(Zonas.tipo_da_zona(k))
			assert_true(Zonas.divisa_aberta(k), "muro %d abre com o líder da zona %d" % [k, k])
			assert_eq(Zonas.zona_maxima_aberta(), k + 1)
		assert_false(Zonas.divisa_aberta(Zonas.ULTIMA_ZONA), "fim da jornada nunca abre")
		assert_eq(Zonas.zona_maxima_aberta(), Zonas.ULTIMA_ZONA)


func test_criativo_abre_todos_os_muros() -> void:
	GameState.modo = GameState.MODO_CRIATIVO
	assert_eq(Zonas.zona_maxima_aberta(), Zonas.ULTIMA_ZONA)


func test_muros_protegidos_e_ponto_de_retorno_ao_sul() -> void:
	for semente: int in SEMENTES:
		_usar(semente)
		for n in range(1, Zonas.ULTIMA_ZONA + 1):
			var z := Zonas.z_da_divisa(n)
			assert_true(Zonas.protegido(Vector3i(10, 3, z)), "muro %d sem túnel" % n)
			assert_false(Zonas.protegido(Vector3i(10, 40, z - 1)))
			var p := Zonas.ponto_de_retorno(30, n)
			assert_eq(Zonas.zona_de(p.x, p.z), n, "retorno do muro %d fica na zona %d" % [n, n])


func test_cada_ginasio_da_jornada_fica_na_sua_zona_sem_sobrepor() -> void:
	for semente: int in SEMENTES:
		_usar(semente)
		var retangulos: Dictionary = {}
		for tipo: String in PlantaGinasio.FISICOS:
			var o := PlantaGinasio.origem(tipo)
			var t := PlantaGinasio.tamanho(tipo)
			var zona := Zonas.zona_do_tipo(tipo)
			for z: int in [o.y, o.y + t.y - 1]:
				assert_eq(Zonas.zona_de(o.x, z), zona, "%s inteiro na zona %d" % [tipo, zona])
			var r := PlantaGinasio.area_com_margem(tipo)
			for outro: String in retangulos:
				assert_false(r.intersects(retangulos[outro]), "%s x %s" % [tipo, outro])
			retangulos[tipo] = r
			assert_true(o.x >= 0 and o.x + t.x <= ChunkManager.WORLD_CHUNKS_X * ChunkData.SIZE_H)
			## Nenhum muro atravessa o prédio nem a rampa dele.
			## O prédio nunca; a rampa (8) pode tocar a do muro (8) só na linha de
			## encontro, a 16 do muro (F0b: 16 + 182 + 8 de margem em 208).
			for z in range(r.position.y, r.end.y):
				if Zonas.terreno_da_divisa(o.x, z):
					assert_false(z >= o.y, "%s: muro dentro do prédio" % tipo)
					assert_eq(z, r.position.y, "%s: rampas só se encontram" % tipo)


func test_cada_ginasio_tem_lider_portoes_e_palco() -> void:
	_usar(SEMENTES[0])
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	for tipo: String in PlantaGinasio.FISICOS:
		var c := PlantaGinasio.config(tipo)
		var lider: Dictionary = {}
		for npc: Dictionary in c["npcs"]:
			if String(npc.get("arena", "")) == "ginasio_%s" % tipo:
				lider = npc
		assert_false(lider.is_empty(), "%s tem líder" % tipo)
		assert_gte(PlantaGinasio.portoes(tipo).size(), 3, "%s tem portões" % tipo)
		assert_gte((c["baus"] as Array).size(), 3, "%s tem baús" % tipo)
		var tem_loja := false
		for npc: Dictionary in c["npcs"]:
			tem_loja = tem_loja or bool(npc.get("loja", false))
		assert_true(tem_loja, "%s tem loja" % tipo)
		if tipo == "rock":
			continue  ## o Pedra (ADR-044) segue com a batalha no lugar do encontro
		## Palco da batalha do líder: dentro da arena, na frente dele.
		var p: Array = lider["pos"]
		var no_campo := PlantaGinasio.no_mundo(tipo, [p[0], int(p[1]) - 6], 0, ginasio.nivel_piso())
		var palco := ginasio.palco_da_arena("ginasio_%s" % tipo, no_campo)
		assert_false(palco.is_empty(), "%s tem palco" % tipo)


func test_equipes_dos_lideres_vem_do_catalogo() -> void:
	for tipo: String in PlantaGinasio.FISICOS:
		if tipo == "normal" or tipo == "rock":
			continue
		var c := PlantaGinasio.config(tipo)
		var ids: Array[String] = []
		for npc: Dictionary in c["npcs"]:
			var arena := String(npc.get("arena", ""))
			if arena.begins_with(Campanha.PREFIXO_INTERMEDIARIO):
				ids.append(arena.trim_prefix(Campanha.PREFIXO_INTERMEDIARIO))
		var esperados: Array[String] = []
		for treinador: Dictionary in CatalogoGinasios.intermediarios(tipo):
			esperados.append(String(treinador["id"]))
		assert_eq(ids, esperados, "%s: os treinadores de ginasios.json, na ordem" % tipo)


func _chunk_de(gerador: WorldGenerator, x: int, z: int) -> ChunkData:
	return gerador.gerar_chunk(floori(x / 16.0), floori(z / 16.0))


func test_muros_da_jornada_gerados_com_portao_fechado() -> void:
	for semente: int in SEMENTES:
		var gerador := WorldGenerator.new(semente)
		var nivel := gerador.nivel_do_vilarejo()
		var faixa: Array = Zonas.divisa()["portao_x"]
		for n in range(2, Zonas.ULTIMA_ZONA + 1):
			var z := Zonas.z_da_divisa(n)
			var x_portao := int(faixa[0]) + 1
			var chunk := _chunk_de(gerador, x_portao, z)
			var lz := posmod(z, 16)
			if n < Zonas.ULTIMA_ZONA:
				var no_portao := chunk.get_block(posmod(x_portao, 16), nivel + 1, lz)
				assert_eq(no_portao, 30, "semente %d: portão %d fechado" % [semente, n])
			else:
				## Fim da jornada: só muro, sem portão, na linha dos portões.
				var ids: Array[int] = []
				for y in range(1, 70):
					ids.append(chunk.get_block(posmod(x_portao, 16), y, lz))
				assert_true(ids.has(31), "fim da jornada é muro")
				assert_false(ids.has(30), "fim da jornada sem portão")
			var longe := _chunk_de(gerador, 3, z)
			var achou := false
			for y in range(1, 70):
				achou = achou or longe.get_block(3, y, lz) == 31
			assert_true(achou, "muro %d longe do portão" % n)


func test_terreno_com_a_cara_do_tipo() -> void:
	var esperado := {"fire": [71, 6, 72], "ice": [73, 14], "ground": [6, 76, 15], "poison": [1, 75]}
	for semente: int in SEMENTES:
		var gerador := WorldGenerator.new(semente)
		Zonas.fixar_semente(semente)
		for tipo: String in esperado:
			var zona := Zonas.zona_do_tipo(tipo)
			## Meio da faixa selvagem: entre o muro de entrada e o prédio.
			var z := Zonas.z_da_divisa(zona - 1) - 40
			var contagem := {}
			for cx in range(8):
				var chunk := gerador.gerar_chunk(cx, floori(z / 16.0))
				for lx in range(16):
					for lz in range(16):
						for y in range(70, 0, -1):
							var id := chunk.get_block(lx, y, lz)
							if BlockRegistry.e_solido(id):
								contagem[id] = int(contagem.get(id, 0)) + 1
								break
			var do_tema := 0
			for id: int in esperado[tipo]:
				do_tema += int(contagem.get(id, 0))
			assert_gt(do_tema, 16 * 16 * 8 / 2, "semente %d: chão de %s" % [semente, tipo])
		Zonas.fixar_semente(-1)


func test_bioma_da_jornada_existe_no_registro() -> void:
	for semente: int in SEMENTES:
		_usar(semente)
		for zona in range(2, Zonas.ULTIMA_ZONA + 1):
			var bioma := WorldGenerator.bioma_em(64, Zonas.z_da_divisa(zona - 1) - 20)
			assert_not_null(BiomeRegistry.get_bioma(bioma), "zona %d: %s" % [zona, bioma])


func test_geracao_deterministica_na_jornada() -> void:
	var a := WorldGenerator.new(4242).gerar_chunk(3, -40)
	WorldGenerator.new(99).gerar_chunk(3, -40)
	var b := WorldGenerator.new(4242).gerar_chunk(3, -40)
	assert_eq(a.dados(), b.dados())


func test_fauna_da_zona_e_do_tipo_e_so_primeiro_estagio() -> void:
	var especies: Dictionary = CreatureRegistry.distribuicao()["especies"]
	for tipo: String in PlantaGinasio.FISICOS:
		if tipo == "normal" or tipo == "rock":
			continue
		for periodo: String in ["dia", "noite"]:
			var lista := CreatureSpawner.especies_da_zona(tipo, periodo)
			assert_false(lista.is_empty(), "%s/%s tem fauna" % [tipo, periodo])
			for def: CreatureDef in lista:
				var dados: Dictionary = especies[def.especie_id]
				assert_true(
					String(dados["ginasio"]) == tipo or bool(dados.get("comum_global", false)),
					"%s fora da zona %s" % [def.especie_id, tipo]
				)
				assert_false(def.eh_lendario())
				assert_eq(def.estagio, 1, "%s é primeiro estágio" % def.especie_id)


func test_nivel_dos_selvagens_cresce_com_a_zona() -> void:
	var anterior := 0
	for zona in range(3, Zonas.ULTIMA_ZONA + 1):
		var faixa := Zonas.faixa_de_nivel(zona, Campanha.FACIL)
		assert_lte(faixa.x, faixa.y)
		assert_gte(faixa.x, anterior, "zona %d" % zona)
		anterior = faixa.x
	assert_gt(Zonas.faixa_de_nivel(3, Campanha.FACIL).x, 8, "acima das Colinas")
