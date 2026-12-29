extends GutTest
## Jornada linear por zonas (ADR-060): muro, portão e regras de passagem.


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func test_vilarejo_e_normal_na_zona_1_pedra_na_zona_2() -> void:
	assert_eq(Zonas.zona_de(64.0, 64.0), Zonas.ZONA_INICIAL, "vilarejo")
	var o := PlantaGinasio.origem("normal")
	assert_eq(Zonas.zona_de(o.x + 5, o.y + 5), Zonas.ZONA_INICIAL, "Ginásio Normal")
	var r := PlantaGinasio.origem("rock")
	var t := PlantaGinasio.tamanho("rock")
	for z: int in [r.y, r.y + t.y - 1]:
		assert_eq(Zonas.zona_de(r.x + 3, z), Zonas.ZONA_NORTE, "Ginásio Pedra inteiro ao norte")


func test_portao_fecha_ate_vencer_o_normal() -> void:
	assert_false(Zonas.divisa_aberta())
	GameState.campanha.ginasios_vencidos.append("normal")
	assert_true(Zonas.divisa_aberta())


func test_muro_protegido_inclusive_no_subsolo() -> void:
	var z := Zonas.z_divisa()
	assert_true(Zonas.protegido(Vector3i(10, 40, z)))
	assert_true(Zonas.protegido(Vector3i(10, 5, z)), "sem túnel por baixo")
	assert_false(Zonas.protegido(Vector3i(10, 40, z + 1)))


func test_mundo_gerado_tem_muro_e_portao_fechado() -> void:
	var gerador := WorldGenerator.new(1234)
	var nivel := gerador.nivel_do_vilarejo()
	var z := Zonas.z_divisa()
	var cz := z / ChunkData.SIZE_H
	var lz := z - cz * ChunkData.SIZE_H
	var faixa: Array = Zonas.divisa()["portao_x"]
	var x_portao := int(faixa[0]) + 1
	var chunk := gerador.gerar_chunk(x_portao / ChunkData.SIZE_H, cz)
	var lx := x_portao - (x_portao / ChunkData.SIZE_H) * ChunkData.SIZE_H
	assert_eq(chunk.get_block(lx, nivel + 1, lz), int(Zonas.divisa()["bloco_portao"]))
	var muro := gerador.gerar_chunk(0, cz)
	var achou := false
	for y in range(1, 64):
		if muro.get_block(3, y, lz) == int(Zonas.divisa()["bloco_muro"]):
			achou = true
	assert_true(achou, "muro de tijolo longe do portão")


func test_ponto_de_retorno_fica_ao_sul_do_muro() -> void:
	var p := Zonas.ponto_de_retorno(30)
	assert_eq(Zonas.zona_de(p.x, p.z), Zonas.ZONA_INICIAL)
	assert_true(Zonas.no_portao(int(p.x)))
