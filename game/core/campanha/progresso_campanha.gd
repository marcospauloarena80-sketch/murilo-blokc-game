class_name ProgressoCampanha
extends RefCounted
## Estado das 18 ranhuras de insígnia e o "próximo desafio" (HUD e Estojo).
## Pura: quem chama passa a sequência da campanha, os ginásios vencidos e as
## insígnias do jogador (GameState.insignias_conquistadas, ids "ginasio_<tipo>").
## Ordem das ranhuras = ordem da campanha (a jornada, da esquerda para a
## direita); sem campanha ativa, a ordem do estojo (Insignias.tipos()).
## Conquistada = tem a insígnia ou venceu o líder; desbloqueada = o ginásio
## anterior da sequência já foi conquistado (ou é o 1º); o resto, bloqueada.

const CONQUISTADA: String = "conquistada"
const DESBLOQUEADA: String = "desbloqueada"
const BLOQUEADA: String = "bloqueada"


## Cada ranhura: {"tipo", "estado", "posicao" (1..18)}.
static func ranhuras(
	sequencia: Array[String], vencidos: Array[String], insignias: Array[String]
) -> Array[Dictionary]:
	var ordem: Array[String] = sequencia if not sequencia.is_empty() else Insignias.tipos()
	var lista: Array[Dictionary] = []
	var anterior_ok := true
	for i in range(ordem.size()):
		var tipo := ordem[i]
		var feito := vencidos.has(tipo) or insignias.has(Insignias.PREFIXO_GINASIO + tipo)
		var estado := BLOQUEADA
		if feito:
			estado = CONQUISTADA
		elif anterior_ok:
			estado = DESBLOQUEADA
		lista.append({"tipo": tipo, "estado": estado, "posicao": i + 1})
		anterior_ok = feito
	return lista


static func conquistadas(ranhuras_atuais: Array[Dictionary]) -> int:
	var total := 0
	for r: Dictionary in ranhuras_atuais:
		if r["estado"] == CONQUISTADA:
			total += 1
	return total


## Primeiro ginásio desbloqueado e não vencido, na ordem da campanha:
## {"tipo", "posicao", "total", "lider", "local"}; {} quando não sobra nenhum.
static func proximo_desafio(ranhuras_atuais: Array[Dictionary]) -> Dictionary:
	for r: Dictionary in ranhuras_atuais:
		if r["estado"] == DESBLOQUEADA:
			var tipo := String(r["tipo"])
			return {
				"tipo": tipo,
				"posicao": int(r["posicao"]),
				"total": ranhuras_atuais.size(),
				"lider": CatalogoGinasios.nome_do_lider(tipo),
				"local": local_do_ginasio(tipo),
			}
	return {}


## Ambiente da zona do ginásio (data/campanha/mundo.json), "" se não houver.
static func local_do_ginasio(tipo: String) -> String:
	for zona: Variant in Zonas.dados().get("zonas", []):
		if zona is Dictionary and String((zona as Dictionary).get("tipo", "")) == tipo:
			return String((zona as Dictionary).get("ambiente", ""))
	return ""


## "Próximo desafio: Ginásio Pedra — Colinas de Pedra (2º de 18)".
static func texto_proximo(proximo: Dictionary, curto: bool = false) -> String:
	if proximo.is_empty():
		return "Campanha concluída!" if curto else "Campanha concluída: todas as insígnias!"
	var ginasio := "Ginásio %s" % TabelaTipos.nome(String(proximo["tipo"]))
	if curto:
		return "Próximo: %s" % ginasio
	var local := String(proximo["local"])
	var onde := " — %s" % local if local != "" else ""
	return (
		"Próximo desafio: %s%s (%dº de %d)"
		% [ginasio, onde, int(proximo["posicao"]), int(proximo["total"])]
	)


## Atalhos com o estado do jogo (GameState).
static func ranhuras_do_jogo() -> Array[Dictionary]:
	return ranhuras(
		GameState.campanha.sequencia,
		GameState.campanha.ginasios_vencidos,
		GameState.insignias_conquistadas
	)
