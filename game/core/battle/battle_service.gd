# gdlint: disable=max-public-methods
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
## Escudos do jogador (ADR-060): os 2 primeiros zeram o dano dos golpes dos dois
## lados no turno; o 3º e o 4º cortam pela metade; depois acabam.
const ESCUDOS_TOTAIS: int = 4
const ESCUDOS_PLENOS: int = 2
## Estilo Pokémon GO (frente MOTOR, 08/nov/2026): barra de energia por Pokémon,
## 0..ENERGIA_MAXIMA. Ataque rápido gera AttackDef.energia; super ataque gasta.
## Rápido e super não gastam PP (o limite do super é a energia).
const ENERGIA_MAXIMA: int = 100
const ACOES_DE_GOLPE: Array[String] = ["golpe", "rapido", "super"]
const TURNOS_GUARDA: int = 5
## Estágio de crítico -> chance (0: 1/24, 1: 1/8, 2: 1/2, 3+: sempre).
const CHANCES_CRITICO: Array[float] = [1.0 / 24.0, 1.0 / 8.0, 0.5, 1.0]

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

## Pokémon do jogador que estiveram em campo (para a regra das 10 batalhas,
## ContadorEvolucao); referências, porque a captura anexa à mesma equipe.
var participantes: Array[CreatureInstance] = []
## Turnos jogados (executar_turno), 0 antes do primeiro.
var turno: int = 0
## Escudo de proteção do jogador (ADR-060): ver ESCUDOS_TOTAIS/ESCUDOS_PLENOS.
var escudos_usados: int = 0
## Estado do estilo GO e dos itens (lido/escrito por AcoesGo e ItensSegurados):
var recarga: Array[int] = [0, 0]  ## turnos de descanso depois de super com recarga
var travado: Array[String] = ["", ""]  ## golpe preso pelo item de Escolha
var critico_extra: Array[int] = [0, 0]  ## Golpe Certeiro / Fruta Lansat
var precisao_extra: Array[bool] = [false, false]  ## Fruta Micle
var age_primeiro: Array[bool] = [false, false]  ## Fruta Custap
var guarda: Array[int] = [0, 0]  ## Guarda Especial: turnos sem queda de atributo
var _estagios: Array[Dictionary] = [{}, {}]  ## 0 = jogador, 1 = oponente
var _confusao: Array[int] = [0, 0]
var _toxico: Array[int] = [0, 0]
var _protegido: Array[bool] = [false, false]
var _protegeu_antes: Array[bool] = [false, false]
var _recuou: Array[bool] = [false, false]
var _agiu: Array[bool] = [false, false]
## Oponentes que já renderam XP (não premia duas vezes o mesmo desmaio).
var _derrotados: Array[CreatureInstance] = []
var _fator_escudo: float = 1.0
## Energia de cada Pokémon nesta batalha (CreatureInstance -> int).
var _energia: Dictionary = {}
var _ultimo_golpe: Array[String] = ["", ""]
var _repeticoes: Array[int] = [0, 0]  ## Metrônomo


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
	if indice_ativo >= 0:
		participantes.append(equipe[indice_ativo])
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
	if not participantes.has(equipe[indice]):
		participantes.append(equipe[indice])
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
	var mult := TabelaTipos.multiplicador(golpe.tipo, alvo.tipos())
	return ItensSegurados.ajustar_multiplicador_tipo(golpe, alvo, mult)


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
	aleatorio: float = 1.0,
	mult_extra: float = 1.0
) -> int:
	return CalculoDano.calcular(
		atacante, alvo, golpe, mult_ataque, mult_defesa, clima_atual, critico, aleatorio, mult_extra
	)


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
	valor *= ItensSegurados.mult_velocidade(membro)
	if membro.status == "paralisado":
		valor *= 0.5
	return valor


## Ações: {"tipo": "rapido"} | {"tipo": "super"} (estilo GO: os 2 golpes
## equipados, com energia) | {"tipo": "golpe", "golpe": id} (clássico, com PP) |
## {"tipo": "troca", "indice": i} | {"tipo": "item", "cura": n} |
## {"tipo": "item_batalha", "item": id} (X Ataque e afins) | {"tipo": "escudo"} |
## {"tipo": "nada"}. O oponente sempre age pelo dicionário recebido (a IA
## decide fora daqui, sem ver a ação do jogador).
func executar_turno(acao_jogador: Dictionary, acao_oponente: Dictionary) -> void:
	mensagens.clear()
	if resultado != Resultado.EM_ANDAMENTO:
		return
	turno += 1
	_fator_escudo = 1.0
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
			"item_batalha":
				AcoesGo.usar_item_batalha(self, lado, String(acao.get("item", "")))
				_agiu[lado] = true
			"escudo":
				_ativar_escudo()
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
		AcoesGo.executar_acao_de_golpe(self, lado, acoes[lado])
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


func escudos_restantes() -> int:
	return maxi(0, ESCUDOS_TOTAIS - escudos_usados)


## Fator do próximo escudo: 0 (dano zero) nos 2 primeiros, 0,5 nos seguintes.
func fator_do_proximo_escudo() -> float:
	return 0.0 if escudos_usados < ESCUDOS_PLENOS else 0.5


func _ativar_escudo() -> void:
	if escudos_restantes() <= 0:
		mensagens.append("Os escudos acabaram!")
		return
	_fator_escudo = fator_do_proximo_escudo()
	escudos_usados += 1
	if _fator_escudo == 0.0:
		mensagens.append("Escudo de proteção! Ninguém sofre dano neste turno.")
	else:
		mensagens.append("Escudo enfraquecido: o dano cai pela metade neste turno.")


func _ordem_dos_golpes(acoes: Array[Dictionary]) -> Array[int]:
	var com_golpe: Array[int] = []
	for lado: int in [0, 1]:
		if ACOES_DE_GOLPE.has(String(acoes[lado].get("tipo", "nada"))):
			com_golpe.append(lado)
	if com_golpe.size() < 2:
		return com_golpe
	var prioridade: Array[float] = [0.0, 0.0]
	for lado: int in [0, 1]:
		var golpe := AttackRegistry.get_ataque(golpe_da_acao(lado, acoes[lado]))
		prioridade[lado] = float(golpe.prioridade) if golpe != null else 0.0
		if age_primeiro[lado]:
			age_primeiro[lado] = false
			prioridade[lado] += 0.5
		else:
			prioridade[lado] += ItensSegurados.ajuste_de_ordem(self, lado)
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


## Pokémon ativo do lado (0 = jogador, 1 = oponente); para ItensSegurados.
func membro_ativo(lado: int) -> CreatureInstance:
	return _ativo(lado)


func nome_do_lado(lado: int) -> String:
	return _nome(lado)


## --- Estilo GO: golpes equipados e energia ------------------------------------


func energia_de(membro: CreatureInstance) -> int:
	return int(_energia.get(membro, 0))


func energia_do_lado(lado: int) -> int:
	return energia_de(_ativo(lado))


func somar_energia(membro: CreatureInstance, quantidade: int) -> void:
	_energia[membro] = clampi(energia_de(membro) + quantidade, 0, ENERGIA_MAXIMA)


## Golpe rápido do ativo do lado; Struggle quando a espécie não tem nenhum.
func golpe_rapido_do_lado(lado: int) -> String:
	var membro := _ativo(lado)
	if membro == null or membro.golpe_rapido == "":
		return GOLPE_LUTA
	return membro.golpe_rapido


## Super ataque do ativo do lado ("" = não tem).
func golpe_super_do_lado(lado: int) -> String:
	var membro := _ativo(lado)
	return membro.golpe_super if membro != null else ""


func custo_do_super(lado: int) -> int:
	var golpe := AttackRegistry.get_ataque(golpe_super_do_lado(lado))
	return golpe.custo_como_super() if golpe != null else 0


func pode_usar_super(lado: int) -> bool:
	var golpe := AttackRegistry.get_ataque(golpe_super_do_lado(lado))
	if golpe == null or energia_do_lado(lado) < golpe.custo_como_super():
		return false
	return golpe.eh_dano() or not ItensSegurados.segura(_ativo(lado), "colete_assalto")


func esta_recarregando(lado: int) -> bool:
	return recarga[lado] > 0


## Golpe que a ação usaria (para ordem e IA); "" = ação sem golpe.
func golpe_da_acao(lado: int, acao: Dictionary) -> String:
	match String(acao.get("tipo", "nada")):
		"rapido":
			return golpe_rapido_do_lado(lado)
		"super":
			return (
				golpe_super_do_lado(lado) if pode_usar_super(lado) else golpe_rapido_do_lado(lado)
			)
		"golpe":
			return String(acao.get("golpe", ""))
	return ""


## X Ataque e afins (AcoesGo): a tela só gasta o item quando pode_ é true.
func pode_usar_item_batalha(lado: int, item_id: String) -> bool:
	return AcoesGo.pode_usar_item_batalha(self, lado, item_id)


func usar_item_batalha(lado: int, item_id: String) -> bool:
	return AcoesGo.usar_item_batalha(self, lado, item_id)


## --- Apoio aos itens segurados (ItensSegurados) ------------------------------


func curar_membro(lado: int, quantidade: int) -> void:
	_curar(_ativo(lado), quantidade, lado)


func esta_confuso(lado: int) -> bool:
	return _confusao[lado] > 0


func curar_confusao(lado: int) -> void:
	_confusao[lado] = 0
	mensagens.append("%s não está mais confuso." % _nome(lado))


func desfazer_quedas(lado: int) -> void:
	for nome_stat: String in _estagios[lado].keys():
		if int(_estagios[lado][nome_stat]) < 0:
			_estagios[lado].erase(nome_stat)
	mensagens.append("Os atributos de %s voltaram ao normal!" % _nome(lado))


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
	recarga[lado] = 0
	travado[lado] = ""
	_ultimo_golpe[lado] = ""
	_repeticoes[lado] = 0
	critico_extra[lado] = 0
	precisao_extra[lado] = false
	age_primeiro[lado] = false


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


## Executa um golpe. gasta_pp = modo clássico (só golpes conhecidos com PP);
## false = estilo GO (golpe equipado, sem PP). Devolve true se o golpe saiu.
func executar_golpe(lado: int, golpe_id: String, gasta_pp: bool = true) -> bool:
	var atacante := _ativo(lado)
	var defensor_lado := 1 - lado
	if not _pode_agir_neste_turno(lado):
		return false
	var golpe: AttackDef = null
	if not gasta_pp:
		golpe = AttackRegistry.get_ataque(golpe_id)
		if golpe_id == GOLPE_LUTA or golpe == null:
			golpe = _golpe_luta()
	elif golpe_id == GOLPE_LUTA or not atacante.tem_pp():
		golpe = _golpe_luta()
	else:
		if not atacante.ataques_conhecidos.has(golpe_id) or atacante.pp_de(golpe_id) <= 0:
			return false
		golpe = AttackRegistry.get_ataque(golpe_id)
		atacante.gastar_pp(golpe_id)
		ItensSegurados.verificar_pp(self, lado, golpe_id)
	if not golpe.eh_dano() and ItensSegurados.segura(atacante, "colete_assalto"):
		mensagens.append("%s não pode usar golpes de status com o Colete!" % _nome(lado))
		return false
	if _ultimo_golpe[lado] == golpe.ataque_id:
		_repeticoes[lado] = mini(_repeticoes[lado] + 1, 5)
	else:
		_repeticoes[lado] = 0
	_ultimo_golpe[lado] = golpe.ataque_id
	mensagens.append("%s usou %s!" % [_nome(lado), golpe.nome])
	_resolver_golpe(lado, golpe, defensor_lado)
	return true


func _resolver_golpe(lado: int, golpe: AttackDef, defensor_lado: int) -> void:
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
		if ItensSegurados.segura(_ativo(lado), "apolice_erro"):
			ItensSegurados.consumir(self, lado)
			mudar_estagio(lado, "spe", 2)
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
	chance *= ItensSegurados.mult_precisao(_ativo(lado), _ativo(1 - lado), _agiu[1 - lado])
	if precisao_extra[lado]:
		precisao_extra[lado] = false
		chance *= 1.2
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
	var fator_fruta := ItensSegurados.fator_fruta_resistencia(self, 1 - lado, golpe, tipo_mult)
	var mult_metronomo := 1.0
	if ItensSegurados.segura(atacante, "metronomo"):
		mult_metronomo = minf(2.0, 1.0 + 0.2 * _repeticoes[lado])
	for _i in range(AcoesGo.numero_de_golpes(self, lado, golpe)):
		if alvo.esta_desmaiado():
			break
		var critico := rng.randf() < AcoesGo.chance_de_critico(self, lado, golpe)
		var dano := calcular_dano(
			atacante,
			alvo,
			golpe,
			_mult_ataque(lado, golpe, critico),
			_mult_defesa(1 - lado, golpe, critico),
			clima,
			critico,
			rng.randf_range(0.85, 1.0),
			mult_metronomo
		)
		dano = int(floor(dano * _fator_escudo * fator_fruta))
		if dano > 0:
			dano = ItensSegurados.dano_sobrevivido(self, 1 - lado, dano)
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
	ItensSegurados.apos_receber_golpe(self, 1 - lado, golpe, total, tipo_mult)
	ItensSegurados.apos_causar_dano(self, lado, golpe, total)
	_aplicar_efeitos(lado, golpe, total, rng.randi_range(1, 100) <= golpe.chance)
	if (
		total > 0
		and not golpe.efeito.contains("recuo")
		and ItensSegurados.segura(atacante, "recuo10")
		and not alvo.esta_desmaiado()
		and not _agiu[1 - lado]
		and rng.randf() < ItensSegurados.CHANCE_RECUO
	):
		_recuou[1 - lado] = true
	ItensSegurados.verificar_frutas(self, 1 - lado)
	ItensSegurados.verificar_frutas(self, lado)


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
				if (
					golpe.eh_dano()
					and not efeito.begins_with("proprio:")
					and not efeito.begins_with("clima:")
					and ItensSegurados.protege_de_efeito_extra(alvo)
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
		turnos_clima = ItensSegurados.turnos_de_clima(_ativo(lado), clima, TURNOS_CLIMA)
		mensagens.append(_texto_clima_inicio())
	elif efeito.begins_with("proprio:") or efeito.begins_with("alvo:"):
		var partes := efeito.split(":")
		if partes.size() == 3:
			var lado_stat := lado if partes[0] == "proprio" else alvo_lado
			if lado_stat == alvo_lado and alvo.esta_desmaiado():
				return
			mudar_estagio(lado_stat, partes[1], int(partes[2]), lado_stat != lado)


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
	ItensSegurados.verificar_frutas(self, lado)
	return true


## por_oponente: a queda veio do outro lado (Amuleto Claro / Guarda Especial
## bloqueiam; Erva Branca desfaz depois).
func mudar_estagio(lado: int, nome_stat: String, delta: int, por_oponente: bool = false) -> void:
	if not STATS_DE_ESTAGIO.has(nome_stat) or delta == 0:
		return
	if por_oponente and delta < 0:
		if guarda[lado] > 0 or ItensSegurados.bloqueia_queda(_ativo(lado)):
			mensagens.append("Os atributos de %s estão protegidos!" % _nome(lado))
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
	if delta < 0:
		ItensSegurados.depois_de_queda(self, lado)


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
			protegido = protegido or ItensSegurados.imune_a_areia(membro)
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
		ItensSegurados.fim_do_turno(self, lado)
		if guarda[lado] > 0:
			guarda[lado] -= 1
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
	if ItensSegurados.segura(ativo, "ovo_sorte"):
		ganho = roundi(ganho * 1.5)
	AcoesGo.dar_experiencia_compartilhada(self, ativo, ganho)
	if ItensSegurados.chave(ativo) == "treino":
		ativo.somar_treino(ItensSegurados.parte(ativo, 1), 8)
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
	if ItensSegurados.segura(jogador_ativo(), "esfera_fumaca") or sorteio < chance_de_fuga():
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
