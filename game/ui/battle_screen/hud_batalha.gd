class_name HudBatalha
extends RefCounted
## Visual da HUD da batalha em tela cheia (BATALHA-UI, 08/nov/2026): placas
## com borda dourada do tema do jogo (tema_vale: azul-noite + dourado), barra
## de vida que muda de cor, botões de golpe na cor do tipo e textos curtos.

const COR_FUNDO_PLACA: Color = Color(0.08, 0.1, 0.16, 0.92)
const COR_BORDA: Color = Color(0.95, 0.78, 0.35, 1.0)  ## dourado do tema
const COR_BORDA_LIDER: Color = Color(1.0, 0.42, 0.25, 1.0)
const COR_VIDA_ALTA: Color = Color(0.35, 0.85, 0.4)
const COR_VIDA_MEDIA: Color = Color(0.98, 0.8, 0.2)
const COR_VIDA_BAIXA: Color = Color(0.95, 0.3, 0.25)
const COR_ENERGIA: Color = Color(0.4, 0.85, 1.0)


static func estilo_placa(borda: Color = COR_BORDA, espessura: int = 3) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = COR_FUNDO_PLACA
	estilo.border_color = borda
	estilo.set_border_width_all(espessura)
	estilo.set_corner_radius_all(12)
	estilo.shadow_color = Color(0, 0, 0, 0.45)
	estilo.shadow_size = 4
	estilo.shadow_offset = Vector2(0, 3)
	return estilo


static func estilo_barra(cor: Color) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = cor
	estilo.set_corner_radius_all(6)
	return estilo


static func estilo_fundo_barra() -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.03, 0.04, 0.08, 0.95)
	estilo.border_color = Color(1, 1, 1, 0.25)
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(6)
	return estilo


static func cor_da_vida(fracao: float) -> Color:
	if fracao > 0.5:
		return COR_VIDA_ALTA
	if fracao > 0.2:
		return COR_VIDA_MEDIA
	return COR_VIDA_BAIXA


## Barra de vida: fundo escuro arredondado e preenchimento na cor da fração.
static func pintar_barra(barra: ProgressBar, cor: Color) -> void:
	var atual := barra.get_theme_stylebox("fill") as StyleBoxFlat
	if atual != null and barra.has_theme_stylebox_override("fill") and atual.bg_color == cor:
		return
	barra.add_theme_stylebox_override("fill", estilo_barra(cor))
	if not barra.has_theme_stylebox_override("background"):
		barra.add_theme_stylebox_override("background", estilo_fundo_barra())


## Botão de golpe na cor do tipo, texto branco com contorno (legível em
## qualquer cor de fundo).
static func pintar_botao_golpe(botao: Button, tipo: String) -> void:
	var cor := TabelaTipos.cor(tipo)
	var estados := {
		"normal": cor.darkened(0.25),
		"hover": cor.darkened(0.05),
		"pressed": cor.darkened(0.45),
		"focus": Color(0, 0, 0, 0),
	}
	for estado: String in estados:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = estados[estado]
		estilo.set_corner_radius_all(10)
		estilo.set_border_width_all(2)
		estilo.border_color = cor.lightened(0.45) if estado != "focus" else COR_BORDA
		estilo.draw_center = estado != "focus"
		estilo.content_margin_left = 10.0
		estilo.content_margin_right = 10.0
		estilo.content_margin_top = 4.0
		estilo.content_margin_bottom = 4.0
		botao.add_theme_stylebox_override(estado, estilo)
	for chave: String in [
		"font_color", "font_hover_color", "font_pressed_color", "font_focus_color"
	]:
		botao.add_theme_color_override(chave, Color.WHITE)
	botao.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	botao.add_theme_constant_override("outline_size", 4)


## Ataque rápido: "Rápido · Ember" / "Fogo · Poder 10 · +6 energia".
static func texto_rapido(ataque: AttackDef) -> String:
	if ataque == null:
		return "Ataque rápido"
	return (
		"Rápido · %s\n%s · Poder %d · +%d energia"
		% [ataque.nome, TabelaTipos.nome(ataque.tipo), ataque.poder, ataque.energia]
	)


## Super ataque: "Super · Flamethrower" / "Fogo · Poder 90 · Energia 30/50".
static func texto_super(ataque: AttackDef, energia: int, custo: int) -> String:
	var poder := "Poder %d" % ataque.poder if ataque.poder > 0 else "Status"
	return (
		"Super · %s\n%s · %s · Energia %d/%d"
		% [ataque.nome, TabelaTipos.nome(ataque.tipo), poder, mini(energia, custo), custo]
	)


## Botão do super quando a espécie não tem golpe de dano para ele (Consolidação
## 2, B-004): diz quando aprende o próximo, ou que não tem.
static func texto_sem_super(nivel_que_aprende: int) -> String:
	if nivel_que_aprende > 0:
		return "Super ataque:\naprende no Nv. %d" % nivel_que_aprende
	return "Super ataque:\nsem super ataque"


static func texto_tipos(membro: CreatureInstance) -> String:
	var tipos: Array[String] = []
	for tipo: String in membro.tipos():
		tipos.append(TabelaTipos.nome(tipo))
	return "/".join(tipos)


## Barra de energia dentro do botão (super ataque), escondida até ter valor.
static func barra_de_energia(botao: Button) -> ProgressBar:
	var barra := botao.get_node_or_null("Energia") as ProgressBar
	if barra != null:
		return barra
	barra = ProgressBar.new()
	barra.name = "Energia"
	barra.show_percentage = false
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra.anchor_left = 0.0
	barra.anchor_right = 1.0
	barra.anchor_top = 1.0
	barra.anchor_bottom = 1.0
	barra.offset_left = 8.0
	barra.offset_right = -8.0
	barra.offset_top = -7.0
	barra.offset_bottom = -3.0
	barra.add_theme_stylebox_override("fill", estilo_barra(COR_ENERGIA))
	barra.add_theme_stylebox_override("background", estilo_fundo_barra())
	barra.visible = false
	botao.add_child(barra)
	return barra
