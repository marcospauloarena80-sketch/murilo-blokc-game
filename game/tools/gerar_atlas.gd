extends SceneTree
## Gera assets/textures/atlas_blocos.png: pixel art própria do Vale Dourado,
## desenhada por código (Ciclo 4, ADR-027). Determinístico (semente fixa por
## tile), então rodar de novo produz o mesmo PNG. Todo tile emenda nas bordas
## (ruído com grade periódica), porque blocos vizinhos repetem a textura.
## Uso: godot --headless -s res://tools/gerar_atlas.gd

const L: int = AtlasBlocos.LADO
const Moveis := preload("res://tools/atlas_moveis.gd")
const Jornada := preload("res://tools/atlas_jornada.gd")
const Ginasios := preload("res://tools/atlas_ginasios.gd")


func _init() -> void:
	var nomes: Array[String] = AtlasBlocos.NOMES
	var linhas: int = ceili(nomes.size() / float(AtlasBlocos.COLUNAS))
	var atlas := Image.create(AtlasBlocos.COLUNAS * L, linhas * L, false, Image.FORMAT_RGBA8)
	for i: int in range(nomes.size()):
		var tile := _desenhar(nomes[i], i)
		var destino := Vector2i((i % AtlasBlocos.COLUNAS) * L, (i / AtlasBlocos.COLUNAS) * L)
		atlas.blit_rect(tile, Rect2i(0, 0, L, L), destino)
	var caminho := ProjectSettings.globalize_path(AtlasBlocos.CAMINHO_PNG)
	DirAccess.make_dir_recursive_absolute(caminho.get_base_dir())
	atlas.save_png(caminho)
	print("ATLAS ", caminho, " ", atlas.get_size())
	quit()


func _desenhar(nome: String, semente: int) -> Image:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7919 * (semente + 1)
	var img := Image.create(L, L, false, Image.FORMAT_RGBA8)
	match nome:
		"grama_topo":
			_grama_topo(img, rng)
		"grama_lado":
			_terra(img, rng)
			_franja_de_grama(img, rng)
		"terra":
			_terra(img, rng)
		"pedra":
			_pedra(img, rng)
		"tronco_lado":
			_casca(img, rng, _paleta(["5a3a20", "6e4826", "84592f", "3f2814"]), false)
		"tronco_topo":
			_aneis(img, rng, _paleta(["9a6d38", "b5854a", "c99a5c", "5a3a20"]), false)
		"folhas":
			_folhas(img, rng)
		"areia":
			_areia(img, rng)
		"gelo":
			_gelo(img, rng)
		"ambar":
			_ambar(img, rng)
		"carvao":
			_pedra(img, rng)
			_minerio(img, rng, _paleta(["2b2733", "3a3545", "4f4860", "1d1a24"]), false)
		"ferrite":
			_pedra(img, rng)
			_minerio(img, rng, _paleta(["a85f2e", "c4753a", "e8a066", "7a3f1c"]), false)
		"cristal_dourado":
			_pedra(img, rng)
			_minerio(img, rng, _paleta(["d9a520", "ffd34d", "fff0b0", "a87612"]), true)
		"bau_lado":
			_bau(img, rng, false)
		"bau_topo":
			_bau(img, rng, true)
		"cama_topo":
			_cama_topo(img, rng)
		"cama_lado":
			_cama_lado(img, rng)
		"tocha":
			_lanterna(img, rng)
		"tronco_raro_lado":
			_casca(img, rng, _paleta(["7a2e1c", "92402a", "a8523a", "561d10"]), true)
		"tronco_raro_topo":
			_aneis(img, rng, _paleta(["a8523a", "c06a48", "d8875e", "561d10"]), true)
		"capim":
			_capim(img, rng)
		"flor_amarela":
			_flor(img, rng, Color.html("ffd447"), Color.html("ff9f1c"))
		"flor_rosa":
			_flor(img, rng, Color.html("ff8fc4"), Color.html("ffe066"))
		"flor_lumen":
			_flor(img, rng, Color.html("8fe9ff"), Color.html("ffffff"))
		"muda":
			_muda(img, rng)
		"cogumelo":
			_cogumelo(img, rng)
		"trigo_1":
			_trigo(img, rng, 8, Color.html("6fbf4a"), false)
		"trigo_2":
			_trigo(img, rng, 16, Color.html("a8c23a"), false)
		"trigo_3":
			_trigo(img, rng, 22, Color.html("d9b43a"), true)
		"terra_arada_topo":
			_terra_arada_topo(img, rng)
		"tabuas":
			_tabuas(img, rng)
		"vidro":
			_vidro(img)
		"porta_baixo":
			_porta(img, rng, false)
		"porta_cima":
			_porta(img, rng, true)
		"tijolo_pedra":
			_tijolos(
				img, rng, _paleta(["9a9ca4", "aeb0b8", "c4c6cc", "7c7e86"]), Color.html("5f6168")
			)
		"pedra_clara":
			_pedra_lisa(img, rng, _paleta(["ddd5c4", "e8e1d2", "f4efe4", "c9bfac"]))
		"pedra_escura":
			_tijolos(
				img, rng, _paleta(["34353c", "3e4048", "4c4e58", "26272c"]), Color.html("18181c")
			)
		"la_vermelha":
			_la(img, rng, _paleta(["b51f24", "c8282d", "dc3c3f", "8e171b"]))
		"la_branca":
			_la(img, rng, _paleta(["e4e4e0", "eeeeea", "fafaf7", "d2d2cc"]))
		"la_preta":
			_la(img, rng, _paleta(["1c1c21", "24242a", "303038", "141418"]))
		"luminaria":
			_luminaria(img, rng)
		"tabuas_escuras":
			_tabuas_cor(
				img, rng, _paleta(["4e3420", "5c3e26", "6e4c30", "3e2818"]), Color.html("26180c")
			)
		"prateleira":
			_prateleira(img, rng)
		"armario":
			_armario(img, rng)
		"tela":
			_tela(img, rng)
		"janela_acesa":
			_janela_acesa(img, rng)
		"cascata":
			_cascata(img, rng)
		"flor_vermelha":
			_flores_vermelhas(img, rng)
		"telha_vermelha":
			_telha(img, rng)
		"faixa_luz":
			_faixa_luz(img, rng)
		"trepadeira":
			_trepadeira(img, rng)
		"corrente":
			_corrente(img, rng)
		"placa":
			_placa(img, rng)
		"medalhao":
			_medalhao(img, rng)
		"telao":
			_telao(img, rng)
		"telao_claro":
			_telao_claro(img, rng)
		_:
			if Moveis.NOMES.has(nome):
				Moveis.desenhar(self, nome, img, rng)
			elif Jornada.NOMES.has(nome):
				Jornada.desenhar(self, nome, img, rng)
			elif Ginasios.NOMES.has(nome):
				Ginasios.desenhar(self, nome, img, rng)
	return img


# --- utilidades -------------------------------------------------------------


func _paleta(hexes: Array) -> Array[Color]:
	var cores: Array[Color] = []
	for h: String in hexes:
		cores.append(Color.html(h))
	return cores


func _ruido(rng: RandomNumberGenerator, grade: int) -> PackedFloat32Array:
	## Ruído de valor periódico: grade x grade pontos aleatórios com volta nas
	## bordas e interpolação suave, então o tile emenda com ele mesmo.
	var pontos := PackedFloat32Array()
	pontos.resize(grade * grade)
	for i: int in range(grade * grade):
		pontos[i] = rng.randf()
	var saida := PackedFloat32Array()
	saida.resize(L * L)
	var passo: float = float(L) / grade
	for y: int in range(L):
		for x: int in range(L):
			var gx: float = x / passo
			var gy: float = y / passo
			var x0: int = floori(gx) % grade
			var y0: int = floori(gy) % grade
			var x1: int = (x0 + 1) % grade
			var y1: int = (y0 + 1) % grade
			var tx: float = smoothstep(0.0, 1.0, gx - floorf(gx))
			var ty: float = smoothstep(0.0, 1.0, gy - floorf(gy))
			var a: float = lerpf(pontos[y0 * grade + x0], pontos[y0 * grade + x1], tx)
			var b: float = lerpf(pontos[y1 * grade + x0], pontos[y1 * grade + x1], tx)
			saida[y * L + x] = lerpf(a, b, ty)
	return saida


func _fbm(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var a := _ruido(rng, 4)
	var b := _ruido(rng, 8)
	var c := _ruido(rng, 16)
	var saida := PackedFloat32Array()
	saida.resize(L * L)
	for i: int in range(L * L):
		saida[i] = a[i] * 0.5 + b[i] * 0.3 + c[i] * 0.2
	return saida


func _tom(paleta: Array[Color], valor: float) -> Color:
	## paleta em ordem: [escuro, médio, claro, mais escuro] -> do escuro ao claro.
	var ordem: Array[Color] = [paleta[3], paleta[0], paleta[1], paleta[2]]
	var idx: int = clampi(int(valor * ordem.size()), 0, ordem.size() - 1)
	return ordem[idx]


func _pintar_ruido(img: Image, rng: RandomNumberGenerator, paleta: Array[Color]) -> void:
	var n := _fbm(rng)
	for y: int in range(L):
		for x: int in range(L):
			var v: float = n[y * L + x] + rng.randf_range(-0.08, 0.08)
			img.set_pixel(x, y, _tom(paleta, clampf((v - 0.25) * 1.8, 0.0, 0.999)))


func _ponto(img: Image, x: int, y: int, cor: Color) -> void:
	img.set_pixel(posmod(x, L), posmod(y, L), cor)


func _bolha(img: Image, cx: int, cy: int, raio: float, paleta: Array[Color]) -> void:
	## Disco com luz no alto à esquerda e sombra embaixo à direita.
	var r: int = ceili(raio)
	for dy: int in range(-r, r + 1):
		for dx: int in range(-r, r + 1):
			var d: float = Vector2(dx, dy).length()
			if d > raio:
				continue
			var luz: float = (-dx - dy) / (raio * 2.0) + 0.5
			var cor: Color = paleta[0]
			if d > raio - 1.0 and dx + dy > 0:
				cor = paleta[3]
			elif luz > 0.72:
				cor = paleta[2]
			elif luz > 0.45:
				cor = paleta[1]
			_ponto(img, cx + dx, cy + dy, cor)


# --- tiles ------------------------------------------------------------------


func _grama_topo(img: Image, rng: RandomNumberGenerator) -> void:
	var verdes := _paleta(["43a23a", "55b545", "72cc56", "34862f"])
	_pintar_ruido(img, rng, verdes)
	for i: int in range(26):  # folhinhas claras em pé
		var x: int = rng.randi_range(0, L - 1)
		var y: int = rng.randi_range(0, L - 1)
		_ponto(img, x, y, verdes[2])
		_ponto(img, x, y - 1, Color.html("9be86f"))
	for i: int in range(3):  # florzinhas do Vale
		var x: int = rng.randi_range(0, L - 1)
		var y: int = rng.randi_range(0, L - 1)
		var petala: Color = Color.html("ffffff") if i % 2 == 0 else Color.html("ffa8d6")
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			_ponto(img, x + d.x, y + d.y, petala)
		_ponto(img, x, y, Color.html("ffd84a"))
	for i: int in range(3):  # brilho dourado
		_ponto(img, rng.randi_range(0, L - 1), rng.randi_range(0, L - 1), Color.html("fff3a0"))


func _terra(img: Image, rng: RandomNumberGenerator) -> void:
	var marrons := _paleta(["7d5233", "8f6240", "a3744d", "5f3b22"])
	_pintar_ruido(img, rng, marrons)
	var pedrinhas := _paleta(["9a8a7a", "b0a090", "c8baa8", "6e6052"])
	for i: int in range(7):
		_bolha(img, rng.randi_range(0, L - 1), rng.randi_range(0, L - 1), 1.3, pedrinhas)


func _franja_de_grama(img: Image, rng: RandomNumberGenerator) -> void:
	var verdes := _paleta(["43a23a", "55b545", "72cc56", "34862f"])
	var alturas := _ruido(rng, 8)
	for x: int in range(L):
		var fundo: int = 5 + int(alturas[x] * 6.0)
		if rng.randf() < 0.12:
			fundo += rng.randi_range(2, 4)  # fio que escorre
		for y: int in range(fundo):
			var cor: Color = verdes[1] if (x + y) % 3 else verdes[0]
			if y == 0:
				cor = verdes[2]
			elif y == fundo - 1:
				cor = verdes[3]
			img.set_pixel(x, y, cor)


func _pedra(img: Image, rng: RandomNumberGenerator) -> void:
	var cinzas := _paleta(["868ea2", "9aa1b3", "b4bac9", "6c7387"])
	var n := _fbm(rng)
	for y: int in range(L):
		for x: int in range(L):
			var v: float = n[y * L + x]
			var relevo: float = v - n[posmod(y + 1, L) * L + posmod(x + 1, L)]
			var valor: float = clampf((v - 0.25) * 1.6 + relevo * 4.0, 0.0, 0.999)
			img.set_pixel(x, y, _tom(cinzas, valor))
	for i: int in range(3):  # rachaduras
		var p := Vector2i(rng.randi_range(0, L - 1), rng.randi_range(0, L - 1))
		for passo: int in range(rng.randi_range(5, 10)):
			_ponto(img, p.x, p.y, Color.html("565d70"))
			p += Vector2i(rng.randi_range(-1, 1), 1 if rng.randf() < 0.6 else 0)


func _casca(img: Image, rng: RandomNumberGenerator, paleta: Array[Color], dourada: bool) -> void:
	var faixas := _ruido(rng, 8)
	var detalhe := _ruido(rng, 16)
	for y: int in range(L):
		for x: int in range(L):
			var v: float = faixas[x] * 0.75 + detalhe[(y / 4) * L + x] * 0.25
			var cor: Color = paleta[0]
			if v < 0.3:
				cor = paleta[3]  # sulco
			elif v > 0.62:
				cor = paleta[2]
			elif v > 0.45:
				cor = paleta[1]
			img.set_pixel(x, y, cor)
	if dourada:
		for i: int in range(6):
			_ponto(img, rng.randi_range(0, L - 1), rng.randi_range(0, L - 1), Color.html("f2c14e"))


func _aneis(img: Image, rng: RandomNumberGenerator, paleta: Array[Color], dourada: bool) -> void:
	var n := _ruido(rng, 4)
	var centro := Vector2(15.5, 15.5)
	for y: int in range(L):
		for x: int in range(L):
			var r: float = Vector2(x, y).distance_to(centro)
			var cor: Color
			if r > 13.5:
				cor = paleta[3]  # casca na borda
			else:
				var anel: float = sin(r * 1.5 + n[y * L + x] * 2.5)
				cor = paleta[2] if anel > 0.35 else (paleta[1] if anel > -0.35 else paleta[0])
				if dourada and absf(r - 7.0) < 0.6:
					cor = Color.html("f2c14e")
			img.set_pixel(x, y, cor)


func _folhas(img: Image, rng: RandomNumberGenerator) -> void:
	var verdes := _paleta(["3f9a3c", "57b84a", "7ad35d", "2f7d32"])
	img.fill(Color.html("23602a"))
	for i: int in range(26):
		_bolha(
			img,
			rng.randi_range(0, L - 1),
			rng.randi_range(0, L - 1),
			rng.randf_range(2.5, 4.5),
			verdes
		)
	for i: int in range(4):  # flor rosa entre as folhas
		_ponto(img, rng.randi_range(0, L - 1), rng.randi_range(0, L - 1), Color.html("ff8fc4"))


func _areia(img: Image, rng: RandomNumberGenerator) -> void:
	var tons := _paleta(["e3cd8f", "edd9a0", "f6e8bb", "d2b878"])
	var n := _fbm(rng)
	for y: int in range(L):
		for x: int in range(L):
			var onda: float = sin((y + n[y * L + x] * 6.0) * TAU / 8.0) * 0.18
			var v: float = n[y * L + x] + onda + rng.randf_range(-0.12, 0.12)
			img.set_pixel(x, y, _tom(tons, clampf((v - 0.2) * 1.5, 0.0, 0.999)))


func _gelo(img: Image, rng: RandomNumberGenerator) -> void:
	var azuis := _paleta(["a6d8fa", "bfe6ff", "e2f5ff", "8cc6f0"])
	_pintar_ruido(img, rng, azuis)
	for y: int in range(L):  # reflexos diagonais
		for x: int in range(L):
			var faixa: int = posmod(x + y, 16)
			if faixa == 0 or faixa == 1:
				img.set_pixel(x, y, Color.html("f4fbff"))
	for i: int in range(2):
		var p := Vector2i(rng.randi_range(0, L - 1), rng.randi_range(0, L - 1))
		for passo: int in range(8):
			_ponto(img, p.x, p.y, Color.html("ffffff"))
			p += Vector2i(1, rng.randi_range(-1, 1))


func _ambar(img: Image, rng: RandomNumberGenerator) -> void:
	var mel := _paleta(["e08a12", "f0a020", "ffc040", "c86e0a"])
	_pintar_ruido(img, rng, mel)
	for i: int in range(6):
		_bolha(
			img,
			rng.randi_range(0, L - 1),
			rng.randi_range(0, L - 1),
			rng.randf_range(1.0, 2.2),
			_paleta(["ffd070", "ffe08a", "fff4c8", "f0a020"])
		)


func _minerio(img: Image, rng: RandomNumberGenerator, paleta: Array[Color], brilho: bool) -> void:
	for i: int in range(5):
		var c := Vector2i(rng.randi_range(2, L - 3), rng.randi_range(2, L - 3))
		for j: int in range(rng.randi_range(3, 5)):
			var p := c + Vector2i(rng.randi_range(-2, 2), rng.randi_range(-2, 2))
			_bolha(img, p.x, p.y, rng.randf_range(1.0, 1.8), paleta)
		if brilho:
			_ponto(img, c.x - 1, c.y - 1, Color.html("ffffff"))


func _tabuas(img: Image, rng: RandomNumberGenerator) -> void:
	var madeira := _paleta(["a8743a", "b98245", "cf9a58", "8e5f2c"])
	var n := _ruido(rng, 16)
	for y: int in range(L):
		for x: int in range(L):
			var v: float = n[(y / 2) * L + x]
			var cor: Color = madeira[2] if v > 0.66 else (madeira[1] if v > 0.4 else madeira[0])
			if y % 8 == 7:
				cor = Color.html("5e3c19")  # junta entre tábuas
			elif y % 8 == 0:
				cor = madeira[2]
			img.set_pixel(x, y, cor)


func _bau(img: Image, rng: RandomNumberGenerator, topo: bool) -> void:
	_tabuas(img, rng)
	var metal := Color.html("8a8f99")
	var metal_claro := Color.html("c3c8d2")
	for y: int in range(L):
		for x: int in range(L):
			var borda: bool = x < 2 or x > L - 3 or (topo and (y < 2 or y > L - 3))
			if borda:
				img.set_pixel(x, y, metal_claro if (x + y) % 2 == 0 else metal)
	if not topo:
		for y: int in range(11, 19):  # fecho dourado
			for x: int in range(13, 19):
				var cor := Color.html("e8c24a") if y < 17 else Color.html("b8901f")
				img.set_pixel(x, y, cor)
		img.set_pixel(15, 14, Color.html("3b2814"))
		img.set_pixel(16, 14, Color.html("3b2814"))


func _cama_topo(img: Image, rng: RandomNumberGenerator) -> void:
	var cobertor := _paleta(["c93f3f", "dc5252", "ef7a7a", "a62e2e"])
	_pintar_ruido(img, rng, cobertor)
	for y: int in range(L):
		for x: int in range(L):
			if x < 2 or x > L - 3:
				img.set_pixel(x, y, Color.html("8e5f2c"))
			elif y >= 3 and y <= 10 and x >= 5 and x <= L - 6:
				img.set_pixel(x, y, Color.html("f6f2ea") if y < 9 else Color.html("d8d2c4"))
			elif y % 6 == 0 and y > 12:
				img.set_pixel(x, y, cobertor[3])


func _cama_lado(img: Image, rng: RandomNumberGenerator) -> void:
	_tabuas(img, rng)
	var cobertor := _paleta(["c93f3f", "dc5252", "ef7a7a", "a62e2e"])
	for y: int in range(0, 14):
		for x: int in range(L):
			img.set_pixel(x, y, cobertor[1] if y > 1 else cobertor[2])
	for x: int in range(L):
		img.set_pixel(x, 14, cobertor[3])


func _lanterna(img: Image, _rng: RandomNumberGenerator) -> void:
	var centro := Vector2(15.5, 15.5)
	for y: int in range(L):
		for x: int in range(L):
			var borda: bool = x < 3 or x > L - 4 or y < 3 or y > L - 4
			var travessa: bool = x == 15 or x == 16 or y == 15 or y == 16
			if borda:
				img.set_pixel(x, y, Color.html("3b2814") if (x + y) % 5 else Color.html("5a3d20"))
			elif travessa:
				img.set_pixel(x, y, Color.html("4a3219"))
			else:
				var t: float = clampf(Vector2(x, y).distance_to(centro) / 13.0, 0.0, 1.0)
				img.set_pixel(x, y, Color.html("fff6c2").lerp(Color.html("ffad42"), t))


func _capim(img: Image, rng: RandomNumberGenerator) -> void:
	## Fundo transparente: vira um "X" de dois planos cruzados no mundo.
	var verdes := _paleta(["4fae3e", "66c44f", "8ade63", "3a8a33"])
	for i: int in range(11):
		var x: int = rng.randi_range(3, L - 4)
		var altura: int = rng.randi_range(12, 26)
		var inclina: float = rng.randf_range(-0.25, 0.25)
		for k: int in range(altura):
			var px: int = clampi(x + int(inclina * k), 0, L - 1)
			var cor: Color = verdes[3] if k < 4 else (verdes[2] if k > altura - 4 else verdes[1])
			img.set_pixel(px, L - 1 - k, cor)


func _flor(img: Image, rng: RandomNumberGenerator, petala: Color, miolo: Color) -> void:
	var caule := Color.html("4a9e3a")
	for k: int in range(18):
		img.set_pixel(15, L - 1 - k, caule)
		if k == 6:
			img.set_pixel(16, L - 1 - k, caule)
			img.set_pixel(17, L - 2 - k, caule)
	var centro := Vector2i(15, L - 21)
	for dy: int in range(-4, 5):
		for dx: int in range(-4, 5):
			var d: float = Vector2(dx, dy).length()
			if d <= 2.0:
				img.set_pixel(centro.x + dx, centro.y + dy, miolo)
			elif d <= 4.2 and (absi(dx) <= 1 or absi(dy) <= 1 or d <= 3.3):
				img.set_pixel(centro.x + dx, centro.y + dy, petala.lightened(0.15 * rng.randf()))


func _muda(img: Image, rng: RandomNumberGenerator) -> void:
	## Broto de árvore: tronquinho fino e uma copa redonda. Fundo transparente.
	var casca := _paleta(["6e4826", "84592f", "9a6d38", "3f2814"])
	var verdes := _paleta(["3a8a33", "4fae3e", "8ade63", "2a6a28"])
	for k: int in range(14):
		_ponto(img, 15, L - 1 - k, casca[1])
		_ponto(img, 16, L - 1 - k, casca[0])
	_bolha(img, 16, L - 21, 7.0, verdes)
	_bolha(img, 10, L - 15, 4.0, verdes)
	_bolha(img, 22, L - 16, 4.5, verdes)
	for i: int in range(6):  # folhinhas claras
		_ponto(img, rng.randi_range(10, 22), L - rng.randi_range(17, 27), verdes[2])


func _cogumelo(img: Image, rng: RandomNumberGenerator) -> void:
	var pe := _paleta(["c9b99a", "e8dcc0", "fff6e0", "8a7a5c"])
	var capa := _paleta(["a8201c", "d63a30", "ff6b5a", "701410"])
	_bolha(img, 16, L - 12, 8.0, capa)
	for dy: int in range(1, 10):  # a copa é meia esfera: apaga a metade de baixo
		for dx: int in range(-9, 10):
			_ponto(img, 16 + dx, L - 12 + dy, Color(0, 0, 0, 0))
	for k: int in range(12):
		for dx: int in range(-2, 3):
			_ponto(img, 16 + dx, L - 1 - k, pe[1] if dx < 1 else pe[0])
	for i: int in range(4):  # pintas
		_ponto(img, rng.randi_range(11, 21), L - rng.randi_range(14, 18), Color.html("fff6e0"))
	_bolha(img, 25, L - 4, 3.0, capa)
	for k: int in range(3):
		_ponto(img, 25, L - 1 - k, pe[1])


func _trigo(
	img: Image, rng: RandomNumberGenerator, altura: int, haste: Color, espiga: bool
) -> void:
	for i: int in range(7):
		var x: int = 4 + i * 4 + rng.randi_range(-1, 1)
		var h: int = altura + rng.randi_range(-2, 2)
		var inclina: float = rng.randf_range(-0.12, 0.12)
		for k: int in range(h):
			var px: int = clampi(x + int(inclina * k), 0, L - 1)
			_ponto(img, px, L - 1 - k, haste.darkened(0.2) if k < 3 else haste)
		if espiga:
			var topo_x: int = clampi(x + int(inclina * h), 1, L - 2)
			for k: int in range(5):
				var grao := Color.html("f2c94c") if k % 2 == 0 else Color.html("d9a520")
				_ponto(img, topo_x, L - 1 - h - k, grao)
				if k > 0 and k < 4:
					_ponto(img, topo_x - 1, L - 1 - h - k, grao)
					_ponto(img, topo_x + 1, L - 1 - h - k, grao)


func _terra_arada_topo(img: Image, rng: RandomNumberGenerator) -> void:
	_terra(img, rng)
	for sulco: int in range(4):
		var y: int = 3 + sulco * 8
		for x: int in range(L):
			_ponto(img, x, y, Color.html("4a2c16"))
			_ponto(img, x, y + 1, Color.html("5f3b22"))
			_ponto(img, x, y - 1, Color.html("a3744d"))


func _vidro(img: Image) -> void:
	## Moldura opaca e brilhos; o miolo fica transparente (o shader do terreno
	## descarta alpha < 0,5), então o vidro deixa ver o outro lado.
	var moldura := Color.html("9cc6e0")
	var moldura_clara := Color.html("e8f6ff")
	var moldura_escura := Color.html("5f8fb0")
	for y: int in range(L):
		for x: int in range(L):
			var borda: int = mini(mini(x, L - 1 - x), mini(y, L - 1 - y))
			if borda == 0:
				img.set_pixel(x, y, moldura_clara if (x + y) % 2 == 0 else moldura)
			elif borda == 1:
				img.set_pixel(x, y, moldura_escura)
	for k: int in range(4, 12):  # reflexo diagonal
		img.set_pixel(k + 2, 16 - k, moldura_clara)
		img.set_pixel(k + 6, 16 - k, moldura_clara)
	for k: int in range(18, 24):
		img.set_pixel(k, 38 - k, moldura_clara)


func _porta(img: Image, rng: RandomNumberGenerator, parte_de_cima: bool) -> void:
	## Porta de tábuas na vertical, com moldura. A de baixo leva a maçaneta; a
	## de cima, uma janelinha de 4 vidros.
	var madeira := _paleta(["a8743a", "b98245", "cf9a58", "8e5f2c"])
	var n := _ruido(rng, 16)
	for y: int in range(L):
		for x: int in range(L):
			var v: float = n[y * L + (x / 2)]
			var cor: Color = madeira[2] if v > 0.66 else (madeira[1] if v > 0.4 else madeira[0])
			if x % 8 == 7:
				cor = Color.html("5e3c19")  # junta entre tábuas
			elif x % 8 == 0:
				cor = madeira[2]
			img.set_pixel(x, y, cor)
	var moldura := Color.html("5e3c19")
	for y: int in range(L):
		for x: int in range(L):
			var na_beira: bool = x < 2 or x > L - 3
			if (parte_de_cima and y < 2) or (not parte_de_cima and y > L - 3):
				na_beira = true
			if na_beira:
				img.set_pixel(x, y, moldura)
	if parte_de_cima:
		for y: int in range(7, 21):
			for x: int in range(8, 24):
				var travessa: bool = x == 15 or x == 16 or y == 13 or y == 14
				img.set_pixel(x, y, moldura if travessa else Color.html("a6d8fa"))
	else:
		for y: int in range(14, 19):
			for x: int in range(23, 28):
				img.set_pixel(x, y, Color.html("e8c24a") if y < 17 else Color.html("b8901f"))


# --- Missão 4: acabamento do Ginásio Normal ----------------------------------


func _tijolos(img: Image, rng: RandomNumberGenerator, paleta: Array[Color], junta: Color) -> void:
	## Fiadas de 8 px; meio tijolo de deslocamento a cada fiada, emenda nas bordas.
	_pintar_ruido(img, rng, paleta)
	for y: int in range(L):
		var fiada: int = y / 8
		for x: int in range(L):
			var desloc: int = 8 if fiada % 2 else 0
			if y % 8 == 7 or posmod(x + desloc, 16) == 15:
				img.set_pixel(x, y, junta)
			elif y % 8 == 0 or posmod(x + desloc, 16) == 0:
				img.set_pixel(x, y, paleta[2])


func _pedra_lisa(img: Image, rng: RandomNumberGenerator, paleta: Array[Color]) -> void:
	## Bloco polido: miolo quase liso e moldura em relevo.
	var n := _fbm(rng)
	for y: int in range(L):
		for x: int in range(L):
			var v: float = n[y * L + x] * 0.35 + 0.45 + rng.randf_range(-0.04, 0.04)
			var cor: Color = _tom(paleta, clampf(v, 0.0, 0.999))
			var borda: int = mini(mini(x, L - 1 - x), mini(y, L - 1 - y))
			if borda == 0:
				cor = paleta[3]
			elif borda == 1:
				cor = paleta[2] if x < L / 2 or y < L / 2 else paleta[0]
			img.set_pixel(x, y, cor)


func _la(img: Image, rng: RandomNumberGenerator, paleta: Array[Color]) -> void:
	## Tecido: ruído fino com trama diagonal suave.
	_pintar_ruido(img, rng, paleta)
	for y: int in range(L):
		for x: int in range(L):
			if posmod(x + y * 2, 6) == 0:
				img.set_pixel(x, y, img.get_pixel(x, y).darkened(0.08))
			elif posmod(x * 2 - y, 7) == 0:
				img.set_pixel(x, y, img.get_pixel(x, y).lightened(0.06))


func _luminaria(img: Image, _rng: RandomNumberGenerator) -> void:
	## Lanterna de ferro com vidro aceso (o shader soma o brilho próprio).
	var centro := Vector2(15.5, 15.5)
	for y: int in range(L):
		for x: int in range(L):
			var borda: int = mini(mini(x, L - 1 - x), mini(y, L - 1 - y))
			if borda < 3:
				img.set_pixel(x, y, Color.html("2a2622") if borda != 1 else Color.html("4a4238"))
			elif x == 15 or x == 16 or y == 10 or y == 21:
				img.set_pixel(x, y, Color.html("3a332b"))
			else:
				var t: float = clampf(Vector2(x, y).distance_to(centro) / 14.0, 0.0, 1.0)
				img.set_pixel(x, y, Color.html("fff8d0").lerp(Color.html("ffb040"), t))


func _tabuas_cor(
	img: Image, rng: RandomNumberGenerator, madeira: Array[Color], junta: Color
) -> void:
	var n := _ruido(rng, 16)
	for y: int in range(L):
		for x: int in range(L):
			var v: float = n[(y / 2) * L + x]
			var cor: Color = madeira[2] if v > 0.66 else (madeira[1] if v > 0.4 else madeira[0])
			if y % 8 == 7:
				cor = junta
			elif y % 8 == 0:
				cor = madeira[2]
			img.set_pixel(x, y, cor)


func _prateleira(img: Image, rng: RandomNumberGenerator) -> void:
	## Duas prateleiras de madeira escura com bolas e poções da loja.
	_tabuas_cor(img, rng, _paleta(["4e3420", "5c3e26", "6e4c30", "3e2818"]), Color.html("26180c"))
	for y: int in range(L):
		for x: int in range(L):
			var fundo: bool = x > 1 and x < L - 2 and (y % 16) > 1 and (y % 16) < 13
			if fundo:
				img.set_pixel(x, y, Color.html("2a1a0e"))
	var produtos: Array[Color] = [
		Color.html("d93636"), Color.html("3a7bd5"), Color.html("8b4fd1"), Color.html("4fbf5a")
	]
	for fileira: int in range(2):
		var base: int = fileira * 16 + 12
		for i: int in range(5):
			var cx: int = 4 + i * 6
			var cor: Color = produtos[rng.randi_range(0, produtos.size() - 1)]
			for dy: int in range(0, 6):
				for dx: int in range(-2, 2):
					var px: int = cx + dx
					var py: int = base - dy
					var bola: bool = Vector2(dx + 0.5, dy - 2.5).length() < 2.8
					if not bola:
						continue
					var c: Color = cor if dy > 2 else Color.html("f4f4f0")
					if dy == 2 or dy == 3 and dx == -2:
						c = Color.html("1a1a1a")
					img.set_pixel(px, py, c)


func _armario(img: Image, _rng: RandomNumberGenerator) -> void:
	## Porta de armário vermelha com frestas e puxador.
	for y: int in range(L):
		for x: int in range(L):
			var cor := Color.html("b8262b")
			if x < 2 or x > L - 3 or y < 2 or y > L - 3:
				cor = Color.html("2a2a2e")
			elif x == 15 or x == 16:
				cor = Color.html("6e1418")
			elif y >= 5 and y <= 10 and y % 2 == 1:
				cor = Color.html("6e1418")
			elif y == 2 or x == 2 or x == 17:
				cor = Color.html("d84a4e")
			img.set_pixel(x, y, cor)
	for y: int in range(14, 20):
		img.set_pixel(12, y, Color.html("e6e6e6"))
		img.set_pixel(19, y, Color.html("e6e6e6"))


func _tela(img: Image, _rng: RandomNumberGenerator) -> void:
	## Monitor do Centro Pokémon: moldura escura e tela azul acesa.
	for y: int in range(L):
		for x: int in range(L):
			var borda: int = mini(mini(x, L - 1 - x), mini(y, L - 1 - y))
			var cor: Color
			if borda < 2:
				cor = Color.html("1c1c22")
			else:
				var t: float = float(y) / L
				cor = Color.html("8fd4ff").lerp(Color.html("2a6fd6"), t)
				if (x + y) % 9 == 0:
					cor = cor.lightened(0.25)
			img.set_pixel(x, y, cor)


# --- Missão 4b: exterior do Ginásio Normal (ADR-046) -------------------------


func _janela_acesa(img: Image, rng: RandomNumberGenerator) -> void:
	## Janela de 4 vidraças com luz quente de dentro: caixilho de ferro e o
	## interior em degradê âmbar (o shader soma o brilho próprio do bloco).
	for y: int in range(L):
		for x: int in range(L):
			var borda: int = mini(mini(x, L - 1 - x), mini(y, L - 1 - y))
			var cor: Color
			if borda < 2:
				cor = Color.html("3a3129") if borda == 0 else Color.html("54483c")
			elif x == 15 or x == 16 or y == 15 or y == 16:
				cor = Color.html("3a3129")
			else:
				var t: float = float(y % 16) / 16.0
				cor = Color.html("fff0c0").lerp(Color.html("f2a54a"), t)
				if rng.randf() < 0.05:
					cor = cor.lightened(0.2)
			img.set_pixel(x, y, cor)
	for k: int in range(3, 9):  # reflexo
		img.set_pixel(k, 12 - k, Color.html("fffbe8"))
		img.set_pixel(k + 16, 12 - k, Color.html("fffbe8"))


func _cascata(img: Image, rng: RandomNumberGenerator) -> void:
	## Cortina d'água: faixas verticais (o shader desliza a textura para baixo)
	## e espuma clara; emenda em cima e embaixo.
	var azuis := _paleta(["3a8cc8", "5fb8e8", "8fd6f5", "d8f4ff"])
	var colunas := PackedFloat32Array()
	for x: int in range(L):
		colunas.append(rng.randf())
	for y: int in range(L):
		for x: int in range(L):
			var v: float = colunas[x] * 0.7 + 0.3 * sin((y + x * 7) * TAU / L) * 0.5 + 0.15
			var cor: Color = _tom(azuis, clampf(v, 0.0, 0.999))
			if posmod(y + int(colunas[x] * 40.0), 11) == 0:
				cor = Color.html("eefaff")
			img.set_pixel(x, y, cor)


func _flores_vermelhas(img: Image, rng: RandomNumberGenerator) -> void:
	## Moita baixa com flores vermelhas (canteiros do ginásio). Fundo transparente.
	var verdes := _paleta(["2f7a2c", "3f9a36", "5cba48", "245f22"])
	_bolha(img, 9, L - 7, 6.0, verdes)
	_bolha(img, 22, L - 7, 6.5, verdes)
	_bolha(img, 16, L - 12, 7.0, verdes)
	for i: int in range(9):
		var cx: int = rng.randi_range(5, L - 6)
		var cy: int = L - rng.randi_range(8, 19)
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				if absi(dx) + absi(dy) < 2:
					_ponto(img, cx + dx, cy + dy, Color.html("e8252e"))
		_ponto(img, cx, cy, Color.html("ffd447"))


func _telha(img: Image, _rng: RandomNumberGenerator) -> void:
	## Telhas vermelhas em fiadas de 8 px: borda de baixo escura e arredondada,
	## topo claro (lembra o telhado escalonado das referências).
	var tons := _paleta(["8a1a1e", "b8262b", "cf3434", "e65a52"])
	for y: int in range(L):
		var fiada: int = y / 8
		var dentro: int = y % 8
		for x: int in range(L):
			var desloc: int = 4 if fiada % 2 else 0
			var u: int = posmod(x + desloc, 8)
			var cor: Color = tons[1]
			if dentro == 7 or (dentro == 6 and (u == 0 or u == 7)):
				cor = tons[0]
			elif dentro <= 1:
				cor = tons[3] if u > 0 and u < 7 else tons[2]
			elif u == 0:
				cor = tons[0]
			elif dentro <= 3:
				cor = tons[2]
			img.set_pixel(x, y, cor)


func _faixa_luz(img: Image, _rng: RandomNumberGenerator) -> void:
	## Friso aceso sob os beirais: luz quente contínua com juntas finas a cada
	## 8 px (emenda com o vizinho e vira uma linha de luz no contorno do prédio).
	for y: int in range(L):
		for x: int in range(L):
			var t: float = absf(y - 15.5) / 16.0
			var cor: Color = Color.html("fff4c8").lerp(Color.html("ffb348"), t)
			if x % 8 == 0:
				cor = cor.darkened(0.18)
			img.set_pixel(x, y, cor)


# --- Missão G1: identidade arquitetônica do Ginásio Normal (ADR-052) -----------


func _trepadeira(img: Image, rng: RandomNumberGenerator) -> void:
	## Ramos que pendem de cima: fios verticais de folhas que emendam em cima e
	## embaixo (blocos empilhados viram uma cortina contínua). Fundo transparente.
	var verdes := _paleta(["2f7a2c", "3f9a36", "5cba48", "245f22"])
	for fio: int in range(5):
		var x0: int = 3 + fio * 6 + rng.randi_range(-1, 1)
		var fase: float = rng.randf() * TAU
		for y: int in range(L):
			var x: int = x0 + roundi(sin(y * TAU / L * 2.0 + fase) * 1.2)
			_ponto(img, x, y, verdes[3])
			if posmod(y + fio * 5, 4) < 2:
				for dx: int in range(-2, 3):
					var cor: Color = verdes[2] if dx < 0 else verdes[1]
					if absi(dx) == 2:
						cor = verdes[0]
					_ponto(img, x + dx, y, cor)
		if rng.randf() < 0.6:
			var fy: int = rng.randi_range(4, L - 5)
			_ponto(img, x0, fy, Color.html("e8252e"))


func _corrente(img: Image, _rng: RandomNumberGenerator) -> void:
	## Elos de ferro alternados no meio do tile (pendurar luminárias). Fundo
	## transparente; emenda em cima e embaixo.
	for y: int in range(L):
		var elo: int = y / 8
		var v: int = y % 8
		var largura: int = 3 if elo % 2 == 0 else 1
		for x: int in range(15 - largura, 17 + largura):
			var borda: bool = x == 15 - largura or x == 16 + largura or v == 0 or v == 7
			if elo % 2 == 0 and not borda:
				continue
			img.set_pixel(x, y, Color.html("2a2724") if borda else Color.html("5a5550"))
		img.set_pixel(15, y, Color.html("6c6660") if elo % 2 == 1 else img.get_pixel(15, y))


func _placa(img: Image, rng: RandomNumberGenerator) -> void:
	## Placa de sinalização: painel quase preto com moldura de madeira clara
	## em cima e embaixo (o texto é um Label3D na frente); emenda dos lados.
	for y: int in range(L):
		for x: int in range(L):
			var cor := Color.html("201d1b").lerp(Color.html("2c2826"), rng.randf())
			if y <= 2 or y >= L - 3:
				cor = Color.html("8e5f2c") if y == 0 or y == L - 1 else Color.html("cf9a58")
			elif y == 3 or y == L - 4:
				cor = Color.html("4a4038")
			img.set_pixel(x, y, cor)


func _medalhao(img: Image, rng: RandomNumberGenerator) -> void:
	## Pedra clara com o anel aceso do símbolo do ginásio (aro e botão), para
	## colunas e pontos de destaque.
	_pedra_lisa(img, rng, _paleta(["ddd5c4", "e8e1d2", "f4efe4", "c9bfac"]))
	var centro := Vector2(15.5, 15.5)
	for y: int in range(L):
		for x: int in range(L):
			var d: float = Vector2(x, y).distance_to(centro)
			if d > 9.0 and d <= 12.0:
				img.set_pixel(
					x, y, Color.html("ffd27a").lerp(Color.html("ff9a2e"), (d - 9.0) / 3.0)
				)
			elif d > 12.0 and d <= 13.0:
				img.set_pixel(x, y, Color.html("7a5a30"))
			elif d <= 4.0:
				img.set_pixel(x, y, Color.html("fff4c8"))
			elif d <= 5.0:
				img.set_pixel(x, y, Color.html("ffb348"))


# --- Arena monumental (ADR-055) ----------------------------------------------


func _telao(img: Image, _rng: RandomNumberGenerator) -> void:
	## Painel do telão da arena: azul aceso contínuo (sem moldura, para os
	## blocos vizinhos formarem uma tela só), com varredura fina a cada 4 px e
	## um leve degradê que emenda em cima e embaixo.
	for y: int in range(L):
		for x: int in range(L):
			var t: float = absf(y - 15.5) / 16.0
			var cor: Color = Color.html("3d8cf0").lerp(Color.html("1f5cc8"), t)
			if y % 4 == 0:
				cor = cor.darkened(0.12)
			elif (x + y * 3) % 11 == 0:
				cor = cor.lightened(0.12)
			img.set_pixel(x, y, cor)


func _telao_claro(img: Image, _rng: RandomNumberGenerator) -> void:
	## Traço claro do símbolo nos telões: ciano quase branco, com a mesma
	## varredura do painel.
	for y: int in range(L):
		for x: int in range(L):
			var t: float = absf(x - 15.5) / 16.0
			var cor: Color = Color.html("f2fbff").lerp(Color.html("a8e4ff"), t)
			if y % 4 == 0:
				cor = cor.darkened(0.08)
			img.set_pixel(x, y, cor)
