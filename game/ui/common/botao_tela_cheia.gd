class_name BotaoTelaCheia
extends Button
## Botão "Tela cheia" / "Sair da tela cheia" (pedido 6): no menu de pausa e
## nas opções com texto; no HUD compacto, um quadrado com quatro cantos
## desenhados (para fora = entrar, para dentro = sair). O rótulo acompanha
## TelaCheia.mudou, inclusive quando o navegador sai sozinho (ESC).
## Some quando a tela cheia não existe (iPhone sem Fullscreen API, headless).

const LADO_COMPACTO: float = 40.0
const COR_FUNDO := Color(0.08, 0.1, 0.16, 0.7)
const COR_BORDA := Color(0.95, 0.78, 0.35)

var compacto: bool = false
## Vazio = TelaCheia.instancia(); os testes injetam o próprio.
var tela_cheia: TelaCheia


func _init(eh_compacto: bool = false) -> void:
	compacto = eh_compacto
	name = "BotaoTelaCheia"


func _ready() -> void:
	if tela_cheia == null:
		tela_cheia = TelaCheia.instancia()
	if compacto:
		focus_mode = Control.FOCUS_NONE
		custom_minimum_size = Vector2(LADO_COMPACTO, LADO_COMPACTO)
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = COR_FUNDO
		estilo.set_corner_radius_all(8)
		estilo.set_border_width_all(2)
		estilo.border_color = COR_BORDA
		for estado: String in ["normal", "hover", "pressed", "focus"]:
			add_theme_stylebox_override(estado, estilo)
	visible = tela_cheia.suportada
	pressed.connect(apertar)
	tela_cheia.mudou.connect(_ao_mudar)
	visibility_changed.connect(atualizar)
	atualizar()


func apertar() -> void:
	tela_cheia.alternar()


func ativa() -> bool:
	return tela_cheia.esta_em_tela_cheia()


func atualizar() -> void:
	var texto := TelaCheia.rotulo(ativa())
	tooltip_text = texto
	if not compacto:
		text = texto
	queue_redraw()


func _ao_mudar(_ativa: bool) -> void:
	atualizar()


## Quatro cantos em L; saindo da tela cheia eles apontam para dentro.
func _draw() -> void:
	if not compacto:
		return
	var m := size.x * 0.25
	var braco := size.x * 0.17
	var dentro := ativa()
	var cantos: Array[Vector2] = [
		Vector2(m, m),
		Vector2(size.x - m, m),
		Vector2(m, size.y - m),
		Vector2(size.x - m, size.y - m)
	]
	for c: Vector2 in cantos:
		var sx := 1.0 if c.x < size.x / 2.0 else -1.0
		var sy := 1.0 if c.y < size.y / 2.0 else -1.0
		if dentro:
			sx = -sx
			sy = -sy
			c += Vector2(-sx, -sy) * braco
		draw_line(c, c + Vector2(sx * braco, 0.0), COR_BORDA, 3.0)
		draw_line(c, c + Vector2(0.0, sy * braco), COR_BORDA, 3.0)
