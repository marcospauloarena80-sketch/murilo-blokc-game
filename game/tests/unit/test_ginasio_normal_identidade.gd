extends GutTest
## Identidade arquitetônica do Ginásio Normal (Missão G1, ADR-052): todo
## ambiente interno do prédio tem teto de vigas em caixotões, luz própria e
## vegetação; recepção com colunas monumentais, bancos, floreiras e emblema no
## tapete; jardim com fonte; placas de sinalização nas passagens. Blocos 47 a
## 50 só existem na construção.

const SALAS: Array[String] = [
	"salao", "loja", "centro_pokemon", "jardim_interno", "galeria", "percurso", "vestiario"
]

var _c: Dictionary
var _mapa: Dictionary = {}
var _elevacao: int


func before_all() -> void:
	_c = PlantaGinasio.config("normal")
	_elevacao = int(_c.get("elevacao", 0))
	for bloco: Dictionary in PlantaGinasio.blocos("normal"):
		_mapa[bloco["pos"]] = bloco["id"]


## id na altura y relativa ao piso do prédio.
func _id(x: int, y: int, z: int) -> int:
	return int(_mapa.get(Vector3i(x, y + _elevacao, z), 0))


func _conta(r: Rect2i, y0: int, y1: int, ids: Array) -> int:
	var n := 0
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			for y in range(y0, y1 + 1):
				if ids.has(_id(x, y, z)):
					n += 1
	return n


func _salas(tipo: String) -> Array[Rect2i]:
	var rects: Array[Rect2i] = []
	for a: Dictionary in _c["ambientes"]:
		if a["tipo"] == tipo:
			rects.append(GinasioMonumental.ret(a))
	return rects


func test_blocos_novos_registrados_com_textura_e_sem_item() -> void:
	for id in range(47, 51):
		var b := BlockRegistry.get_block(id)
		assert_not_null(b, "bloco %d" % id)
		if b != null:
			assert_eq(b.drop_id, "", "%s não dropa item" % b.nome)
			assert_gte(AtlasBlocos.indice(b.textura_lado), 0, "%s tem textura" % b.nome)
	assert_true(BlockRegistry.e_cruz(GinasioMonumental.TREPADEIRA), "trepadeira em cruz")
	assert_false(BlockRegistry.e_solido(GinasioMonumental.TREPADEIRA), "trepadeira não bloqueia")
	assert_false(BlockRegistry.e_solido(GinasioMonumental.CORRENTE), "corrente não bloqueia")
	assert_gt(BlockRegistry.tabela_brilhos()[GinasioMonumental.MEDALHAO], 0.0, "medalhão aceso")


func test_toda_sala_tem_teto_de_vigas_e_luz() -> void:
	for tipo: String in SALAS:
		for r: Rect2i in _salas(tipo):
			var vigas := _conta(
				r,
				GinasioMonumental.Y_TETO - 1,
				GinasioMonumental.Y_TETO - 1,
				[GinasioMonumental.TABUA, GinasioMonumental.MADEIRA]
			)
			assert_gt(vigas, r.size.x + r.size.y, "%s: vigas no teto" % tipo)
			var luz := _conta(
				r,
				0,
				GinasioMonumental.Y_TETO - 1,
				[GinasioMonumental.LANTERNA, GinasioMonumental.TOCHA, GinasioMonumental.FAIXA]
			)
			assert_gte(luz, 3, "%s: iluminação própria" % tipo)


func test_luminarias_pendem_de_corrente() -> void:
	var correntes := 0
	for p: Vector3i in _mapa:
		if _mapa[p] != GinasioMonumental.CORRENTE:
			continue
		correntes += 1
		var abaixo := int(_mapa.get(p + Vector3i.DOWN, 0))
		assert_has(
			[GinasioMonumental.LANTERNA, GinasioMonumental.TOCHA, GinasioMonumental.CORRENTE],
			abaixo,
			"corrente em %s segura uma luminária" % p
		)
	assert_gt(correntes, 15, "luminárias pendentes")


func test_recepcao_monumental() -> void:
	var r: Rect2i = _salas("salao")[0]
	assert_eq(_conta(r, 1, 8, [GinasioMonumental.MEDALHAO]), 4, "medalhão só nas 4 do tapete")
	assert_gte(_conta(r, 9, 9, [GinasioMonumental.VERMELHO]), 8, "capitéis vermelhos")
	assert_gte(_conta(r, 1, 1, [GinasioMonumental.VERMELHO]), 4, "assentos dos bancos")
	assert_gte(_conta(r, 2, 2, [GinasioMonumental.FLORES]), 6, "floreiras")
	assert_gte(_conta(r, 1, 8, [GinasioMonumental.TREPADEIRA]), 6, "trepadeiras")
	assert_gte(_conta(r, 0, 0, [GinasioMonumental.FAIXA]), 4, "luz embutida no piso")
	var meio := r.position.x + r.size.x / 2
	assert_eq(_id(meio, 0, r.position.y + 3), GinasioMonumental.BRANCO, "emblema no tapete")


func test_jardim_tem_fonte_e_banco() -> void:
	var r: Rect2i = _salas("jardim_interno")[0]
	assert_gte(_conta(r, 1, 3, [GinasioMonumental.AGUA]), 4, "água da fonte")
	assert_eq(_conta(r, 1, 5, [GinasioMonumental.CASCATA]), 1, "queda d'água")
	assert_gte(_conta(r, 1, 1, [GinasioMonumental.VERMELHO]), 2, "banco")


func test_placas_de_sinalizacao_nas_passagens() -> void:
	var sinais: Array = _c.get("sinalizacao", [])
	assert_gte(sinais.size(), 6, "placas")
	for sinal: Dictionary in sinais:
		assert_true(["+x", "-x", "+z", "-z"].has(sinal["face"]), "face de %s" % sinal["texto"])
		var r := GinasioMonumental.ret(sinal)
		var y := int(sinal["y"])
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				assert_eq(
					_id(x, y, z), GinasioMonumental.PLACA, "%s em %d,%d" % [sinal["texto"], x, z]
				)
				## A célula para onde o texto aponta fica livre (o texto aparece).
				var n := {
					"+x": Vector2i(1, 0),
					"-x": Vector2i(-1, 0),
					"+z": Vector2i(0, 1),
					"-z": Vector2i(0, -1)
				}
				var d: Vector2i = n[sinal["face"]]
				assert_false(
					BlockRegistry.e_solido(_id(x + d.x, y, z + d.y)),
					"frente de %s livre" % sinal["texto"]
				)
