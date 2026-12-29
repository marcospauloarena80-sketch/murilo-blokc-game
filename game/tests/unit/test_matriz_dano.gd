extends GutTest
## Consolidação 2, B-002 (R2.4): matriz de dano do estilo GO pelo BattleService
## de verdade. rápido × super × {neutro, vantagem, desvantagem, resistência
## dupla, imunidade} × {comum, lendário} × {Nv 5, 20, 50} × {sem, com escudo}.
## Sem escudo o jogador ataca; com escudo o oponente ataca e o jogador se
## protege (o escudo é ação do jogador). Golpes fixos (Thunder Shock rápido,
## Thunderbolt super, elétricos com STAB e precisão 100) para a efetividade
## depender só do alvo. Confere: dano > 0 quando não imune, dano no alvo e não
## no atacante, vida descontada = "perdeu N de vida", energia e recarga.

const RAPIDO_ID: String = "thunder_shock"
const SUPER_ID: String = "thunderbolt"
const ATACANTES: Dictionary = {"comum": "pikachu", "lendario": "zapdos"}
## efetividade -> [espécie do alvo, multiplicador esperado]
const ALVOS: Dictionary = {
	"neutro": ["rattata", 1.0],
	"vantagem": ["squirtle", 2.0],
	"desvantagem": ["magnemite", 0.5],
	"resistencia_dupla": ["appletun", 0.25],
	"imunidade": ["sandshrew", 0.0],
}
const NIVEIS: Array[int] = [5, 20, 50]
const MODOS: Array[String] = ["rapido", "super"]
const SEMENTE: int = 11


func _atacante(especie: String, nivel: int) -> CreatureInstance:
	var inst := CreatureInstance.new(especie, nivel)
	inst.golpe_rapido = RAPIDO_ID
	inst.golpe_super = SUPER_ID
	return inst


## Um turno. escudo: "" (jogador ataca), "pleno" ou "enfraquecido" (oponente
## ataca, jogador usa o escudo). Devolve o que mudou.
func _turno(
	atk_especie: String, alvo_especie: String, nivel: int, modo: String, escudo: String
) -> Dictionary:
	var atk := _atacante(atk_especie, nivel)
	var alvo := CreatureInstance.new(alvo_especie, nivel)
	var rng := RandomNumberGenerator.new()
	rng.seed = SEMENTE
	var lado_atk := 0 if escudo == "" else 1
	var equipe: Array[CreatureInstance] = [atk if lado_atk == 0 else alvo]
	var b := BattleService.new(equipe, alvo if lado_atk == 0 else atk, rng)
	if escudo == "enfraquecido":
		b.escudos_usados = BattleService.ESCUDOS_PLENOS
	if modo == "super":
		b.somar_energia(atk, BattleService.ENERGIA_MAXIMA)
	var energia_antes := b.energia_de(atk)
	var vida_alvo := alvo.vida_atual
	var vida_atk := atk.vida_atual
	var acao_atk := {"tipo": modo}
	var acao_def := {"tipo": "escudo" if escudo != "" else "nada"}
	if lado_atk == 0:
		b.executar_turno(acao_atk, acao_def)
	else:
		b.executar_turno(acao_def, acao_atk)
	return {
		"b": b,
		"atk": atk,
		"alvo": alvo,
		"lado_atk": lado_atk,
		"dano": vida_alvo - alvo.vida_atual,
		"dano_no_atacante": vida_atk - atk.vida_atual,
		"energia_antes": energia_antes,
		"energia_depois": b.energia_de(atk),
		"vida_alvo_antes": vida_alvo,
	}


func _linha_de_dano(r: Dictionary) -> String:
	var b: BattleService = r["b"]
	for linha: String in b.mensagens:
		if linha.ends_with("de vida.") and linha.contains(" perdeu "):
			return linha
	return ""


func _conferir_energia(r: Dictionary, modo: String, rotulo: String) -> void:
	var b: BattleService = r["b"]
	if modo == "rapido":
		var ganho := AttackRegistry.get_ataque(RAPIDO_ID).energia
		assert_eq(int(r["energia_depois"]), int(r["energia_antes"]) + ganho, rotulo + " energia")
	else:
		var custo := AttackRegistry.get_ataque(SUPER_ID).energia
		assert_eq(int(r["energia_depois"]), int(r["energia_antes"]) - custo, rotulo + " energia")
	assert_eq(b.recarga[int(r["lado_atk"])], 0, rotulo + " sem recarga (Thunderbolt)")


func _matriz_do_nivel(nivel: int) -> void:
	for tipo_atk: String in ATACANTES:
		for efetividade: String in ALVOS:
			var alvo_especie := String(ALVOS[efetividade][0])
			var mult := float(ALVOS[efetividade][1])
			var alvo_tipos := CreatureRegistry.get_creature(alvo_especie).tipos
			assert_eq(TabelaTipos.multiplicador("electric", alvo_tipos), mult, alvo_especie)
			for modo: String in MODOS:
				var rotulo := "%s %s %s Nv.%d" % [tipo_atk, modo, efetividade, nivel]
				var sem := _turno(String(ATACANTES[tipo_atk]), alvo_especie, nivel, modo, "")
				_conferir_sem_escudo(sem, mult, modo, rotulo)
				_conferir_escudo(
					String(ATACANTES[tipo_atk]), alvo_especie, nivel, modo, mult, rotulo
				)


func _conferir_sem_escudo(r: Dictionary, mult: float, modo: String, rotulo: String) -> void:
	var b: BattleService = r["b"]
	var atk: CreatureInstance = r["atk"]
	var golpe := AttackRegistry.get_ataque(RAPIDO_ID if modo == "rapido" else SUPER_ID)
	assert_true(b.mensagens.has("%s usou %s!" % [atk.nome_exibido(), golpe.nome]), rotulo)
	assert_eq(int(r["dano_no_atacante"]), 0, rotulo + ": dano não volta para o atacante")
	if mult == 0.0:
		assert_eq(int(r["dano"]), 0, rotulo + ": imune")
		assert_eq(b.ultimo_multiplicador, 0.0, rotulo)
	else:
		assert_gt(int(r["dano"]), 0, rotulo + ": dano > 0")
		var alvo: CreatureInstance = r["alvo"]
		var linha := _linha_de_dano(r)
		assert_true(linha.begins_with(alvo.nome_exibido()), rotulo + ": " + linha)
		assert_true(linha.ends_with("perdeu %d de vida." % int(r["dano"])), rotulo + ": " + linha)
		assert_eq(b.ultimo_multiplicador, mult, rotulo)
	_conferir_energia(r, modo, rotulo)


## Mesma semente: o turno sem escudo (oponente atacando o jogador parado) é a
## referência; escudo pleno zera e o enfraquecido divide por 2 (arredonda para
## baixo, regra existente).
func _conferir_escudo(
	atk_especie: String, alvo_especie: String, nivel: int, modo: String, mult: float, rotulo: String
) -> void:
	var referencia := _turno_oponente_sem_escudo(atk_especie, alvo_especie, nivel, modo)
	var pleno := _turno(atk_especie, alvo_especie, nivel, modo, "pleno")
	var meio := _turno(atk_especie, alvo_especie, nivel, modo, "enfraquecido")
	assert_eq(int(pleno["dano"]), 0, rotulo + " escudo pleno")
	assert_eq(int(pleno["dano_no_atacante"]), 0, rotulo + " escudo pleno: atacante intacto")
	_conferir_energia(pleno, modo, rotulo + " escudo pleno")
	var ref_dano := int(referencia["dano"])
	if mult == 0.0:
		assert_eq(int(meio["dano"]), 0, rotulo + " escudo enfraquecido, imune")
	elif ref_dano < int(referencia["vida_alvo_antes"]):
		assert_eq(int(meio["dano"]), int(floor(ref_dano * 0.5)), rotulo + " escudo enfraquecido")
	else:
		assert_lte(int(meio["dano"]), ref_dano, rotulo + " escudo enfraquecido (nocaute)")
	_conferir_energia(meio, modo, rotulo + " escudo enfraquecido")


func _turno_oponente_sem_escudo(
	atk_especie: String, alvo_especie: String, nivel: int, modo: String
) -> Dictionary:
	var atk := _atacante(atk_especie, nivel)
	var alvo := CreatureInstance.new(alvo_especie, nivel)
	var rng := RandomNumberGenerator.new()
	rng.seed = SEMENTE
	var equipe: Array[CreatureInstance] = [alvo]
	var b := BattleService.new(equipe, atk, rng)
	if modo == "super":
		b.somar_energia(atk, BattleService.ENERGIA_MAXIMA)
	var vida := alvo.vida_atual
	b.executar_turno({"tipo": "nada"}, {"tipo": modo})
	assert_gt(vida, 0)
	return {"dano": vida - alvo.vida_atual, "vida_alvo_antes": vida}


func test_matriz_nivel_5() -> void:
	_matriz_do_nivel(5)


func test_matriz_nivel_20() -> void:
	_matriz_do_nivel(20)


func test_matriz_nivel_50() -> void:
	_matriz_do_nivel(50)


func test_atacantes_sao_comum_e_lendario() -> void:
	assert_false(CreatureRegistry.get_creature("pikachu").eh_lendario())
	assert_true(CreatureRegistry.get_creature("zapdos").eh_lendario())


func test_super_com_recarga_descansa_no_turno_seguinte() -> void:
	var snorlax := CreatureInstance.new("snorlax", 50)
	snorlax.golpe_super = "hyper_beam"
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var equipe: Array[CreatureInstance] = [snorlax]
	var b := BattleService.new(equipe, CreatureInstance.new("blissey", 50), rng)
	b.somar_energia(snorlax, BattleService.ENERGIA_MAXIMA)
	b.executar_turno({"tipo": "super"}, {"tipo": "nada"})
	assert_eq(b.energia_de(snorlax), BattleService.ENERGIA_MAXIMA - 80)
	assert_eq(b.recarga[0], 1)
	var vida := b.oponente_ativo().vida_atual
	b.executar_turno({"tipo": "rapido"}, {"tipo": "nada"})
	assert_true(b.mensagens.has("Snorlax precisa descansar!"))
	assert_eq(b.oponente_ativo().vida_atual, vida, "descansando não ataca")
	assert_eq(b.recarga[0], 0)


func test_super_sem_energia_usa_o_rapido_e_ganha_energia() -> void:
	var pikachu := _atacante("pikachu", 20)
	var equipe: Array[CreatureInstance] = [pikachu]
	var b := BattleService.new(equipe, CreatureInstance.new("rattata", 20))
	var vida := b.oponente_ativo().vida_atual
	b.executar_turno({"tipo": "super"}, {"tipo": "nada"})
	assert_true(b.mensagens.has("Pikachu usou Thunder Shock!"))
	assert_lt(b.oponente_ativo().vida_atual, vida)
	assert_eq(b.energia_de(pikachu), AttackRegistry.get_ataque(RAPIDO_ID).energia)
