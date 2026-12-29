# gdlint: disable=max-public-methods
extends GutTest
## Campanha (ADR-041): 18 ginásios, Normal primeiro, sequência salva e nunca
## ressorteada, níveis por posição e dificuldade, desbloqueio em ordem e
## recompensa completa uma vez só.


func _campanha(dificuldade: String = Campanha.FACIL, semente: int = 42) -> Campanha:
	var campanha := Campanha.new()
	campanha.iniciar(dificuldade, semente)
	return campanha


func test_catalogo_tem_os_18_tipos_com_equipes_validas() -> void:
	var tipos := CatalogoGinasios.tipos()
	assert_eq(tipos.size(), 18)
	for tipo: String in TabelaTipos.TIPOS:
		assert_true(tipos.has(tipo), "falta o ginásio %s" % tipo)
		var equipe := CatalogoGinasios.equipe(tipo)
		assert_eq(equipe.size(), 6, "equipe do ginásio %s" % tipo)
		for especie: String in equipe:
			assert_not_null(CreatureRegistry.get_creature(especie), "%s/%s" % [tipo, especie])


func test_lideres_confirmados_e_pendentes() -> void:
	assert_eq(CatalogoGinasios.nome_do_lider("normal"), "André")
	assert_eq(CatalogoGinasios.nome_do_lider("rock"), "Romeu")
	assert_eq(CatalogoGinasios.nome_do_lider("ground"), "Maya")
	assert_false(CatalogoGinasios.lider_confirmado("psychic"), "nome não inventado")
	assert_eq(CatalogoGinasios.nome_do_lider("psychic"), "Líder do tipo Psíquico")


func test_insignia_tem_um_nome_so_o_do_ginasio() -> void:
	## Auditoria QA-014: o log dizia "insígnia do André" e o diálogo, "Insígnia
	## Normal". O nome vem do ginásio, inclusive nos que não têm prédio.
	assert_eq(CatalogoGinasios.nome_da_insignia("normal"), "Insígnia Normal")
	assert_eq(CatalogoGinasios.nome_da_insignia("rock"), "Insígnia Pedra")
	assert_eq(CatalogoGinasios.nome_da_insignia("psychic"), "Insígnia Psíquico")
	for tipo: String in PlantaGinasio.FISICOS:
		var nome := CatalogoGinasios.nome_da_insignia(tipo)
		for npc: Dictionary in PlantaGinasio.config(tipo)["npcs"]:
			for chave: String in ["falas", "falas_vencido", "falas_bloqueado"]:
				for fala: Variant in npc.get(chave, []):
					if String(fala).contains("Insígnia "):
						assert_string_contains(String(fala), nome, "%s/%s" % [npc["id"], chave])


func test_intermediarios_do_normal_tem_especies_validas() -> void:
	var treinadores := CatalogoGinasios.intermediarios("normal")
	assert_eq(treinadores.size(), 4)
	for treinador: Dictionary in treinadores:
		for par: Variant in treinador["equipe"]:
			assert_not_null(CreatureRegistry.get_creature(String((par as Array)[0])))


func test_sequencia_comeca_no_normal_e_tem_os_18_sem_repetir() -> void:
	for semente: int in [1, 2, 3, 999, 123456]:
		var sequencia := Campanha.gerar_sequencia(semente)
		assert_eq(sequencia[0], "normal")
		assert_eq(sequencia.size(), 18)
		var unicos: Dictionary = {}
		for tipo: String in sequencia:
			unicos[tipo] = true
		assert_eq(unicos.size(), 18)


func test_mesma_semente_mesma_sequencia_e_sementes_diferentes_variam() -> void:
	assert_eq(Campanha.gerar_sequencia(7), Campanha.gerar_sequencia(7))
	var diferentes := 0
	for semente: int in range(1, 11):
		if Campanha.gerar_sequencia(semente) != Campanha.gerar_sequencia(7):
			diferentes += 1
	assert_gt(diferentes, 0, "a ordem varia entre campanhas")


func test_sequencia_salva_nunca_e_ressorteada() -> void:
	var campanha := _campanha(Campanha.MEDIA, 5)
	var dados := campanha.serializar()
	dados["semente"] = 999  ## mesmo com outra semente, vale a lista salva
	var carregada := Campanha.carregar_serializado(JSON.parse_string(JSON.stringify(dados)))
	assert_eq(carregada.sequencia, campanha.sequencia)
	assert_eq(carregada.dificuldade, Campanha.MEDIA)


func test_sequencia_corrompida_no_save_e_regerada_pela_semente() -> void:
	var carregada := Campanha.carregar_serializado({"semente": 5, "sequencia": ["fire"]})
	assert_eq(carregada.sequencia, Campanha.gerar_sequencia(5))


func test_niveis_do_andre_seguem_a_tabela_aprovada() -> void:
	assert_eq(Campanha.niveis_equipe(0, Campanha.FACIL), [5, 7, 10, 12, 14, 16])
	assert_eq(Campanha.niveis_equipe(0, Campanha.MEDIA), [10, 12, 16, 19, 22, 25])
	assert_eq(Campanha.niveis_equipe(0, Campanha.DIFICIL), [15, 18, 23, 28, 33, 38])


func test_nivel_cresce_com_a_posicao_e_com_a_dificuldade() -> void:
	for dif: String in Campanha.DIFICULDADES:
		var anterior := 0
		for pos in range(18):
			var ace := Campanha.nivel_ace(pos, dif)
			assert_gte(ace, anterior)
			anterior = ace
	assert_eq(Campanha.nivel_ace(17, Campanha.FACIL), 70)
	assert_eq(Campanha.nivel_ace(17, Campanha.MEDIA), 85)
	assert_eq(Campanha.nivel_ace(17, Campanha.DIFICIL), 100)
	assert_lt(Campanha.nivel_ace(9, Campanha.FACIL), Campanha.nivel_ace(9, Campanha.DIFICIL))


func test_primeiro_lider_exige_os_4_intermediarios_em_ordem() -> void:
	var campanha := _campanha()
	assert_false(campanha.disponivel("normal"))
	assert_true(campanha.intermediario_disponivel("theo"))
	assert_false(campanha.intermediario_disponivel("marina"))
	for id: String in ["theo", "marina", "rafael_normal", "helena"]:
		assert_true(campanha.intermediario_disponivel(id), id)
		campanha.registrar_vitoria(Campanha.PREFIXO_INTERMEDIARIO + id, false)
	assert_true(campanha.disponivel("normal"))


## Auditoria QA-011 (04/nov/2026): com 3 vencidos o motivo ainda falava de
## "os treinadores do ginásio", sem dizer que só faltava a Helena.
func test_motivo_do_lider_diz_quem_ainda_falta_vencer() -> void:
	var campanha := _campanha()
	var motivo := "Vença antes os treinadores do ginásio. "
	assert_eq(campanha.motivo_bloqueio("normal"), motivo + "Faltam: Theo, Marina, Rafael e Helena.")
	campanha.intermediarios_vencidos.assign(["theo", "marina"])
	assert_eq(campanha.motivo_bloqueio("normal"), motivo + "Faltam: Rafael e Helena.")
	campanha.intermediarios_vencidos.assign(["theo", "marina", "rafael_normal"])
	assert_eq(campanha.motivo_bloqueio("normal"), motivo + "Falta: Helena.")


func test_cada_ginasio_exige_o_anterior_da_sequencia() -> void:
	var campanha := _campanha()
	## O 2º é sempre o Pedra (ADR-060), que tem treinadores próprios antes do líder.
	campanha.intermediarios_vencidos.assign(
		["theo", "marina", "rafael_normal", "helena", "rock_mineira", "rock_alpinista"]
	)
	var segundo := campanha.sequencia[1]
	assert_false(campanha.disponivel(segundo))
	assert_ne(campanha.motivo_bloqueio(segundo), "")
	campanha.registrar_vitoria("ginasio_normal", false)
	assert_true(campanha.disponivel(segundo))


func test_recompensa_completa_sai_uma_vez_e_revanche_paga_fracao() -> void:
	var campanha := _campanha(Campanha.MEDIA)
	var primeira := campanha.registrar_vitoria("ginasio_normal", true)
	assert_true(primeira["unica"])
	assert_eq(primeira["moedas"], 1000)
	assert_eq(primeira["trofeu"], "Medalhão da Maestria")
	var revanche := campanha.registrar_vitoria("ginasio_normal", true)
	assert_false(revanche["unica"])
	assert_eq(revanche["moedas"], 100)
	assert_eq(revanche["trofeu"], "")
	var sem_paga := campanha.registrar_vitoria("ginasio_normal", false)
	assert_eq(sem_paga["moedas"], 0)
	assert_eq(campanha.trofeus, ["Medalhão da Maestria"])
	assert_eq(campanha.ginasios_vencidos, ["normal"])


func test_intermediario_entrega_itens_so_na_primeira_vitoria() -> void:
	var campanha := _campanha()
	var premio := campanha.registrar_vitoria("intermediario_theo", true)
	assert_eq(premio["moedas"], 100)
	assert_eq(premio["itens"], {"poke_bola": 3})
	var revanche := campanha.registrar_vitoria("intermediario_theo", true)
	assert_eq(revanche["itens"], {})


func test_arena_do_lider_tem_equipe_e_niveis_da_posicao() -> void:
	var campanha := _campanha(Campanha.DIFICIL)
	var arena := campanha.construir_arena("ginasio_normal")
	assert_eq(arena.guardiao_nome, "André")
	assert_true(arena.da_insignia)
	var equipe := arena.construir_equipe()
	assert_eq(equipe.size(), 6)
	assert_eq(equipe[0].especie_id, "sentret")
	assert_eq(equipe[5].nivel, 38)
	var ultimo := campanha.sequencia[17]
	var ultima := campanha.construir_arena("ginasio_" + ultimo).construir_equipe()
	assert_eq(ultima[5].nivel, 100)


func test_arena_do_intermediario_soma_bonus_da_dificuldade() -> void:
	var facil := _campanha(Campanha.FACIL).construir_arena("intermediario_helena")
	var dificil := _campanha(Campanha.DIFICIL).construir_arena("intermediario_helena")
	assert_eq(facil.construir_equipe()[2].nivel, 12)
	assert_eq(dificil.construir_equipe()[2].nivel, 21)
	assert_false(facil.da_insignia)


func test_perfil_da_ia_acompanha_a_dificuldade() -> void:
	assert_eq(_campanha(Campanha.FACIL).perfil_ia(), IaBatalha.FACIL)
	assert_eq(_campanha(Campanha.DIFICIL).perfil_ia(), IaBatalha.DIFICIL)


func test_jornada_linear_o_segundo_ginasio_e_sempre_o_pedra() -> void:
	## ADR-060: Normal (zona 1) e Pedra (zona 2, atrás do Muro das Colinas).
	for semente: int in [1, 7, 99, 12345]:
		var sequencia := Campanha.gerar_sequencia(semente)
		assert_eq(sequencia[0], "normal")
		assert_eq(sequencia[1], "rock")


## Consolidação 08/nov: save antigo com semente de campanha diferente da do mundo.
func test_save_antigo_alinha_a_ordem_das_zonas_sem_perder_vitorias() -> void:
	var c := Campanha.new()
	c.iniciar(Campanha.FACIL, 111)
	c.ginasios_vencidos = ["normal"] as Array[String]
	assert_true(c.alinhar_ao_mundo(222))
	assert_eq(c.semente, 222)
	assert_eq(c.sequencia, Campanha.gerar_sequencia(222))
	assert_false(c.alinhar_ao_mundo(222), "já alinhado")


func test_save_com_vitoria_fora_da_ordem_do_mundo_mantem_a_sequencia() -> void:
	var c := Campanha.new()
	c.iniciar(Campanha.FACIL, 111)
	var nova := Campanha.gerar_sequencia(222)
	c.ginasios_vencidos = ["normal", nova[5]] as Array[String]
	var antes := c.sequencia.duplicate()
	assert_false(c.alinhar_ao_mundo(222))
	assert_eq(c.sequencia, antes)
