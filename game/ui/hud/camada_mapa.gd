class_name CamadaMapa
extends Control
## Camada desenhada por cima do Minimapa (consolidação 08/nov): o PokéRadar
## (anel verde-água com varredura girando e pontos dos selvagens próximos) e os
## marcadores de missão (MissoesMapa). As listas são refeitas a cada
## INTERVALO_SEG; o desenho é só _draw de círculos e linhas (sem alocar por
## quadro além do redesenho). Só o marcador principal pulsa; se ele está fora
## do mapa, fica preso na borda como uma seta apontando para ele. Os demais
## marcadores ficam fixos e menores, e os concluídos quase transparentes.
## Toque/clique perto de um marcador ou ponto do radar mostra a ficha.

const INTERVALO_SEG: float = 0.5
const RAIO_TOQUE_PX: float = 16.0
const MARGEM_BORDA_PX: float = 7.0
const VOLTA_RADAR_SEG: float = 2.5
const COR_RADAR := Color(0.25, 0.95, 0.8)
const COR_COMUM := Color(0.45, 1.0, 0.55)
const COR_RARO := Color(1.0, 0.82, 0.2)
const COR_DISPONIVEL := Color(1.0, 0.85, 0.1)
const COR_ATIVA := Color(0.3, 0.75, 1.0)
const COR_CONCLUIDA := Color(0.75, 0.78, 0.8, 0.55)
const COR_CONTORNO := Color(0.05, 0.06, 0.1, 0.9)

var mapa: Minimapa
var missoes: Array[Dictionary] = []
var radar: Array[Dictionary] = []
var indice_principal: int = -1

var _tempo_lista: float = INTERVALO_SEG
var _tempo: float = 0.0


func _init() -> void:
	name = "CamadaMapa"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	if mapa == null or not mapa.visible:
		return
	_tempo += delta
	_tempo_lista += delta
	if _tempo_lista >= INTERVALO_SEG:
		_tempo_lista = 0.0
		atualizar_listas()
	queue_redraw()


func atualizar_listas() -> void:
	if not is_inside_tree():
		return
	var arvore := get_tree()
	var entradas: Dictionary = {}
	var ginasio := arvore.get_first_node_in_group(GinasioFisico.GRUPO) as GinasioFisico
	if ginasio != null:
		for tipo: String in PlantaGinasio.FISICOS:
			entradas[tipo] = ginasio.posicao_de_entrada(tipo)
	missoes = MissoesMapa.coletar(arvore.get_nodes_in_group("npc"), entradas)
	indice_principal = MissoesMapa.principal(missoes)
	var jogador := arvore.get_first_node_in_group("player") as Node3D
	radar = (
		PokeRadar.detectar(jogador.global_position, arvore.get_nodes_in_group("creature"))
		if jogador != null
		else ([] as Array[Dictionary])
	)


## Pixels de tela (locais) por bloco do mundo.
func escala() -> float:
	return size.x / float(Minimapa.LADO_TEXTURA * Minimapa.BLOCOS_POR_PIXEL)


## Posição local de um ponto do mundo (pode cair fora do retângulo).
func ponto_local(x: float, z: float) -> Vector2:
	var centro := mapa.centro_atual() if mapa != null else Vector2i.ZERO
	return size * 0.5 + Vector2(x - centro.x, z - centro.y) * escala()


## Ficha do que estiver mais perto do toque (posição local); "" = nada perto.
func ficha_em(local: Vector2) -> String:
	var melhor := ""
	var melhor_dist := RAIO_TOQUE_PX
	for i in range(missoes.size()):
		var m := missoes[i]
		var p := _posicao_marcador(i)
		if p == Vector2.INF:
			continue
		var d := p.distance_to(local)
		if d <= melhor_dist:
			melhor_dist = d
			melhor = "%s\n%s" % [m["titulo"], m["detalhe"]]
	for achado: Dictionary in radar:
		var d := ponto_local(float(achado["x"]), float(achado["z"])).distance_to(local)
		if d < melhor_dist:
			melhor_dist = d
			melhor = PokeRadar.texto_ficha(achado)
	return melhor


func ficha_principal() -> String:
	if indice_principal < 0 or indice_principal >= missoes.size():
		return ""
	var m := missoes[indice_principal]
	return "%s\n%s" % [m["titulo"], m["detalhe"]]


## Onde o marcador i é desenhado; Vector2.INF = fora do mapa e escondido.
func _posicao_marcador(i: int) -> Vector2:
	var m := missoes[i]
	var p := ponto_local(float(m["x"]), float(m["z"]))
	if Rect2(Vector2.ZERO, size).has_point(p):
		return p
	if i != indice_principal:
		return Vector2.INF
	var minimo := Vector2.ONE * MARGEM_BORDA_PX
	return p.clamp(minimo, size - minimo)


func _draw() -> void:
	if mapa == null:
		return
	_desenhar_radar()
	for i in range(missoes.size()):
		if i != indice_principal:
			_desenhar_marcador(i, false)
	if indice_principal >= 0:
		_desenhar_marcador(indice_principal, true)


func _desenhar_radar() -> void:
	var centro := size * 0.5
	var raio := PokeRadar.RAIO_BLOCOS * escala()
	draw_arc(centro, raio, 0.0, TAU, 48, Color(COR_RADAR, 0.55), 1.5, true)
	var angulo := fmod(_tempo / VOLTA_RADAR_SEG, 1.0) * TAU
	var ponta := centro + Vector2(cos(angulo), sin(angulo)) * raio
	draw_line(centro, ponta, Color(COR_RADAR, 0.45), 1.5, true)
	var lado := maxf(2.0, raio * 0.06)
	for achado: Dictionary in radar:
		var p := ponto_local(float(achado["x"]), float(achado["z"]))
		## O ponto acende quando a varredura passa e apaga devagar até a volta seguinte.
		var atraso := fposmod(angulo - (p - centro).angle(), TAU) / TAU
		var alfa := lerpf(1.0, 0.6, atraso)
		if bool(achado["raro"]):
			_estrela(p, lado * 2.0, Color(COR_RARO, alfa))
		else:
			draw_circle(p, lado, Color(COR_COMUM, alfa))
		if not bool(achado["conhecido"]):
			draw_arc(p, lado + 1.5, 0.0, TAU, 12, Color(1, 1, 1, alfa * 0.8), 1.0, true)


func _estrela(p: Vector2, r: float, cor: Color) -> void:
	var pontos := PackedVector2Array()
	for k in range(8):
		var raio_k := r if k % 2 == 0 else r * 0.4
		var a := k * PI / 4.0 - PI / 2.0
		pontos.append(p + Vector2(cos(a), sin(a)) * raio_k)
	draw_colored_polygon(pontos, cor)


func _desenhar_marcador(i: int, principal: bool) -> void:
	var p := _posicao_marcador(i)
	if p == Vector2.INF:
		return
	var m := missoes[i]
	var base := clampf(size.x / 40.0, 3.5, 7.0)
	var cor := COR_DISPONIVEL
	match String(m["estado"]):
		MissoesMapa.ATIVA:
			cor = COR_ATIVA
		MissoesMapa.CONCLUIDA:
			cor = COR_CONCLUIDA
			base *= 0.6
	if principal:
		var onda := fmod(_tempo * 1.2, 1.0)
		draw_arc(p, base * (1.3 + onda * 1.6), 0.0, TAU, 24, Color(cor, 1.0 - onda), 2.0, true)
		base *= 1.0 + 0.25 * sin(_tempo * 6.0)
		var dentro := Rect2(Vector2.ZERO, size).has_point(ponto_local(float(m["x"]), float(m["z"])))
		if not dentro:
			_seta_para_fora(p, cor, base)
	if bool(m["ginasio"]):
		var quadrado := Rect2(p - Vector2.ONE * base, Vector2.ONE * base * 2.0)
		draw_rect(quadrado.grow(1.0), COR_CONTORNO)
		draw_rect(quadrado, cor)
	else:
		draw_circle(p, base + 1.0, COR_CONTORNO)
		draw_circle(p, base, cor)
	if String(m["estado"]) == MissoesMapa.CONCLUIDA:
		draw_polyline(
			PackedVector2Array(
				[
					p + Vector2(-0.5, 0.0) * base,
					p + Vector2(-0.1, 0.45) * base,
					p + Vector2(0.55, -0.45) * base
				]
			),
			COR_CONTORNO,
			1.2
		)
	elif String(m["estado"]) == MissoesMapa.DISPONIVEL and not bool(m["ginasio"]):
		draw_line(p + Vector2(0, -0.6) * base, p + Vector2(0, 0.15) * base, COR_CONTORNO, 1.5)
		draw_circle(p + Vector2(0, 0.5) * base, 0.9, COR_CONTORNO)
	else:
		draw_circle(p, base * 0.35, COR_CONTORNO)


func _seta_para_fora(p: Vector2, cor: Color, base: float) -> void:
	var direcao := (p - size * 0.5).normalized()
	var ponta := p + direcao * base * 1.8
	var lado := direcao.orthogonal() * base * 0.8
	draw_colored_polygon(PackedVector2Array([ponta, p + lado, p - lado]), cor)
