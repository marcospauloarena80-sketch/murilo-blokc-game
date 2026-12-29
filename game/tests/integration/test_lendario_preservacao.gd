extends GutTest
## Consolidação 2, B-007 e B-008 (R2.5): o lendário recebido é o mesmo que foi
## enfrentado e chega intacto pelo depósito, pela equipe e pelo save. Só
## compara: nenhum IV 31, golpe garantido, bônus ou mudança de nível. Hoje o
## jogo usa IV fixo (CreatureInstance.IV_PADRAO), sem EV e sem natureza.

const STATS: Array[String] = ["hp", "atk", "def", "spa", "spd", "spe"]
const ARENA_COMUM: String = "treinador_tico"
const ARQUIVO: String = "saves/b008_lendario.json"


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.mudar_estado(GameState.State.PLAYING)


func after_each() -> void:
	var caminho := PastaUsuario.caminho(ARQUIVO)
	if FileAccess.file_exists(caminho):
		DirAccess.remove_absolute(caminho)
	GameState.reiniciar_para_novo_jogo()


## Retrato comparável de um Pokémon: tudo o que define a força dele.
func _retrato(inst: CreatureInstance) -> Dictionary:
	var atributos := {}
	for nome_stat: String in STATS:
		atributos[nome_stat] = inst.stat(nome_stat)
	return {
		"especie": inst.especie_id,
		"nivel": inst.nivel,
		"atributos": atributos,
		"vida_maxima": inst.vida_maxima_efetiva(),
		"golpes": inst.ataques_conhecidos.duplicate(),
		"golpe_rapido": inst.golpe_rapido,
		"golpe_super": inst.golpe_super,
		"natureza": inst.natureza,
		"treino": inst.treino.duplicate(),
		"item": inst.item_segurado,
	}


func _chefe(especie: String) -> CreatureInstance:
	var arena := ArenaRegistry.get_arena(Lendarios.id_da_arena(especie))
	var equipe := arena.construir_equipe()
	assert_eq(equipe.size(), 1, especie + ": só o lendário")
	return equipe[0]


func _abrir_desafio(item: Dictionary) -> void:
	GameState.reiniciar_para_novo_jogo(String(item["dificuldade"]))
	GameState.campanha.ginasios_vencidos.append(String(item["mundo"]))
	GameState.equipe_cubelins = [CreatureInstance.new("eevee", 50)]


func test_b007_chefe_e_recompensa_iguais_em_todos_os_lendarios() -> void:
	var comparados := 0
	for item: Dictionary in Lendarios.entradas():
		var especie := String(item["especie"])
		_abrir_desafio(item)
		var chefe := _chefe(especie)
		var antes := _retrato(chefe)
		assert_eq(chefe.vida_atual, chefe.vida_maxima_efetiva(), especie + ": chefe inteiro")
		## Durante: a batalha só tira vida; o retrato não muda.
		var equipe: Array[CreatureInstance] = [GameState.equipe_cubelins[0]]
		var batalha := BattleService.new(equipe, chefe)
		batalha.executar_turno({"tipo": "rapido"}, {"tipo": "rapido"})
		assert_eq(_retrato(chefe), antes, especie + ": retrato do chefe durante a batalha")
		var recebido := DesafioLendario.conquistar_pela_vitoria(Lendarios.id_da_arena(especie))
		assert_not_null(recebido, especie)
		if recebido == null:
			continue
		assert_eq(_retrato(recebido), antes, especie + ": recompensa = chefe")
		assert_eq(recebido.nivel, Lendarios.nivel_do_desafio(GameState.campanha, especie), especie)
		assert_eq(recebido.vida_atual, recebido.vida_maxima_efetiva(), especie + ": vida cheia")
		assert_eq(recebido.natureza, "", especie + ": sem natureza (regra atual)")
		assert_true(recebido.treino.is_empty(), especie + ": sem treino (regra atual)")
		comparados += 1
	assert_eq(comparados, Lendarios.entradas().size())
	gut.p("B007|lendários comparados: %d" % comparados)


func test_b007_iv_continua_o_padrao() -> void:
	var item := Lendarios.do_mundo("normal", Campanha.FACIL)[0]
	_abrir_desafio(item)
	var especie := String(item["especie"])
	var recebido := DesafioLendario.conquistar_pela_vitoria(Lendarios.id_da_arena(especie))
	var base := recebido.especie_def().stat_base("atk")
	assert_eq(
		recebido.stat("atk"),
		CreatureInstance.calcular_stat(base, recebido.nivel, false),
		"fórmula com IV_PADRAO = %d" % CreatureInstance.IV_PADRAO
	)
	assert_eq(CreatureInstance.IV_PADRAO, 15)


## Salva como main.gd (CreatureInstance.serializar e Campanha.serializar, JSON
## em arquivo) e carrega como menu.gd (carregar_serializado), na pasta de
## testes da execução (PastaUsuario), nunca no save real.
func _salvar_e_carregar() -> void:
	var dados := {
		"equipe_cubelins": _serializar_lista(GameState.equipe_cubelins),
		"deposito_cubelins": _serializar_lista(GameState.deposito_cubelins),
		"campanha": GameState.campanha.serializar(),
	}
	var caminho := PastaUsuario.caminho(ARQUIVO)
	DirAccess.make_dir_recursive_absolute(caminho.get_base_dir())
	var arquivo := FileAccess.open(caminho, FileAccess.WRITE)
	arquivo.store_string(JSON.stringify(dados))
	arquivo.close()
	GameState.reiniciar_para_novo_jogo()
	var lido: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	GameState.equipe_cubelins = _carregar_lista(lido["equipe_cubelins"])
	GameState.deposito_cubelins = _carregar_lista(lido["deposito_cubelins"])
	GameState.campanha = Campanha.carregar_serializado(lido["campanha"])


func _serializar_lista(lista: Array[CreatureInstance]) -> Array:
	var resultado: Array = []
	for inst: CreatureInstance in lista:
		resultado.append(inst.serializar())
	return resultado


func _carregar_lista(lista: Array) -> Array[CreatureInstance]:
	var resultado: Array[CreatureInstance] = []
	for dados: Variant in lista:
		resultado.append(CreatureInstance.carregar_serializado(dados as Dictionary))
	return resultado


func _usar_numa_batalha() -> void:
	var batalha := BattleService.new(
		GameState.equipe_cubelins, ArenaRegistry.get_arena(ARENA_COMUM).construir_equipe()
	)
	batalha.de_treinador = true
	DesafioLendario.vigiar_batalha(batalha)


func test_b008_conquistar_deposito_equipe_salvar_carregar() -> void:
	var item := Lendarios.do_mundo("normal", Campanha.FACIL)[0]
	_abrir_desafio(item)
	var especie := String(item["especie"])
	var lendario := DesafioLendario.conquistar_pela_vitoria(Lendarios.id_da_arena(especie))
	lendario.vida_atual -= 3  ## a vida atual também precisa voltar igual
	var retrato := _retrato(lendario)
	var vida := lendario.vida_atual
	## Equipe -> depósito -> equipe (na frente, para lutar).
	assert_eq(Armazenamento.depositar(lendario), "")
	assert_true(GameState.deposito_cubelins.has(lendario))
	assert_eq(Armazenamento.tornar_companheiro(lendario), "")
	assert_eq(GameState.equipe_cubelins[0], lendario)
	assert_eq(_retrato(lendario), retrato, "depósito e equipe não mudam nada")
	_usar_numa_batalha()
	assert_eq(int(GameState.campanha.lendarios[especie]["restantes"]), 2)
	_salvar_e_carregar()
	var carregado: CreatureInstance = null
	for membro: CreatureInstance in GameState.equipe_cubelins:
		if membro.especie_id == especie:
			carregado = membro
	assert_not_null(carregado, "voltou na equipe")
	if carregado == null:
		return
	assert_eq(_retrato(carregado), retrato, "nível, atributos e golpes iguais depois do save")
	assert_eq(carregado.vida_atual, vida)
	var ficha: Dictionary = GameState.campanha.lendarios[especie]
	assert_eq(int(ficha["utilizacoes"]), 1)
	assert_eq(int(ficha["restantes"]), 2, "usos restantes preservados")
	assert_eq(String(ficha["situacao"]), Lendarios.DISPONIVEL)
	## Depois de carregar, continua contando e esgota no 3º uso.
	_usar_numa_batalha()
	_usar_numa_batalha()
	assert_eq(String(GameState.campanha.lendarios[especie]["situacao"]), Lendarios.ESGOTADO)


func test_b008_no_deposito_tambem_volta_igual() -> void:
	var item := Lendarios.do_mundo("normal", Campanha.FACIL)[0]
	_abrir_desafio(item)
	var especie := String(item["especie"])
	var lendario := DesafioLendario.conquistar_pela_vitoria(Lendarios.id_da_arena(especie))
	var retrato := _retrato(lendario)
	assert_eq(Armazenamento.depositar(lendario), "")
	_salvar_e_carregar()
	assert_eq(GameState.deposito_cubelins.size(), 1)
	assert_eq(_retrato(GameState.deposito_cubelins[0]), retrato)
	assert_eq(int(GameState.campanha.lendarios[especie]["restantes"]), Lendarios.LIMITE_USOS)
