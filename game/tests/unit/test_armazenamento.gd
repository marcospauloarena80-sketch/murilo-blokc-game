extends GutTest
## Armazenamento (ADR-043): equipe 1..6, caixas, favoritos protegidos, filtros.


func before_each() -> void:
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []


func after_each() -> void:
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []


func test_depositar_e_retirar_sem_duplicar() -> void:
	var a := CreatureInstance.new("charmander", 5)
	var b := CreatureInstance.new("eevee", 5)
	GameState.equipe_cubelins = [a, b]
	assert_eq(Armazenamento.depositar(a), "")
	assert_eq(Armazenamento.depositar(a), "Esse Pokémon não está na equipe.")
	assert_eq(GameState.deposito_cubelins.size(), 1)
	assert_eq(Armazenamento.retirar(a), "")
	assert_eq(GameState.equipe_cubelins.size(), 2)
	assert_eq(GameState.deposito_cubelins.size(), 0)


func test_equipe_nunca_fica_vazia() -> void:
	var a := CreatureInstance.new("charmander", 5)
	GameState.equipe_cubelins = [a]
	assert_ne(Armazenamento.depositar(a), "")
	assert_eq(GameState.equipe_cubelins.size(), 1)


func test_equipe_maxima_de_seis() -> void:
	for i in range(GameState.MAX_EQUIPE):
		GameState.equipe_cubelins.append(CreatureInstance.new("sentret", 3))
	var extra := CreatureInstance.new("eevee", 3)
	GameState.deposito_cubelins = [extra]
	assert_ne(Armazenamento.retirar(extra), "")
	assert_eq(GameState.equipe_cubelins.size(), GameState.MAX_EQUIPE)
	assert_true(GameState.deposito_cubelins.has(extra))


func test_favorito_nao_pode_ser_solto() -> void:
	var a := CreatureInstance.new("eevee", 3)
	a.favorito = true
	GameState.deposito_cubelins = [a]
	assert_ne(Armazenamento.soltar(a), "")
	assert_eq(GameState.deposito_cubelins.size(), 1)
	a.favorito = false
	assert_eq(Armazenamento.soltar(a), "")
	assert_eq(GameState.deposito_cubelins.size(), 0)


func test_caixa_so_no_deposito_e_dentro_do_limite() -> void:
	var a := CreatureInstance.new("eevee", 3)
	GameState.equipe_cubelins = [a]
	assert_ne(Armazenamento.mover_para_caixa(a, 2), "")
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = [a]
	assert_eq(Armazenamento.mover_para_caixa(a, 2), "")
	assert_eq(a.caixa, 2)
	assert_ne(Armazenamento.mover_para_caixa(a, CreatureInstance.MAX_CAIXAS), "")
	assert_eq(a.caixa, 2)


func test_filtros_por_nome_tipo_caixa_favorito_e_evolucao() -> void:
	var eevee := CreatureInstance.new("eevee", 10)
	var charmander := CreatureInstance.new("charmander", 20)
	var snorlax := CreatureInstance.new("snorlax", 30)
	charmander.caixa = 1
	snorlax.favorito = true
	var lista: Array[CreatureInstance] = [snorlax, charmander, eevee]
	assert_eq(Armazenamento.filtrar(lista, {"texto": "char"}), [charmander])
	assert_eq(Armazenamento.filtrar(lista, {"tipo": "fire"}), [charmander])
	assert_eq(Armazenamento.filtrar(lista, {"caixa": 1}), [charmander])
	assert_eq(Armazenamento.filtrar(lista, {"favoritos": true}), [snorlax])
	assert_false(Armazenamento.filtrar(lista, {"evolui": true}).has(snorlax))


func test_ordenacao() -> void:
	var eevee := CreatureInstance.new("eevee", 10)
	var charmander := CreatureInstance.new("charmander", 20)
	var lista: Array[CreatureInstance] = [eevee, charmander]
	assert_eq(Armazenamento.filtrar(lista, {"ordem": "numero"})[0], charmander)
	assert_eq(Armazenamento.filtrar(lista, {"ordem": "nome"})[0], charmander)
	assert_eq(Armazenamento.filtrar(lista, {"ordem": "nivel"})[0], charmander)
	eevee.nivel = 50
	assert_eq(Armazenamento.filtrar(lista, {"ordem": "nivel"})[0], eevee)


func test_caixa_favorito_e_historico_sobrevivem_ao_save() -> void:
	var a := CreatureInstance.new("eevee", 3)
	a.caixa = 4
	a.favorito = true
	a.bloquear_evolucao = true
	a.registrar("Capturado")
	var volta := CreatureInstance.carregar_serializado(a.serializar())
	assert_eq(volta.caixa, 4)
	assert_true(volta.favorito)
	assert_true(volta.bloquear_evolucao)
	assert_eq(volta.historico, ["Capturado"] as Array[String])
