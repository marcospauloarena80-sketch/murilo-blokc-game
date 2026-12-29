extends RefCounted
## Tiles do kit dos ginásios monumentais (Consolidação 2, F-004): acentos de
## cor, telhados preto e verde, faixas acesas, cascatas de lava, tóxica e de
## energia, vidro de estufa e as peças dos pilotos Fogo e Planta. À parte de
## gerar_atlas.gd (limite de linhas); "g" é o gerador, de onde vêm as
## utilidades (_paleta, _ruido, _fbm, _tom, _ponto, _bolha, _tijolos, _la...).

const L: int = AtlasBlocos.LADO
const NOMES: Array[String] = [
	"la_laranja",
	"la_amarela",
	"la_verde",
	"la_lima",
	"telha_preta",
	"telha_verde",
	"faixa_brasa",
	"faixa_verde",
	"cascata_lava",
	"cascata_toxica",
	"cascata_energia",
	"vidro_estufa",
	"chama",
	"tijolo_vulcanico",
	"basalto_brasa",
	"tijolo_musgo",
	"folhas_floridas",
	"tabuas_claras",
]


static func desenhar(g: Object, nome: String, img: Image, rng: RandomNumberGenerator) -> void:
	match nome:
		"la_laranja":
			g._la(img, rng, g._paleta(["d8641a", "e8762a", "f58f3e", "b04e10"]))
		"la_amarela":
			g._la(img, rng, g._paleta(["e8b81e", "f5c832", "ffdc5a", "c09412"]))
		"la_verde":
			g._la(img, rng, g._paleta(["2c7a2e", "348c36", "42a044", "205c22"]))
		"la_lima":
			g._la(img, rng, g._paleta(["7cc834", "8cd844", "a4ea5c", "5ea224"]))
		"telha_preta":
			_telha(img, g._paleta(["141418", "24242c", "34343e", "4a4654"]))
		"telha_verde":
			_telha(img, g._paleta(["1e4a26", "2c6634", "3a7e42", "58a05e"]))
		"faixa_brasa":
			_faixa(img, Color.html("ffe08a"), Color.html("ff5a14"))
		"faixa_verde":
			_faixa(img, Color.html("e4ffb8"), Color.html("5cc83c"))
		"cascata_lava":
			_cascata(img, rng, g._paleta(["c8300c", "ff6a14", "ffa628", "ffe27a"]), "fff4c0")
		"cascata_toxica":
			_cascata(img, rng, g._paleta(["3a8a1e", "5cbc2a", "8ce23e", "d0ff8a"]), "f0ffd0")
		"cascata_energia":
			_cascata(img, rng, g._paleta(["5a2a9a", "7a44c8", "a070f0", "dcc4ff"]), "f4ecff")
		"vidro_estufa":
			_vidro_estufa(img)
		"chama":
			_chama(img, rng)
		"tijolo_vulcanico":
			g._tijolos(
				img, rng, g._paleta(["5c1610", "6e1c14", "84261a", "46100c"]), Color.html("1c0a08")
			)
		"basalto_brasa":
			_basalto_brasa(g, img, rng)
		"tijolo_musgo":
			_tijolo_musgo(g, img, rng)
		"folhas_floridas":
			_folhas_floridas(g, img, rng)
		"tabuas_claras":
			g._tabuas_cor(
				img, rng, g._paleta(["c8a676", "d6b686", "e4c898", "aa8a5c"]), Color.html("7a5e3a")
			)


## Telhas em fiadas de 8 px, como a vermelha do Normal, em outra paleta
## [mais escuro, médio, claro, brilho].
static func _telha(img: Image, tons: Array[Color]) -> void:
	for y: int in range(L):
		var fiada: int = y / 8
		var dentro: int = y % 8
		for x: int in range(L):
			var u: int = posmod(x + (4 if fiada % 2 else 0), 8)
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


## Friso aceso: luz contínua do miolo à borda, juntas finas a cada 8 px.
static func _faixa(img: Image, miolo: Color, borda: Color) -> void:
	for y: int in range(L):
		for x: int in range(L):
			var cor: Color = miolo.lerp(borda, absf(y - 15.5) / 16.0)
			if x % 8 == 0:
				cor = cor.darkened(0.18)
			img.set_pixel(x, y, cor)


## Cortina vertical (emenda em cima e embaixo), como a cascata d'água.
static func _cascata(
	img: Image, rng: RandomNumberGenerator, tons: Array[Color], espuma: String
) -> void:
	var colunas := PackedFloat32Array()
	for x: int in range(L):
		colunas.append(rng.randf())
	for y: int in range(L):
		for x: int in range(L):
			var v: float = colunas[x] * 0.7 + 0.3 * sin((y + x * 7) * TAU / L) * 0.5 + 0.15
			var cor: Color = tons[clampi(int(v * 4.0), 0, 3)]
			if posmod(y + int(colunas[x] * 40.0), 11) == 0:
				cor = Color.html(espuma)
			img.set_pixel(x, y, cor)


## Vidro de estufa: caixilho verde-escuro em cruz (4 vidraças). Pedido 6 do
## F-012 (F0a parte 3): menos transparente e verde. Cada vidraça tem a metade
## em vidro verde fosco (opaco, mais claro no alto) e só uma janela livre de
## 8 x 8 no canto de cima (o shader descarta alpha < 0,5), com reflexo: cerca
## de 28% do tile deixa ver através (antes, 66%).
static func _vidro_estufa(img: Image) -> void:
	var caixilho := Color.html("2e5a34")
	var caixilho_claro := Color.html("4f8a52")
	var reflexo := Color.html("e4fff0")
	var fosco_alto := Color.html("9ee0a8")
	var fosco_baixo := Color.html("6cbc78")
	for y: int in range(L):
		for x: int in range(L):
			var borda: int = mini(mini(x, L - 1 - x), mini(y, L - 1 - y))
			if borda <= 1 or x == 15 or x == 16 or y == 15 or y == 16:
				img.set_pixel(
					x, y, caixilho if borda == 0 or x == 16 or y == 16 else caixilho_claro
				)
				continue
			## Vidraça: janela livre no canto de cima à esquerda, o resto fosco.
			var lx: int = x % 16
			var ly: int = y % 16
			if lx < 10 and ly < 10:
				continue
			var t: float = float(ly) / 15.0
			img.set_pixel(x, y, fosco_alto.lerp(fosco_baixo, t))
	for k: int in range(3, 9):
		img.set_pixel(k + 1, 12 - k, reflexo)
		img.set_pixel(k + 17, 28 - k, reflexo)


## Chama (forma cruz): língua de fogo de base larga, miolo amarelo e
## borda vermelha; fundo transparente.
static func _chama(img: Image, rng: RandomNumberGenerator) -> void:
	var cores: Array[Color] = [
		Color.html("c8200c"), Color.html("ff5a14"), Color.html("ffa628"), Color.html("fff0a0")
	]
	for y: int in range(6, L):
		var t: float = float(y - 6) / float(L - 7)  ## 0 no alto, 1 na base
		var meia: float = 1.0 + 11.0 * sqrt(t) + rng.randf_range(-0.6, 0.6)
		for x: int in range(L):
			var d: float = absf(x - 15.5) / meia
			if d > 1.0:
				continue
			var nivel: int = clampi(int((1.0 - d) * 3.2 + t * 0.8), 0, 3)
			img.set_pixel(x, y, cores[nivel])


## Basalto com rachaduras de brasa (o brilho próprio vem do bloco).
static func _basalto_brasa(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	g._pintar_ruido(img, rng, g._paleta(["2a2426", "352e30", "443b3c", "1c1819"]))
	for i: int in range(4):
		var p := Vector2i(rng.randi_range(0, L - 1), rng.randi_range(0, L - 1))
		for passo: int in range(rng.randi_range(10, 18)):
			g._ponto(img, p.x, p.y, Color.html("ff7a1e") if passo % 3 else Color.html("ffd24a"))
			p += Vector2i(rng.randi_range(-1, 1), 1 if rng.randf() < 0.6 else 0)


## Tijolo de pedra com musgo escorrendo das juntas (Planta).
static func _tijolo_musgo(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	g._tijolos(img, rng, g._paleta(["8a8e84", "9ea294", "b2b6a8", "70746a"]), Color.html("4c5046"))
	var verdes: Array[Color] = g._paleta(["3f7a2c", "4f9436", "6aae48", "2f5e22"])
	var n: PackedFloat32Array = g._ruido(rng, 8)
	for y: int in range(L):
		for x: int in range(L):
			if n[y * L + x] > 0.58:
				img.set_pixel(x, y, verdes[(x + y) % 4])


## Folhagem com flores rosas e brancas (jardins suspensos).
static func _folhas_floridas(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	g._pintar_ruido(img, rng, g._paleta(["2f7a2c", "3f9a36", "5cba48", "245f22"]))
	for i: int in range(7):
		var cx: int = rng.randi_range(0, L - 1)
		var cy: int = rng.randi_range(0, L - 1)
		var petala := Color.html("ff8fc4") if i % 3 else Color.html("fff4fa")
		for d: Vector2i in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
			g._ponto(img, cx + d.x, cy + d.y, petala)
		g._ponto(img, cx, cy, Color.html("ffd447"))
