# gdlint: disable=max-public-methods
class_name Arena3D
extends Node3D
## Cena 3D do terço superior da tela de batalha (Ciclo 9, Frente 9B): chão
## circular, céu, duas criaturas frente a frente montadas por código a partir
## de CreatureDef e câmera lateral. As animações usam Tween sem await; sem
## renderização (headless/testes) os efeitos finais são aplicados na hora.

enum Lado { JOGADOR, OPONENTE }

const POS_JOGADOR: Vector3 = Vector3(-1.4, 0.0, 0.0)
const POS_OPONENTE: Vector3 = Vector3(1.4, 0.0, 0.0)
const DISTANCIA_INVESTIDA: float = 0.6
const DURACAO_IDA_S: float = 0.15
const DURACAO_VOLTA_S: float = 0.3
const COR_DANO: Color = Color(1.0, 0.15, 0.15)
## Entrada do corpo do jogador vindo do companheiro (B-006).
const DURACAO_ENTRADA_S: float = 0.45
const DISTANCIA_MAX_ENTRADA: float = 25.0
## Maior altura de um corpo na arena (antes da escala do palco).
const ALTURA_MAX_M: float = 1.8
## Altura (local) do ponto do corpo que a câmera precisa enxergar: a de um
## Pokémon pequeno; os altos aparecem mesmo com a parte de baixo coberta.
const ALTURA_OLHO_M: float = 0.25
## ADR-055: no palco (o campo da arena monumental) a cena fica maior, para as
## criaturas terem o tamanho do campo, e a câmera de lado sobe um pouco.
const ESCALA_PALCO: float = 2.5
const CAMERA_PALCO: Vector3 = Vector3(0.0, 1.9, 4.8)
const ALVO_PALCO: Vector3 = Vector3(0.0, 0.5, 0.0)
## Batalha no local: câmeras tentadas em ordem (frente, trás, mais alto). H-004:
## depois das seis de lado, as mesmas alturas giradas 30 e 55 graus em volta do
## palco (vila densa: tronco ou copa no caminho escondia o Pokémon) e, por fim,
## duas de cima. Nenhuma passa do eixo dos dois corpos (não se sobrepõem).
const CAMERAS_BASE: Array[Vector3] = [
	CAMERA_PALCO,
	Vector3(0.0, 1.9, -4.8),
	Vector3(0.0, 3.6, 4.2),
	Vector3(0.0, 3.6, -4.2),
	Vector3(0.0, 5.5, 3.0),
	Vector3(0.0, 5.5, -3.0),
]
const GIROS_CAMERA_GRAUS: Array[float] = [30.0, -30.0, 55.0, -55.0]
const CAMERAS_DE_CIMA: Array[Vector3] = [Vector3(0.0, 8.0, 1.2), Vector3(0.0, 8.0, -1.2)]
static var _cameras_candidatas: Array[Vector3] = _montar_cameras()

## Falso em headless; testes podem ligar para exercitar os Tweens.
var animacoes_ligadas: bool = DisplayServer.get_name() != "headless"
var no_palco: bool = false
## Animação própria de cada golpe (BATALHA-UI): pool de peças + roteiro.
var efeitos: EfeitosGolpe
## Batalha de líder (estilo raid): efeitos maiores e câmera mais viva.
var intensidade: float = 1.0

var _corpos: Array[Node3D] = [null, null]
var _tweens: Array[Tween] = []
var _bola: Node3D
var _livre_em_s: float = 0.0
var _camera_fora_do_palco: Transform3D
var _decoracao: Node3D
var _tween_camera: Tween
var _v_offset_base: float = 0.0
## Altura local do chão sob cada lado (batalha no local: o terreno não é plano).
var _altura_chao: Array[float] = [0.0, 0.0]


func _ready() -> void:
	_montar_cenario()
	efeitos = EfeitosGolpe.new()
	efeitos.name = "Efeitos"
	efeitos.tremer_camera = tremer_camera
	add_child(efeitos)


static func _montar_cameras() -> Array[Vector3]:
	var lista: Array[Vector3] = CAMERAS_BASE.duplicate()
	for graus: float in GIROS_CAMERA_GRAUS:
		for base: Vector3 in CAMERAS_BASE:
			lista.append(base.rotated(Vector3.UP, deg_to_rad(graus)))
	lista.append_array(CAMERAS_DE_CIMA)
	return lista


func _montar_cenario() -> void:
	var chao := MeshInstance3D.new()
	chao.name = "Chao"
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = 3.2
	cilindro.bottom_radius = 3.2
	cilindro.height = 0.2
	chao.mesh = cilindro
	chao.material_override = CorpoCubelin.criar_material(Color(0.36, 0.6, 0.3), false)
	chao.position = Vector3(0.0, -0.1, 0.0)
	add_child(chao)

	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color(0.53, 0.78, 0.95)  ## mesmo azul do céu do jogo
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.8, 0.85, 0.9)
	var mundo_amb := WorldEnvironment.new()
	mundo_amb.name = "Ceu"
	mundo_amb.environment = ambiente
	add_child(mundo_amb)

	var sol := DirectionalLight3D.new()
	sol.name = "Sol"
	sol.rotation_degrees = Vector3(-50.0, -30.0, 0.0)
	add_child(sol)

	var camera := Camera3D.new()
	camera.name = "Camera"
	camera.position = Vector3(0.0, 1.1, 4.6)
	add_child(camera)
	camera.look_at(Vector3(0.0, 0.5, 0.0))


## Leva a cena para a base dada (o centro do campo, com +x apontando do
## desafiante para o líder e a escala do palco), sem o chão e o sol próprios: o
## campo e a luz passam a ser os da arena de verdade (a SubViewport usa o
## mesmo mundo 3D do jogo).
func entrar_no_palco(base: Transform3D) -> void:
	var camera := $Camera as Camera3D
	if not no_palco:
		_camera_fora_do_palco = camera.transform
	transform = base
	($Chao as Node3D).visible = false
	($Sol as Node3D).visible = false
	camera.transform = Transform3D(Basis.looking_at(ALVO_PALCO - CAMERA_PALCO), CAMERA_PALCO)
	no_palco = true
	assentar_no_chao()


## Batalha no local: cada lado pousa no topo do bloco que está embaixo dele
## (antes o Pokémon ficava na altura do selvagem e afundava num morro).
func assentar_no_chao() -> void:
	_altura_chao = [0.0, 0.0]
	if not no_palco or not is_inside_tree():
		return
	for lado: int in [Lado.JOGADOR, Lado.OPONENTE]:
		var base := POS_JOGADOR if lado == Lado.JOGADOR else POS_OPONENTE
		var chao := _topo_do_chao(to_global(base))
		if is_nan(chao):
			continue
		var escala := maxf(global_transform.basis.get_scale().y, 0.001)
		_altura_chao[lado] = clampf((chao - to_global(base).y) / escala, -3.0, 3.0)
		if _corpos[lado] != null:
			_corpos[lado].position = _posicao_base(lado)


## Y do chão sob o ponto (NAN = nada). Procura primeiro de 2,5 m acima (um
## telhado ou copa mais alto não conta); se esse começo já está dentro do
## terreno (morro), procura de 6 m acima.
func _topo_do_chao(ponto: Vector3) -> float:
	var perto := _primeiro_solido(ponto + Vector3(0.0, 2.5, 0.0), ponto - Vector3(0.0, 6.0, 0.0))
	if not is_nan(perto):
		return perto
	return _primeiro_solido(ponto + Vector3(0.0, 6.0, 0.0), ponto - Vector3(0.0, 6.0, 0.0))


## Y do primeiro bloco no segmento; NAN se não há ou se `de` já está dentro de um.
func _primeiro_solido(de: Vector3, ate: Vector3) -> float:
	var espaco := get_world_3d().direct_space_state
	var consulta := PhysicsRayQueryParameters3D.create(de, ate)
	consulta.hit_from_inside = true
	for _tentativa in range(6):
		var batida := espaco.intersect_ray(consulta)
		if batida.is_empty():
			return NAN
		if batida["collider"] is StaticBody3D:
			if (batida["normal"] as Vector3).is_zero_approx():
				return NAN  ## começou dentro do bloco
			return float((batida["position"] as Vector3).y)
		var excluir := consulta.exclude
		excluir.append(batida["rid"])
		consulta.exclude = excluir
	return NAN


## Batalha no local (ADR-060): fora da arena a câmera de lado pode cair atrás de
## uma casa, árvore ou morro. Tenta frente/trás e depois mais alto (vista de
## cima por sobre muros); sem lado livre, fica no de mais espaço e para antes
## do primeiro bloco no caminho.
func desobstruir_camera() -> void:
	if not no_palco or not is_inside_tree():
		return
	var escolha := _melhor_camera()
	var melhor: Vector3 = escolha[0]
	var fracao: float = escolha[1]
	if fracao < 1.0:
		melhor = ALVO_PALCO + (melhor - ALVO_PALCO) * maxf(fracao - 0.08, 0.2)
	($Camera as Camera3D).transform = Transform3D(Basis.looking_at(ALVO_PALCO - melhor), melhor)


## [posição local, fração livre] da primeira câmera candidata livre (ou da melhor).
func _melhor_camera() -> Array:
	var melhor := CAMERA_PALCO
	var fracao_melhor := -1.0
	for local: Vector3 in _cameras_candidatas:
		var fracao := _fracao_camera(local)
		if fracao >= 0.999:
			return [local, 1.0]
		if fracao > fracao_melhor + 0.01:
			fracao_melhor = fracao
			melhor = local
	return [melhor, fracao_melhor]


## H-004: fração livre da câmera `local`: o pior entre a linha até o centro do
## palco e as linhas até o corpo baixo de cada lado (Igglybuff, com 0,39 m, sumia
## atrás de folhas e paredes que não cortavam a linha do centro).
func _fracao_camera(local: Vector3) -> float:
	var camera := to_global(local)
	var fracao := _fracao_livre(to_global(ALVO_PALCO), camera)
	for lado: int in [Lado.JOGADOR, Lado.OPONENTE]:
		var corpo := _posicao_base(lado) + Vector3(0.0, ALTURA_OLHO_M, 0.0)
		fracao = minf(fracao, _fracao_livre(to_global(corpo), camera))
	return fracao


## 0..1: quanto o palco está livre (linha entre os dois lados e melhor câmera).
## O BattleScreen gira o palco em volta do selvagem até achar 1.
func espaco_livre() -> float:
	if not no_palco or not is_inside_tree():
		return 1.0
	var acima := Vector3(0.0, 0.6, 0.0)
	var entre := _fracao_livre(to_global(POS_JOGADOR + acima), to_global(POS_OPONENTE + acima))
	return minf(entre, float(_melhor_camera()[1]))


## Fração do segmento até o primeiro corpo estático (blocos); 1 = livre.
func _fracao_livre(de: Vector3, ate: Vector3) -> float:
	var espaco := get_world_3d().direct_space_state
	var consulta := PhysicsRayQueryParameters3D.create(de, ate)
	consulta.hit_from_inside = true  ## começar dentro de um bloco = 0 livre
	for _tentativa in range(6):
		var batida := espaco.intersect_ray(consulta)
		if batida.is_empty():
			return 1.0
		if batida["collider"] is StaticBody3D:
			return de.distance_to(batida["position"]) / maxf(de.distance_to(ate), 0.001)
		var excluir := consulta.exclude
		excluir.append(batida["rid"])
		consulta.exclude = excluir
	return 1.0


func sair_do_palco() -> void:
	if not no_palco:
		return
	transform = Transform3D.IDENTITY
	($Chao as Node3D).visible = true
	($Sol as Node3D).visible = true
	($Camera as Camera3D).transform = _camera_fora_do_palco
	no_palco = false
	_altura_chao = [0.0, 0.0]


func montar(def_jogador: CreatureDef, def_oponente: CreatureDef) -> void:
	trocar_corpo(Lado.JOGADOR, def_jogador)
	trocar_corpo(Lado.OPONENTE, def_oponente)


func trocar_corpo(lado: int, def: CreatureDef) -> void:
	_cancelar_animacoes()
	if _corpos[lado] != null:
		_corpos[lado].queue_free()
	## Modelo 3D do Cobblemon (W3), com a caixa de reserva; gigantes (Wailord, Onix…)
	## encolhem para caber no enquadramento da arena.
	var corpo: CorpoPokemon = CorpoCubelin.montar_pokemon(def)
	var altura: float = corpo.altura()
	corpo.scale = Vector3.ONE * (ALTURA_MAX_M / altura if altura > ALTURA_MAX_M else 1.0)
	corpo.position = _posicao_base(lado)
	## A frente do corpo é -Z: jogador olha para +X, oponente para -X.
	corpo.rotation.y = -PI / 2.0 if lado == Lado.JOGADOR else PI / 2.0
	## Repouso que as animações de golpe restauram (gigantes ficam encolhidos).
	corpo.set_meta("giro_base", corpo.rotation.y)
	corpo.set_meta("escala_base", corpo.scale.x)
	corpo.set_meta("altura", minf(altura, ALTURA_MAX_M))
	add_child(corpo)
	_corpos[lado] = corpo
	corpo.tocar("battle_idle")


func corpo_do_lado(lado: int) -> Node3D:
	return _corpos[lado]


## Entrada (Consolidação 2, B-006): o corpo nasce em `origem` (posição global
## do companheiro no mundo) e vai até o posto. Longe demais ou sem animação
## (headless), fica direto no posto. Devolve true se a entrada foi animada.
func entrar_de(lado: int, origem: Vector3) -> bool:
	var corpo := _corpos[lado]
	if corpo == null or not is_inside_tree() or not animacoes_ligadas:
		return false
	var posto := _posicao_base(lado)
	if origem.distance_to(to_global(posto)) > DISTANCIA_MAX_ENTRADA:
		return false
	corpo.position = to_local(origem)
	var tween := _novo_tween(DURACAO_ENTRADA_S)
	tween.tween_property(corpo, "position", posto, DURACAO_ENTRADA_S).set_trans(Tween.TRANS_QUAD)
	return true


## Avanço de 0,6 e volta em 0,3 s.
func investida(lado: int) -> void:
	var corpo := _corpos[lado]
	if corpo == null or not animacoes_ligadas:
		return
	if corpo.has_method("tocar"):
		corpo.call("tocar", "ataque_fisico")
	var base := _posicao_base(lado)
	var sentido: float = 1.0 if lado == Lado.JOGADOR else -1.0
	var tween := _novo_tween(DURACAO_IDA_S + DURACAO_VOLTA_S)
	tween.tween_property(corpo, "position:x", base.x + sentido * DISTANCIA_INVESTIDA, DURACAO_IDA_S)
	tween.tween_property(corpo, "position:x", base.x, DURACAO_VOLTA_S)


## Pisca vermelho ao levar dano.
func piscar_dano(lado: int) -> void:
	var corpo := _corpos[lado]
	if corpo == null or not animacoes_ligadas:
		return
	if corpo.has_method("piscar_dano"):
		corpo.call("piscar_dano")
		return
	var caixa := corpo.get_node_or_null("Caixa") as MeshInstance3D
	if caixa == null:
		return
	var material := caixa.material_override as StandardMaterial3D
	var cor_original: Color = material.albedo_color
	var tween := _novo_tween(0.3)
	tween.tween_property(material, "albedo_color", COR_DANO, 0.1)
	tween.tween_property(material, "albedo_color", cor_original, 0.1)
	tween.tween_property(material, "albedo_color", COR_DANO, 0.05)
	tween.tween_property(material, "albedo_color", cor_original, 0.05)


## Cubo de captura: a esfera encolhe o alvo, balança 2 vezes e só então mostra
## o resultado (escapou = o alvo volta ao tamanho normal).
func animar_captura(sucesso: bool, bola_id: String = "poke_bola") -> void:
	var alvo := _corpos[Lado.OPONENTE]
	if alvo == null:
		return
	if not animacoes_ligadas:
		alvo.visible = not sucesso
		return
	_remover_bola()
	## Bola voxel com as cores e o padrão da bola usada (ADR-060).
	_bola = PokebolaVoxel.criar(bola_id)
	_bola.position = _posicao_base(Lado.OPONENTE) + Vector3(0.0, 1.8, 0.0)
	add_child(_bola)
	var bola := _bola
	var tween := _novo_tween(0.35 + 2 * 0.4)
	tween.set_parallel(true)
	tween.tween_property(bola, "position:y", 0.25, 0.35)
	tween.tween_property(alvo, "scale", alvo.scale * 0.05, 0.35)
	tween.set_parallel(false)
	for i in range(2):
		tween.tween_property(bola, "rotation:z", 0.45, 0.1)
		tween.tween_property(bola, "rotation:z", -0.45, 0.2)
		tween.tween_property(bola, "rotation:z", 0.0, 0.1)
	tween.tween_callback(_resolver_captura.bind(sucesso))


## Evolução: flash branco e troca de forma no meio dele.
func evoluir_jogador(def: CreatureDef) -> void:
	if not animacoes_ligadas:
		trocar_corpo(Lado.JOGADOR, def)
		return
	var flash := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.9
	esfera.height = 1.8
	flash.mesh = esfera
	var material := CorpoCubelin.criar_material(Color(1, 1, 1, 0), true)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flash.material_override = material
	flash.position = _posicao_base(Lado.JOGADOR) + Vector3(0.0, 0.5, 0.0)
	add_child(flash)
	## trocar_corpo cancela os Tweens da fila, então o flash usa um próprio.
	var tween := create_tween()
	tween.tween_property(material, "albedo_color:a", 1.0, 0.25)
	tween.tween_callback(trocar_corpo.bind(Lado.JOGADOR, def))
	tween.tween_property(material, "albedo_color:a", 0.0, 0.35)
	tween.tween_callback(flash.queue_free)


func _resolver_captura(sucesso: bool) -> void:
	var alvo := _corpos[Lado.OPONENTE]
	if sucesso:
		if alvo != null:
			alvo.visible = false
	else:
		if alvo != null:
			alvo.scale = alvo.scale * 20.0
		_remover_bola()


func _posicao_base(lado: int) -> Vector3:
	var base := POS_JOGADOR if lado == Lado.JOGADOR else POS_OPONENTE
	return base + Vector3(0.0, _altura_chao[lado], 0.0)


## Enfileira: uma animação nova só começa depois que a anterior terminou
## (o golpe do jogador e a resposta do selvagem saem no mesmo quadro).
func _novo_tween(duracao_s: float) -> Tween:
	var atraso := _reservar(duracao_s)
	var tween := create_tween()
	if atraso > 0.0:
		tween.tween_interval(atraso)
	_tweens.append(tween)
	return tween


## Reserva duracao_s na fila e devolve quanto esperar antes de começar.
func _reservar(duracao_s: float) -> float:
	var agora: float = Time.get_ticks_msec() / 1000.0
	var atraso: float = maxf(0.0, _livre_em_s - agora)
	_livre_em_s = agora + atraso + duracao_s
	return atraso


## Segundos até a fila de animações esvaziar (a HUD espera o golpe acertar).
func tempo_ate_livre() -> float:
	return maxf(0.0, _livre_em_s - Time.get_ticks_msec() / 1000.0)


func _cancelar_animacoes() -> void:
	for tween in _tweens:
		if tween.is_valid():
			tween.kill()
	_tweens.clear()
	_livre_em_s = 0.0
	_remover_bola()
	if efeitos != null:
		efeitos.cancelar()
	for lado: int in [Lado.JOGADOR, Lado.OPONENTE]:
		var corpo := _corpos[lado]
		if corpo != null and is_instance_valid(corpo):
			corpo.position = _posicao_base(lado)
			corpo.rotation = Vector3(0.0, corpo.get_meta("giro_base", corpo.rotation.y), 0.0)
			corpo.scale = Vector3.ONE * float(corpo.get_meta("escala_base", 1.0))
			corpo.visible = true


func _remover_bola() -> void:
	if _bola != null and is_instance_valid(_bola):
		_bola.queue_free()
	_bola = null


## Vitória (ADR-060): dois pulinhos com giro.
func comemorar(lado: int) -> void:
	var corpo := _corpos[lado]
	if corpo == null or not animacoes_ligadas:
		return
	var y0 := _posicao_base(lado).y
	var tween := _novo_tween(1.0)
	for i in range(2):
		tween.tween_property(corpo, "position:y", y0 + 0.45, 0.18).set_trans(Tween.TRANS_QUAD)
		tween.tween_property(corpo, "position:y", y0, 0.18).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(corpo, "rotation:y", corpo.rotation.y + TAU, 0.4)
	if corpo.has_method("tocar"):
		corpo.call("tocar", "feliz")


## Desmaio: tomba de lado e afunda um pouco.
func desmaiar(lado: int) -> void:
	var corpo := _corpos[lado]
	if corpo == null or not animacoes_ligadas:
		return
	var tween := _novo_tween(0.6)
	tween.set_parallel(true)
	if corpo.has_method("tocar"):
		corpo.call("tocar", "desmaio")  ## animação própria ou o tombo do CorpoPokemon
	else:
		tween.tween_property(corpo, "rotation:z", PI / 2.0, 0.5)
	tween.tween_property(corpo, "position:y", _posicao_base(lado).y - 0.15, 0.5)


## Escudo de proteção: bolha azul (dano zero) ou rachada laranja (meio dano).
func escudo(lado: int, fator: float) -> void:
	var corpo := _corpos[lado]
	if corpo == null or not animacoes_ligadas:
		return
	var bolha := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 1.0
	esfera.height = 2.0
	bolha.mesh = esfera
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.3, 0.7, 1.0, 0.35) if fator == 0.0 else Color(1.0, 0.6, 0.2, 0.3)
	bolha.material_override = mat
	bolha.position = _posicao_base(lado) + Vector3(0.0, 0.7, 0.0)
	bolha.scale = Vector3.ONE * 0.1
	add_child(bolha)
	var tween := _novo_tween(1.4)
	tween.tween_property(bolha, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK)
	tween.tween_interval(0.9)
	tween.tween_property(bolha, "scale", Vector3.ONE * 0.01, 0.2)
	tween.tween_callback(bolha.queue_free)


## --- Golpes (BATALHA-UI) ---


## Animação própria do golpe (CatalogoGolpesVisuais): movimento do corpo do
## atacante, efeito até o alvo, impacto, reação e som, na fila das outras.
## Devolve a família tocada ("" sem animação: headless ou corpo faltando).
func animar_golpe(lado: int, golpe_id: String, acertou: bool = true) -> String:
	var visual := CatalogoGolpesVisuais.visual(golpe_id)
	var atacante := _corpos[lado]
	var alvo := _corpos[1 - lado]
	if not animacoes_ligadas or atacante == null or alvo == null or efeitos == null:
		return ""
	efeitos.intensidade = intensidade
	var cena := {
		"base_a": _posicao_base(lado),
		"base_b": _posicao_base(1 - lado),
		"sentido": 1.0 if lado == Lado.JOGADOR else -1.0,
		"alt_a": float(atacante.get_meta("altura", 0.8)),
		"alt_b": float(alvo.get_meta("altura", 0.8)),
		"lado_b": 1 - lado,
	}
	var duracao := float(visual.get("duracao_s", 1.0))
	efeitos.tocar(visual, atacante, alvo, cena, _reservar(duracao), acertou)
	return String(visual["familia_id"])


## Tela cheia (BATALHA-UI): em pé (mais alta que larga) a câmera mantém a
## largura, senão as criaturas nas pontas saem do quadro.
func ajustar_enquadramento(tela: Vector2) -> void:
	var camera := get_node_or_null("Camera") as Camera3D
	if camera != null:
		camera.keep_aspect = (Camera3D.KEEP_WIDTH if tela.y > tela.x else Camera3D.KEEP_HEIGHT)


## A HUD cobre o alto e o baixo da tela: as criaturas ficam na faixa livre
## (topo..fundo, em px). A câmera desce/sobe (v_offset) para centrar a cena na
## faixa e abre o campo de visão quando a faixa é baixa (celular deitado).
func enquadrar_faixa(tela: Vector2, topo: float, fundo: float) -> void:
	var camera := get_node_or_null("Camera") as Camera3D
	if camera == null or tela.y <= 0.0 or fundo <= topo:
		return
	var faixa := fundo - topo
	var alvo := ALVO_PALCO if no_palco else Vector3(0.0, 0.5, 0.0)
	var distancia := camera.position.distance_to(alvo)
	var altura_cena_m := ALTURA_MAX_M * 1.4  ## criatura + folga
	var proporcao := tela.x / tela.y if camera.keep_aspect == Camera3D.KEEP_WIDTH else 1.0
	var visivel_m := maxf(altura_cena_m * tela.y / faixa, 2.0 * distancia * tan(deg_to_rad(37.5)))
	var fov := rad_to_deg(2.0 * atan(visivel_m * proporcao / (2.0 * distancia)))
	camera.fov = clampf(fov, 60.0, 100.0)
	visivel_m = 2.0 * distancia * tan(deg_to_rad(camera.fov / 2.0)) / proporcao
	_v_offset_base = ((topo + fundo) / 2.0 - tela.y / 2.0) / tela.y * visivel_m
	camera.v_offset = _v_offset_base


## Tremor rápido da câmera da arena (sem mexer no enquadramento).
func tremer_camera(forca: float) -> void:
	var camera := get_node_or_null("Camera") as Camera3D
	if camera == null or not animacoes_ligadas:
		return
	if _tween_camera != null and _tween_camera.is_valid():
		_tween_camera.kill()
	_tween_camera = create_tween()
	for i in range(4):
		var lado := forca if i % 2 == 0 else -forca
		_tween_camera.tween_property(camera, "h_offset", lado, 0.04)
		_tween_camera.parallel().tween_property(
			camera, "v_offset", _v_offset_base - lado * 0.6, 0.04
		)
	_tween_camera.tween_property(camera, "h_offset", 0.0, 0.05)
	_tween_camera.parallel().tween_property(camera, "v_offset", _v_offset_base, 0.05)


## Entrada do líder (estilo raid): a câmera começa colada no Pokémon do líder e
## abre até o enquadramento da batalha. Devolve a duração.
func entrada_do_lider(duracao_s: float = 2.2) -> float:
	var camera := get_node_or_null("Camera") as Camera3D
	if camera == null or not animacoes_ligadas:
		return 0.0
	var final := camera.transform
	var foco := _posicao_base(Lado.OPONENTE) + Vector3(0.0, 0.7, 0.0)
	var perto := foco + Vector3(-1.6, 0.35, 1.1)
	camera.transform = Transform3D(Basis.looking_at(foco - perto), perto)
	var tween := _novo_tween(duracao_s)
	tween.tween_interval(duracao_s * 0.35)
	(
		tween
		. tween_property(camera, "transform", final, duracao_s * 0.65)
		. set_trans(Tween.TRANS_CUBIC)
		. set_ease(Tween.EASE_IN_OUT)
	)
	var corpo := _corpos[Lado.OPONENTE]
	if corpo != null and corpo.has_method("tocar"):
		corpo.call("tocar", "feliz")
	return duracao_s


## Fora do palco de verdade, a arena própria ganha a cara do ginásio: chão na
## cor do tipo, anel claro e quatro colunas (o palco de verdade já tem a dele).
func decorar_ginasio(tipo: String) -> void:
	limpar_decoracao()
	if no_palco or tipo == "":
		return
	var cor := TabelaTipos.cor(tipo)
	var chao := get_node_or_null("Chao") as MeshInstance3D
	if chao != null:
		chao.material_override = CorpoCubelin.criar_material(cor.darkened(0.35), false)
	_decoracao = Node3D.new()
	_decoracao.name = "DecoracaoGinasio"
	var anel := MeshInstance3D.new()
	var toro := TorusMesh.new()
	toro.inner_radius = 2.4
	toro.outer_radius = 2.6
	anel.mesh = toro
	anel.material_override = CorpoCubelin.criar_material(cor.lightened(0.4), false)
	anel.position = Vector3(0.0, 0.01, 0.0)
	anel.scale = Vector3(1.0, 0.1, 1.0)
	_decoracao.add_child(anel)
	for i in range(4):
		var coluna := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = Vector3(0.35, 2.4, 0.35)
		coluna.mesh = caixa
		coluna.material_override = CorpoCubelin.criar_material(cor, false)
		var ang := PI / 4.0 + i * PI / 2.0
		coluna.position = Vector3(cos(ang) * 3.0, 1.2, sin(ang) * 2.2 - 1.2)
		_decoracao.add_child(coluna)
	add_child(_decoracao)


func limpar_decoracao() -> void:
	if _decoracao != null and is_instance_valid(_decoracao):
		_decoracao.queue_free()
	_decoracao = null
	var chao := get_node_or_null("Chao") as MeshInstance3D
	if chao != null:
		chao.material_override = CorpoCubelin.criar_material(Color(0.36, 0.6, 0.3), false)
