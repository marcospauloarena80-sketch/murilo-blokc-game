extends GutTest
## ADR-057: as peças do Theo têm os elementos da prancha nos lugares certos
## (frente = -Z, esquerdo do personagem = -X, célula de 0,05 m).


func test_cabeca_tem_oculos_na_testa_com_lentes_azuis_e_tira() -> void:
	var m := TheoPecas.cabeca("neutro")

	assert_eq(m.material_de(Vector3i(1, 10, -2)), "lente", "lente esquerda no alto da testa")
	assert_eq(m.material_de(Vector3i(7, 11, -2)), "lente", "lente direita")
	assert_eq(m.cor_de(Vector3i(-1, 10, -2)), TheoPecas.ARMACAO, "armação em volta")
	assert_eq(m.cor_de(Vector3i(4, 10, -2)), TheoPecas.ARMACAO_ESCURA, "ponte")
	assert_eq(m.cor_de(Vector3i(4, 9, -1)), TheoPecas.TIRA, "tira na frente, sobre o cabelo")
	assert_eq(m.cor_de(Vector3i(4, 9, 9)), TheoPecas.TIRA, "tira atrás")
	assert_eq(m.material_de(Vector3i(4, 8, -1)), "cabelo", "cabelo entre a franja e os óculos")
	assert_eq(m.material_de(Vector3i(4, 7, -1)), "cabelo", "franja")
	assert_false(m.tem(Vector3i(4, 12, -2)), "óculos de 2 u de altura")
	assert_false(m.tem(Vector3i(4, 10, -3)), "óculos só 1 u à frente da testa")


func test_cabeca_tem_cabelo_em_camadas_com_tufos_acima_do_topo() -> void:
	var m := TheoPecas.cabeca("neutro")

	assert_eq(m.material_de(Vector3i(4, 9, 4)), "cabelo", "calota no topo")
	assert_eq(m.material_de(Vector3i(-1, 6, 4)), "cabelo", "1ª camada lateral")
	assert_eq(m.material_de(Vector3i(-2, 6, 4)), "cabelo", "2ª camada lateral")
	assert_eq(m.material_de(Vector3i(4, 5, 10)), "cabelo", "2ª camada na nuca")
	assert_eq(m.material_de(Vector3i(2, 11, 3)), "cabelo", "tufo 2 u acima do topo")
	assert_false(m.tem(Vector3i(4, 12, 4)), "nada acima da linha 12")
	assert_false(m.tem(Vector3i(1, 6, -1)), "franja irregular")


func test_rosto_tem_pupila_castanha_e_boca_aberta_quando_feliz() -> void:
	var neutro := TheoPecas.cabeca("neutro")
	var feliz := TheoPecas.cabeca("feliz")

	assert_eq(neutro.cor_de(Vector3i(2, 4, 0)), TheoPecas.PUPILA)
	assert_eq(neutro.cor_de(Vector3i(1, 4, 0)), TheoPecas.OLHO_BRANCO)
	assert_eq(neutro.contar_faces_expostas(), feliz.contar_faces_expostas(), "só as placas mudam")
	var total_neutro := 0
	var total_feliz := 0
	var malha_neutra := neutro.construir({})
	var malha_feliz := feliz.construir({})
	for s in malha_neutra.get_surface_count():
		total_neutro += malha_neutra.surface_get_array_len(s)
	for s in malha_feliz.get_surface_count():
		total_feliz += malha_feliz.surface_get_array_len(s)
	assert_ne(total_neutro, total_feliz)


func test_tronco_tem_jaqueta_camiseta_capuz_alca_cinto_e_mochila() -> void:
	var m := TheoPecas.tronco()

	assert_eq(m.cor_de(Vector3i(1, 8, -1)), TheoPecas.JAQUETA_CLARA, "painel da jaqueta à frente")
	assert_eq(m.cor_de(Vector3i(0, 8, 3)), TheoPecas.JAQUETA, "lateral azul")
	assert_eq(m.material_de(Vector3i(4, 10, 0)), "camisa", "camiseta aparece no meio")
	assert_eq(m.cor_de(Vector3i(4, 2, -1)), Color.TRANSPARENT, "nada à frente do meio na barra")
	assert_eq(m.cor_de(Vector3i(5, 13, 7)), TheoPecas.CAPUZ, "capuz dobrado nas costas")
	assert_eq(
		m.cor_de(Vector3i(5, 15, 8)), TheoPecas.CAPUZ, "gola do capuz erguida atrás do pescoço"
	)
	assert_eq(m.cor_de(Vector3i(8, 13, -2)), TheoPecas.ALCA_COURO, "alça começa no ombro direito")
	assert_eq(
		m.cor_de(Vector3i(1, 2, -2)), TheoPecas.ALCA_COURO, "alça termina no quadril esquerdo"
	)
	assert_eq(m.material_de(Vector3i(4, 7, -2)), "metal", "fivela dourada")
	assert_eq(m.cor_de(Vector3i(5, 0, 2)), TheoPecas.CINTO, "cinto")
	assert_eq(m.cor_de(Vector3i(4, 6, 8)), TheoPecas.MOCHILA, "mochila amarela atrás")
	assert_eq(m.cor_de(Vector3i(0, 5, 8)), TheoPecas.MOCHILA_SOMBRA, "bolso lateral")
	assert_eq(m.cor_de(Vector3i(4, 11, 10)), TheoPecas.POKE_VERMELHO, "símbolo na tampa")


func test_braco_tem_manga_azul_remendo_munhequeira_e_luva_com_placa() -> void:
	var direito := TheoPecas.braco(false)

	assert_eq(direito.cor_de(Vector3i(-1, 0, 2)), TheoPecas.JAQUETA, "manga entra no tronco (-X)")
	assert_eq(direito.cor_de(Vector3i(1, -3, 1)), TheoPecas.JAQUETA_CLARA, "punho claro")
	assert_eq(direito.material_de(Vector3i(1, -6, 1)), "pele", "antebraço de fora")
	assert_eq(direito.cor_de(Vector3i(1, -11, 1)), TheoPecas.MUNHEQUEIRA)
	assert_eq(direito.cor_de(Vector3i(1, -12, 1)), TheoPecas.LUVA)
	assert_eq(direito.material_de(Vector3i(1, -14, 1)), "pele", "pontas dos dedos")

	var esquerdo := TheoPecas.braco(true)
	assert_eq(esquerdo.cor_de(Vector3i(4, 0, 2)), TheoPecas.JAQUETA, "manga entra no tronco (+X)")
	var malha := esquerdo.construir({})
	var malha_direito := direito.construir({})
	var placas_esq := 0
	var placas_dir := 0
	for s in malha.get_surface_count():
		placas_esq += malha.surface_get_array_len(s)
	for s in malha_direito.get_surface_count():
		placas_dir += malha_direito.surface_get_array_len(s)
	assert_eq(placas_esq - placas_dir, 4, "o remendo do ombro só existe no braço esquerdo")


func test_perna_tem_bermuda_com_bolso_perna_de_fora_e_tenis_azul() -> void:
	var m := TheoPecas.perna(false)

	assert_eq(m.material_de(Vector3i(2, -4, 2)), "calca", "bermuda")
	assert_true(m.tem(Vector3i(5, -6, 2)), "bolso lateral saliente (+X)")
	assert_false(m.tem(Vector3i(5, -2, 2)), "bolso só do meio da coxa pra baixo")
	assert_eq(m.material_de(Vector3i(2, -11, 2)), "pele", "perna de fora")
	assert_eq(m.material_de(Vector3i(2, -16, 2)), "borracha", "solado")
	assert_eq(m.cor_de(Vector3i(2, -14, 2)), TheoPecas.GOLA_TENIS, "gola cinza do tênis")
	assert_eq(m.cor_de(Vector3i(2, -15, 2)), TheoPecas.TENIS, "cabedal azul")
	assert_eq(m.cor_de(Vector3i(2, -15, -1)), TheoPecas.BIQUEIRA)
	assert_eq(m.limites().position.y, -16.0, "pés em -0,95 m")

	var esquerda := TheoPecas.perna(true)
	assert_true(esquerda.tem(Vector3i(-1, -6, 2)), "bolso da esquerda pra -X")


func test_nenhuma_peca_passa_do_bloco() -> void:
	var cabeca := TheoPecas.cabeca("neutro").limites()
	assert_gte(cabeca.position.x, -2.0)
	assert_lte(cabeca.end.x, 11.0, "cabelo e óculos: 13 u")
	assert_lte(cabeca.end.y, 12.0, "topo dos tufos e dos óculos")
	assert_gte(cabeca.position.z, -2.0, "óculos 1 u à frente da cara")
	var tronco := TheoPecas.tronco().limites()
	assert_gte(tronco.position.x, 0.0)
	assert_lte(tronco.end.x, 10.0)
	assert_lte(tronco.end.z, 12.0, "mochila até 12 u atrás")
	assert_lte(tronco.end.y, 16.0, "gola do capuz")
	var braco := TheoPecas.braco(true).limites()
	assert_gte(braco.position.y, -14.0)
	var perna := TheoPecas.perna(true).limites()
	assert_gte(perna.position.y, -16.0)
	assert_lte(perna.end.y, 1.0)
