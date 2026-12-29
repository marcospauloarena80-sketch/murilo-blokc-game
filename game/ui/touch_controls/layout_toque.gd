class_name LayoutToque
extends RefCounted
## Onde fica cada peça do HUD e dos controles de toque (ADR-051), calculado num
## lugar só para o Hud e os TouchControls nunca se cobrirem. Puro: recebe o
## tamanho da tela e as preferências e devolve retângulos em pixels da tela.
##
## Em pé: hotbar embaixo em toda a largura, faixa fina de vida e fome acima dela,
## joystick à esquerda e Ação + Pular à direita acima da faixa, centro livre
## para o personagem; objetivo em cima à esquerda, minimapa em cima à direita e
## Menu + Pausa logo abaixo dele. Deitado: joystick e botões nos cantos de baixo,
## hotbar e faixa centralizadas entre eles, Menu + Pausa ao lado do minimapa.
## Tablet (lado menor >= 600): botões crescem com o lado menor, mas numa
## proporção um pouco menor que a do celular, e margens maiores.

const ESPACO: float = 8.0
const SEPARACAO_SLOT: float = 4.0
const SEPARACAO_ICONE: float = 1.0
const ICONES: int = 10
const LADO_MIN_TABLET: float = 600.0
const LARGURA_MOEDAS: float = 160.0
const ALTURA_MOEDAS: float = 20.0
## Peças que espelham na mão esquerda (joystick passa para a direita).
const ESPELHADAS: PackedStringArray = [
	"joystick", "zona_joystick", "pular", "acao", "descer", "mochila", "montar"
]


static func calcular(tela: Vector2, tamanho: float = 1.0, mao_esquerda: bool = false) -> Dictionary:
	var curto := minf(tela.x, tela.y)
	var tablet := curto >= LADO_MIN_TABLET
	var em_pe := tela.y > tela.x
	var m := 16.0 if tablet else 12.0
	## Auditoria QA-019: no tablet eram 9,5% do lado menor (73 px em 768) e os
	## botões pareciam pequenos. Agora 12%, começando no teto do celular (80).
	var lado := clampf(roundf(curto * 0.15), 52.0, 80.0)
	if tablet:
		lado = clampf(roundf(curto * 0.12), 80.0, 112.0)
	lado = roundf(lado * tamanho)
	lado = maxf(48.0, lado)  ## área de toque mínima mesmo com botões pequenos
	var secundario := maxf(44.0, roundf(lado * 0.75))
	var raio := roundf(lado * 1.05)
	var icone := 18.0 if tablet else 14.0
	var lado_mapa := 128.0 if tablet else 96.0

	## Hotbar: em pé usa a largura toda; deitado fica entre joystick e botões.
	var livre := tela.x - 2.0 * m
	if not em_pe:
		livre -= 2.0 * (maxf(2.0 * raio, 2.0 * lado + ESPACO) + ESPACO)
	var slot := minf(52.0 if tablet else 44.0, floorf((livre - 7.0 * SEPARACAO_SLOT) / 8.0))
	var largura_hotbar := 8.0 * slot + 7.0 * SEPARACAO_SLOT
	var hotbar := Rect2((tela.x - largura_hotbar) / 2.0, tela.y - m - slot, largura_hotbar, slot)
	var largura_fileira := ICONES * icone + (ICONES - 1) * SEPARACAO_ICONE
	var largura_faixa := 2.0 * largura_fileira + 12.0
	var faixa := Rect2(
		(tela.x - largura_faixa) / 2.0, hotbar.position.y - 6.0 - icone, largura_faixa, icone
	)
	var barras := Rect2(faixa.position.x, faixa.position.y - 18.0, largura_faixa, 14.0)
	var base := barras.position.y - 12.0 if em_pe else tela.y - m

	var r := {}
	r["slot"] = slot
	r["icone"] = icone
	r["lado"] = lado
	r["secundario"] = secundario
	r["raio"] = raio
	r["em_pe"] = em_pe
	r["hotbar"] = hotbar
	r["faixa"] = faixa
	r["barras"] = barras
	r["indicador"] = Rect2(tela.x / 2.0 - 70.0, barras.position.y - 22.0, 140.0, 18.0)
	var pular := Rect2(tela.x - m - lado, base - lado, lado, lado)
	var acao := Rect2(pular.position.x - ESPACO - lado, base - lado, lado, lado)
	r["pular"] = pular
	r["acao"] = acao
	## Largura do botão de baixo: "Mochila" e "Pousar" não cabem num quadrado de 44.
	r["descer"] = Rect2(pular.position.x, pular.position.y - ESPACO - secundario, lado, secundario)
	r["mochila"] = Rect2(acao.position.x, acao.position.y - ESPACO - secundario, lado, secundario)
	## W16: Montar/Descer da montaria, acima da Mochila (só com montaria na equipe).
	var mochila: Rect2 = r["mochila"]
	r["montar"] = Rect2(acao.position.x, mochila.position.y - ESPACO - secundario, lado, secundario)
	r["joystick"] = Rect2(m, base - 2.0 * raio, 2.0 * raio, 2.0 * raio)
	## Joystick flutuante: nasce onde o dedo toca nesta área (embaixo, do lado da mão).
	r["zona_joystick"] = Rect2(0.0, tela.y * 0.3, tela.x * 0.45, tela.y * 0.7)
	var mapa := Rect2(tela.x - m - lado_mapa, m, lado_mapa, lado_mapa)
	r["minimapa"] = mapa
	r["minimapa_grande"] = minf(320.0, curto - 2.0 * m)
	r["margem"] = m
	var pausa := Rect2(tela.x - m - secundario, mapa.end.y + ESPACO, secundario, secundario)
	if not em_pe:
		pausa = Rect2(mapa.position.x - ESPACO - secundario, m, secundario, secundario)
	r["pausa"] = pausa
	var menu := Rect2(
		pausa.position.x - ESPACO - secundario, pausa.position.y, secundario, secundario
	)
	r["menu"] = menu
	var abaixo := pausa.end.y if em_pe else mapa.end.y
	r["moedas"] = Rect2(tela.x - m - LARGURA_MOEDAS, abaixo + 4.0, LARGURA_MOEDAS, ALTURA_MOEDAS)
	var limite := mapa.position.x if em_pe else menu.position.x
	r["objetivo"] = Rect2(m, m, limite - ESPACO - m, 0.0)

	if mao_esquerda:
		for chave: String in ESPELHADAS:
			var ret: Rect2 = r[chave]
			ret.position.x = tela.x - ret.position.x - ret.size.x
			r[chave] = ret
	return r
