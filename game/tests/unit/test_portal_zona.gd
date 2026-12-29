extends GutTest
## Portal temático das zonas (Consolidação 2, F-008): guarita ~15 x 12 com
## emblema e coroa do tema, lanternas e o muro do tema seguinte, sem tocar nas
## células do portão. Não está ligado ao mundo real.

const TEMA_FOGO := {
	"tipo": "fire",
	"muro": 108,
	"emblema": {"vermelho": 85, "branco": 86, "preto": 36},
	"geradores": {"torre": "pagode"},
	"materiais": {"45": 89, "61": 90, "62": 91, "63": 92, "64": 93, "65": 94},
}


func _conta(m: Dictionary, id: int) -> int:
	var n := 0
	for p: Vector3i in m:
		if m[p] == id:
			n += 1
	return n


func test_celulas_do_portao_ficam_livres() -> void:
	for tema: Dictionary in [{}, TEMA_FOGO]:
		var m := PortalZona.gerar(tema)
		var vao := PortalZona.celulas_do_portao()
		assert_eq(vao.size(), PortalZona.LARGURA_PORTAO * PortalZona.ALTURA_PORTAO)
		for p: Vector3i in vao:
			assert_false(m.has(p), "vão livre em %s" % p)


func test_tamanho_da_guarita() -> void:
	var m := PortalZona.gerar(TEMA_FOGO)
	var minimo := Vector3i(1 << 20, 1 << 20, 1 << 20)
	var maximo := -minimo
	for p: Vector3i in m:
		minimo = minimo.min(p)
		maximo = maximo.max(p)
	## A coroa passa um bloco para fora da torre (beiral/cornija).
	assert_between(maximo.x - minimo.x + 1, PortalZona.LARGURA, PortalZona.LARGURA + 2)
	assert_eq(maximo.z - minimo.z + 1, PortalZona.PROFUNDIDADE)
	assert_eq(minimo.y, 0, "chão")
	assert_lte(maximo.y, PortalZona.TOPO_TORRE + 1 + KitTorres.ALTURA_COROA)


func test_muro_emblema_e_coroa_do_tema() -> void:
	var m := PortalZona.gerar(TEMA_FOGO)
	assert_gt(_conta(m, 108), 50, "paredes no muro do tema")
	assert_eq(_conta(m, PortalZona.MURO_PADRAO), 0)
	assert_gt(_conta(m, 85), 0, "emblema nas cores do tema")
	assert_eq(_conta(m, GinasioMonumental.VERMELHO), 0, "sem o vermelho do Normal")
	assert_gt(_conta(m, 91) + _conta(m, 93), 0, "pagode com a telha preta do tema")
	assert_eq(_conta(m, GinasioMonumental.TELHA), 0, "remapeamento aplicado")
	assert_gt(_conta(m, GinasioMonumental.LANTERNA), 8, "lanternas")


func test_sem_tema_usa_o_muro_e_a_coroa_padrao() -> void:
	var m := PortalZona.gerar({})
	assert_gt(_conta(m, PortalZona.MURO_PADRAO), 50)
	assert_eq(PortalZona.coroa({}), "ameias")
	assert_eq(PortalZona.coroa(TEMA_FOGO), "pagode")
	assert_eq(PortalZona.coroa({"geradores": {"torre": "nao_existe"}}), "ameias")
	assert_eq(PortalZona.muro({}, {"muro": 71}), 71, "a opção vence")


func test_nao_deixa_estado_no_gerador_monumental() -> void:
	PortalZona.gerar(TEMA_FOGO)
	assert_eq(GinasioMonumental.tema_atual(), {}, "tema limpo depois do portal")
	var m: Dictionary = {}
	GinasioMonumental.emblema_em_pe(m, 0, 0, 0, PortalZona.RAIO_EMBLEMA)
	assert_gt(_conta(m, GinasioMonumental.VERMELHO), 0, "emblema volta às cores do Normal")


func test_portal_so_entra_no_mundo_real_pelo_flag_implantado() -> void:
	## F-036: o portal passou a valer no mundo real, só com o flag "implantado"
	## do mundo.json (e geometria 3, fora do mundo de teste); o ChunkManager
	## continua sem chamar PortalZona.
	assert_true(Zonas.monumental_implantado())
	assert_true(PortalZona.tem_no_muro(1))
	assert_true(PortalZona.tem_no_muro(PortalZona.ULTIMO_MURO))
	assert_false(PortalZona.tem_no_muro(0))
	assert_false(PortalZona.tem_no_muro(PortalZona.ULTIMO_MURO + 1), "o muro 18 não tem portão")
	Zonas.usar_geometria(2)
	assert_false(PortalZona.tem_no_muro(1), "geometria antiga sem portal")
	assert_eq(PortalZona.blocos_do_muro(1).size(), 0)
	Zonas.usar_geometria(0)
	for caminho: String in ["res://systems/chunk_manager.gd"]:
		assert_false(
			FileAccess.get_file_as_string(caminho).contains("PortalZona"), "%s sem portal" % caminho
		)
