extends GutTest
## Proteção do prédio de ginásio (ADR-044): na Aventura nada se quebra nem se
## constrói do piso para cima, e edições antigas lá dentro (paredes quebradas
## antes da proteção) não voltam ao carregar o save. O Criativo segue livre.

var _cm: ChunkManager
var _nivel: int


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	_cm = ChunkManager.new()
	_cm._worldgen = WorldGenerator.new(3)
	_nivel = _cm._worldgen.nivel_do_vilarejo()


func after_each() -> void:
	_cm.free()
	GameState.reiniciar_para_novo_jogo()


func _parede_do_normal() -> Vector3i:
	var o := PlantaGinasio.origem("normal")
	return Vector3i(o.x, _nivel + 2, o.y + 20)


func test_parede_do_ginasio_e_protegida_na_aventura() -> void:
	assert_true(_cm.bloco_protegido(_parede_do_normal()))
	var o := PlantaGinasio.origem("rock")
	assert_true(_cm.bloco_protegido(Vector3i(o.x + 5, _nivel + 1, o.y + 5)))
	assert_false(_cm.bloco_protegido(Vector3i(64, _nivel + 1, 64)), "vilarejo livre")
	assert_false(_cm.bloco_protegido(_parede_do_normal() + Vector3i(0, -3, 0)), "subsolo livre")


func test_criativo_nao_protege() -> void:
	GameState.modo = GameState.MODO_CRIATIVO
	assert_false(_cm.bloco_protegido(_parede_do_normal()))


func test_delta_antigo_dentro_do_ginasio_nao_volta() -> void:
	var parede := _parede_do_normal()
	var chave_parede := "%d,%d,%d" % [parede.x, parede.y, parede.z]
	_cm.aplicar_delta({chave_parede: BlockRegistry.AR_ID, "64,40,64": 3})
	var salvo := _cm.exportar_delta()
	assert_false(salvo.has(chave_parede), "parede quebrada antes da proteção volta inteira")
	assert_true(salvo.has("64,40,64"), "fora do ginásio nada muda")


func test_delta_do_criativo_dentro_do_ginasio_fica() -> void:
	GameState.modo = GameState.MODO_CRIATIVO
	var parede := _parede_do_normal()
	var chave_parede := "%d,%d,%d" % [parede.x, parede.y, parede.z]
	_cm.aplicar_delta({chave_parede: BlockRegistry.AR_ID})
	assert_true(_cm.exportar_delta().has(chave_parede))
