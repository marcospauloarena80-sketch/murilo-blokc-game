class_name CaptureService
extends RefCounted
## Chance de captura pela fórmula oficial (geração V em diante), com a taxa de
## captura da espécie, o bônus da Poké Bola e o bônus de status. Pura e
## testável — o sorteio vem sempre por parâmetro. Ver ADR-040 (D16).

## As bolas e suas regras vêm de data/pokemon/bolas.json (Bolas, ADR-060).
const BONUS_STATUS: Dictionary = {
	"dormindo": 2.5,
	"congelado": 2.5,
	"paralisado": 1.5,
	"envenenado": 1.5,
	"envenenado_grave": 1.5,
	"queimado": 1.5,
}


static func eh_bola(item_id: String) -> bool:
	return Bolas.existe(item_id)


## Bônus da bola; sem alvo/contexto vale o multiplicador fixo (Poké 1x,
## Grande 1,5x, Ultra 2x, Mestra 255).
static func bonus_da_bola(
	item_id: String, alvo: CreatureInstance = null, contexto: Dictionary = {}
) -> float:
	if alvo == null:
		if Bolas.garantida(item_id):
			return 255.0
		return float(Bolas.dados(item_id).get("parametros", {}).get("x", 1.0))
	return Bolas.multiplicador(item_id, alvo, contexto)


## Valor "a" da fórmula: ((3·máx − 2·atual) · taxa · bola) / (3·máx) · status.
static func valor_modificado(alvo: CreatureInstance, bonus_bola: float) -> float:
	var maximo := float(maxi(1, alvo.vida_maxima_efetiva()))
	var atual := float(clampi(alvo.vida_atual, 1, int(maximo)))
	var taxa := float(alvo.especie_def().taxa_captura)
	var a := (3.0 * maximo - 2.0 * atual) * taxa * bonus_bola / (3.0 * maximo)
	return a * float(BONUS_STATUS.get(alvo.status, 1.0))


## Probabilidade de capturar: as 4 balançadas passam com (a/255)^(3/16) cada.
static func chance_de_captura(alvo: CreatureInstance, bonus_bola: float = 1.0) -> float:
	var a := valor_modificado(alvo, bonus_bola)
	if a >= 255.0:
		return 1.0
	return pow(a / 255.0, 0.75)


static func tentar_capturar(alvo: CreatureInstance, bonus_bola: float, sorteio: float) -> bool:
	return sorteio < chance_de_captura(alvo, bonus_bola)
