extends GutTest
## Doces (E-003): 3 por captura da linha; soltar do depósito dá 1/2/3 pelo
## estágio; favorito, equipe, companheiro e lendário ficam protegidos.


func before_each() -> void:
	GameState.campanha = Campanha.new()
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []
	Doces.ligar()


func after_each() -> void:
	GameState.campanha = Campanha.new()
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []


func test_captura_da_linha_da_3_doces_uma_vez_so() -> void:
	Doces.ligar()  ## ligar de novo não duplica
	EventBus.creature_captured.emit("charmeleon")
	assert_eq(Doces.saldo("charmander"), 3)
	EventBus.creature_captured.emit("charizard")
	assert_eq(Doces.saldo("charmander"), 6)
	assert_eq(Doces.saldo("eevee"), 0)
	assert_true(Doces.registro()[-1].contains("+3"))


func test_soltar_da_1_2_3_pelo_estagio() -> void:
	var esperado := {"charmander": 1, "charmeleon": 2, "charizard": 3}
	for especie: String in esperado:
		var c := CreatureInstance.new(especie, 5)
		GameState.deposito_cubelins = [c]
		var antes := Doces.saldo("charmander")
		assert_eq(Armazenamento.ganho_ao_soltar(c), esperado[especie], especie)
		assert_eq(Armazenamento.soltar(c), "")
		assert_eq(Doces.saldo("charmander") - antes, esperado[especie], especie)
		assert_eq(GameState.deposito_cubelins.size(), 0)


func test_soltar_entra_no_registro() -> void:
	var c := CreatureInstance.new("charmeleon", 5)
	GameState.deposito_cubelins = [c]
	Armazenamento.soltar(c)
	assert_true(Doces.registro()[-1].begins_with("Soltou Charmeleon"))
	assert_true(Doces.registro()[-1].contains("+2"))


func test_favorito_nao_solta_nem_da_doce() -> void:
	var c := CreatureInstance.new("charmander", 5)
	c.favorito = true
	GameState.deposito_cubelins = [c]
	assert_ne(Armazenamento.soltar(c), "")
	assert_eq(Doces.saldo("charmander"), 0)
	assert_eq(GameState.deposito_cubelins.size(), 1)


func test_equipe_e_companheiro_precisam_ir_ao_deposito() -> void:
	var a := CreatureInstance.new("charmander", 5)
	var b := CreatureInstance.new("eevee", 5)
	GameState.equipe_cubelins = [a, b]
	assert_ne(Armazenamento.soltar(a), "", "companheiro (o 1º) não solta")
	assert_ne(Armazenamento.soltar(b), "")
	assert_eq(Doces.saldo("charmander"), 0)
	assert_eq(GameState.equipe_cubelins.size(), 2)
	assert_eq(Armazenamento.depositar(b), "")
	assert_eq(Armazenamento.soltar(b), "")
	assert_eq(Doces.saldo("eevee"), 1)


func test_lendario_conquistado_nao_solta() -> void:
	var c := CreatureInstance.new("mewtwo", 50)
	GameState.deposito_cubelins = [c]
	assert_ne(Armazenamento.soltar(c), "")
	assert_eq(GameState.deposito_cubelins.size(), 1)
	assert_eq(Armazenamento.ganho_ao_soltar(c), 0)


func test_soltar_no_limite_nao_passa_de_999() -> void:
	Doces.adicionar("charmander", 999)
	var c := CreatureInstance.new("charizard", 5)
	GameState.deposito_cubelins = [c]
	assert_eq(Armazenamento.ganho_ao_soltar(c), 0, "a tela mostra o que realmente entra")
	assert_eq(Armazenamento.soltar(c), "")
	assert_eq(Doces.saldo("charmander"), Doces.LIMITE)
