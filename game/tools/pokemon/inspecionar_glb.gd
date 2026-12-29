extends SceneTree
## Inspeção dos GLB de Pokémon convertidos (spike W3): para cada GLB lista
## animações (duração, loop, trilhas), ossos, AABB/altura, frente (osso "head"
## em −Z?) e se as animações-chave mexem o esqueleto;
## salva uma captura 3/4 (pose ground_idle, cubo de 1 m de referência) e um JSON com tudo.
## Uso (precisa de janela para renderizar):
##   godot --path game --rendering-driver opengl3 --resolution 900x900 \
##     -s res://tools/pokemon/inspecionar_glb.gd \
##     -- <pasta_saida_absoluta> res://assets/models/pokemon/0001_bulbasaur/bulbasaur.glb,...

const CHAVE: Array = ["ground_idle", "ground_walk", "battle_idle", "faint", "physical", "special"]
const QUADROS_ESPERA: int = 10

var _quadro: int = 0
var _fila: PackedStringArray = []
var _indice: int = -1
var _espera: int = 0
var _saida: String = ""
var _palco: Node3D
var _atual: Node3D
var _camera: Camera3D
var _relatorio: Dictionary = {}
var _cubo: MeshInstance3D
var _caixa_pose: AABB


func _process(_delta: float) -> bool:
	_quadro += 1
	if _quadro == 1:
		_iniciar()
		return false
	if _espera > 0:
		_espera -= 1
		if _espera == 0:
			var nome := (
				_fila[_indice / 2].get_file().get_basename()
				+ ("" if _indice % 2 == 0 else "_frente")
			)
			root.get_texture().get_image().save_png(_saida.path_join(nome + ".png"))
			print("CAPTURA ", nome)
		return false
	_indice += 1
	if _indice >= _fila.size() * 2:
		var f := FileAccess.open(_saida.path_join("inspecao.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify(_relatorio, "\t"))
		f.close()
		quit()
		return true
	if _indice % 2 == 0:
		_preparar(_fila[_indice / 2])
	else:
		_vista_frente()
	_espera = QUADROS_ESPERA
	return false


func _iniciar() -> void:
	var args := OS.get_cmdline_user_args()
	_saida = args[0]
	DirAccess.make_dir_recursive_absolute(_saida)
	_fila = args[1].split(",")
	_palco = Node3D.new()
	root.add_child(_palco)
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color(0.62, 0.74, 0.86)
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.8, 0.8, 0.85)
	ambiente.ambient_light_energy = 0.7
	var we := WorldEnvironment.new()
	we.environment = ambiente
	_palco.add_child(we)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-50, -30, 0)
	sol.light_energy = 1.1
	_palco.add_child(sol)
	_camera = Camera3D.new()
	_camera.fov = 35.0
	_palco.add_child(_camera)
	_camera.current = true


func _preparar(caminho: String) -> void:
	if _atual:
		_atual.queue_free()
	_atual = Node3D.new()
	_palco.add_child(_atual)
	var cena := load(caminho) as PackedScene
	var nome := caminho.get_file().get_basename()
	var info: Dictionary = {"caminho": caminho}
	if cena == null:
		info["erro"] = "falhou ao carregar"
		_relatorio[nome] = info
		return
	var modelo := cena.instantiate() as Node3D
	_atual.add_child(modelo)
	var esqueleto := modelo.find_children("*", "Skeleton3D", true, false).pop_front() as Skeleton3D
	var animador := (
		modelo.find_children("*", "AnimationPlayer", true, false).pop_front() as AnimationPlayer
	)
	var malhas := modelo.find_children("*", "MeshInstance3D", true, false)
	var caixa := AABB()
	var primeira := true
	var filtros: Array = []
	for m: MeshInstance3D in malhas:
		var a := m.global_transform * m.get_aabb()
		caixa = a if primeira else caixa.merge(a)
		primeira = false
		for s in m.mesh.get_surface_count():
			var mat := m.get_active_material(s)
			if mat is BaseMaterial3D:
				var tex := (mat as BaseMaterial3D).albedo_texture
				filtros.append(
					{
						"filtro": (mat as BaseMaterial3D).texture_filter,
						"textura": str(tex.get_size()) if tex else "nenhuma",
						"transparencia": (mat as BaseMaterial3D).transparency
					}
				)
	info["aabb"] = {"pos": _v(caixa.position), "tamanho": _v(caixa.size)}
	info["altura_m"] = snappedf(caixa.size.y, 0.001)
	info["materiais"] = filtros
	info["ossos"] = esqueleto.get_bone_count() if esqueleto else 0
	if esqueleto:
		var cabeca := esqueleto.find_bone("head")
		if cabeca >= 0:
			var p := esqueleto.get_bone_global_rest(cabeca).origin
			info["cabeca_rest"] = _v(p)
			info["frente"] = "-Z" if p.z < caixa.get_center().z else "+Z"
	var anims: Array = []
	if animador:
		for n in animador.get_animation_list():
			var an := animador.get_animation(n)
			anims.append(
				{
					"nome": String(n),
					"duracao": snappedf(an.length, 0.001),
					"loop": an.loop_mode,
					"trilhas": an.get_track_count()
				}
			)
		var mexe: Dictionary = {}
		for n: String in CHAVE:
			if animador.has_animation(n):
				mexe[n] = _movimento(animador, esqueleto, n)
		info["animacoes_chave"] = mexe
	info["animacoes"] = anims
	_relatorio[nome] = info
	if animador and animador.has_animation("ground_idle"):
		animador.play("ground_idle")
		animador.seek(0.0, true)
		animador.pause()
	## Caixa dos ossos na pose atual (a AABB da malha é a do bind pose, que pode estar esticada).
	_caixa_pose = caixa
	if esqueleto:
		var pts := AABB(
			esqueleto.global_transform * esqueleto.get_bone_global_pose(0).origin, Vector3.ZERO
		)
		for i in esqueleto.get_bone_count():
			pts = pts.expand(esqueleto.global_transform * esqueleto.get_bone_global_pose(i).origin)
		info["ossos_pose_idle"] = {"min": _v(pts.position), "max": _v(pts.end)}
		_caixa_pose = pts.grow(0.15)
		_caixa_pose = _caixa_pose.merge(
			AABB(
				Vector3(pts.position.x, 0.0, pts.position.z), Vector3(pts.size.x, 0.01, pts.size.z)
			)
		)
	## Cubo de 1 m de referência ao lado (+X do modelo).
	var cubo := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE
	cubo.mesh = bm
	var mc := StandardMaterial3D.new()
	mc.albedo_color = Color(0.45, 0.45, 0.45)
	cubo.material_override = mc
	cubo.position = Vector3(caixa.end.x + 0.8, 0.5, caixa.get_center().z)
	_atual.add_child(cubo)
	_cubo = cubo
	var chao := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	chao.mesh = pm
	var mchao := StandardMaterial3D.new()
	mchao.albedo_color = Color(0.42, 0.62, 0.36)
	chao.material_override = mchao
	_atual.add_child(chao)
	## Câmera 3/4 pela frente (−Z), enquadrando modelo + cubo.
	cubo.position = Vector3(_caixa_pose.end.x + 0.8, 0.5, _caixa_pose.get_center().z)
	var total := _caixa_pose.merge(AABB(cubo.position - Vector3.ONE * 0.5, Vector3.ONE))
	var centro := total.get_center()
	var raio := total.size.length() * 0.5
	var dist := raio / tan(deg_to_rad(_camera.fov * 0.5)) * 1.05
	var dir := Vector3(0.75, 0.55, -1.0).normalized()
	_camera.position = centro + dir * dist
	_camera.look_at(centro, Vector3.UP)
	_camera.far = dist * 4.0 + 100.0
	print("INSPECAO ", nome, " ", JSON.stringify(info))


## Maior deslocamento (m) de qualquer osso entre 0 e várias amostras da animação.
func _movimento(animador: AnimationPlayer, esqueleto: Skeleton3D, n: String) -> Dictionary:
	if esqueleto == null:
		return {}
	var an := animador.get_animation(n)
	animador.play(n)
	animador.seek(0.0, true)
	var base: Array = []
	for i in esqueleto.get_bone_count():
		base.append(esqueleto.get_bone_global_pose(i))
	var maior := 0.0
	var maior_ang := 0.0
	for k in range(1, 6):
		animador.seek(an.length * k / 6.0, true)
		for i in esqueleto.get_bone_count():
			var t := esqueleto.get_bone_global_pose(i)
			maior = maxf(maior, t.origin.distance_to(base[i].origin))
			var b0: Basis = base[i].basis
			if absf(t.basis.determinant()) > 1e-6 and absf(b0.determinant()) > 1e-6:
				maior_ang = maxf(
					maior_ang,
					rad_to_deg(
						t.basis.get_rotation_quaternion().angle_to(b0.get_rotation_quaternion())
					)
				)
			else:
				maior = maxf(maior, (t.basis.get_scale() - b0.get_scale()).length())
	animador.stop()
	return {
		"desloc_max_m": snappedf(maior, 0.001),
		"rot_max_graus": snappedf(maior_ang, 0.1),
		"mexe": maior > 0.002 or maior_ang > 0.5
	}


func _v(v: Vector3) -> Array:
	return [snappedf(v.x, 0.001), snappedf(v.y, 0.001), snappedf(v.z, 0.001)]


func _vista_frente() -> void:
	_cubo.visible = false
	var c := _caixa_pose.get_center()
	var raio := maxf(_caixa_pose.size.x, _caixa_pose.size.y) * 0.5 + 0.1
	var dist := raio / tan(deg_to_rad(_camera.fov * 0.5)) * 1.1
	_camera.position = c + Vector3(0.0, 0.15, -1.0).normalized() * (dist + _caixa_pose.size.z * 0.5)
	_camera.look_at(c, Vector3.UP)
