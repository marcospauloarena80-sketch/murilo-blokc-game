class_name RegistroPokedex
extends PanelContainer
## Animação de registro (ADR-060): espécie capturada pela primeira vez ganha o
## cartão "Novo registro na Pokédex!" com número, nome e tipos, que entra
## crescendo, pisca e some sozinho.

const DURACAO_S: float = 2.6


static func mostrar(pai: Node, def: CreatureDef) -> RegistroPokedex:
	var cartao := RegistroPokedex.new()
	cartao.name = "RegistroPokedex"
	pai.add_child(cartao)
	cartao._montar(def)
	return cartao


func _montar(def: CreatureDef) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.86, 0.13, 0.17, 0.95)
	estilo.border_color = Color(1, 1, 1)
	estilo.set_border_width_all(4)
	estilo.set_corner_radius_all(14)
	estilo.content_margin_left = 24
	estilo.content_margin_right = 24
	estilo.content_margin_top = 14
	estilo.content_margin_bottom = 14
	add_theme_stylebox_override("panel", estilo)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(v)
	var titulo := Label.new()
	titulo.text = "Novo registro na Pokédex!"
	titulo.add_theme_font_size_override("font_size", 22)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(titulo)
	var nome := Label.new()
	nome.name = "Nome"
	nome.text = "#%03d  %s" % [def.numero_dex, def.nome]
	nome.add_theme_font_size_override("font_size", 30)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(nome)
	var tipos := Label.new()
	var nomes: PackedStringArray = []
	for t: String in def.tipos:
		nomes.append(TabelaTipos.nome(t))
	tipos.text = " / ".join(nomes)
	tipos.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tipos)
	## Depois do conteúdo: centraliza pelo tamanho mínimo (sem isso ia para o canto).
	set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	pivot_offset = get_combined_minimum_size() / 2.0
	scale = Vector2(0.2, 0.2)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.25).set_trans(Tween.TRANS_BACK)
	tween.tween_property(self, "scale", Vector2.ONE, 0.12)
	tween.tween_property(self, "modulate", Color(1.3, 1.3, 1.3), 0.15)
	tween.tween_property(self, "modulate", Color.WHITE, 0.15)
	tween.tween_interval(DURACAO_S - 0.67)
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)
