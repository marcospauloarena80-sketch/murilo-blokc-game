extends GutTest
## F0a parte 3 (Consolidação 2): pedidos dos pilotos Fogo (F-011) e Planta
## (F-012) ao kit dos ginásios. M1 sem paliativo (ids de perigo do JSON e
## reconferência depois da montagem), emblema por tipo desenhado direto pelo
## gerador (com o Centro Pokémon preservado e a Poké Bola do telhado pelo tema),
## percurso M3 sem plataformas móveis, cascatas e magma animados no shader,
## vidro de estufa menos transparente e o mundo de teste (terreno plano em
## volta e ordem da campanha liberada só com o kit). O Normal não muda.

const EMBLEMA_TESTE: String = "res://tests/fixtures/emblema_teste.gd"
const CENOGRAFIA_TESTE: String = "res://tests/fixtures/cenografia_teste.gd"
const TemaGrass := preload("res://core/campanha/temas/tema_grass.gd")
const MARCA_EMBLEMA: int = 201
const MAGMA: int = 72
const CASCATA_LAVA: int = 103
const GRAMA: int = 1
## Planta do Normal: claraboia da recepção (centro 59, 64), forro y 20 (com a
## elevação); emblema lateral da Loja no plano x 1, centro z 69, y 10, raio 3.
const TELHADO := Vector3i(59, 20, 64)
const LATERAL_LOJA := Vector3i(1, 10, 69)

var _base: Dictionary = {}
var _mapa_base: Dictionary = {}


func before_all() -> void:
	MundoTeste.definir("")
	_base = PlantaGinasio.config("normal").duplicate(true)
	GinasioMonumental.gerar(_base.duplicate(true), _mapa_base)


func after_all() -> void:
	MundoTeste.definir("")


func _com_tema(tema: Dictionary) -> Dictionary:
	var c := _base.duplicate(true)
	c["tema"] = tema
	var mapa: Dictionary = {}
	GinasioMonumental.gerar(c, mapa)
	return mapa


func _conta(mapa: Dictionary, id: int) -> int:
	var n := 0
	for p: Vector3i in mapa:
		if mapa[p] == id:
			n += 1
	return n


func _mapa_de(lista: Array[Dictionary]) -> Dictionary:
	var m: Dictionary = {}
	for b: Dictionary in lista:
		m[b["pos"]] = int(b["id"])
	return m


# --- M1 (Fogo, pedido 2) ------------------------------------------------------------


func test_retorno_aceita_ids_de_perigo_lidos_do_json() -> void:
	var c: Dictionary = JSON.parse_string(
		(
			'{"ambientes": [{"tipo": "percurso", "x": [0, 10], "z": [0, 10],'
			+ ' "piso_de_retorno": {"perigo": [72, 103], "largada": [1, 1]}}]}'
		)
	)
	var perigo: Array = c["ambientes"][0]["piso_de_retorno"]["perigo"]
	assert_typeof(perigo[0], TYPE_FLOAT, "o JSON lê o id como float")
	assert_false(GinasioFisico.retorno_do_percurso(c, Vector2i(5, 5), MAGMA, 0).is_empty())
	assert_false(GinasioFisico.retorno_do_percurso(c, Vector2i(5, 5), 0, CASCATA_LAVA).is_empty())
	assert_true(GinasioFisico.retorno_do_percurso(c, Vector2i(5, 5), 33, 0).is_empty())
	assert_true(GinasioFisico.retorno_do_percurso(c, Vector2i(20, 5), MAGMA, 0).is_empty())


func test_retornos_reconferidos_depois_da_montagem() -> void:
	var g := GinasioFisico.new()
	g.atualizar_retornos()
	assert_false(g.tem_retorno("normal"), "mundo real: nenhum ginásio com M1")
	## A planta montada depois (a cenografia mexia na configuração): a marca
	## aparece na reconferência seguinte, sem ninguém escrever no privado.
	var a: Dictionary = PlantaGinasio.config("normal")["ambientes"][0]
	a[GinasioFisico.CHAVE_RETORNO] = {"perigo": [MAGMA], "largada": [0, 0]}
	g.atualizar_retornos()
	assert_true(g.tem_retorno("normal"), "reconferido")
	MundoTeste.definir("")  ## esquece a configuração mexida
	MundoTeste.definir("fire")
	g.atualizar_retornos()
	assert_true(g.tem_retorno("normal"), "Fogo no mundo de teste: M1 vem do JSON gerado")
	MundoTeste.definir("")
	g.atualizar_retornos()
	assert_false(g.tem_retorno("normal"))
	g.free()


func test_tema_fire_sem_paliativo_no_privado() -> void:
	var fonte := FileAccess.get_file_as_string("res://core/campanha/temas/tema_fire.gd")
	assert_false(fonte.contains("_retornos"), "não escreve no _retornos do GinasioFisico")
	assert_false(fonte.contains("_avisar_ginasio_fisico"))


func test_fogo_tem_o_m1_no_json_gerado() -> void:
	var dados: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(MundoTeste.PASTA % "fire")
	)
	var com_retorno := 0
	for a: Dictionary in dados["ambientes"]:
		if a.has(GinasioFisico.CHAVE_RETORNO):
			com_retorno += 1
	assert_eq(com_retorno, 2, "percurso e 2ª etapa (retorno_percurso)")
	assert_false((dados["tema"] as Dictionary).has("ajustes_ambientes"))


# --- M3 sem plataformas móveis (Planta, pedido 1) -----------------------------------


func test_planta_sem_plataformas_moveis_nem_piscinas() -> void:
	MundoTeste.definir("grass")
	for a: Dictionary in PlantaGinasio.config("normal")["ambientes"]:
		if a["tipo"] == "percurso":
			assert_false(a.has("moveis"), "sem plataformas móveis")
			assert_false(a.has("piscinas"))
	MundoTeste.definir("")
	for a: Dictionary in PlantaGinasio.config("normal")["ambientes"]:
		if a["tipo"] == "percurso":
			assert_true(a.has("moveis"), "o Normal continua com as dele")


# --- emblema por tipo (Planta, pedidos 2 a 4) ---------------------------------------


func test_desenho_do_emblema_vem_do_script_do_tipo() -> void:
	assert_true(TemaGinasio.desenho_do_emblema({"cenografia": EMBLEMA_TESTE}).is_valid())
	assert_false(TemaGinasio.desenho_do_emblema({"cenografia": CENOGRAFIA_TESTE}).is_valid())
	assert_false(TemaGinasio.desenho_do_emblema({}).is_valid())


func test_emblema_desenhado_direto_e_centro_preservado() -> void:
	var mapa := _com_tema({"cenografia": EMBLEMA_TESTE})
	assert_gt(_conta(mapa, MARCA_EMBLEMA), 500, "discos com o desenho do tipo")
	assert_eq(mapa.get(LATERAL_LOJA, -1), MARCA_EMBLEMA, "emblema lateral da Loja")
	assert_eq(mapa.get(TELHADO + Vector3i(0, 0, 8), -1), MARCA_EMBLEMA, "telhado da recepção")
	## Centro Pokémon: Poké Bola do Normal do piso para cima.
	var centro := Rect2i()
	for a: Dictionary in _base["ambientes"]:
		if a["tipo"] == "centro_pokemon":
			centro = GinasioMonumental.ret(a)
	var e := int(_base["elevacao"])
	var conferidas := 0
	for p: Vector3i in _mapa_base:
		if p.y < e or not centro.has_point(Vector2i(p.x, p.z)):
			continue
		if [34, 35, 36].has(_mapa_base[p]):
			conferidas += 1
			if mapa.get(p, -1) != _mapa_base[p]:
				fail_test("Centro Pokémon mudou em %s" % p)
				return
	assert_gt(conferidas, 20)
	## Sem tema, o desenho volta ao padrão (nenhum estado fica para trás).
	var depois: Dictionary = {}
	GinasioMonumental.gerar(_base.duplicate(true), depois)
	assert_eq(depois, _mapa_base)


func test_pokebola_do_telhado_passa_pelas_cores_do_tema() -> void:
	assert_eq(_mapa_base.get(TELHADO + Vector3i(0, 0, 8), -1), GinasioMonumental.VERMELHO)
	assert_eq(_mapa_base.get(TELHADO + Vector3i(0, 0, -8), -1), GinasioMonumental.BRANCO)
	var mapa := _com_tema({"emblema": {"vermelho": 71, "branco": 76, "preto": 33}})
	assert_eq(mapa.get(TELHADO + Vector3i(0, 0, 8), -1), 71, "metade vermelha pelo tema")
	assert_eq(mapa.get(TELHADO + Vector3i(0, 0, -8), -1), 76, "metade branca pelo tema")
	assert_eq(mapa.get(TELHADO + Vector3i(0, 0, 10), -1), 33, "borda pelo tema")


func test_planta_folha_no_emblema_lateral_da_loja() -> void:
	MundoTeste.definir("grass")
	var m := _mapa_de(PlantaGinasio.blocos("normal"))
	MundoTeste.definir("")
	var certas := 0
	var total := 0
	for u in range(-3, 4):
		for v in range(-3, 4):
			if Vector2(u, v).length() > 3.5:
				continue
			total += 1
			var p := LATERAL_LOJA + Vector3i(0, v, u)
			if m.get(p, -1) == TemaGrass.cor_da_folha(u, v, 3):
				certas += 1
	assert_gt(total, 30)
	assert_true(certas * 10 >= total * 9, "folha no emblema lateral (%d/%d)" % [certas, total])
	## A faixa do meio da Poké Bola (linha v = 0 toda escura) não ficou.
	assert_ne(m.get(LATERAL_LOJA + Vector3i(0, 0, -2), -1), TemaGrass.NERVURA)


# --- animação (Fogo 4, Planta 5) ----------------------------------------------------


func test_cascatas_e_magma_animados_no_shader_do_terreno() -> void:
	var p := ChunkManager.parametros_de_animacao()
	assert_eq(int(p["camada_cascata"]), AtlasBlocos.indice("cascata"))
	var escorrem: Vector4 = p["camadas_escorrem"]
	for nome: String in ["cascata_lava", "cascata_toxica", "cascata_energia"]:
		assert_true(_tem(escorrem, AtlasBlocos.indice(nome)), "%s desce" % nome)
	var fluem: Vector4 = p["camadas_fluem"]
	assert_true(_tem(fluem, AtlasBlocos.indice("magma")), "magma flui")
	assert_true(_tem(fluem, AtlasBlocos.indice("lodo_toxico")), "lodo flui")
	assert_eq(int(p["camada_folhas_floridas"]), AtlasBlocos.indice("folhas_floridas"))
	var codigo := (load("res://assets/shaders/terreno.gdshader") as Shader).code
	for uniforme: String in p:
		assert_true(codigo.contains(uniforme), "uniforme %s no shader" % uniforme)


func _tem(v: Vector4, camada: int) -> bool:
	return camada >= 0 and (v.x == camada or v.y == camada or v.z == camada or v.w == camada)


# --- vidro de estufa (Planta 6) -----------------------------------------------------


func test_vidro_de_estufa_menos_transparente_e_verde() -> void:
	var atlas := (load(AtlasBlocos.CAMINHO_PNG) as Texture2D).get_image()
	if atlas.is_compressed():
		atlas.decompress()
	atlas.convert(Image.FORMAT_RGBA8)
	var i := AtlasBlocos.indice("vidro_estufa")
	var lado := AtlasBlocos.LADO
	var tile := atlas.get_region(
		Rect2i((i % AtlasBlocos.COLUNAS) * lado, (i / AtlasBlocos.COLUNAS) * lado, lado, lado)
	)
	var opacos := 0
	var verdes := 0
	for y in range(lado):
		for x in range(lado):
			var c := tile.get_pixel(x, y)
			if c.a < 0.5:
				continue
			opacos += 1
			if c.g > c.r and c.g > c.b:
				verdes += 1
	var total := lado * lado
	assert_true(opacos * 100 >= total * 60, "no máximo 40%% furado (%d/%d)" % [opacos, total])
	assert_true(verdes * 100 >= opacos * 80, "tom verde (%d/%d)" % [verdes, opacos])


# --- mundo de teste (Fogo 3, Fogo 5, Planta 8) --------------------------------------


func test_terreno_plano_em_volta_so_no_mundo_de_teste() -> void:
	assert_false(PlantaGinasio.config("normal").has("terreno_plano"), "mundo real: rampa")
	MundoTeste.definir("fire")
	assert_true(bool(PlantaGinasio.config("normal").get("terreno_plano", false)))
	var gerador := WorldGenerator.new(12345)
	var nivel := gerador.nivel_do_vilarejo()
	var o := PlantaGinasio.origem("normal")
	var margem := int(PlantaGinasio.config("normal")["margem_terreno"])
	## Coluna na margem oeste, no meio do prédio.
	var x := o.x - 2
	var z := o.y + 60
	var chunk := gerador.gerar_chunk(floori(x / 16.0), floori(z / 16.0))
	var lx := posmod(x, 16)
	var lz := posmod(z, 16)
	MundoTeste.definir("")
	assert_gt(margem, 1)
	assert_eq(chunk.get_block(lx, nivel - 1, lz), GRAMA, "chão de grama no nível do piso")
	for y in range(nivel, WorldGenerator.TOPO_NATURAL):
		if chunk.get_block(lx, y, lz) != BlockRegistry.AR_ID:
			fail_test("relevo acima do piso em y %d" % y)
			return
	assert_eq(chunk.get_block(lx, nivel - 2, lz), 2, "terra por baixo")


func test_libera_so_destrava_a_ordem_da_campanha() -> void:
	var c := Campanha.new()
	c.iniciar(Campanha.FACIL, 4242)
	var tipo: String = c.sequencia[3]
	var outro: String = c.sequencia[4]
	MundoTeste.definir(tipo)
	assert_true(c.motivo_bloqueio(tipo).begins_with("Vença antes o ginásio"), "sem libera: ordem")
	MundoTeste.definir(tipo, false, true)
	assert_true(MundoTeste.libera())
	assert_false(MundoTeste.kit(), "libera não liga o kit")
	assert_false(c.motivo_bloqueio(tipo).begins_with("Vença antes o ginásio"), "libera: liberado")
	var treinadores := CatalogoGinasios.intermediarios(tipo)
	if not treinadores.is_empty():
		assert_eq(c.motivo_intermediario(String(treinadores[0]["id"])), "", "1º treinador")
	assert_true(c.motivo_bloqueio(outro).begins_with("Vença antes o ginásio"), "só o testado")
	assert_eq(c.ginasios_vencidos.size(), 0, "o save não ganha vitória")
	MundoTeste.definir("", false, true)
	assert_false(MundoTeste.libera(), "sem tipo, libera não vale")
	assert_true(c.motivo_bloqueio(tipo).begins_with("Vença antes o ginásio"), "desligado")


func test_kit_continua_liberando_a_ordem() -> void:
	var c := Campanha.new()
	c.iniciar(Campanha.FACIL, 4242)
	var tipo: String = c.sequencia[3]
	MundoTeste.definir(tipo, true)
	assert_false(c.motivo_bloqueio(tipo).begins_with("Vença antes o ginásio"), "kit: liberado")
	MundoTeste.definir("")


func test_libera_gera_o_mesmo_ginasio_que_sem_libera() -> void:
	for tipo: String in ["fire", "grass"]:
		MundoTeste.definir(tipo)
		var sem := JSON.stringify(PlantaGinasio.config("normal"))
		var blocos_sem := PlantaGinasio.blocos("normal")
		MundoTeste.definir(tipo, false, true)
		var com := JSON.stringify(PlantaGinasio.config("normal"))
		var blocos_com := PlantaGinasio.blocos("normal")
		assert_eq(com, sem, "%s: mesma configuração" % tipo)
		assert_eq(blocos_com.size(), blocos_sem.size(), "%s: mesmos blocos" % tipo)
		assert_eq(_mapa_de(blocos_com), _mapa_de(blocos_sem), "%s: mesmos blocos" % tipo)
		## O kit, ao contrário, troca coroas, M1 e portão (a vitrine).
		MundoTeste.definir(tipo, true)
		assert_ne(JSON.stringify(PlantaGinasio.config("normal")), sem, "%s: kit muda" % tipo)
	MundoTeste.definir("")
