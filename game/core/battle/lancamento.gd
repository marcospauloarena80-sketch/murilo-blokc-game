class_name Lancamento
extends RefCounted
## Lançamento de Poké Bola no estilo Pokémon GO (ADR-060): um anel que encolhe
## dentro do alvo; soltar com o anel pequeno rende Nice/Great/Excellent, a
## bola curva rende mais e a fruta Frambo ajuda. Puro: o tamanho do anel
## (0 = mínimo, 1 = máximo) vem de fora.

const NICE: float = 1.15
const GREAT: float = 1.5
const EXCELLENT: float = 1.85
const CURVA: float = 1.7
## Fruta usada antes do lançamento -> multiplicador da captura.
const FRUTAS: Dictionary = {"fruta_frambo": 1.5, "fruta_frambo_dourada": 2.5}
## Anel completo em segundos (encolhe e volta a crescer).
const CICLO_S: float = 1.6
const CICLO_CURVA_S: float = 1.1


## Rótulo do acerto pelo tamanho do anel na hora de soltar.
static func classificar(anel: float) -> String:
	if anel < 0.0 or anel > 1.0:
		return ""
	if anel <= 0.2:
		return "Excellent"
	if anel <= 0.5:
		return "Great"
	if anel <= 0.85:
		return "Nice"
	return ""


static func bonus_do_acerto(rotulo: String) -> float:
	match rotulo:
		"Excellent":
			return EXCELLENT
		"Great":
			return GREAT
		"Nice":
			return NICE
	return 1.0


## Multiplicador total do lançamento (somado ao da bola em CaptureService).
static func multiplicador(anel: float, curva: bool, fruta: String = "") -> float:
	var m := bonus_do_acerto(classificar(anel))
	if curva:
		m *= CURVA
	return m * float(FRUTAS.get(fruta, 1.0))


## Tamanho do anel no instante t (vai de 1 a 0 e volta, em laço).
static func anel_em(t: float, curva: bool) -> float:
	var ciclo := CICLO_CURVA_S if curva else CICLO_S
	var fase := fposmod(t, ciclo) / ciclo
	return absf(1.0 - 2.0 * fase)


## Texto mostrado ao jogador para o rótulo de classificar() (a chave interna fica em inglês).
static func texto(rotulo: String) -> String:
	match rotulo:
		"Excellent":
			return "Excelente"
		"Great":
			return "Ótimo"
		"Nice":
			return "Bom"
	return rotulo
