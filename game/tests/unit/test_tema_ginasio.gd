extends GutTest
## Ganchos de tema do gerador monumental (Consolidação 2, F-002): sem a chave
## "tema" nada muda (o teste de ouro do Normal prova); com ela, remapeamento
## final de materiais, cores do emblema e dos estandartes, despacho por
## gerador e palco de cenografia por tipo.

const CENOGRAFIA_TESTE: String = "res://tests/fixtures/cenografia_teste.gd"
const MARCA: int = 200

var _base: Dictionary
var _mapa_base: Dictionary = {}


func before_all() -> void:
	_base = PlantaGinasio.config("normal")
	GinasioMonumental.gerar(_base.duplicate(true), _mapa_base)


func _com_tema(tema: Dictionary) -> Dictionary:
	var c := _base.duplicate(true)
	c["tema"] = tema
	var mapa: Dictionary = {}
	GinasioMonumental.gerar(c, mapa)
	return mapa


func _conta(mapa: Dictionary, id: int) -> int:
	var n := 0
	for pos: Vector3i in mapa:
		if mapa[pos] == id:
			n += 1
	return n


func test_tema_vazio_nao_muda_nada() -> void:
	var mapa := _com_tema({})
	assert_eq(mapa.size(), _mapa_base.size())
	assert_eq(mapa, _mapa_base, "tema vazio = Normal")


func test_remapeamento_final_troca_todos_os_ids() -> void:
	var mapa := _com_tema({"materiais": {"31": 33}, "preservar": []})
	var tijolos := _conta(_mapa_base, GinasioMonumental.TIJOLO)
	assert_gt(tijolos, 0)
	assert_eq(_conta(mapa, GinasioMonumental.TIJOLO), 0, "nenhum tijolo sobra")
	assert_eq(
		_conta(mapa, GinasioMonumental.ESCURA),
		tijolos + _conta(_mapa_base, GinasioMonumental.ESCURA)
	)
	assert_eq(mapa.size(), _mapa_base.size(), "mesmas células, só o id muda")


func test_cores_do_emblema_e_dos_estandartes() -> void:
	var mapa := _com_tema({"emblema": {"vermelho": 72, "branco": 71, "preto": 33}})
	var trocadas := 0
	for pos: Vector3i in _mapa_base:
		var antes: int = _mapa_base[pos]
		var depois: int = mapa.get(pos, -1)
		if antes == depois:
			continue
		trocadas += 1
		var esperado := {
			GinasioMonumental.VERMELHO: 72,
			GinasioMonumental.BRANCO: 71,
			GinasioMonumental.PRETO: 33
		}
		if depois != int(esperado.get(antes, -1)):
			fail_test("só as cores do emblema mudam (%s: %d -> %d)" % [pos, antes, depois])
			return
	assert_gt(trocadas, 100, "emblemas e estandartes recoloridos")
	## Fora do emblema o vermelho continua (mostra que não é um remapeamento).
	assert_gt(_conta(mapa, GinasioMonumental.VERMELHO), 0)


func test_desenho_do_estandarte_do_tema() -> void:
	var mapa := _com_tema({"emblema": {"estandarte": ["PPP", "PPP", "P.P"]}})
	assert_ne(mapa, _mapa_base, "o estandarte pequeno mudou de desenho")
	## Sem tema o desenho volta ao padrão (nenhum estado fica para trás).
	var depois: Dictionary = {}
	GinasioMonumental.gerar(_base.duplicate(true), depois)
	assert_eq(depois, _mapa_base)


func test_despacho_por_gerador_do_tema() -> void:
	TemaGinasio.registrar_gerador("teste_marca", _marca)
	var mapa := _com_tema({"geradores": {"torre": "teste_marca"}})
	for a: Dictionary in _base["ambientes"]:
		if String(a["tipo"]) != "torre":
			continue
		var r := GinasioMonumental.ret(a)
		var y := int(a.get("base", 10)) + int(_base["elevacao"])
		var p := Vector3i(r.position.x, y, r.position.y)
		assert_eq(mapa.get(p, -1), MARCA, "torre trocada pelo gerador do tema")
	assert_eq(_conta(_mapa_base, MARCA), 0)
	TemaGinasio.remover_gerador("teste_marca")


func test_gerador_por_ambiente() -> void:
	TemaGinasio.registrar_gerador("teste_marca", _marca)
	var c := _base.duplicate(true)
	c["tema"] = {"tipo": "teste"}
	var alvo: Dictionary = {}
	for a: Dictionary in c["ambientes"]:
		if String(a["tipo"]) == "torre":
			a["gerador"] = "teste_marca"
			alvo = a
			break
	var mapa: Dictionary = {}
	GinasioMonumental.gerar(c, mapa)
	var r := GinasioMonumental.ret(alvo)
	var y := int(alvo.get("base", 10)) + int(c["elevacao"])
	assert_eq(mapa.get(Vector3i(r.position.x, y, r.position.y), -1), MARCA)
	TemaGinasio.remover_gerador("teste_marca")


func test_gerador_desconhecido_cai_no_padrao_e_o_validador_acusa() -> void:
	var tema := {"geradores": {"torre": "nao_existe"}}
	assert_eq(_com_tema(tema), _mapa_base)
	assert_gt(TemaGinasio.validar(tema).size(), 0)


func test_palco_de_cenografia_por_tipo() -> void:
	var mapa := _com_tema({"cenografia": CENOGRAFIA_TESTE})
	assert_eq(mapa.get(Vector3i(1, 1, 1), -1), MARCA, "cenografia rodou")
	assert_eq(mapa.size(), _mapa_base.size() + (0 if _mapa_base.has(Vector3i(1, 1, 1)) else 1))


func test_cenografia_auto_usa_a_pasta_dos_temas() -> void:
	assert_eq(
		TemaGinasio.caminho_cenografia({"tipo": "fire", "cenografia": "auto"}),
		"res://core/campanha/temas/tema_fire.gd"
	)
	assert_eq(TemaGinasio.caminho_cenografia({}), "")
	## Script ausente: nada acontece.
	assert_eq(_com_tema({"tipo": "inexistente", "cenografia": "auto"}), _mapa_base)


func test_validador_recusa_remapear_cor_do_emblema() -> void:
	var tema := {"materiais": {"34": 72}}
	assert_gt(TemaGinasio.validar(tema).size(), 0, "34 é o vermelho do emblema padrão")
	var ok := {"materiais": {"34": 72}, "emblema": {"vermelho": 71, "branco": 35, "preto": 36}}
	assert_eq(TemaGinasio.validar(ok), PackedStringArray(), "o emblema não usa mais o 34")
	var limpo := {"materiais": {"31": 33}, "emblema": {"vermelho": 71}}
	assert_eq(TemaGinasio.validar(limpo), PackedStringArray())


func _centro() -> Rect2i:
	for a: Dictionary in _base["ambientes"]:
		if String(a["tipo"]) == "centro_pokemon":
			return GinasioMonumental.ret(a)
	return Rect2i()


func test_centro_pokemon_padrao_fica_fora_do_remapeamento() -> void:
	var mapa := _com_tema({"materiais": {"31": 33, "32": 77, "23": 82}})
	var centro := _centro()
	var elevacao := int(_base["elevacao"])
	var dentro := 0
	var fora_trocados := 0
	for pos: Vector3i in _mapa_base:
		if centro.has_point(Vector2i(pos.x, pos.z)) and pos.y >= elevacao:
			dentro += 1
			if mapa[pos] != _mapa_base[pos]:
				fail_test("Centro Pokémon mudou em %s" % pos)
				return
		elif mapa[pos] != _mapa_base[pos]:
			fora_trocados += 1
	assert_gt(dentro, 1000)
	assert_gt(fora_trocados, 1000, "o resto do prédio foi remapeado")


func _marca(a: Dictionary, r: Rect2i, m: Dictionary, elevacao: int) -> void:
	m[Vector3i(r.position.x, int(a.get("base", 10)), r.position.y)] = MARCA
	assert_true(a.has("tipo") and elevacao >= 0)
