class_name InsigniaConquista
extends CanvasLayer
## Animação de conquista (10.7): ao ganhar a insígnia de um ginásio
## (EventBus.insignia_conquistada) a insígnia entra girando e crescendo no
## centro da tela com "Insígnia X conquistada!" e some em ~2 s. Não bloqueia:
## não entra na pilha de telas e ignora o mouse; várias seguidas vão em fila.

const DURACAO_SEG: float = 2.0
const LADO: float = 128.0

var _fila: Array[String] = []
var _icone: TextureRect
var _texto: Label
var _tween: Tween


func _ready() -> void:
	layer = 60
	visible = false
	var raiz := Control.new()
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(raiz)
	_icone = TextureRect.new()
	_icone.name = "Icone"
	_icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icone.size = Vector2(LADO, LADO)
	_icone.pivot_offset = Vector2(LADO, LADO) / 2.0
	_icone.set_anchors_preset(Control.PRESET_CENTER)
	_icone.position = -Vector2(LADO, LADO) / 2.0 - Vector2(0, 40)
	raiz.add_child(_icone)
	_texto = Label.new()
	_texto.name = "Texto"
	_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.add_theme_font_size_override("font_size", 26)
	_texto.add_theme_color_override("font_outline_color", Color.BLACK)
	_texto.add_theme_constant_override("outline_size", 8)
	_texto.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_texto.anchor_top = 0.5
	_texto.anchor_bottom = 0.5
	_texto.offset_left = -170
	_texto.offset_right = 170
	_texto.offset_top = LADO / 2.0 - 24
	_texto.offset_bottom = LADO / 2.0 + 40
	raiz.add_child(_texto)
	EventBus.insignia_conquistada.connect(_ao_conquistar)


func _ao_conquistar(arena_id: String) -> void:
	var tipo := Insignias.tipo_da_arena(arena_id)
	if tipo == "":
		return  ## arenas antigas sem insígnia de ginásio no estojo
	_fila.append(tipo)
	if not tocando():
		_proxima()


func tocando() -> bool:
	return _tween != null and _tween.is_running()


func texto_atual() -> String:
	return _texto.text


func _proxima() -> void:
	if _fila.is_empty():
		visible = false
		return
	var tipo: String = _fila.pop_front()
	_icone.texture = Insignias.textura(tipo)
	_texto.text = "%s conquistada!" % Insignias.nome(tipo)
	_icone.scale = Vector2.ZERO
	_icone.rotation = -TAU
	_icone.modulate.a = 1.0
	_texto.modulate.a = 0.0
	visible = true
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(_icone, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_BACK).set_ease(
		Tween.EASE_OUT
	)
	_tween.tween_property(_icone, "rotation", 0.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(
		Tween.EASE_OUT
	)
	_tween.tween_property(_texto, "modulate:a", 1.0, 0.3).set_delay(0.4)
	_tween.tween_property(_icone, "modulate:a", 0.0, 0.4).set_delay(DURACAO_SEG - 0.4)
	_tween.tween_property(_texto, "modulate:a", 0.0, 0.4).set_delay(DURACAO_SEG - 0.4)
	_tween.chain().tween_callback(_proxima)
