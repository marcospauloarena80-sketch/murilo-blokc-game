class_name VisorPokemon
extends SubViewportContainer
## Visualizador 3D da Pokédex (W17): CorpoPokemon num mundo próprio, fundo transparente.
## Arrastar (mouse ou dedo) gira; roda do mouse, pinça ou aproximar() muda o zoom. Gira
## sozinho devagar até a primeira mão. Só renderiza enquanto visível.

const FOV: float = 32.0
const ZOOM_MIN: float = 0.6
const ZOOM_MAX: float = 2.2
const GIRO_POR_PIXEL: float = 0.012
const GIRO_SOZINHO: float = 0.35  ## rad/s

var corpo: CorpoPokemon
var zoom: float = 1.0

var _visor: SubViewport
var _pivo: Node3D
var _camera: Camera3D
var _tocado: bool = false


func _init() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_visor = SubViewport.new()
	_visor.own_world_3d = true
	_visor.transparent_bg = true
	_visor.msaa_3d = Viewport.MSAA_2X
	_visor.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(_visor)
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_CLEAR_COLOR
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.92, 0.94, 1.0)
	ambiente.ambient_light_energy = 0.75
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	_visor.add_child(mundo)
	var sol := DirectionalLight3D.new()
	sol.rotation = Vector3(-0.8, PI + 0.6, 0.0)
	sol.light_energy = 0.85
	_visor.add_child(sol)
	_pivo = Node3D.new()
	_pivo.name = "Pivo"
	_visor.add_child(_pivo)
	_camera = Camera3D.new()
	_camera.fov = FOV
	_camera.current = true
	_visor.add_child(_camera)


## Troca o Pokémon mostrado (def da forma escolhida). null = vazio.
func mostrar(def: CreatureDef) -> void:
	if corpo != null:
		corpo.queue_free()
		corpo = null
	_pivo.rotation = Vector3(0.0, -0.5, 0.0)  ## três quartos, como a miniatura
	zoom = 1.0
	_tocado = false
	if def == null:
		return
	corpo = CorpoPokemon.criar(def)
	_pivo.add_child(corpo)
	corpo.tocar("idle")
	_enquadrar()


## "idle" | "walk" | "feliz" | "grito" (sem a animação, o corpo faz o efeito procedural).
func animar(nome_logico: String) -> void:
	if corpo != null:
		corpo.tocar(nome_logico, true)


func aproximar(fator: float) -> void:
	zoom = clampf(zoom * fator, ZOOM_MIN, ZOOM_MAX)
	_enquadrar()


func girar(radianos: float) -> void:
	_tocado = true
	_pivo.rotation.y += radianos


func _enquadrar() -> void:
	var altura := corpo.altura() if corpo != null else 1.0
	var dados := ModelosPokemon.dados(corpo.slug) if corpo != null else {}
	var largura := (
		float(dados.get("largura_m", altura)) if dados.get("largura_m") != null else altura
	)
	## Sem a profundidade no índice: a largura vale 1,5x para o corpo girado não sair do quadro.
	var tamanho := maxf(maxf(altura, largura * 1.5), 0.2)
	var distancia := tamanho * 1.5 / (2.0 * tan(deg_to_rad(FOV) / 2.0)) / zoom
	var alvo := Vector3(0.0, altura * 0.5, 0.0)
	var posicao := alvo + Vector3(0.0, tamanho * 0.25, -distancia)
	_camera.transform = Transform3D(Basis.looking_at(alvo - posicao, Vector3.UP), posicao)


func _process(delta: float) -> void:
	if not _tocado and is_visible_in_tree():
		_pivo.rotation.y += GIRO_SOZINHO * delta


func _gui_input(event: InputEvent) -> void:
	if (
		event is InputEventMouseMotion
		and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT
	):
		girar((event as InputEventMouseMotion).relative.x * GIRO_POR_PIXEL)
		accept_event()
	elif event is InputEventScreenDrag:
		girar((event as InputEventScreenDrag).relative.x * GIRO_POR_PIXEL)
		accept_event()
	elif event is InputEventMagnifyGesture:
		aproximar((event as InputEventMagnifyGesture).factor)
		accept_event()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		var botao := (event as InputEventMouseButton).button_index
		if botao == MOUSE_BUTTON_WHEEL_UP:
			aproximar(1.1)
			accept_event()
		elif botao == MOUSE_BUTTON_WHEEL_DOWN:
			aproximar(1.0 / 1.1)
			accept_event()
