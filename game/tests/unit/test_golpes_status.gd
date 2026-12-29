extends GutTest
## Consolidação 2, B-002 (parte de status) e B-005. Golpe de status continua
## usável (vaga de super, ação clássica com PP e Disco de Super Golpe) e produz
## o efeito da família; um golpe por família de efeito existente nos golpes de
## status de data/pokemon/golpes.json. B-005: mensagens claras sem mudar regra
## (escudo bloqueou/reduziu, sem energia, golpe sem efeito, imunidade).

const NIVEL: int = 50
const TENTATIVAS: int = 30


## Usa o golpe de status como super ataque até acertar (precisão < 100 erra
## em algumas sementes). Devolve a batalha depois do turno que acertou.
func _usar_como_super(golpe_id: String, alvo_especie: String = "rattata") -> BattleService:
	for semente in range(TENTATIVAS):
		var b := _batalha(golpe_id, alvo_especie, semente)
		b.executar_turno({"tipo": "super"}, {"tipo": "nada"})
		var errou := false
		for linha: String in b.mensagens:
			errou = errou or linha.contains("errou")
		if not errou:
			return b
	fail_test("%s errou em todas as sementes" % golpe_id)
	return null


func _batalha(golpe_id: String, alvo_especie: String, semente: int) -> BattleService:
	var atacante := CreatureInstance.new("clefable", NIVEL)
	atacante.golpe_super = golpe_id
	var reserva := CreatureInstance.new("eevee", NIVEL)
	var equipe: Array[CreatureInstance] = [atacante, reserva]
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var b := BattleService.new(equipe, CreatureInstance.new(alvo_especie, NIVEL), rng)
	b.somar_energia(atacante, BattleService.ENERGIA_MAXIMA)
	return b


func _gastou_energia(b: BattleService, golpe_id: String) -> void:
	assert_eq(
		b.energia_do_lado(0),
		BattleService.ENERGIA_MAXIMA - AttackRegistry.get_ataque(golpe_id).energia,
		golpe_id + ": gastou a energia do super"
	)


func test_condicoes_de_status() -> void:
	var casos := {
		"spore": "dormindo",
		"thunder_wave": "paralisado",
		"poison_gas": "envenenado",
		"toxic": "envenenado_grave",
		"will_o_wisp": "queimado",
	}
	for golpe_id: String in casos:
		var b := _usar_como_super(golpe_id)
		assert_eq(b.oponente_ativo().status, String(casos[golpe_id]), golpe_id)
		_gastou_energia(b, golpe_id)


func test_confundir() -> void:
	var b := _usar_como_super("confuse_ray")
	assert_true(b.esta_confuso(1))


func test_muda_atributo_do_alvo_e_o_proprio() -> void:
	var b := _usar_como_super("growl")
	assert_eq(b.estagio(1, "atk"), -1, "alvo:atk:-1")
	b = _usar_como_super("swords_dance")
	assert_eq(b.estagio(0, "atk"), 2, "proprio:atk:+2")


func test_cura() -> void:
	var b := _batalha("recover", "rattata", 1)
	var clefable := b.jogador_ativo()
	clefable.vida_atual = 10
	b.executar_turno({"tipo": "super"}, {"tipo": "nada"})
	assert_gt(clefable.vida_atual, 10)


func test_protecao_bloqueia_o_golpe_do_oponente() -> void:
	var b := _batalha("protect", "rattata", 1)
	var vida := b.jogador_ativo().vida_atual
	b.executar_turno({"tipo": "super"}, {"tipo": "rapido"})
	assert_true(b.mensagens.has("Clefable se protegeu!"))
	assert_eq(b.jogador_ativo().vida_atual, vida)


func test_clima() -> void:
	var b := _usar_como_super("rain_dance")
	assert_eq(b.clima, "chuva")


func test_dano_proprio_com_aumentos() -> void:
	var b := _usar_como_super("clangorous_soul")
	assert_eq(b.estagio(0, "spa"), 1)
	assert_lt(b.jogador_ativo().vida_atual, b.jogador_ativo().vida_maxima_efetiva())


## Famílias que hoje não fazem nada sozinhas (regra atual, sem mudança aqui):
## Teleport (troca_saida só troca depois de dano), Focus Energy (critico_alto
## só é lido em golpe de dano) e Splash (sem efeito). B-005: o log avisa.
func test_familias_sem_efeito_avisam_no_log() -> void:
	for golpe_id: String in ["teleport", "focus_energy", "splash"]:
		var b := _usar_como_super(golpe_id)
		assert_true(b.mensagens.has("Mas não teve efeito!"), golpe_id + ": " + str(b.mensagens))
		assert_eq(b.jogador_ativo().especie_id, "clefable", golpe_id + ": não trocou")


func test_status_continua_na_acao_classica_com_pp() -> void:
	var clefable := CreatureInstance.new("clefable", NIVEL)
	clefable.ataques_conhecidos = ["growl"] as Array[String]
	clefable.pp = {"growl": 5}
	var equipe: Array[CreatureInstance] = [clefable]
	var b := BattleService.new(equipe, CreatureInstance.new("rattata", NIVEL))
	b.executar_turno({"tipo": "golpe", "golpe": "growl"}, {"tipo": "nada"})
	assert_eq(clefable.pp_de("growl"), 4)
	assert_eq(b.estagio(1, "atk"), -1)


func test_status_continua_no_disco_de_super_golpe() -> void:
	var disco := ItemRegistry.get_item("disco_super_golpe")
	var charmander := CreatureInstance.new("charmander", 30)
	var opcoes := UsoItem.golpes_para_troca(disco, charmander)
	assert_true(opcoes.has("growl"), str(opcoes))
	assert_true(bool(UsoItem.trocar_golpe(disco, charmander, "growl")["ok"]))
	assert_eq(charmander.golpe_super, "growl")


## --- B-005 -----------------------------------------------------------------


func _contra(oponente: String, golpe_rapido: String = "thunder_shock") -> BattleService:
	var pikachu := CreatureInstance.new("pikachu", 20)
	pikachu.golpe_rapido = golpe_rapido
	var equipe: Array[CreatureInstance] = [pikachu]
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	return BattleService.new(equipe, CreatureInstance.new(oponente, 20), rng)


func test_mensagem_escudo_bloqueou_e_reduziu() -> void:
	var rattata := CreatureInstance.new("rattata", 20)
	rattata.golpe_rapido = "tackle"
	var equipe: Array[CreatureInstance] = [CreatureInstance.new("pikachu", 20)]
	var b := BattleService.new(equipe, rattata)
	b.executar_turno({"tipo": "escudo"}, {"tipo": "rapido"})
	var i := b.mensagens.find("Pikachu perdeu 0 de vida.")
	assert_gt(i, -1, str(b.mensagens))
	assert_eq(b.mensagens[i + 1], "O escudo bloqueou todo o dano!")
	b.escudos_usados = BattleService.ESCUDOS_PLENOS
	b.executar_turno({"tipo": "escudo"}, {"tipo": "rapido"})
	assert_true(b.mensagens.has("O escudo reduziu o dano pela metade."), str(b.mensagens))


func test_mensagem_sem_energia_diz_que_usou_o_rapido() -> void:
	var b := _contra("rattata")
	b.executar_turno({"tipo": "super"}, {"tipo": "nada"})
	var i := b.mensagens.find("Pikachu não tem energia para o super ataque!")
	assert_gt(i, -1)
	assert_eq(b.mensagens[i + 1], "Pikachu usa o ataque rápido no lugar.")
	assert_eq(b.mensagens[i + 2], "Pikachu usou Thunder Shock!")


func test_mensagem_imunidade_explica_o_tipo() -> void:
	var b := _contra("sandshrew")
	b.executar_turno({"tipo": "rapido"}, {"tipo": "nada"})
	var i := b.mensagens.find("Não afetou Sandshrew selvagem...")
	assert_gt(i, -1, str(b.mensagens))
	assert_eq(
		b.mensagens[i + 1],
		"Golpes do tipo %s não afetam Sandshrew selvagem." % TabelaTipos.nome("electric")
	)
