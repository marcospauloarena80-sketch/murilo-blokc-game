class_name BattleService
extends RefCounted
## Batalha por turnos 1x1 com equipes de até 6 (ADR-007, ADR-040). Lógica
## pura, sem Node: tipos oficiais com tipo duplo e imunidade, STAB, crítico,
## precisão, prioridade, PP, estados de condição, estágios de atributo, clima
## e trocas. Toda aleatoriedade vem do RandomNumberGenerator injetado — com a
## mesma semente, a batalha se repete igual (testável).

enum Resultado { EM_ANDAMENTO, VITORIA, DERROTA, FUGIU, CAPTUROU }

const STAB: float = 1.5
const CRITICO: float = 1.5
const CHANCE_CRITICO: float = 1.0 / 24.0
const CHANCE_CRITICO_ALTO: float = 1.0 / 8.0
const TURNOS_CLIMA: int = 5
const GOLPE_LUTA: String = "struggle"  ## sem PP em nenhum golpe
const STATS_DE_ESTAGIO: Array[String] = ["atk", "def", "spa", "spd", "spe", "precisao", "evasao"]
const IMUNES_A_STATUS: Dictionary = {
	"queimado": ["fire"],
	"envenenado": ["poison", "steel"],
	"envenenado_grave": ["poison", "steel"],
	"paralisado": ["electric"],
	"congelado": ["ice"],
}
const STATUS_DO_EFEITO: Dictionary = {
	"queimar": "queimado",
	"envenenar": "envenenado",
	"envenenar_grave": "envenenado_grave",
	"paralisar": "paralisado",
	"dormir": "dormindo",
	"congelar": "congelado",
}
const NOMES_STATUS: Dictionary = {
	"queimado": "queimado",
	"envenenado": "envenenado",
	"envenenado_grave": "gravemente envenenado",
	"paralisado": "paralisado",
	"dormindo": "dormindo",
	"congelado": "congelado",
}
const NOMES_STAT: Dictionary = {
	"atk": "Ataque",
	"def": "Defesa",
	"spa": "Ataque Especial",
	"spd": "Defesa Especial",
	"spe": "Velocidade",
	"precisao": "Precisão",
	"evasao": "Evasão",
}

var equipe: Array[CreatureInstance]
var indice_ativo: int
var equipe_oponente: Array[CreatureInstance]
var indice_oponente: int = 0
var resultado: Resultado = Resultado.EM_ANDAMENTO
var de_treinador: bool = false
var clima: String = ""
var turnos_clima: int = 0
var rng: RandomNumberGenerator
## Mensagens do último turno, na ordem em que aconteceram.
var mensagens: Array[String] = []
## Multiplicador de tipo do último golpe que acertou (para animação e testes).
var ultimo_multiplicador: float = 1.0
## Chamado quando o oponente ativo desmaia e há substituto: recebe a batalha e
## devolve o índice escolhido (IA). Vazio = primeiro capaz.
var escolher_substituto_oponente: Callable = Callable()
## XP total ganho pelo ativo do jogador nesta batalha.
var xp_ganho: int = 0
## Multiplicador de experiência do troféu do 1º líder (ADR-043); 1.0 = sem bônus.
var bonus_xp: float = 1.0
## Atalho de compatibilidade: o Pokémon ativo do oponente.
var selvagem: CreatureInstance:
	get:
		return equipe_oponente[indice_oponente]

var _estagios: Array[Dictionary] = [{}, {}]  ## 0 = jogador, 1 = oponente
var _confusao: Array[int] = [0, 0]
var _toxico: Array[int] = [0, 0]
var _protegido: Array[bool] = [false, false]
var _protegeu_antes: Array[bool] = [false, false]
var _recuou: Array[bool] = [false, false]
var _agiu: Array[bool] = [false, false]
## Oponentes que já renderam XP (não premia duas vezes o mesmo desmaio).
var _derrotados: Array[CreatureInstance] = []


func _init(
	equipe_jogador: Array[CreatureInstance],
	oponente: Variant,
	gerador: RandomNumberGenerator = null
) -> void:
	equipe = equipe_jogador
	if oponente is CreatureInstance:
		equipe_oponente = [oponente as CreatureInstance]
	else:
		for membro: Variant in oponente as Array:
			equipe_oponente.append(membro as CreatureInstance)
	indice_ativo = _primeiro_index_capaz(equipe)
	indice_oponente = maxi(0, _primeiro_index_capaz(equipe_oponente))
	rng = gerador if gerador != null else RandomNumberGenerator.new()
	_resetar_volateis(0)
	_resetar_volateis(1)


static func _primeiro_index_capaz(lista: Array[CreatureInstance]) -> int:
	for i in range(lista.size()):
		if not lista[i].esta_desmaiado():
			return i
	return -1


func jogador_ativo() -> CreatureInstance:
	if indice_ativo < 0:
		return null
	return equipe[indice_ativo]


func oponente_ativo() -> CreatureInstance:
	return equipe_oponente[indice_oponente]


func capazes_restantes_oponente() -> int:
	var total := 0
	for membro: CreatureInstance in equipe_oponente:
		if not membro.esta_desmaiado():
			total += 1
	return total


func precisa_trocar() -> bool:
	## O ativo do jogador desmaiou e ainda há quem lute: a próxima ação é trocar.
	var ativo := jogador_ativo()
	return resultado == Resultado.EM_ANDAMENTO and ativo != null and ativo.esta_desmaiado()


func trocar_ativo(indice: int) -> bool:
	if resultado != Resultado.EM_ANDAMENTO:
		return false
	if indice < 0 or indice >= equipe.size() or indice == indice_ativo:
		return false
	if equipe[indice].esta_desmaiado():
		return false
	indice_ativo = indice
	_resetar_volateis(0)
	mensagens.append("Vai, %s!" % equipe[indice].nome_exibido())
	return true


func estagio(lado: int, nome_stat: String) -> int:
	return int(_estagios[lado].get(nome_stat, 0))


static func multiplicador_estagio(valor: int) -> float:
	if valor >= 0:
		return (2.0 + valor) / 2.0
	return 2.0 / (2.0 - valor)


static func multiplicador_estagio_precisao(valor: int) -> float:
	if valor >= 0:
		return (3.0 + valor) / 3.0
	return 3.0 / (3.0 - valor)


static func multiplicador_tipo(golpe: AttackDef, alvo: CreatureInstance) -> float:
	return TabelaTipos.multiplicador(golpe.tipo, alvo.tipos())


## Dano oficial (geração V em diante), sem o arredondamento por etapa.
## `aleatorio` vai de 0,85 a 1,0. Estágios já convertidos em multiplicador.
static func calcular_dano(
	atacante: CreatureInstance,
	alvo: CreatureInstance,
	golpe: AttackDef,
	mult_ataque: float = 1.0,
	mult_defesa: float = 1.0,
	clima_atual: String = "",
	critico: bool = false,
	aleatorio: float = 1.0
) -> int:
	if not golpe.eh_dano():
		return 0
	var tipo_mult := multiplicador_tipo(golpe, alvo)
	if tipo_mult == 0.0:
		return 0
	if golpe.efeito.contains("dano_nivel"):
		return atacante.nivel
	var fisico := golpe.categoria == "fisico"
	var ataque := float(atacante.stat("atk" if fisico else "spa")) * mult_ataque
	var defesa := float(alvo.stat("def" if fisico else "spd")) * mult_defesa
	var base := floorf(floorf(2.0 * atacante.nivel / 5.0 + 2.0) * golpe.poder * ataque / defesa)
	var dano := floorf(base / 50.0) + 2.0
	if clima_atual == "sol":
		dano *= 1.5 if golpe.tipo == "fire" else (0.5 if golpe.tipo == "water" else 1.0)
	elif clima_atual == "chuva":
		dano *= 1.5 if golpe.tipo == "water" else (0.5 if golpe.tipo == "fire" else 1.0)
	if critico:
		dano *= CRITICO
	dano *= aleatorio
	if atacante.tipos().has(golpe.tipo):
		dano *= STAB
	dano *= tipo_mult
	if fisico and atacante.status == "queimado":
		dano *= 0.5
	return maxi(1, int(floorf(dano)))


## Dano médio esperado, sem crítico — usado pela IA, que não pode ver o futuro.
func dano_esperado(lado_atacante: int, golpe: AttackDef) -> float:
	var atacante := _ativo(lado_atacante)
	var alvo := _ativo(1 - lado_atacante)
	if not golpe.eh_dano() or atacante == null or alvo == null:
		return 0.0
	var acerto := 1.0 if golpe.precisao <= 0 else golpe.precisao / 100.0
	var golpes := 3.0 if golpe.efeito.contains("multiplos_golpes") else 1.0
	if golpe.efeito.contains("dois_golpes"):
		golpes = 2.0
	var dano := calcular_dano(
		atacante,
		alvo,
		golpe,
		_mult_ataque(lado_atacante, golpe, false),
		_mult_defesa(1 - lado_atacante, golpe, false),
		clima,
		false,
		0.925
	)
	return dano * golpes * acerto


func velocidade_efetiva(lado: int) -> float:
	var membro := _ativo(lado)
	if membro == null:
		return 0.0
	var valor := membro.stat("spe") * multiplicador_estagio(estagio(lado, "spe"))
	if membro.status == "paralisado":
		valor *= 0.5
	return valor


## Ações: {"tipo": "golpe", "golpe": id} | {"tipo": "troca", "indice": i} |
## {"tipo": "item", "cura": n} | {"tipo": "nada"}. O oponente sempre age pelo
## dicionário recebido (a IA decide fora daqui, sem ver a ação do jogador).
func executar_turno(acao_jogador: Dictionary, acao_oponente: Dictionary) -> void:
	mensagens.clear()
	if resultado != Resultado.EM_ANDAMENTO:
		return
	_protegido.fill(false)
	_recuou.fill(false)
	_agiu.fill(false)
	var acoes: Array[Dictionary] = [acao_jogador, acao_oponente]
	## Trocas e itens acontecem antes dos golpes.
	for lado: int in [0, 1]:
		var acao := acoes[lado]
		match String(acao.get("tipo", "nada")):
			"troca":
				_executar_troca(lado, int(acao.get("indice", -1)))
				_agiu[lado] = true
			"item":
				_executar_cura(lado, int(acao.get("cura", 0)))
				_agiu[lado] = true
	## Quem entrou em campo para golpear; se cair antes de agir, perde a vez.
	var atores: Array[CreatureInstance] = [_ativo(0), _ativo(1)]
	var ordem := _ordem_dos_golpes(acoes)
	for lado: int in ordem:
		if resultado != Resultado.EM_ANDAMENTO:
			break
		var membro := _ativo(lado)
		if membro == null or membro != atores[lado] or membro.esta_desmaiado():
			continue
		_executar_golpe(lado, String(acoes[lado].get("golpe", "")))
		_agiu[lado] = true
		_verificar_desmaios()
	if resultado == Resultado.EM_ANDAMENTO:
		_fim_do_turno()
		_verificar_desmaios()
	## O substituto do oponente entra no fim do turno, como nos jogos.
	if resultado == Resultado.EM_ANDAMENTO and oponente_ativo().esta_desmaiado():
		_enviar_substituto_oponente()
	for lado: int in [0, 1]:
		_protegeu_antes[lado] = _protegido[lado]


func _ordem_dos_golpes(acoes: Array[Dictionary]) -> Array[int]:
	var com_golpe: Array[int] = []
	for lado: int in [0, 1]:
		if String(acoes[lado].get("tipo", "nada")) == "golpe":
			com_golpe.append(lado)
	if com_golpe.size() < 2:
		return com_golpe
	var prioridade: Array[int] = [0, 0]
	for lado: int in [0, 1]:
		var golpe := AttackRegistry.get_ataque(String(acoes[lado].get("golpe", "")))
		prioridade[lado] = golpe.prioridade if golpe != null else 0
	var jogador_primeiro: bool
	if prioridade[0] != prioridade[1]:
		jogador_primeiro = prioridade[0] > prioridade[1]
	else:
		var v0 := velocidade_efetiva(0)
		var v1 := velocidade_efetiva(1)
		jogador_primeiro = rng.randf() < 0.5 if v0 == v1 else v0 > v1
	var ordem: Array[int] = [0, 1]
	if not jogador_primeiro:
		ordem.reverse()
	return ordem


func _ativo(lado: int) -> CreatureInstance:
	if lado == 0:
		return jogador_ativo()
	return oponente_ativo()


func _nome(lado: int) -> String:
	var membro := _ativo(lado)
	if lado == 1 and not de_treinador:
		return "%s selvagem" % membro.nome_exibido()
	return membro.nome_exibido()


func _resetar_volateis(lado: int) -> void:
	_estagios[lado] = {}
	_confusao[lado] = 0
	_toxico[lado] = 0
	_protegeu_antes[lado] = false


func _executar_troca(lado: int, indice: int) -> void:
	if lado == 0:
		trocar_ativo(indice)
		return
	if indice >= 0 and indice < equipe_oponente.size():
		if not equipe_oponente[indice].esta_desmaiado() and indice != indice_oponente:
			indice_oponente = indice
			_resetar_volateis(1)
			mensagens.append("O treinador enviou %s!" % oponente_ativo().nome_exibido())


func _executar_cura(lado: int, cura: int) -> void:
	var membro := _ativo(lado)
	if membro == null or membro.esta_desmaiado():
		return
	var antes := membro.vida_atual
	usar_pocao(membro, cura)
	mensagens.append(
		"%s recuperou %d de vida." % [membro.nome_exibido(), membro.vida_atual - antes]
	)


func _executar_golpe(lado: int, golpe_id: String) -> void:
	var atacante := _ativo(lado)
	var defensor_lado := 1 - lado
	if not _pode_agir_neste_turno(lado):
		return
	var golpe: AttackDef = null
	if golpe_id == GOLPE_LUTA or not atacante.tem_pp():
		golpe = _golpe_luta()
	else:
		if not atacante.ataques_conhecidos.has(golpe_id) or atacante.pp_de(golpe_id) <= 0:
			return
		golpe = AttackRegistry.get_ataque(golpe_id)
		atacante.gastar_pp(golpe_id)
	mensagens.append("%s usou %s!" % [_nome(lado), golpe.nome])
	if golpe.efeito.contains("protecao"):
		if _protegeu_antes[lado] and rng.randf() >= 1.0 / 3.0:
			mensagens.append("Mas falhou!")
		else:
			_protegido[lado] = true
			mensagens.append("%s se protegeu!" % _nome(lado))
		return
	var alvo_afetado := golpe.eh_dano() or _efeito_atinge_alvo(golpe)
	if alvo_afetado and _protegido[defensor_lado]:
		mensagens.append("%s se protegeu do golpe!" % _nome(defensor_lado))
		return
	if alvo_afetado and not _acertou(lado, golpe):
		mensagens.append("O golpe de %s errou!" % _nome(lado))
		return
	## Golpe de status que causa condição respeita imunidade de tipo
	## (Thunder Wave não afeta Terrestre).
	if (
		not golpe.eh_dano()
		and alvo_afetado
		and multiplicador_tipo(golpe, _ativo(defensor_lado)) == 0.0
	):
		for efeito: String in golpe.efeitos():
			if STATUS_DO_EFEITO.has(efeito):
				mensagens.append("Não afetou %s..." % _nome(defensor_lado))
				return
	if golpe.eh_dano():
		_aplicar_dano_do_golpe(lado, golpe)
	else:
		_aplicar_efeitos(lado, golpe, 0, true)


func _golpe_luta() -> AttackDef:
	var luta := AttackDef.new()
	luta.ataque_id = GOLPE_LUTA
	luta.nome = "Struggle"
	luta.tipo = ""
	luta.categoria = "fisico"
	luta.poder = 50
	luta.precisao = 0
	luta.efeito = "dano_proprio"
	luta.chance = 100
	return luta


func _pode_agir_neste_turno(lado: int) -> bool:
	var membro := _ativo(lado)
	if _recuou[lado]:
		mensagens.append("%s recuou e não conseguiu agir!" % _nome(lado))
		return false
	match membro.status:
		"dormindo":
			membro.turnos_sono -= 1
			if membro.turnos_sono > 0:
				mensagens.append("%s está dormindo." % _nome(lado))
				return false
			membro.status = ""
			mensagens.append("%s acordou!" % _nome(lado))
		"congelado":
			if rng.randf() < 0.2:
				membro.status = ""
				mensagens.append("%s descongelou!" % _nome(lado))
			else:
				mensagens.append("%s está congelado!" % _nome(lado))
				return false
		"paralisado":
			if rng.randf() < 0.25:
				mensagens.append("%s está paralisado e não consegue se mover!" % _nome(lado))
				return false
	if _confusao[lado] > 0:
		_confusao[lado] -= 1
		if _confusao[lado] == 0:
			mensagens.append("%s não está mais confuso." % _nome(lado))
		elif rng.randf() < 1.0 / 3.0:
			var auto := AttackDef.new()
			auto.tipo = ""
			auto.categoria = "fisico"
			auto.poder = 40
			var dano := calcular_dano(membro, membro, auto, 1.0, 1.0, "", false, 1.0)
			membro.vida_atual = maxi(0, membro.vida_atual - dano)
			mensagens.append("%s está confuso e se feriu!" % _nome(lado))
			return false
	return true


func _efeito_atinge_alvo(golpe: AttackDef) -> bool:
	for efeito: String in golpe.efeitos():
		if efeito.begins_with("alvo:") or STATUS_DO_EFEITO.has(efeito) or efeito == "confundir":
			return true
	return false


func _acertou(lado: int, golpe: AttackDef) -> bool:
	if golpe.precisao <= 0:
		return true
	var ajuste := estagio(lado, "precisao") - estagio(1 - lado, "evasao")
	var chance := golpe.precisao / 100.0 * multiplicador_estagio_precisao(clampi(ajuste, -6, 6))
	return rng.randf() < chance


func _mult_ataque(lado: int, golpe: AttackDef, critico: bool) -> float:
	var nome_stat := "atk" if golpe.categoria == "fisico" else "spa"
	var valor := estagio(lado, nome_stat)
	if critico:
		valor = maxi(0, valor)
	return multiplicador_estagio(valor)


func _mult_defesa(lado: int, golpe: AttackDef, critico: bool) -> float:
	var nome_stat := "def" if golpe.categoria == "fisico" else "spd"
	var valor := estagio(lado, nome_stat)
	if critico:
		valor = mini(0, valor)
	return multiplicador_estagio(valor)


func _numero_de_golpes(golpe: AttackDef) -> int:
	if golpe.efeito.contains("dois_golpes"):
		return 2
	if golpe.efeito.contains("multiplos_golpes"):
		var sorteio := rng.randf()
		if sorteio < 0.35:
			return 2
		if sorteio < 0.70:
			return 3
		if sorteio < 0.85:
			return 4
		return 5
	return 1


func _aplicar_dano_do_golpe(lado: int, golpe: AttackDef) -> void:
	var atacante := _ativo(lado)
	var alvo := _ativo(1 - lado)
	var tipo_mult := multiplicador_tipo(golpe, alvo)
	if tipo_mult == 0.0:
		ultimo_multiplicador = 0.0
		mensagens.append("Não afetou %s..." % _nome(1 - lado))
		return
	var total := 0
	var acertos := 0
	for _i in range(_numero_de_golpes(golpe)):
		if alvo.esta_desmaiado():
			break
		var chance_critico := (
			CHANCE_CRITICO_ALTO if golpe.efeito.contains("critico_alto") else CHANCE_CRITICO
		)
		var critico := rng.randf() < chance_critico
		var dano := calcular_dano(
			atacante,
			alvo,
			golpe,
			_mult_ataque(lado, golpe, critico),
			_mult_defesa(1 - lado, golpe, critico),
			clima,
			critico,
			rng.randf_range(0.85, 1.0)
		)
		dano = mini(dano, alvo.vida_atual)
		alvo.vida_atual -= dano
		total += dano
		acertos += 1
		if critico:
			mensagens.append("Um golpe crítico!")
	ultimo_multiplicador = tipo_mult
	var texto := TabelaTipos.texto_efetividade(tipo_mult)
	if texto != "":
		mensagens.append(texto)
	if acertos > 1:
		mensagens.append("Acertou %d vezes!" % acertos)
	mensagens.append("%s perdeu %d de vida." % [_nome(1 - lado), total])
	_aplicar_efeitos(lado, golpe, total, rng.randi_range(1, 100) <= golpe.chance)


func _aplicar_efeitos(lado: int, golpe: AttackDef, dano_causado: int, sorteou: bool) -> void:
	var atacante := _ativo(lado)
	var alvo := _ativo(1 - lado)
	for efeito: String in golpe.efeitos():
		match efeito:
			"drenar":
				_curar(atacante, int(ceilf(dano_causado / 2.0)), lado)
			"dano_proprio":
				var recuo := maxi(
					1, int(dano_causado / (4 if golpe.ataque_id == GOLPE_LUTA else 3))
				)
				atacante.vida_atual = maxi(0, atacante.vida_atual - recuo)
				mensagens.append("%s foi atingido pelo recuo!" % _nome(lado))
			"cura":
				_curar(atacante, int(atacante.vida_maxima_efetiva() / 2.0), lado)
			"troca_saida", "multiplos_golpes", "dois_golpes", "dano_nivel", "critico_alto":
				pass
			_:
				if (
					not sorteou
					or (
						golpe.eh_dano()
						and alvo.esta_desmaiado()
						and not efeito.begins_with("proprio:")
					)
				):
					continue
				_aplicar_efeito_secundario(lado, efeito, not golpe.eh_dano())
	if golpe.efeito.contains("troca_saida") and lado == 0 and dano_causado > 0:
		var proximo := _proximo_capaz_jogador()
		if proximo != -1:
			trocar_ativo(proximo)


func _aplicar_efeito_secundario(lado: int, efeito: String, golpe_de_status: bool) -> void:
	var alvo_lado := 1 - lado
	var alvo := _ativo(alvo_lado)
	if STATUS_DO_EFEITO.has(efeito):
		if not aplicar_status(alvo_lado, String(STATUS_DO_EFEITO[efeito])) and golpe_de_status:
			mensagens.append("Não teve efeito em %s." % _nome(alvo_lado))
	elif efeito == "recuo":
		if not _agiu[alvo_lado]:
			_recuou[alvo_lado] = true
	elif efeito == "confundir":
		if _confusao[alvo_lado] == 0:
			_confusao[alvo_lado] = rng.randi_range(2, 5)
			mensagens.append("%s ficou confuso!" % _nome(alvo_lado))
	elif efeito.begins_with("clima:"):
		clima = efeito.get_slice(":", 1)
		turnos_clima = TURNOS_CLIMA
		mensagens.append(_texto_clima_inicio())
	elif efeito.begins_with("proprio:") or efeito.begins_with("alvo:"):
		var partes := efeito.split(":")
		if partes.size() == 3:
			var lado_stat := lado if partes[0] == "proprio" else alvo_lado
			if lado_stat == alvo_lado and alvo.esta_desmaiado():
				return
			mudar_estagio(lado_stat, partes[1], int(partes[2]))


func aplicar_status(lado: int, novo_status: String) -> bool:
	var membro := _ativo(lado)
	if membro == null or membro.esta_desmaiado() or membro.status != "":
		return false
	for tipo: String in IMUNES_A_STATUS.get(novo_status, []):
		if membro.tipos().has(tipo):
			return false
	membro.status = novo_status
	if novo_status == "dormindo":
		membro.turnos_sono = rng.randi_range(2, 4)
	if novo_status == "envenenado_grave":
		_toxico[lado] = 0
	mensagens.append("%s ficou %s!" % [_nome(lado), NOMES_STATUS[novo_status]])
	return true


func mudar_estagio(lado: int, nome_stat: String, delta: int) -> void:
	if not STATS_DE_ESTAGIO.has(nome_stat) or delta == 0:
		return
	var atual := estagio(lado, nome_stat)
	var novo := clampi(atual + delta, -6, 6)
	if novo == atual:
		mensagens.append("%s de %s não muda mais!" % [NOMES_STAT[nome_stat], _nome(lado)])
		return
	_estagios[lado][nome_stat] = novo
	var verbo := "aumentou" if delta > 0 else "diminuiu"
	if absi(delta) >= 2:
		verbo += " muito"
	mensagens.append("%s de %s %s!" % [NOMES_STAT[nome_stat], _nome(lado), verbo])


func _curar(membro: CreatureInstance, quantidade: int, lado: int) -> void:
	if membro.esta_desmaiado() or quantidade <= 0:
		return
	var antes := membro.vida_atual
	membro.vida_atual = mini(membro.vida_maxima_efetiva(), membro.vida_atual + quantidade)
	if membro.vida_atual > antes:
		mensagens.append("%s recuperou vida." % _nome(lado))


func _texto_clima_inicio() -> String:
	match clima:
		"sol":
			return "O sol ficou forte!"
		"chuva":
			return "Começou a chover!"
		"areia":
			return "Uma tempestade de areia começou!"
		"neve":
			return "Começou a nevar!"
	return ""


func _fim_do_turno() -> void:
	for lado: int in [0, 1]:
		var membro := _ativo(lado)
		if membro == null or membro.esta_desmaiado():
			continue
		if clima == "areia":
			var protegido := false
			for tipo: String in ["rock", "ground", "steel"]:
				protegido = protegido or membro.tipos().has(tipo)
			if not protegido:
				_perder_fracao(lado, 16, "foi atingido pela areia")
		match membro.status:
			"queimado":
				_perder_fracao(lado, 16, "sofreu com a queimadura")
			"envenenado":
				_perder_fracao(lado, 8, "sofreu com o veneno")
			"envenenado_grave":
				_toxico[lado] += 1
				var dano := maxi(1, int(membro.vida_maxima_efetiva() * _toxico[lado] / 16.0))
				membro.vida_atual = maxi(0, membro.vida_atual - dano)
				mensagens.append("%s sofreu com o veneno!" % _nome(lado))
	if clima != "":
		turnos_clima -= 1
		if turnos_clima <= 0:
			clima = ""
			mensagens.append("O clima voltou ao normal.")


func _perder_fracao(lado: int, divisor: int, texto: String) -> void:
	var membro := _ativo(lado)
	var dano := maxi(1, int(membro.vida_maxima_efetiva() / float(divisor)))
	membro.vida_atual = maxi(0, membro.vida_atual - dano)
	mensagens.append("%s %s!" % [_nome(lado), texto])


func _proximo_capaz_jogador() -> int:
	for i in range(equipe.size()):
		if i != indice_ativo and not equipe[i].esta_desmaiado():
			return i
	return -1


func _verificar_desmaios() -> void:
	var oponente := oponente_ativo()
	if oponente.esta_desmaiado() and not _derrotados.has(oponente):
		_derrotados.append(oponente)
		mensagens.append("%s desmaiou!" % _nome(1))
		_dar_experiencia(oponente)
		if capazes_restantes_oponente() == 0:
			resultado = Resultado.VITORIA
			return
	var jogador := jogador_ativo()
	var aviso := "%s desmaiou!" % _nome(0) if jogador != null else ""
	if jogador != null and jogador.esta_desmaiado() and not mensagens.has(aviso):
		mensagens.append(aviso)
	if _primeiro_index_capaz(equipe) == -1:
		resultado = Resultado.DERROTA


func _dar_experiencia(derrotado: CreatureInstance) -> void:
	var ativo := jogador_ativo()
	if ativo == null or ativo.esta_desmaiado():
		return
	var ganho := maxi(1, roundi(derrotado.xp_ao_ser_derrotado(de_treinador) * bonus_xp))
	var nivel_antes := ativo.nivel
	var especie_antes := ativo.especie_id
	var nome_antes := ativo.nome_exibido()
	ativo.ganhar_xp(ganho)
	xp_ganho += ganho
	mensagens.append("%s ganhou %d de experiência." % [nome_antes, ganho])
	if ativo.nivel > nivel_antes:
		mensagens.append("%s subiu para o nível %d!" % [nome_antes, ativo.nivel])
	for golpe_id: String in ativo.golpes_novos:
		var aprendido := AttackRegistry.get_ataque(golpe_id).nome
		var esquecido := String(ativo.golpes_esquecidos.get(golpe_id, ""))
		if esquecido == "":
			mensagens.append("%s aprendeu %s!" % [nome_antes, aprendido])
		else:
			## Auditoria QA-012: o jogador vê qual golpe saiu do lugar do novo.
			mensagens.append(
				(
					"%s esqueceu %s e aprendeu %s!"
					% [nome_antes, AttackRegistry.get_ataque(esquecido).nome, aprendido]
				)
			)
	if ativo.especie_id != especie_antes:
		mensagens.append("%s evoluiu para %s!" % [nome_antes, ativo.especie_def().nome])


func _enviar_substituto_oponente() -> void:
	var escolhido := -1
	if escolher_substituto_oponente.is_valid():
		escolhido = int(escolher_substituto_oponente.call(self))
	if (
		escolhido < 0
		or escolhido >= equipe_oponente.size()
		or equipe_oponente[escolhido].esta_desmaiado()
	):
		escolhido = _primeiro_index_capaz(equipe_oponente)
	indice_oponente = escolhido
	_resetar_volateis(1)
	mensagens.append("O treinador enviou %s!" % oponente_ativo().nome_exibido())


func chance_de_fuga() -> float:
	var vj := velocidade_efetiva(0)
	var vo := maxf(1.0, velocidade_efetiva(1))
	return clampf(0.5 + (vj - vo) / vo * 0.5, 0.1, 0.95)


func tentar_fugir(sorteio: float) -> bool:
	if resultado != Resultado.EM_ANDAMENTO or de_treinador:
		return false
	if sorteio < chance_de_fuga():
		resultado = Resultado.FUGIU
		return true
	return false


func usar_pocao(alvo: CreatureInstance, cura: int) -> void:
	if alvo.esta_desmaiado():
		return
	alvo.vida_atual = mini(alvo.vida_maxima_efetiva(), alvo.vida_atual + cura)


func capturar() -> void:
	resultado = Resultado.CAPTUROU


static func calcular_recompensa_xp(derrotado: CreatureInstance, treinador: bool = false) -> int:
	return derrotado.xp_ao_ser_derrotado(treinador)
