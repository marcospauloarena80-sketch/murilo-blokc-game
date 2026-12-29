class_name PainelGuardaRoupa
extends VBoxContainer
## Guarda-roupa (D16, W15): um seletor por slot com as peças que o jogador tem
## (no Criativo, todas as que já têm geometria). Mexe no GuardaRoupa de
## GameState.aparencia_atual e avisa por `mudou`; quem usa reaplica a
## aparência no boneco. Com `com_previa` mostra o próprio Murilo girado em
## três quartos numa SubViewport (Laboratório, onde o mundo fica coberto).
## Usado no criador de personagem e no Laboratório.

signal mudou

const NADA: String = "— nada —"
const LADO_PREVIA: Vector2 = Vector2(220, 260)

var com_previa: bool = false

var _seletores: Dictionary = {}  ## slot -> OptionButton
var _aviso: Label
var _corpo_previa: CorpoMurilo


func _ready() -> void:
	name = "GuardaRoupa"
	var titulo := Label.new()
	titulo.text = "Guarda-roupa"
	titulo.add_theme_font_size_override("font_size", 18)
	add_child(titulo)
	if com_previa:
		add_child(_montar_previa())
	_aviso = Label.new()
	_aviso.name = "Aviso"
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso.text = "Você ainda não tem peças: compre nas lojas dos ginásios."
	add_child(_aviso)
	var grade := GridContainer.new()
	grade.columns = 2
	add_child(grade)
	for slot: String in GuardaRoupa.SLOTS:
		var rotulo := Label.new()
		rotulo.text = String(GuardaRoupa.NOMES_SLOT[slot])
		grade.add_child(rotulo)
		var seletor := OptionButton.new()
		seletor.name = "Slot_" + slot
		seletor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		seletor.clip_text = true
		seletor.item_selected.connect(_ao_escolher.bind(slot))
		grade.add_child(seletor)
		_seletores[slot] = seletor
	atualizar()


## Peças que aparecem no slot: as possuídas com geometria; no Criativo, todas
## com geometria.
static func pecas_do_slot(slot: String) -> Array[String]:
	var guarda := GameState.aparencia_atual.guarda_roupa
	var lista: Array[String] = []
	for id: String in GuardaRoupa.pecas():
		var peca := GuardaRoupa.peca(id)
		if String(peca["slot"]) != slot or not AcessoriosPecas.tem_forma(id):
			continue
		if ModoCriativo.ativo() or guarda.possui(id):
			lista.append(id)
	return lista


func atualizar() -> void:
	var guarda := GameState.aparencia_atual.guarda_roupa
	var alguma := false
	for slot: String in GuardaRoupa.SLOTS:
		var seletor: OptionButton = _seletores[slot]
		seletor.clear()
		seletor.add_item(NADA)
		seletor.set_item_metadata(0, "")
		var ids := pecas_do_slot(slot)
		for id: String in ids:
			seletor.add_item(String(GuardaRoupa.peca(id)["nome"]))
			seletor.set_item_metadata(seletor.item_count - 1, id)
			if guarda.no_slot(slot) == id:
				seletor.select(seletor.item_count - 1)
		seletor.disabled = ids.is_empty()
		alguma = alguma or not ids.is_empty()
	_aviso.visible = not alguma
	if _corpo_previa != null:
		_corpo_previa.aplicar_aparencia(GameState.aparencia_atual)


## Veste (ou tira, com "— nada —") pelo nome do slot e id; também usado nos testes.
func escolher(slot: String, id: String) -> void:
	var guarda := GameState.aparencia_atual.guarda_roupa
	if id == "":
		guarda.tirar(slot)
	else:
		guarda.vestir(id, ModoCriativo.ativo())
	atualizar()
	mudou.emit()


func _ao_escolher(indice: int, slot: String) -> void:
	escolher(slot, String((_seletores[slot] as OptionButton).get_item_metadata(indice)))


func _montar_previa() -> SubViewportContainer:
	var moldura := SubViewportContainer.new()
	moldura.name = "Previa"
	moldura.stretch = true
	moldura.custom_minimum_size = LADO_PREVIA
	moldura.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var janela := SubViewport.new()
	janela.own_world_3d = true
	janela.transparent_bg = true
	moldura.add_child(janela)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45.0, -135.0, 0.0)
	janela.add_child(luz)
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color(0.9, 0.93, 1.0)
	ambiente.environment.ambient_light_energy = 0.7
	janela.add_child(ambiente)
	_corpo_previa = (
		(load("res://entities/characters/corpo_murilo.tscn") as PackedScene).instantiate()
		as CorpoMurilo
	)
	_corpo_previa.aplicar_aparencia(GameState.aparencia_atual)
	_corpo_previa.rotation.y = PI * 0.8
	janela.add_child(_corpo_previa)
	var camera := Camera3D.new()
	camera.fov = 40.0
	camera.position = Vector3(0.0, 0.3, 3.4)
	janela.add_child(camera)
	camera.look_at_from_position(camera.position, Vector3(0.0, 0.1, 0.0))
	return moldura
