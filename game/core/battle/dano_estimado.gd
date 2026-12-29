class_name DanoEstimado
extends RefCounted
## Dano efetivo esperado de um golpe pela fórmula EXISTENTE (CalculoDano), sem
## sorteio, contra um alvo neutro de mesmo nível (Consolidação 2, B-001/B-003).
## Não é fórmula nova: só chama CalculoDano com aleatório 1,0, sem crítico, sem
## clima e sem estágios, e multiplica pelo número médio de acertos e pela
## precisão. A efetividade de tipo contra o adversário de verdade continua
## sendo aplicada na hora do golpe (BattleService), não aqui.
##
## Alvo neutro: espelho da espécie do atacante no mesmo nível (IV padrão, sem
## treino nem natureza), sem tipo (efetividade 1,0) e com Defesa = Defesa
## Especial = média das duas, para que físico × especial dependa só do
## Ataque × Ataque Especial do atacante.

## Média do sorteio de AcoesGo.numero_de_golpes: 2 e 3 (35 % cada), 4 e 5 (15 %).
const ACERTOS_MEDIOS_MULTIPLOS: float = 3.1
## Dado Viciado: 4 ou 5 acertos (50 % cada).
const ACERTOS_MEDIOS_DADO: float = 4.5
const MAX_ALVOS_GUARDADOS: int = 64

## Alvos neutros já montados ("espécie:nível"); o alvo é uma CreatureInstance e
## montá-lo escolhe os golpes dele, o que chamaria esta classe de novo.
static var _alvos: Dictionary = {}
static var _montando_alvo: bool = false


static func contra_alvo_neutro(atacante: CreatureInstance, golpe_id: String) -> float:
	return de_golpe(atacante, AttackRegistry.get_ataque(golpe_id))


static func de_golpe(atacante: CreatureInstance, golpe: AttackDef) -> float:
	if atacante == null or golpe == null or not golpe.eh_dano() or _montando_alvo:
		return 0.0
	var alvo := _alvo_para(atacante)
	## A queimadura do momento não decide qual golpe fica equipado.
	var status_antes := atacante.status
	atacante.status = ""
	var por_acerto := CalculoDano.calcular(atacante, alvo, golpe, 1.0, 1.0, "", false, 1.0, 1.0)
	atacante.status = status_antes
	return float(por_acerto) * acertos_esperados(atacante, golpe) * precisao(golpe)


static func acertos_esperados(atacante: CreatureInstance, golpe: AttackDef) -> float:
	if golpe.efeito.contains("dois_golpes"):
		return 2.0
	if not golpe.efeito.contains("multiplos_golpes"):
		return 1.0
	if ItensSegurados.segura(atacante, "dado_viciado"):
		return ACERTOS_MEDIOS_DADO
	return ACERTOS_MEDIOS_MULTIPLOS


static func _alvo_para(atacante: CreatureInstance) -> AlvoNeutro:
	var chave := "%s:%d" % [atacante.especie_id, atacante.nivel]
	if not _alvos.has(chave):
		if _alvos.size() >= MAX_ALVOS_GUARDADOS:
			_alvos.clear()
		_montando_alvo = true
		_alvos[chave] = AlvoNeutro.new(atacante)
		_montando_alvo = false
	return _alvos[chave]


## Precisão 0 = nunca erra.
static func precisao(golpe: AttackDef) -> float:
	return 1.0 if golpe.precisao <= 0 else golpe.precisao / 100.0


class AlvoNeutro:
	extends CreatureInstance

	var _defesa: int = 1

	func _init(espelho: CreatureInstance) -> void:
		super(espelho.especie_id, espelho.nivel)
		_defesa = maxi(1, roundi((super.stat("def") + super.stat("spd")) / 2.0))

	func tipos() -> Array[String]:
		return []

	func stat(nome_stat: String) -> int:
		if nome_stat == "def" or nome_stat == "spd":
			return _defesa
		return super.stat(nome_stat)
