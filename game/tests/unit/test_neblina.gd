extends GutTest
## Neblina localizada no Ginásio Normal (ADR-054).

var _area := Rect2(5, 85, 119, 182)


func test_longe_do_ginasio_a_neblina_fica_como_sempre() -> void:
	assert_eq(Neblina.distancias(Vector3(60, 40, 20), _area), Neblina.PADRAO, "no vilarejo")
	assert_eq(Neblina.distancias(Vector3(60, 40, 44), _area), Neblina.PADRAO, "a 41 da praça")


func test_dentro_do_ginasio_a_neblina_recua() -> void:
	assert_eq(Neblina.distancias(Vector3(64, 40, 90), _area), Neblina.GINASIO, "praça")
	assert_eq(Neblina.distancias(Vector3(64, 40, 200), _area), Neblina.GINASIO, "percurso")


func test_transicao_suave_na_faixa() -> void:
	var antes := Neblina.distancias(Vector3(64, 40, 85 - 30), _area)
	var meio := Neblina.distancias(Vector3(64, 40, 85 - 20), _area)
	var perto := Neblina.distancias(Vector3(64, 40, 85 - 10), _area)
	assert_gt(meio.y, antes.y, "fica mais limpa chegando")
	assert_gt(perto.y, meio.y, "e mais ainda perto")
	assert_lt(perto.y, Neblina.GINASIO.y, "sem salto na borda")
	assert_almost_eq(meio.y, (Neblina.PADRAO.y + Neblina.GINASIO.y) / 2.0, 0.01, "metade no meio")


func test_area_do_ginasio_vem_da_planta() -> void:
	var c := PlantaGinasio.config("normal")
	var o := PlantaGinasio.origem("normal")
	var area := Neblina.area_do_ginasio()
	assert_eq(area.position, Vector2(o), "origem")
	assert_eq(area.size, Vector2(float(c["largura"]), float(c["profundidade"])), "tamanho")
