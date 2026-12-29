class_name CorpoPokemon
extends Node3D
## Corpo 3D de um Pokémon (W3, plano §4.2): instancia o .glb convertido do Cobblemon
## (ModelosPokemon), escala pelo baseScale (16 px = 1 bloco = 1 m), pivô no chão (o ponto mais
## baixo da pose de repouso fica em y = 0), frente em -Z, e toca as animações por nome lógico
## (idle, walk, run, battle_idle, ataque_fisico, ataque_especial, dano, desmaio, feliz, voo, nado).
## Sem modelo disponível (espécie sem .glb ou pacote g<N> ainda não carregado no Web), monta a
## caixa de sempre (filho "Caixa", o mesmo desenho do CorpoCubelin) e troca pelo modelo quando
## EventBus.pacote_modelos_carregado chega. LOD de animação: parado fora da tela e a ~10 Hz a mais
## de 20 m da câmera.

signal modelo_carregado

const DIST_LOD_M: float = 20.0
const INTERVALO_LOD_S: float = 0.1
const MISTURA_S: float = 0.15
const COR_DANO: Color = Color(1.0, 0.2, 0.2)
## Nomes lógicos que tocam em laço; os outros tocam uma vez e voltam ao repouso.
const LOGICAS_EM_LACO: Array[String] = [
	"idle", "walk", "run", "battle_idle", "voo", "nado", "dormir"
]
## Na falta da animação, estes caem no repouso; os demais viram efeito procedural.
const LOGICAS_DE_POSTURA: Array[String] = ["walk", "run", "battle_idle", "voo", "nado", "dormir"]

var slug: String = ""
var def: CreatureDef
var modelo: Node3D  ## instância do .glb (filho "Modelo"); null enquanto em caixa
var caixa: MeshInstance3D  ## caixa reserva (filho "Caixa"); null com modelo

var _com_caixa: bool = true
var _dados: Dictionary = {}
var _animador: AnimationPlayer
var _logica: String = ""
var _anim_atual: String = ""
var _repouso: String = "idle"
var _notificador: VisibleOnScreenNotifier3D
var _longe: bool = false
var _acumulado: float = 0.0
var _tween: Tween
var _tween_dano: Tween
var _sobreposicao: StandardMaterial3D


## Corpo pronto para add_child. slug vazio = def.especie_id. caixa_reserva = false quando
## quem chama já tem a própria caixa (Creature do mundo).
static func criar(
	nova_def: CreatureDef, novo_slug: String = "", caixa_reserva: bool = true
) -> CorpoPokemon:
	var corpo := CorpoPokemon.new()
	corpo.name = "Corpo"
	corpo.configurar(nova_def, novo_slug, caixa_reserva)
	return corpo


func configurar(nova_def: CreatureDef, novo_slug: String = "", caixa_reserva: bool = true) -> void:
	def = nova_def
	slug = novo_slug if novo_slug != "" else (nova_def.especie_id if nova_def != null else "")
	_com_caixa = caixa_reserva
	_dados = ModelosPokemon.dados(slug)
	if not _montar_modelo() and _com_caixa and caixa == null:
		_montar_caixa()


func _ready() -> void:
	if modelo == null and not _dados.is_empty():
		EventBus.pacote_modelos_carregado.connect(_ao_pacote_carregado)
		PacotesModelos.pedir(
			get_tree(), ModelosPokemon.geracao_do_pacote(String(_dados.get("pacote", "")))
		)
	set_process(modelo != null)


func tem_modelo() -> bool:
	return modelo != null


## Altura em metros na pose de repouso (já com baseScale); a caixa usa o tamanho do formato.
func altura() -> float:
	if modelo != null and _dados.get("altura_m") != null:
		return float(_dados["altura_m"])
	if caixa != null:
		return (caixa.mesh as BoxMesh).size.y
	return 0.7


## Toca a animação do nome lógico. Devolve true quando tocou uma animação do modelo e false
## quando usou o efeito procedural (ataque = avanço, dano = piscar, desmaio = tombar...).
func tocar(nome_logico: String, reiniciar: bool = false) -> bool:
	_logica = nome_logico
	var real := _animacao_real(nome_logico)
	if real == "" and LOGICAS_DE_POSTURA.has(nome_logico):
		real = _animacao_real(_repouso)
	if _animador == null or real == "":
		if not LOGICAS_DE_POSTURA.has(nome_logico) and nome_logico != "idle":
			_procedural(nome_logico)
		return false
	if real == _anim_atual and _animador.is_playing() and not reiniciar:
		return true
	if nome_logico == "idle" or nome_logico == "battle_idle":
		_repouso = nome_logico  ## para onde volta depois de um ataque/grito
	_animador.play(real, MISTURA_S)
	_anim_atual = real
	return true


## Pisca vermelho ao levar dano (modelo: camada por cima; caixa: cor do material).
func piscar_dano() -> void:
	if _tween_dano != null and _tween_dano.is_valid():
		_tween_dano.kill()
	if modelo != null:
		if _sobreposicao == null:
			_sobreposicao = StandardMaterial3D.new()
			_sobreposicao.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_sobreposicao.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			_sobreposicao.albedo_color = Color(COR_DANO, 0.0)
		for malha: Node in modelo.find_children("*", "MeshInstance3D", true, false):
			(malha as MeshInstance3D).material_overlay = _sobreposicao
		_tween_dano = create_tween()
		_tween_dano.tween_property(_sobreposicao, "albedo_color:a", 0.6, 0.1)
		_tween_dano.tween_property(_sobreposicao, "albedo_color:a", 0.0, 0.1)
		_tween_dano.tween_property(_sobreposicao, "albedo_color:a", 0.6, 0.05)
		_tween_dano.tween_property(_sobreposicao, "albedo_color:a", 0.0, 0.05)
		_tween_dano.tween_callback(_tirar_sobreposicao)
	elif caixa != null:
		var material := caixa.material_override as StandardMaterial3D
		var original: Color = def.cor if def != null else material.albedo_color
		_tween_dano = create_tween()
		_tween_dano.tween_property(material, "albedo_color", COR_DANO, 0.1)
		_tween_dano.tween_property(material, "albedo_color", original, 0.1)
		_tween_dano.tween_property(material, "albedo_color", COR_DANO, 0.05)
		_tween_dano.tween_property(material, "albedo_color", original, 0.05)


## Balanço de lado a lado (captura, ataque especial sem animação).
func balancar() -> void:
	var visual := _visual()
	if visual == null:
		return
	_novo_tween()
	_tween.tween_property(visual, "rotation:z", 0.3, 0.12)
	_tween.tween_property(visual, "rotation:z", -0.3, 0.24)
	_tween.tween_property(visual, "rotation:z", 0.0, 0.12)


## Vira a frente (-Z) para o ponto, só no plano horizontal.
func virar_para(alvo: Vector3) -> void:
	var d := alvo - global_position
	d.y = 0.0
	if d.length_squared() < 0.000001:
		return
	global_rotation.y = atan2(-d.x, -d.z)


## --- Montagem ---


func _montar_modelo() -> bool:
	if modelo != null:
		return true
	if _dados.is_empty() or not ModelosPokemon.disponivel(slug):
		return false
	var cena := load(ModelosPokemon.caminho(slug)) as PackedScene
	if cena == null:
		return false
	modelo = cena.instantiate() as Node3D
	modelo.name = "Modelo"
	var escala := float(_dados.get("base_scale", 1.0))
	modelo.scale = Vector3.ONE * escala
	modelo.position.y = -float(_dados.get("chao_y", 0.0)) * escala
	add_child(modelo)
	if caixa != null:
		remove_child(caixa)
		caixa.queue_free()
		caixa = null
	var animadores := modelo.find_children("*", "AnimationPlayer", true, false)
	_animador = animadores[0] as AnimationPlayer if not animadores.is_empty() else null
	if _animador != null:
		_marcar_lacos()
		_animador.animation_finished.connect(_ao_terminar_animacao)
	_criar_notificador()
	tocar(_logica if _logica != "" else "idle")
	if is_inside_tree():
		set_process(true)
	return true


func _montar_caixa() -> void:
	var d := def if def != null else CreatureDef.new()
	var montado := CorpoCubelin.montar(d)
	caixa = montado.get_node("Caixa") as MeshInstance3D
	montado.remove_child(caixa)
	montado.free()
	add_child(caixa)


func _marcar_lacos() -> void:
	var animacoes: Dictionary = _dados.get("animacoes", {})
	var em_laco: Array = (_dados.get("loops", []) as Array).duplicate()
	for logica: String in LOGICAS_EM_LACO:
		em_laco.append(String(animacoes.get(logica, "")))
	for nome: Variant in em_laco:
		if String(nome) != "" and _animador.has_animation(String(nome)):
			_animador.get_animation(String(nome)).loop_mode = Animation.LOOP_LINEAR


func _criar_notificador() -> void:
	var alto := maxf(
		0.3, float(_dados.get("altura_m", 1.0)) if _dados.get("altura_m") != null else 1.0
	)
	var largo := maxf(
		0.3, float(_dados.get("largura_m", 1.0)) if _dados.get("largura_m") != null else 1.0
	)
	_notificador = VisibleOnScreenNotifier3D.new()
	_notificador.name = "NaTela"
	_notificador.aabb = AABB(Vector3(-largo / 2.0, 0.0, -largo / 2.0), Vector3(largo, alto, largo))
	_notificador.screen_entered.connect(_ao_entrar_na_tela)
	_notificador.screen_exited.connect(_ao_sair_da_tela)
	add_child(_notificador)


## --- LOD de animação ---


func _process(delta: float) -> void:
	if _animador == null:
		return
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	var longe := (
		camera != null
		and camera.global_position.distance_squared_to(global_position) > DIST_LOD_M * DIST_LOD_M
	)
	if longe != _longe:
		_longe = longe
		_acumulado = 0.0
		_animador.callback_mode_process = (
			AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			if longe
			else AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
		)
	if _longe and _animador.active:
		_acumulado += delta
		if _acumulado >= INTERVALO_LOD_S:
			_animador.advance(_acumulado)
			_acumulado = 0.0


func _ao_entrar_na_tela() -> void:
	if _animador != null:
		_animador.active = true


func _ao_sair_da_tela() -> void:
	if _animador != null:
		_animador.active = false


## --- Internos ---


func _animacao_real(nome_logico: String) -> String:
	var animacoes: Dictionary = _dados.get("animacoes", {})
	var real := String(animacoes.get(nome_logico, ""))
	if real != "" and _animador != null and not _animador.has_animation(real):
		return ""
	return real


func _ao_terminar_animacao(nome: StringName) -> void:
	if String(nome) != _anim_atual or _logica == "desmaio":
		return
	if not LOGICAS_EM_LACO.has(_logica):
		tocar(_repouso)


func _ao_pacote_carregado(_geracao: int) -> void:
	if modelo != null or not ModelosPokemon.disponivel(slug):
		return
	if _montar_modelo():
		EventBus.pacote_modelos_carregado.disconnect(_ao_pacote_carregado)
		modelo_carregado.emit()


func _visual() -> Node3D:
	return modelo if modelo != null else caixa


func _novo_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()


func _tirar_sobreposicao() -> void:
	if modelo == null:
		return
	for malha: Node in modelo.find_children("*", "MeshInstance3D", true, false):
		(malha as MeshInstance3D).material_overlay = null


## Efeitos sem animação do modelo (também valem para a caixa).
func _procedural(nome_logico: String) -> void:
	var visual := _visual()
	if visual == null:
		return
	match nome_logico:
		"ataque_fisico":
			var base := visual.position
			_novo_tween()
			_tween.tween_property(visual, "position", base + Vector3(0.0, 0.0, -0.5), 0.15)
			_tween.tween_property(visual, "position", base, 0.2)
		"ataque_especial":
			balancar()
		"dano":
			piscar_dano()
		"desmaio":
			if _animador != null:
				_animador.pause()
			_novo_tween()
			_tween.tween_property(visual, "rotation:z", PI / 2.0, 0.4)
		"feliz", "grito":
			var base_y := visual.position.y
			_novo_tween()
			_tween.tween_property(visual, "position:y", base_y + 0.3, 0.15)
			_tween.tween_property(visual, "position:y", base_y, 0.15)
