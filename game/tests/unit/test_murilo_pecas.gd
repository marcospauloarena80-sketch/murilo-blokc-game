extends GutTest
## ADR-056: as peças do Murilo têm os elementos de identidade da capa nos
## lugares certos da grade (frente = -Z, esquerdo do personagem = -X).


func test_cabeca_tem_olhos_na_frente_com_pupila_do_lado_de_dentro() -> void:
	var m := MuriloPecas.cabeca("neutro")

	for celula: Vector3i in [
		Vector3i(1, 4, 0), Vector3i(1, 5, 0), Vector3i(7, 4, 0), Vector3i(7, 5, 0)
	]:
		assert_eq(m.material_de(celula), "olhos", "branco em %s" % celula)
		assert_eq(m.cor_de(celula), MuriloPecas.OLHO_BRANCO)
	for celula: Vector3i in [Vector3i(2, 4, 0), Vector3i(6, 5, 0)]:
		assert_eq(m.cor_de(celula), MuriloPecas.PUPILA, "pupila em %s" % celula)
	assert_eq(m.material_de(Vector3i(4, 4, 0)), "pele", "o meio da cara é pele")


func test_cabeca_tem_bone_em_cima_com_aba_a_frente_e_painel_branco() -> void:
	var m := MuriloPecas.cabeca("neutro")

	assert_eq(
		m.material_de(Vector3i(4, 10, 4)), "detalhe", "copa acima do topo da cabeça (linha 8)"
	)
	assert_eq(m.cor_de(Vector3i(4, 10, 4)), MuriloPecas.BONE)
	assert_eq(m.cor_de(Vector3i(4, 10, -1)), MuriloPecas.BONE_PAINEL, "painel frontal branco")
	assert_true(m.tem(Vector3i(4, 8, -5)), "aba na linha 8, 4 u à frente da cara")
	assert_false(m.tem(Vector3i(4, 9, -5)), "a aba tem 1 u de espessura")
	assert_false(m.tem(Vector3i(-1, 10, -1)), "canto da copa chanfrado")


func test_cabeca_tem_cabelo_nas_laterais_na_nuca_e_franja() -> void:
	var m := MuriloPecas.cabeca("neutro")

	assert_eq(m.material_de(Vector3i(-1, 6, 4)), "cabelo", "lateral esquerda")
	assert_eq(m.material_de(Vector3i(9, 6, 4)), "cabelo", "lateral direita")
	assert_eq(m.material_de(Vector3i(4, 5, 9)), "cabelo", "nuca, 1ª camada")
	assert_eq(m.material_de(Vector3i(4, 5, 10)), "cabelo", "nuca, 2ª camada")
	assert_false(m.tem(Vector3i(4, 2, 9)), "a nuca não desce até o queixo")
	assert_eq(m.material_de(Vector3i(2, 7, -1)), "cabelo", "franja na testa")
	assert_false(m.tem(Vector3i(2, 5, -1)), "a franja não cobre os olhos")
	assert_eq(m.material_de(Vector3i(-1, 3, 3)), "pele", "orelha sob o cabelo")


func test_expressao_feliz_so_muda_as_placas_da_boca() -> void:
	var neutro := MuriloPecas.cabeca("neutro")
	var feliz := MuriloPecas.cabeca("feliz")

	assert_eq(neutro.contar_faces_expostas(), feliz.contar_faces_expostas(), "mesmas células")
	var malha_neutra := neutro.construir({})
	var malha_feliz := feliz.construir({})
	var total_neutro := 0
	var total_feliz := 0
	for s in malha_neutra.get_surface_count():
		total_neutro += malha_neutra.surface_get_array_len(s)
	for s in malha_feliz.get_surface_count():
		total_feliz += malha_feliz.surface_get_array_len(s)
	assert_ne(total_neutro, total_feliz, "boca feliz tem mais placas")


func test_tronco_tem_colete_alcas_cinto_e_mochila() -> void:
	var m := MuriloPecas.tronco()

	assert_eq(m.cor_de(Vector3i(0, 8, -1)), MuriloPecas.COLETE_CLARO, "painel do colete à frente")
	assert_eq(m.material_de(Vector3i(4, 8, 0)), "camisa", "camisa aparece no meio")
	assert_eq(m.cor_de(Vector3i(2, 8, -1)), MuriloPecas.ALCA, "alça esquerda")
	assert_eq(m.cor_de(Vector3i(7, 8, -1)), MuriloPecas.ALCA, "alça direita")
	assert_eq(m.cor_de(Vector3i(5, 0, 0)), MuriloPecas.CINTO, "cinto na base")
	assert_eq(m.material_de(Vector3i(4, 0, -2)), "metal", "fivela de metal")
	assert_eq(m.cor_de(Vector3i(4, 6, 8)), MuriloPecas.MOCHILA, "corpo da mochila atrás (z > 6)")
	assert_eq(m.cor_de(Vector3i(4, 11, 8)), MuriloPecas.MOCHILA_CLARO, "tampa")
	assert_eq(m.cor_de(Vector3i(4, 12, 10)), MuriloPecas.POKE_VERMELHO, "símbolo na tampa")
	assert_eq(m.material_de(Vector3i(3, 6, 11)), "metal", "fecho da presilha")
	assert_eq(m.cor_de(Vector3i(2, 13, -1)), MuriloPecas.COLETE, "gola vermelha")
	assert_false(m.tem(Vector3i(4, 13, -1)), "gola aberta no meio")


func test_braco_tem_manga_larga_antebraco_de_pele_e_luva_sem_dedos() -> void:
	var m := MuriloPecas.braco(false)

	assert_eq(
		m.material_de(Vector3i(-1, 0, 2)),
		"camisa",
		"manga entra 1 u no tronco (-X no braço direito)"
	)
	assert_false(m.tem(Vector3i(4, 0, 2)), "manga não passa do lado de fora")
	assert_false(m.tem(Vector3i(-1, 1, -1)), "ombro chanfrado")
	assert_eq(m.material_de(Vector3i(1, -7, 1)), "pele", "antebraço")
	assert_eq(m.cor_de(Vector3i(1, -12, 1)), MuriloPecas.LUVA, "luva")
	assert_eq(m.material_de(Vector3i(1, -14, 1)), "pele", "pontas dos dedos de fora")
	assert_eq(m.cor_de(Vector3i(3, -12, 1)), MuriloPecas.LUVA_CLARA, "nós no lado de fora (+X)")
	assert_true(m.tem(Vector3i(0, -13, -1)), "polegar à frente, do lado de dentro")

	var esquerdo := MuriloPecas.braco(true)
	assert_eq(
		esquerdo.material_de(Vector3i(4, 0, 2)),
		"camisa",
		"manga entra no tronco (+X no braço esquerdo)"
	)
	assert_eq(
		esquerdo.cor_de(Vector3i(0, -12, 1)), MuriloPecas.LUVA_CLARA, "nós no lado de fora (-X)"
	)
	assert_true(esquerdo.tem(Vector3i(3, -13, -1)))


func test_perna_tem_jeans_barra_e_tenis_com_solado_branco() -> void:
	var m := MuriloPecas.perna(false)

	assert_eq(m.material_de(Vector3i(2, -5, 2)), "calca")
	assert_true(m.tem(Vector3i(2, -13, -1)), "barra avança à frente")
	assert_true(m.tem(Vector3i(5, -13, 2)), "barra avança pro lado de fora (+X)")
	assert_eq(m.material_de(Vector3i(2, -16, 2)), "borracha", "solado")
	assert_eq(m.cor_de(Vector3i(2, -16, -1)), MuriloPecas.SOLA, "solado avança 1 u à frente")
	assert_eq(m.cor_de(Vector3i(2, -14, 2)), MuriloPecas.TENIS, "cabedal vermelho")
	assert_eq(m.cor_de(Vector3i(2, -15, -1)), MuriloPecas.BIQUEIRA, "biqueira branca")
	assert_eq(m.cor_de(Vector3i(2, -14, -1)), MuriloPecas.LINGUA, "língua escura")
	assert_eq(m.limites().position.y, -16.0, "pés 16 u abaixo do quadril (-0,95 m)")

	var esquerda := MuriloPecas.perna(true)
	assert_true(esquerda.tem(Vector3i(-1, -13, 2)), "barra da esquerda avança pra -X")


func test_nenhuma_peca_passa_da_meia_largura_do_bloco() -> void:
	var cabeca := MuriloPecas.cabeca("neutro").limites()
	assert_gte(cabeca.position.x, -1.0)
	assert_lte(cabeca.end.x, 10.0, "cabeça com cabelo e boné: 11 u")
	assert_lte(cabeca.end.y, 12.0, "topo da copa do boné")
	var tronco := MuriloPecas.tronco().limites()
	assert_gte(tronco.position.x, 0.0)
	assert_lte(tronco.end.x, 10.0)
	assert_lte(tronco.end.z, 12.0, "mochila até 12 u atrás da origem (0,45 m)")
	var braco := MuriloPecas.braco(true).limites()
	assert_gte(braco.position.y, -14.0)
	assert_lte(braco.end.y, 2.0)
	var perna := MuriloPecas.perna(true).limites()
	assert_gte(perna.position.y, -16.0)
	assert_lte(perna.end.y, 1.0)
