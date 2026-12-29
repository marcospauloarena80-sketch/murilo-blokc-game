extends GutTest
## Evolução fora de batalha (ADR-043): pedra, troca simulada, bloqueio e registro.


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func test_pedra_evolui_e_e_gasta_so_quando_serve() -> void:
	var pikachu := CreatureInstance.new("pikachu", 10)
	pikachu.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	GameState.equipe_cubelins = [pikachu]
	assert_eq(Evolucao.itens_que_servem(pikachu), [] as Array[String])
	GameState.adicionar_item("pedra_trovao", 1)
	GameState.adicionar_item("pedra_fogo", 1)
	assert_eq(Evolucao.itens_que_servem(pikachu), ["pedra_trovao"] as Array[String])
	assert_false(Evolucao.usar_item(pikachu, "pedra_fogo"), "pedra errada não faz nada")
	assert_eq(Bolsa.contar("pedra_fogo"), 1)
	assert_true(Evolucao.usar_item(pikachu, "pedra_trovao"))
	assert_eq(pikachu.especie_id, "raichu")
	assert_eq(Bolsa.contar("pedra_trovao"), 0)
	assert_true(GameState.especies_capturadas.has("raichu"), "Pokédex registra a evolução")
	assert_string_contains(" ".join(PackedStringArray(pikachu.historico)), "Raichu")


func test_sem_pedra_nao_evolui() -> void:
	var pikachu := CreatureInstance.new("pikachu", 10)
	pikachu.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	assert_false(Evolucao.usar_item(pikachu, "pedra_trovao"))
	assert_eq(pikachu.especie_id, "pikachu")


func test_troca_sem_item_quando_a_especie_nao_pede() -> void:
	var kadabra := CreatureInstance.new("kadabra", 20)
	kadabra.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	GameState.equipe_cubelins = [kadabra]
	assert_eq(Evolucao.troca_possivel(kadabra)["para"], "alakazam")
	assert_true(Evolucao.trocar(kadabra))
	assert_eq(kadabra.especie_id, "alakazam")
	assert_true(GameState.equipe_cubelins.has(kadabra), "o Pokémon volta para a equipe")


func test_troca_que_pede_item_segurado() -> void:
	var porygon := CreatureInstance.new("porygon", 10)
	porygon.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	assert_true(Evolucao.troca_possivel(porygon).is_empty())
	assert_eq(Evolucao.item_faltando_para_troca(porygon), "melhoria")
	assert_false(Evolucao.trocar(porygon))
	GameState.adicionar_item("melhoria", 1)
	assert_true(Evolucao.trocar(porygon))
	assert_eq(porygon.especie_id, "porygon2")
	assert_eq(Bolsa.contar("melhoria"), 0)


func test_especie_sem_troca_nao_troca() -> void:
	var eevee := CreatureInstance.new("eevee", 10)
	eevee.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	assert_true(Evolucao.troca_possivel(eevee).is_empty())
	assert_false(Evolucao.trocar(eevee))


func test_evolucao_muda_atributos_tipos_e_golpes() -> void:
	var eevee := CreatureInstance.new("eevee", 20)
	eevee.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	var ataque_antes := eevee.stat("spa")
	GameState.adicionar_item("pedra_gelo", 1)
	assert_true(Evolucao.usar_item(eevee, "pedra_gelo"))
	assert_eq(eevee.especie_id, "glaceon")
	assert_eq(eevee.tipos(), ["ice"] as Array[String])
	assert_gt(eevee.stat("spa"), ataque_antes)


func test_bloquear_evolucao_por_nivel() -> void:
	var charmander := CreatureInstance.new("charmander", 15)
	charmander.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS  ## ADR-060
	charmander.bloquear_evolucao = true
	charmander.ganhar_xp(charmander.xp_para_proximo_nivel())
	assert_eq(charmander.nivel, 16)
	assert_eq(charmander.especie_id, "charmander")
	assert_eq(charmander.evolucao_pendente(), "", "impedida: nem pergunta")
	charmander.bloquear_evolucao = false
	assert_eq(charmander.evolucao_pendente(), "charmeleon")
	assert_eq(charmander.especie_id, "charmander", "liberar não evolui sozinho")


func test_consumir_e_tudo_ou_nada() -> void:
	GameState.adicionar_item("pedra_lunar", 1)
	assert_false(Bolsa.consumir("pedra_lunar", 2))
	assert_eq(Bolsa.contar("pedra_lunar"), 1)
	assert_true(Bolsa.consumir("pedra_lunar", 1))
	assert_eq(Bolsa.contar("pedra_lunar"), 0)
