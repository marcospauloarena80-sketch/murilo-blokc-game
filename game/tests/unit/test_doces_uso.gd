extends GutTest
## Doces (E-004): +1 nível pelo funil do Doce Raro e +1 batalha no contador pelo
## funil das poções. Nunca evolui sozinho nem pula o requisito natural.


func before_each() -> void:
	GameState.campanha = Campanha.new()
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []


func after_each() -> void:
	GameState.campanha = Campanha.new()
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []


func test_custo_por_nivel_de_destino() -> void:
	var casos := {1: 2, 9: 2, 10: 4, 19: 4, 20: 6, 29: 6, 30: 8, 99: 8}
	for nivel: int in casos:
		assert_eq(Doces.custo_nivel(nivel), casos[nivel], "Nv.%d -> Nv.%d" % [nivel, nivel + 1])


func test_subir_nivel_gasta_e_sobe_um() -> void:
	var c := CreatureInstance.new("charmander", 5)
	Doces.adicionar("charmander", 10)
	var r := Doces.subir_nivel(c)
	assert_true(r["ok"], r["texto"])
	assert_eq(c.nivel, 6)
	assert_eq(Doces.saldo("charmander"), 8)
	assert_true(Doces.registro()[-1].contains("-2"))


func test_subir_nivel_igual_ao_doce_raro() -> void:
	var a := CreatureInstance.new("eevee", 12)
	var b := CreatureInstance.new("eevee", 12)
	UsoItem.usar(ItemRegistry.get_item("doce_raro"), a)
	Doces.adicionar("eevee", 20)
	Doces.subir_nivel(b)
	assert_eq([b.nivel, b.xp, b.vida_atual], [a.nivel, a.xp, a.vida_atual])


func test_sem_saldo_nao_sobe_nem_gasta() -> void:
	var c := CreatureInstance.new("charmander", 25)
	Doces.adicionar("charmander", 5)  ## Nv.25 -> 26 custa 6
	var r := Doces.subir_nivel(c)
	assert_false(r["ok"])
	assert_eq(c.nivel, 25)
	assert_eq(Doces.saldo("charmander"), 5)


func test_nivel_maximo_e_desmaiado_nao_gastam() -> void:
	Doces.adicionar("charmander", 50)
	var topo := CreatureInstance.new("charmander", CreatureInstance.NIVEL_MAXIMO)
	assert_false(Doces.subir_nivel(topo)["ok"])
	var caido := CreatureInstance.new("charmander", 5)
	caido.vida_atual = 0
	assert_false(Doces.subir_nivel(caido)["ok"])
	assert_eq(Doces.saldo("charmander"), 50)


func test_subir_nivel_oferece_evolucao_mas_nao_evolui() -> void:
	var c := CreatureInstance.new("charmander", 15)
	c.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS
	Doces.adicionar("charmander", 10)
	watch_signals(EventBus)
	Doces.subir_nivel(c)
	assert_eq(c.nivel, 16)
	assert_signal_emitted(EventBus, "evolucao_oferecida")
	assert_eq(c.especie_id, "charmander", "só o jogador aceita")


func test_subir_nivel_sem_as_10_batalhas_nao_libera_evolucao() -> void:
	var c := CreatureInstance.new("charmander", 15)
	Doces.adicionar("charmander", 10)
	watch_signals(EventBus)
	Doces.subir_nivel(c)
	assert_eq(c.nivel, 16)
	assert_signal_not_emitted(EventBus, "evolucao_oferecida")
	assert_eq(c.evolucao_pendente(), "")


func test_cinco_doces_somam_uma_batalha() -> void:
	var c := CreatureInstance.new("charmander", 5)
	Doces.adicionar("charmander", 12)
	assert_eq(Doces.somar_batalha(c), "")
	assert_eq(c.batalhas_selvagens, 1)
	assert_eq(Doces.saldo("charmander"), 7)
	assert_true(c.historico[-1].contains("Doces"))
	assert_eq(c.nivel, 5, "contador não sobe nível")


func test_contador_recusa_sem_gastar() -> void:
	var sem_saldo := CreatureInstance.new("charmander", 5)
	Doces.adicionar("charmander", 4)
	assert_ne(Doces.somar_batalha(sem_saldo), "")
	var final := CreatureInstance.new("charizard", 40)
	Doces.adicionar("charmander", 20)
	assert_ne(Doces.somar_batalha(final), "", "não evolui")
	var preso := CreatureInstance.new("charmander", 5)
	preso.bloquear_evolucao = true
	assert_ne(Doces.somar_batalha(preso), "")
	var cheio := CreatureInstance.new("charmander", 5)
	cheio.batalhas_selvagens = CreatureInstance.BATALHAS_NECESSARIAS
	assert_ne(Doces.somar_batalha(cheio), "", "contador já completo")
	assert_eq(Doces.saldo("charmander"), 24)
	assert_eq(sem_saldo.batalhas_selvagens, 0)


func test_contador_completo_oferece_mas_nao_evolui_nem_pula_nivel() -> void:
	var pronto := CreatureInstance.new("charmander", 16)
	pronto.batalhas_selvagens = 9
	var cedo := CreatureInstance.new("charmander", 5)
	cedo.batalhas_selvagens = 9
	Doces.adicionar("charmander", 20)
	watch_signals(EventBus)
	Doces.somar_batalha(cedo)
	assert_signal_not_emitted(EventBus, "evolucao_oferecida")
	assert_eq(cedo.evolucao_pendente(), "", "falta o nível: doce não substitui")
	Doces.somar_batalha(pronto)
	assert_signal_emitted(EventBus, "evolucao_oferecida")
	assert_eq(pronto.especie_id, "charmander")
