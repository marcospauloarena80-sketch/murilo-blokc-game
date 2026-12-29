extends Node
## Miniaturas da Pokédex (W17, plano §10.4): renderiza a forma-base de cada número da Pokédex
## (CorpoPokemon, pose de repouso, frente em três quartos) em LADO×LADO com fundo transparente e
## junta numa folha-atlas por geração: assets/pokedex/miniaturas_g<N>.png, COLUNAS por linha,
## célula = número - primeiro número da geração (MiniaturasPokedex lê assim). Sem .glb, o corpo
## é a caixa na cor da espécie. Precisa de renderizador de verdade (no --headless sai vazio):
##   godot --path . --rendering-driver opengl3 res://tools/pokemon/gerar_miniaturas.tscn [-- 1,2]
## (lista opcional de gerações; sem ela, todas e também as formas). Roda como cena (não -s) para
## ter os autoloads. C-007: "-- formas" gera miniaturas_formas.png + miniaturas_formas.json
## (uma célula por id de IndicePokedex.ids_formas(), índice {"celulas": {slug: célula}}).
## Regeração parcial (modelo corrigido depois): "-- slugs=rowlet,raichu_alola" redesenha só as
## células desses ids nas folhas que já existem (base -> folha da geração; forma -> folha formas).

const LADO: int = 64
const RENDER: int = 256  ## renderiza grande, recorta o que tem pixel e reduz para LADO
const MARGEM: float = 0.06  ## folga em volta do recorte
const COLUNAS: int = 16
const GIRO_Y: float = 0.62  ## ~35°: três quartos, rosto ainda de frente
const INCLINACAO: float = 0.32  ## câmera um pouco acima
const FOLGA: float = 1.08
const SAIDA: String = "res://assets/pokedex"

var _visor: SubViewport
var _camera: Camera3D
var _palco: Node3D


func _ready() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	_montar_estudio()
	var geracoes: Array[int] = []
	var formas := false
	var args := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA))
	if not args.is_empty() and args[0].begins_with("slugs="):
		await _regerar_slugs(args[0].trim_prefix("slugs=").split(",", false))
		get_tree().quit()
		return
	if not args.is_empty():
		for g: String in args[0].split(","):
			if g == "formas":
				formas = true
			else:
				geracoes.append(g.to_int())
	else:
		geracoes.assign(range(1, 10))
		formas = true
	for geracao: int in geracoes:
		await _gerar_folha(geracao)
	if formas:
		await _gerar_formas()
	get_tree().quit()


func _gerar_formas() -> void:
	var ids := IndicePokedex.ids_formas()
	var folha := _folha_vazia(ids.size())
	var celulas: Dictionary = {}
	var com_modelo := 0
	for i in ids.size():
		celulas[ids[i]] = i
		if await _desenhar(folha, i, CreatureRegistry.get_creature(ids[i])):
			com_modelo += 1
	_reduzir_cores(folha)
	var caminho := ProjectSettings.globalize_path(SAIDA.path_join("miniaturas_formas.png"))
	folha.save_png(caminho)
	var indice := {"versao": 1, "lado": LADO, "colunas": COLUNAS, "celulas": celulas}
	var f := FileAccess.open(SAIDA.path_join("miniaturas_formas.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(indice, "\t", true) + "\n")
	f.close()
	print("MINIATURAS formas: %d ids, %d com modelo -> %s" % [ids.size(), com_modelo, caminho])


## Redesenha só as células dos ids pedidos nas folhas existentes (ver cabeçalho).
func _regerar_slugs(ids: PackedStringArray) -> void:
	var celulas_formas := IndicePokedex.celulas_formas()
	var folhas: Dictionary = {}  ## caminho -> Image
	for id: String in ids:
		var def := CreatureRegistry.get_creature(id)
		if def == null:
			push_warning("MINIATURAS: id desconhecido " + id)
			continue
		var arq := ""
		var celula := -1
		if celulas_formas.has(id):
			arq = "miniaturas_formas.png"
			celula = int(celulas_formas[id])
		elif IndicePokedex.id_base(def.numero_dex) == id:
			arq = "miniaturas_g%d.png" % def.geracao
			celula = IndicePokedex.numeros_da_geracao(def.geracao).find(def.numero_dex)
		if celula < 0:
			push_warning("MINIATURAS: %s sem célula (rode a folha inteira)" % id)
			continue
		var caminho := ProjectSettings.globalize_path(SAIDA.path_join(arq))
		if not folhas.has(caminho):
			folhas[caminho] = Image.load_from_file(caminho)
		var parcial := Image.create_empty(LADO, LADO, false, Image.FORMAT_RGBA8)
		await _desenhar(parcial, 0, def)
		_reduzir_cores(parcial)
		var folha: Image = folhas[caminho]
		folha.convert(Image.FORMAT_RGBA8)
		var destino := Vector2i((celula % COLUNAS) * LADO, (celula / COLUNAS) * LADO)
		folha.fill_rect(Rect2i(destino, Vector2i(LADO, LADO)), Color(0, 0, 0, 0))
		folha.blit_rect(parcial, Rect2i(0, 0, LADO, LADO), destino)
		print("MINIATURAS: %s -> %s célula %d" % [id, arq, celula])
	for caminho: String in folhas:
		(folhas[caminho] as Image).save_png(caminho)


func _gerar_folha(geracao: int) -> void:
	var nums := IndicePokedex.numeros_da_geracao(geracao)
	var folha := _folha_vazia(nums.size())
	var com_modelo := 0
	for i in nums.size():
		if await _desenhar(folha, i, IndicePokedex.def_base(nums[i])):
			com_modelo += 1
	_reduzir_cores(folha)
	var caminho := ProjectSettings.globalize_path(SAIDA.path_join("miniaturas_g%d.png" % geracao))
	folha.save_png(caminho)
	print(
		(
			"MINIATURAS g%d: %d números, %d com modelo -> %s"
			% [geracao, nums.size(), com_modelo, caminho]
		)
	)


func _folha_vazia(celulas: int) -> Image:
	var linhas := maxi(ceili(celulas / float(COLUNAS)), 1)
	return Image.create_empty(COLUNAS * LADO, linhas * LADO, false, Image.FORMAT_RGBA8)


## Renderiza o corpo da espécie/forma na célula i da folha; true quando tinha modelo (não caixa).
func _desenhar(folha: Image, i: int, def: CreatureDef) -> bool:
	var corpo := CorpoPokemon.criar(def)
	_palco.add_child(corpo)
	var com_modelo := corpo.tem_modelo()
	corpo.tocar("idle")
	_enquadrar(corpo)
	## Um quadro de processo aplica a pose de idle; o desenho é forçado (force_draw): com a janela
	## encoberta ou a tela bloqueada (macOS) o laço principal não desenha e frame_post_draw nunca
	## chegava (C-006), e sem desenhar a célula sairia com a imagem da espécie anterior.
	await get_tree().process_frame
	for _q in 3:
		RenderingServer.force_draw(false, 1.0 / 60.0)
	var imagem := _visor.get_texture().get_image()
	imagem.convert(Image.FORMAT_RGBA8)
	imagem = _recortar(imagem)
	folha.blit_rect(
		imagem, Rect2i(0, 0, LADO, LADO), Vector2i((i % COLUNAS) * LADO, (i / COLUNAS) * LADO)
	)
	_palco.remove_child(corpo)
	corpo.free()
	return com_modelo


## 4 bits por canal e alfa em 4 níveis: a folha fica ~4x menor (WebP sem perda na importação)
## sem diferença visível em 64 px.
func _reduzir_cores(folha: Image) -> void:
	var dados := folha.get_data()
	for i in range(0, dados.size(), 4):
		for c in 3:
			dados[i + c] = (dados[i + c] >> 4) * 17
		var a := dados[i + 3]
		dados[i + 3] = 0 if a < 40 else (255 if a > 215 else (a / 64) * 85)
	folha.set_data(folha.get_width(), folha.get_height(), false, Image.FORMAT_RGBA8, dados)


## Quadrado em volta dos pixels visíveis (a caixa envolvente das malhas sobra muito em alguns
## modelos), centrado e reduzido para LADO.
func _recortar(imagem: Image) -> Image:
	var usado := imagem.get_used_rect()
	if usado.size.x <= 0 or usado.size.y <= 0:
		return Image.create_empty(LADO, LADO, false, Image.FORMAT_RGBA8)
	var lado := int(ceil(maxi(usado.size.x, usado.size.y) * (1.0 + MARGEM * 2.0)))
	var quadrado := Image.create_empty(lado, lado, false, Image.FORMAT_RGBA8)
	var destino := Vector2i((lado - usado.size.x) / 2, lado - usado.size.y - int(lado * MARGEM))
	quadrado.blit_rect(imagem, usado, destino)
	quadrado.resize(LADO, LADO, Image.INTERPOLATE_LANCZOS)
	return quadrado


## Câmera ortográfica que cabe a caixa envolvente do corpo, vista do ângulo de três quartos.
func _enquadrar(corpo: Node3D) -> void:
	var caixa := AABB()
	var primeira := true
	for malha: Node in corpo.find_children("*", "MeshInstance3D", true, false):
		var m := malha as MeshInstance3D
		var a := m.global_transform * m.get_aabb()
		caixa = a if primeira else caixa.merge(a)
		primeira = false
	if primeira:
		caixa = AABB(Vector3(-0.35, 0.0, -0.35), Vector3(0.7, 0.7, 0.7))
	var centro := caixa.get_center()
	## Frente do corpo em -Z: a câmera fica em -Z, girada GIRO_Y e erguida INCLINACAO.
	var direcao := Vector3(sin(GIRO_Y), 0.0, -cos(GIRO_Y))
	direcao = (direcao * cos(INCLINACAO) + Vector3.UP * sin(INCLINACAO)).normalized()
	var raio := caixa.size.length() + 2.0
	_camera.position = centro + direcao * raio
	_camera.look_at(centro, Vector3.UP)
	var base := _camera.global_transform.basis
	var meia_l := 0.0
	var meia_a := 0.0
	for i in 8:
		var p := caixa.get_endpoint(i) - centro
		meia_l = maxf(meia_l, absf(p.dot(base.x)))
		meia_a = maxf(meia_a, absf(p.dot(base.y)))
	_camera.size = maxf(maxf(meia_l, meia_a) * 2.0 * FOLGA, 0.05)


func _montar_estudio() -> void:
	_visor = SubViewport.new()
	_visor.size = Vector2i(RENDER, RENDER)
	_visor.transparent_bg = true
	_visor.own_world_3d = true
	_visor.msaa_3d = Viewport.MSAA_4X
	_visor.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_visor)
	_palco = Node3D.new()
	_visor.add_child(_palco)
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_CLEAR_COLOR
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.92, 0.94, 1.0)
	ambiente.ambient_light_energy = 0.75
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	_visor.add_child(mundo)
	var sol := DirectionalLight3D.new()
	sol.rotation = Vector3(-0.8, PI + 0.6, 0.0)  ## do lado da câmera, de cima
	sol.light_energy = 0.85
	_visor.add_child(sol)
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.current = true
	_visor.add_child(_camera)
