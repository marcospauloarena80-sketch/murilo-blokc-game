extends GutTest
## Simulação de balanceamento dos ginásios físicos (Missão 3, ADR-044). Fora
## da suíte; rodar com -gdir=res://tools/bench -gselect=test_balanceamento.
## Batalhas reais do BattleService com a IA da campanha (perfil por
## dificuldade) contra um jogador simulado que sempre usa o golpe de maior
## dano esperado, troca só quando o ativo desmaia e não usa itens.
## Cenário "justo": equipe do jogador no nível do Pokémon mais forte do
## treinador. Cenário "fixo": a mesma equipe do Fácil (ace do Fácil + 2)
## enfrentando as três dificuldades. Sementes fixas: resultado reprodutível.

const BATALHAS: int = 100
const EQUIPE_REFERENCIA: Array[String] = ["charmeleon", "ivysaur", "pikachu"]
const SEMENTE_CAMPANHA: int = 7
const LIMITE_TURNOS: int = 300


func _melhor_golpe(b: BattleService) -> String:
	var golpes := IaBatalha._golpes_com_pp(b.jogador_ativo())
	if golpes.is_empty():
		return BattleService.GOLPE_LUTA
	var melhor := golpes[0]
	var melhor_dano := -1.0
	for golpe_id: String in golpes:
		var dano := b.dano_esperado(0, AttackRegistry.get_ataque(golpe_id))
		if dano > melhor_dano:
			melhor_dano = dano
			melhor = golpe_id
	return melhor


func _proximo_capaz(b: BattleService) -> int:
	for i in range(b.equipe.size()):
		if not b.equipe[i].esta_desmaiado():
			return i
	return -1


## {vitorias, turnos_medios, vida_restante_media (fração da equipe)}
func _simular(campanha: Campanha, arena_id: String, nivel_jogador: int) -> Dictionary:
	var vitorias := 0
	var turnos_total := 0
	var vida_total := 0.0
	var perfil := campanha.perfil_ia()
	for n in range(BATALHAS):
		var equipe: Array[CreatureInstance] = []
		for especie: String in EQUIPE_REFERENCIA:
			equipe.append(CreatureInstance.new(especie, nivel_jogador))
		var rng := RandomNumberGenerator.new()
		rng.seed = 1000 + n
		var b := BattleService.new(
			equipe, campanha.construir_arena(arena_id).construir_equipe(), rng
		)
		b.de_treinador = true
		b.escolher_substituto_oponente = func(bb: BattleService) -> int:
			return IaBatalha.escolher_substituto(bb, perfil)
		var turnos := 0
		while b.resultado == BattleService.Resultado.EM_ANDAMENTO and turnos < LIMITE_TURNOS:
			if b.precisa_trocar():
				b.trocar_ativo(_proximo_capaz(b))
				continue
			b.executar_turno(
				{"tipo": "golpe", "golpe": _melhor_golpe(b)},
				IaBatalha.escolher_acao_classica(b, perfil)
			)
			turnos += 1
		if b.resultado == BattleService.Resultado.VITORIA:
			vitorias += 1
		turnos_total += turnos
		var vida := 0.0
		var maximo := 0.0
		for membro: CreatureInstance in equipe:
			vida += membro.vida_atual
			maximo += membro.stat("hp")
		vida_total += vida / maxf(1.0, maximo)
	return {
		"vitorias": vitorias,
		"turnos": float(turnos_total) / BATALHAS,
		"vida": vida_total / BATALHAS,
	}


func _ace(campanha: Campanha, arena_id: String) -> int:
	var maior := 0
	for membro: Dictionary in campanha.construir_arena(arena_id).equipe:
		maior = maxi(maior, int(membro["nivel"]))
	return maior


func _niveis(campanha: Campanha, arena_id: String) -> String:
	var lista: Array[String] = []
	for membro: Dictionary in campanha.construir_arena(arena_id).equipe:
		lista.append("%s %d" % [membro["especie_id"], membro["nivel"]])
	return ", ".join(lista)


func test_simular_ginasios_fisicos() -> void:
	var arenas: Array[String] = [
		"intermediario_theo",
		"intermediario_marina",
		"intermediario_rafael_normal",
		"intermediario_helena",
		"ginasio_normal",
		"intermediario_rock_mineira",
		"intermediario_rock_alpinista",
		"ginasio_rock",
	]
	var facil := Campanha.new()
	facil.iniciar(Campanha.FACIL, SEMENTE_CAMPANHA)
	print("BAL posicao_pedra=%d" % facil.posicao("rock"))
	for arena_id: String in arenas:
		var nivel_fixo := _ace(facil, arena_id) + 2
		for dificuldade: String in Campanha.DIFICULDADES:
			var campanha := Campanha.new()
			campanha.iniciar(dificuldade, SEMENTE_CAMPANHA)
			var ace := _ace(campanha, arena_id)
			var justo := _simular(campanha, arena_id, ace)
			var fixo := _simular(campanha, arena_id, nivel_fixo)
			print(
				(
					(
						"BAL %s %s ia=%s equipe=[%s] | justo nv%d: %d%% vit, %.1f turnos, %.0f%% vida"
						+ " | fixo nv%d: %d%% vit, %.1f turnos, %.0f%% vida"
					)
					% [
						arena_id,
						dificuldade,
						campanha.perfil_ia(),
						_niveis(campanha, arena_id),
						ace,
						justo["vitorias"],
						justo["turnos"],
						float(justo["vida"]) * 100.0,
						nivel_fixo,
						fixo["vitorias"],
						fixo["turnos"],
						float(fixo["vida"]) * 100.0,
					]
				)
			)
	assert_true(true)
