extends GutTest
## Plataformas móveis do Percurso de Desafios (ADR-054): balsas opcionais que
## vão e voltam sobre as piscinas, sem bater em bloco e sem atalho para as
## plataformas altas, as ilhas da Marina e do Rafael ou o baú.

const PlayerScene := preload("res://entities/player/player.tscn")

var _c: Dictionary
var _mapa: Dictionary = {}
var _e: int


func before_all() -> void:
	_c = PlantaGinasio.config("normal")
	_e = int(_c["elevacao"])
	for bloco: Dictionary in PlantaGinasio.blocos("normal"):
		_mapa[bloco["pos"]] = bloco["id"]


func _moveis() -> Array:
	var lista: Array = []
	for a: Dictionary in _c["ambientes"]:
		lista.append_array(a.get("moveis", []))
	return lista


func _percurso() -> Dictionary:
	for a: Dictionary in _c["ambientes"]:
		if String(a["tipo"]) == "percurso":
			return a
	return {}


## Retângulo varrido pela plataforma de "de" até "ate".
func _varrido(m: Dictionary) -> Rect2i:
	var tam: Array = m["tam"]
	var a := Vector2i(int(m["de"][0]), int(m["de"][1]))
	var b := Vector2i(int(m["ate"][0]), int(m["ate"][1]))
	var r := Rect2i(a, Vector2i(int(tam[0]), int(tam[1])))
	return r.merge(Rect2i(b, r.size))


func test_ida_e_volta_suave() -> void:
	var a := Vector3(0, 5, 0)
	var b := Vector3(10, 5, 0)
	assert_eq(PlataformaMovel.posicao_em(a, b, 8.0, 0.0), a, "começa em de")
	assert_almost_eq(PlataformaMovel.posicao_em(a, b, 8.0, 4.0), b, Vector3.ONE * 0.001, "meio")
	assert_almost_eq(PlataformaMovel.posicao_em(a, b, 8.0, 8.0), a, Vector3.ONE * 0.001, "volta")
	assert_almost_eq(PlataformaMovel.posicao_em(a, b, 8.0, 2.0).x, 5.0, 0.001, "metade do caminho")
	var perto_da_ponta := PlataformaMovel.posicao_em(a, b, 8.0, 0.4).x
	assert_lt(perto_da_ponta, 0.3, "devagar na ponta")


func test_duas_balsas_no_percurso() -> void:
	assert_eq(_moveis().size(), 2, "uma balsa em cada etapa")
	assert_eq((_percurso()["moveis"] as Array).size(), 2, "no Percurso de Desafios")
	assert_eq((_percurso()["plataformas"] as Array).size(), 28, "as 28 plataformas continuam")


func test_caminho_livre_de_blocos() -> void:
	for m: Dictionary in _moveis():
		var r := _varrido(m)
		var h := int(m["altura"])
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				for y in range(h, h + 3):
					var id := int(_mapa.get(Vector3i(x, y + _e, z), 0))
					assert_false(BlockRegistry.e_solido(id), "livre em (%d, %d, %d)" % [x, y, z])


func test_sem_atalho_para_plataforma_alta() -> void:
	for m: Dictionary in _moveis():
		var perto := _varrido(m).grow(2)
		var h := int(m["altura"])
		for p: Array in _percurso()["plataformas"]:
			var alvo := Rect2i(
				int(p[0]), int(p[1]), int(p[2]) - int(p[0]) + 1, int(p[3]) - int(p[1]) + 1
			)
			if perto.intersects(alvo):
				assert_gt(int(p[4]), h + 1, "plataforma %s fora do alcance de um pulo" % [p])
		for bau: Dictionary in _c["baus"]:
			var pos: Array = bau["pos"]
			assert_false(perto.has_point(Vector2i(int(pos[0]), int(pos[1]))), "longe do baú")


func test_ginasio_fisico_monta_as_balsas_no_nivel_certo() -> void:
	var fisico := GinasioFisico.new()
	add_child_autofree(fisico)
	var balsas: Array = []
	for filho: Node in fisico.get_children():
		## Só as do Normal: os monumentais (F-036) trazem as plataformas deles.
		if (
			filho is PlataformaMovel
			and PlantaGinasio.tipo_em(floori(filho.de.x), floori(filho.de.z)) == "normal"
		):
			balsas.append(filho)
	assert_eq(balsas.size(), 2, "duas balsas")
	var m: Dictionary = _moveis()[0]
	var o := PlantaGinasio.origem("normal")
	var p := balsas[0] as PlataformaMovel
	assert_eq(p.de.y, float(fisico.nivel_piso() + _e + 1 + int(m["altura"])), "pé no nível")
	assert_eq(p.de.x, o.x + float(m["de"][0]) + 1.5, "centro em x")
	assert_eq(p.periodo, float(m["periodo"]), "ciclo")


## Validação no navegador: o pulo em cima da balsa em movimento deixava o
## jogador parado no ar enquanto a balsa saía de baixo, e ele caía na água.
## Quem pula de cima segue com a balsa até pousar de novo nela.
func test_pulo_em_cima_da_balsa_acompanha_a_balsa() -> void:
	var balsa := PlataformaMovel.new()
	balsa.de = Vector3(0, 60, 0)
	balsa.ate = Vector3(12, 60, 0)
	balsa.periodo = 8.0
	add_child_autofree(balsa)
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)
	player.global_position = Vector3(0, 61.0, 0)
	player.set_physics_process(true)  # sem ChunkManager no teste
	await wait_physics_frames(150)
	assert_true(player.is_on_floor(), "em pé na balsa")
	var x0 := player.global_position.x
	var b0 := balsa.global_position.x
	player.velocity.y = Player.FORCA_PULO
	await wait_physics_frames(20)
	assert_false(player.is_on_floor(), "ainda no ar")
	var balsa_andou := balsa.global_position.x - b0
	assert_gt(balsa_andou, 1.0, "balsa em movimento")
	assert_almost_eq(player.global_position.x - x0, balsa_andou, 0.6, "no ar segue a balsa")
	await wait_physics_frames(45)
	assert_true(player.is_on_floor(), "pousa de novo")
	assert_lt(absf(player.global_position.x - balsa.global_position.x), 1.5, "em cima da balsa")


## A balsa freia nas pontas e quem pula de cima segue com a velocidade do
## pulo: com ciclo curto o jogador passava dela e caía na água (validação no
## celular). Com o ciclo do JSON, pular em qualquer ponto da ida e volta pousa
## de novo na balsa.
func test_pulo_em_qualquer_ponto_pousa_na_balsa() -> void:
	for m: Dictionary in _moveis():
		var tam: Array = m["tam"]
		for fase: float in [0.1, 0.2, 0.3, 0.4, 0.6, 0.7, 0.8, 0.9]:
			var balsa := PlataformaMovel.new()
			balsa.de = Vector3(float(m["de"][0]), 80.0, float(m["de"][1]))
			balsa.ate = Vector3(float(m["ate"][0]), 80.0, float(m["ate"][1]))
			balsa.periodo = float(m["periodo"])
			balsa.tamanho = Vector2(float(tam[0]), float(tam[1]))
			balsa._tempo = fase * balsa.periodo
			add_child(balsa)
			await wait_physics_frames(1)
			var player := PlayerScene.instantiate() as Player
			add_child(player)
			player.global_position = balsa.global_position + Vector3(0, 1.0, 0)
			player.set_physics_process(true)
			await wait_physics_frames(8)
			player.velocity.y = Player.FORCA_PULO
			await wait_physics_frames(80)
			var d := player.global_position - balsa.global_position
			var dentro := absf(d.x) < balsa.tamanho.x / 2.0 and absf(d.z) < balsa.tamanho.y / 2.0
			assert_true(
				player.is_on_floor() and dentro, "%s fase %.1f: desvio %s" % [m["de"], fase, d]
			)
			player.free()
			balsa.free()
