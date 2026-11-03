extends GutTest
## Ver docs/01-GDD.md §3 e docs/07-DECISOES.md ADR-024/ADR-040 — tempestade
## dobra o peso das espécies de tipo Elétrico no sorteio de spawn, sem
## suprimir as outras (o peso base vem da raridade).


func _vezes(especie_id: String, periodo: String = "noite") -> int:
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	var vezes := 0
	for def: CreatureDef in spawner._especies_do_periodo_e_bioma(periodo, "campos_dourados"):
		if def.especie_id == especie_id:
			vezes += 1
	return vezes


func _ligar_tempestade() -> void:
	var clima := WeatherSystem.new()
	add_child_autofree(clima)
	clima._sortear_clima(0.95)  # tempestade
	assert_true(clima.eh_tempestade(), "pré-condição: tempestade")


func test_sem_tempestade_eletrico_tem_o_peso_da_raridade() -> void:
	assert_true(CreatureRegistry.get_creature("shinx").tipos.has("electric"))
	assert_eq(_vezes("shinx"), CreatureSpawner.PESO_POR_RARIDADE["comum"])


func test_com_tempestade_eletrico_tem_peso_dobrado() -> void:
	_ligar_tempestade()
	assert_eq(
		_vezes("shinx"),
		2 * CreatureSpawner.PESO_POR_RARIDADE["comum"],
		"tempestade deveria dobrar o peso do tipo Elétrico"
	)


func test_com_tempestade_outros_tipos_mantem_o_peso() -> void:
	_ligar_tempestade()
	assert_eq(
		_vezes("rookidee", "dia"),
		CreatureSpawner.PESO_POR_RARIDADE["comum"],
		"tempestade só afeta o tipo Elétrico, não Voador"
	)
