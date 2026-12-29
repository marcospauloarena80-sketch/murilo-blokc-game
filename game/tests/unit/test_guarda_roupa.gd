extends GutTest
## Guarda-roupa (D16, W15): vestir/tirar, posse, save ida e volta, save antigo
## sem o campo, dados das 18 lojas e camadas sobre o CorpoMurilo (sem peças a
## malha é idêntica à do corpo da capa).

const CorpoScene := preload("res://entities/characters/corpo_murilo.tscn")
const CAMINHOS: Dictionary = CorpoMurilo.CAMINHOS


func test_vestir_exige_posse_e_troca_no_slot() -> void:
	var g := GuardaRoupa.new()
	assert_false(g.vestir("bone_treinador"), "sem posse não veste")
	assert_true(g.ganhar("bone_treinador"))
	assert_false(g.ganhar("bone_treinador"), "não ganha duas vezes")
	assert_true(g.vestir("bone_treinador"))
	assert_eq(g.no_slot("chapeu"), "bone_treinador")
	g.ganhar("capacete_mineiro")
	g.vestir("capacete_mineiro")
	assert_eq(g.no_slot("chapeu"), "capacete_mineiro", "mesmo slot: troca")
	g.tirar("chapeu")
	assert_eq(g.no_slot("chapeu"), "")
	assert_true(g.vestir("oculos_protecao", true), "Criativo veste sem posse")
	assert_false(g.vestir("nao_existe", true))


func test_vestidas_seguem_a_ordem_dos_slots() -> void:
	var g := GuardaRoupa.new()
	for id: String in ["mochila_escalada", "capacete_mineiro", "colete_couro"]:
		g.ganhar(id)
		g.vestir(id)
	assert_eq(g.vestidas(), ["capacete_mineiro", "colete_couro", "mochila_escalada"])


func test_save_ida_e_volta_pela_aparencia() -> void:
	var a := CharacterAppearance.new()
	a.guarda_roupa.ganhar("bone_treinador")
	a.guarda_roupa.ganhar("tenis_corrida")
	a.guarda_roupa.vestir("tenis_corrida")
	var texto := JSON.stringify(a.serializar())
	var b := CharacterAppearance.new()
	b.carregar_serializado(JSON.parse_string(texto))
	assert_eq(b.guarda_roupa.posse, ["bone_treinador", "tenis_corrida"])
	assert_eq(b.guarda_roupa.no_slot("tenis"), "tenis_corrida")
	assert_eq(b.guarda_roupa.no_slot("chapeu"), "")


func test_save_antigo_sem_campo_carrega_vazio() -> void:
	var b := CharacterAppearance.new()
	b.carregar_serializado({"cor_pele": [1.0, 0.5, 0.5, 1.0]})
	assert_eq(b.guarda_roupa.posse, [])
	assert_eq(b.guarda_roupa.vestidas(), [])
	var c := CharacterAppearance.new()
	c.carregar_serializado(
		{
			"guarda_roupa":
			{"posse": ["sumiu", 3, "luvas_couro"], "vestido": {"chapeu": "luvas_couro"}}
		}
	)
	assert_eq(c.guarda_roupa.posse, ["luvas_couro"], "ignora lixo e peça inexistente")
	assert_eq(c.guarda_roupa.vestidas(), [], "peça fora do próprio slot não veste")


func test_dados_das_18_lojas_e_pecas() -> void:
	var jogaveis: Array[String] = []
	for tipo: String in TabelaTipos.TIPOS:
		var cat := LojaRoupas.catalogo(tipo)
		assert_false(cat.is_empty(), "catalogo_%s.json" % tipo)
		assert_gte((cat.get("produtos", []) as Array).size(), 4, tipo)
		for produto: Dictionary in cat.get("produtos", []):
			var peca := GuardaRoupa.peca(String(produto["peca"]))
			assert_false(peca.is_empty(), String(produto["peca"]))
			assert_true(
				GuardaRoupa.SLOTS.has(String(peca.get("slot", ""))), String(produto["peca"])
			)
			assert_eq(String(peca.get("ginasio", "")), tipo)
			assert_gt(int(peca.get("preco", 0)), 0)
			if LojaRoupas.jogavel(tipo):
				assert_true(AcessoriosPecas.tem_forma(String(produto["peca"])), "geometria")
		if LojaRoupas.jogavel(tipo):
			jogaveis.append(tipo)
	## Consolidação 08/nov: as 64 peças ganharam geometria; as 18 lojas vendem.
	assert_eq(jogaveis.size(), 18, "as 18 lojas jogáveis")


func _arrays_das_malhas(corpo: CorpoMurilo) -> Dictionary:
	var saida: Dictionary = {}
	for caminho: String in CAMINHOS:
		var malha := (corpo.get_node(caminho) as MeshInstance3D).mesh
		var superficies: Array = []
		for s in malha.get_surface_count():
			superficies.append(malha.surface_get_arrays(s))
		saida[caminho] = superficies
	return saida


func test_corpo_sem_pecas_e_identico_ao_da_capa() -> void:
	## Montado direto de MuriloPecas (o caminho antigo) contra o CorpoMurilo
	## com uma aparência de guarda-roupa vazio.
	var corpo := CorpoScene.instantiate() as CorpoMurilo
	corpo.aplicar_aparencia(CharacterAppearance.new())
	add_child_autofree(corpo)
	var atual := _arrays_das_malhas(corpo)
	for caminho: String in CAMINHOS:
		var peca: String = CAMINHOS[caminho]
		var m: MontadorVoxel
		match peca:
			"cabeca":
				m = MuriloPecas.cabeca("neutro")
			"tronco":
				m = MuriloPecas.tronco()
			"braco":
				m = MuriloPecas.braco(caminho.begins_with("OmbroEsquerdo"))
			_:
				m = MuriloPecas.perna(caminho.begins_with("QuadrilEsquerdo"))
		var esperado := m.construir(corpo.materiais(), MuriloPecas.DESLOCAMENTO[peca])
		var superficies: Array = []
		for s in esperado.get_surface_count():
			superficies.append(esperado.surface_get_arrays(s))
		assert_eq(atual[caminho], superficies, "%s idêntico sem peças" % caminho)


func test_vestir_muda_so_as_partes_da_peca_e_tirar_volta() -> void:
	var corpo := CorpoScene.instantiate() as CorpoMurilo
	add_child_autofree(corpo)
	var antes := _arrays_das_malhas(corpo)
	var aparencia := CharacterAppearance.new()
	aparencia.guarda_roupa.vestir("capacete_mineiro", true)
	corpo.aplicar_aparencia(aparencia)
	var com := _arrays_das_malhas(corpo)
	assert_ne(com["Cabeca"], antes["Cabeca"], "capacete muda a cabeça")
	for caminho: String in CAMINHOS:
		if caminho != "Cabeca":
			assert_eq(com[caminho], antes[caminho], "%s intacto" % caminho)
	aparencia.guarda_roupa.tirar("chapeu")
	corpo.aplicar_aparencia(aparencia)
	assert_eq(_arrays_das_malhas(corpo), antes, "tirar volta ao corpo da capa")


func test_todas_as_pecas_com_forma_desenham() -> void:
	for id: String in AcessoriosPecas.PARTES:
		var corpo := CorpoScene.instantiate() as CorpoMurilo
		add_child(corpo)
		var antes := _arrays_das_malhas(corpo)
		var aparencia := CharacterAppearance.new()
		assert_true(aparencia.guarda_roupa.vestir(id, true), id)
		corpo.aplicar_aparencia(aparencia)
		assert_ne(_arrays_das_malhas(corpo), antes, "%s muda o boneco" % id)
		corpo.free()
