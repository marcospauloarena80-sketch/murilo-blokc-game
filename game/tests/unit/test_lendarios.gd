extends GutTest
## Desafios lendários (docs/15-LENDARIOS.md): distribuição sem repetição pelos
## 3 grupos × 18 mundos, requisitos de desbloqueio, limite de 3 usos que não se
## contorna e registro por save que vai e volta pelo JSON.

const LABELS_FORA: Array[String] = ["ultra_beast", "paradox"]


func _campanha(dificuldade: String = Campanha.FACIL) -> Campanha:
	var campanha := Campanha.new()
	campanha.iniciar(dificuldade, 42)
	return campanha


func _um_do_grupo(dificuldade: String) -> Dictionary:
	for item: Dictionary in Lendarios.entradas():
		if String(item["dificuldade"]) == dificuldade:
			return item
	return {}


func test_todos_os_lendarios_e_miticos_oficiais_aparecem_uma_vez() -> void:
	var oficiais: Dictionary = {}
	for id: String in CatalogoPokemon.especies():
		var def: CreatureDef = CatalogoPokemon.especies()[id]
		if def.eh_lendario() and def.especie_base == id:
			oficiais[id] = true
	assert_eq(oficiais.size(), 94, "71 lendários + 23 míticos (labels do Cobblemon)")
	var vistos: Dictionary = {}
	var repetidos: Array[String] = []
	for item: Dictionary in Lendarios.entradas():
		var especie := String(item["especie"])
		if vistos.has(especie):
			repetidos.append(especie)
		vistos[especie] = true
		assert_true(oficiais.has(especie), "%s é lendário/mítico oficial" % especie)
		assert_eq(int(item["ocorrencia"]), 1)
	assert_eq(repetidos, [] as Array[String], "nenhuma espécie repetida")
	assert_eq(vistos.size(), oficiais.size(), "nenhum oficial de fora")


func test_cada_grupo_cobre_os_18_mundos_com_no_maximo_dois() -> void:
	var tipos := CatalogoGinasios.tipos()
	var tamanhos: Array[int] = []
	for dificuldade: String in Campanha.DIFICULDADES:
		var total := 0
		for tipo: String in tipos:
			var n := Lendarios.do_mundo(tipo, dificuldade).size()
			assert_between(n, 1, 2, "%s/%s" % [dificuldade, tipo])
			total += n
		tamanhos.append(total)
	assert_eq(tamanhos, [31, 31, 32] as Array[int])


func test_grupos_equilibrados_em_poder_e_raridade() -> void:
	var medias: Array[float] = []
	for dificuldade: String in Campanha.DIFICULDADES:
		var soma := 0.0
		var miticos := 0
		var itens: Array[Dictionary] = []
		for item: Dictionary in Lendarios.entradas():
			if String(item["dificuldade"]) == dificuldade:
				itens.append(item)
		for item: Dictionary in itens:
			soma += CreatureRegistry.get_creature(String(item["especie"])).soma_base()
			if String(item["classe"]) == "mitico":
				miticos += 1
		medias.append(soma / itens.size())
		assert_between(miticos, 7, 8, "míticos no grupo %s" % dificuldade)
	assert_lt(medias.max() - medias.min(), 15.0, "média de atributos-base parecida")


func test_mundo_compativel_ou_afinidade_registrada() -> void:
	for item: Dictionary in Lendarios.entradas():
		var def := CreatureRegistry.get_creature(String(item["especie"]))
		var compativel := def.tipos.has(String(item["mundo"]))
		assert_eq(bool(item["tipo_compativel"]), compativel, String(item["especie"]))
		if not compativel:
			assert_ne(String(item["afinidade"]), "", "%s explica a afinidade" % def.especie_id)


func test_ultra_beasts_e_paradoxos_ficam_fora_e_indisponiveis() -> void:
	var fora: Dictionary = Lendarios.dados()["fora_dos_grupos"]
	for label: String in LABELS_FORA:
		for especie: Variant in fora[label]:
			assert_true(Lendarios.entrada(String(especie)).is_empty(), String(especie))
			var def := CreatureRegistry.get_creature(String(especie))
			assert_eq(def.disponibilidade, "indisponivel", String(especie))


func test_catalogo_marca_os_conquistaveis_como_lendario() -> void:
	for item: Dictionary in Lendarios.entradas():
		var def := CreatureRegistry.get_creature(String(item["especie"]))
		assert_eq(def.disponibilidade, "lendario", def.especie_id)


func test_entrada_tem_os_campos_pedidos() -> void:
	for item: Dictionary in Lendarios.entradas():
		for campo: String in [
			"mundo",
			"dificuldade",
			"metodo",
			"requisito",
			"desbloqueio",
			"limite_usos",
			"registro_pokedex"
		]:
			assert_true(item.has(campo), "%s: %s" % [item["especie"], campo])
		assert_eq(int(item["limite_usos"]), Lendarios.LIMITE_USOS)
		assert_eq(String(item["requisito"]["lider_vencido"]), String(item["mundo"]))


func test_desafio_so_abre_depois_do_lider_na_mesma_dificuldade() -> void:
	var item := _um_do_grupo(Campanha.MEDIA)
	var especie := String(item["especie"])
	var mundo := String(item["mundo"])
	var facil := _campanha(Campanha.FACIL)
	facil.ginasios_vencidos.append(mundo)
	assert_string_contains(Lendarios.motivo_bloqueio(facil, especie), "Média")
	var media := _campanha(Campanha.MEDIA)
	assert_string_contains(Lendarios.motivo_bloqueio(media, especie), "líder")
	media.ginasios_vencidos.append(mundo)
	assert_eq(Lendarios.motivo_bloqueio(media, especie), "")
	Lendarios.conquistar(media.lendarios, especie, media)
	assert_eq(Lendarios.motivo_bloqueio(media, especie), "Já conquistado.")


func test_arena_do_desafio_tem_so_o_lendario_no_nivel_da_posicao() -> void:
	var item := _um_do_grupo(Campanha.DIFICIL)
	var campanha := _campanha(Campanha.DIFICIL)
	var especie := String(item["especie"])
	var arena := Lendarios.construir_arena(campanha, Lendarios.id_da_arena(especie))
	assert_not_null(arena)
	assert_false(arena.da_insignia)
	assert_eq(arena.equipe.size(), 1)
	assert_eq(String(arena.equipe[0]["especie_id"]), especie)
	var pos := campanha.posicao(String(item["mundo"]))
	assert_eq(
		int(arena.equipe[0]["nivel"]),
		mini(100, Campanha.nivel_ace(pos, Campanha.DIFICIL) + Lendarios.BONUS_NIVEL)
	)
	assert_null(Lendarios.construir_arena(campanha, "lendario_pikachu"))


func test_tres_usos_e_esgota() -> void:
	var campanha := _campanha()
	var registro := campanha.lendarios
	assert_false(Lendarios.pode_entrar_em_campo(registro, "mewtwo"), "sem ficha não luta")
	Lendarios.conquistar(registro, "mewtwo", campanha)
	for i in range(3):
		assert_true(Lendarios.pode_entrar_em_campo(registro, "mewtwo"))
		assert_false(Lendarios.registrar_uso(registro, "mewtwo").is_empty())
	assert_false(Lendarios.pode_entrar_em_campo(registro, "mewtwo"))
	assert_true(Lendarios.registrar_uso(registro, "mewtwo").is_empty(), "não passa de 3")
	var ficha: Dictionary = registro["mewtwo"]
	assert_eq(int(ficha["utilizacoes"]), 3)
	assert_eq(int(ficha["restantes"]), 0)
	assert_eq(ficha["situacao"], Lendarios.ESGOTADO)
	assert_string_contains(Lendarios.motivo_fora_de_campo(registro, "mewtwo"), "não entra")
	assert_true(Lendarios.pode_entrar_em_campo(registro, "eevee"), "comum não tem limite")


func test_forma_conta_como_a_especie_base() -> void:
	var campanha := _campanha()
	Lendarios.conquistar(campanha.lendarios, "kyogre", campanha)
	if CreatureRegistry.get_creature("kyogre_primal") == null:
		pass_test("sem forma primal no catálogo")
		return
	assert_true(Lendarios.pode_entrar_em_campo(campanha.lendarios, "kyogre_primal"))
	Lendarios.registrar_uso(campanha.lendarios, "kyogre_primal")
	assert_eq(int(campanha.lendarios["kyogre"]["utilizacoes"]), 1)


func test_evolucao_leva_a_ficha_junto() -> void:
	var campanha := _campanha()
	Lendarios.conquistar(campanha.lendarios, "cosmoem", campanha)
	Lendarios.registrar_uso(campanha.lendarios, "cosmoem")
	Lendarios.transferir_evolucao(campanha.lendarios, "cosmoem", "lunala")
	assert_eq(campanha.lendarios["cosmoem"]["especie_atual"], "lunala")
	assert_true(Lendarios.pode_entrar_em_campo(campanha.lendarios, "lunala"))
	assert_false(Lendarios.pode_entrar_em_campo(campanha.lendarios, "cosmoem"))
	Lendarios.registrar_uso(campanha.lendarios, "lunala")
	assert_eq(int(campanha.lendarios["cosmoem"]["utilizacoes"]), 2, "usos continuam")


func test_registro_vai_e_volta_pelo_save() -> void:
	var campanha := _campanha(Campanha.MEDIA)
	var especie := String(_um_do_grupo(Campanha.MEDIA)["especie"])
	Lendarios.conquistar(campanha.lendarios, especie, campanha)
	Lendarios.registrar_uso(campanha.lendarios, especie)
	var texto := JSON.stringify(campanha.serializar())
	var carregada := Campanha.carregar_serializado(JSON.parse_string(texto))
	var ficha: Dictionary = carregada.lendarios[especie]
	assert_eq(int(ficha["utilizacoes"]), 1)
	assert_eq(int(ficha["restantes"]), 2)
	assert_eq(ficha["dificuldade"], Campanha.MEDIA)
	assert_eq(ficha["mundo"], String(Lendarios.entrada(especie)["mundo"]))
	assert_eq(ficha["origem"], Lendarios.ORIGEM)
	assert_eq(ficha["jogador"], "aventura-42")
	assert_eq(ficha["situacao"], Lendarios.DISPONIVEL)


func test_save_antigo_sem_registro_carrega() -> void:
	var dados := _campanha().serializar()
	dados.erase("lendarios")
	var carregada := Campanha.carregar_serializado(dados)
	assert_eq(carregada.lendarios, {})
	assert_eq(carregada.sequencia.size(), 18)


func test_save_editado_nao_devolve_usos() -> void:
	var registro := (
		Lendarios
		. carregar_registro(
			{
				"mewtwo": {"utilizacoes": 3, "restantes": 3, "situacao": "disponivel"},
				"lugia": {"utilizacoes": -5},
				"pikachu": {"utilizacoes": 0},
				"mew": "lixo",
			}
		)
	)
	assert_eq(int(registro["mewtwo"]["restantes"]), 0, "restantes recalculado")
	assert_eq(registro["mewtwo"]["situacao"], Lendarios.ESGOTADO)
	assert_eq(int(registro["lugia"]["utilizacoes"]), 0)
	assert_false(registro.has("pikachu"), "só lendários dos dados")
	assert_false(registro.has("mew"))
	var sem_usos := Lendarios.carregar_registro({"zapdos": {}})
	assert_eq(int(sem_usos["zapdos"]["restantes"]), 0, "ficha sem contagem vale esgotada")


func test_texto_da_pokedex() -> void:
	var campanha := _campanha()
	var item := Lendarios.entrada("mewtwo")
	var texto := Lendarios.texto_pokedex(campanha, "mewtwo")
	assert_string_contains(texto, "conquistável no mundo %s" % TabelaTipos.nome(item["mundo"]))
	assert_string_contains(
		texto, "(dificuldade %s)" % Campanha.NOMES_DIFICULDADE[String(item["dificuldade"])]
	)
	assert_eq(Lendarios.texto_pokedex(campanha, "eevee"), "")
