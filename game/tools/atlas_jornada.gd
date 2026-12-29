extends RefCounted
## Tiles dos temas das zonas 3-18 da jornada (frente MUNDO, ADR-061), à parte
## de gerar_atlas.gd para o arquivo caber no limite de linhas. "g" é o gerador:
## de lá vêm as texturas-base (terra, pedra lisa, tijolos) e as utilidades.

const L: int = AtlasBlocos.LADO
const NOMES: Array[String] = [
	"basalto",
	"magma",
	"neve_topo",
	"neve_lado",
	"grama_escura_topo",
	"grama_escura_lado",
	"lodo_toxico",
	"arenito",
	"marmore",
	"placa_metal",
	"painel_energia",
	"cristal_rosa",
	"cristal_ametista",
	"ardosia",
	"tatame",
	"nuvem",
]


static func desenhar(g: Object, nome: String, img: Image, rng: RandomNumberGenerator) -> void:
	match nome:
		"basalto":
			_pedra_cor(g, img, rng, g._paleta(["3a3436", "47403f", "5a5150", "2a2527"]), "1c1819")
		"magma":
			_magma(g, img, rng)
		"neve_topo":
			_neve(g, img, rng)
		"neve_lado":
			g._terra(img, rng)
			_franja_cor(g, img, rng, g._paleta(["e8f1f8", "f4f9fd", "ffffff", "c8d8e6"]))
		"grama_escura_topo":
			g._pintar_ruido(img, rng, g._paleta(["24452c", "2d5536", "3a6a43", "1a3420"]))
			_salpicar(g, img, rng, 18, Color.html("4f8a5a"))
		"grama_escura_lado":
			g._terra(img, rng)
			_franja_cor(g, img, rng, g._paleta(["24452c", "2d5536", "3a6a43", "1a3420"]))
		"lodo_toxico":
			_lodo(g, img, rng)
		"arenito":
			_arenito(g, img, rng)
		"marmore":
			_marmore(g, img, rng)
		"placa_metal":
			_placa_metal(g, img, rng)
		"painel_energia":
			_painel_energia(g, img, rng)
		"cristal_rosa":
			_cristal(g, img, rng, g._paleta(["e87ab8", "f59ccd", "ffd0ea", "b8508c"]))
		"cristal_ametista":
			_cristal(g, img, rng, g._paleta(["7a4bc8", "9566e0", "c9a8ff", "54309a"]))
		"ardosia":
			g._tijolos(
				img, rng, g._paleta(["3c4150", "454b5c", "565d70", "2e3240"]), Color.html("1e2029")
			)
		"tatame":
			_tatame(g, img, rng)
		"nuvem":
			g._pintar_ruido(img, rng, g._paleta(["e6edf5", "f0f5fa", "ffffff", "d2dce8"]))


static func _salpicar(
	g: Object, img: Image, rng: RandomNumberGenerator, quantos: int, cor: Color
) -> void:
	for i: int in range(quantos):
		g._ponto(img, rng.randi_range(0, L - 1), rng.randi_range(0, L - 1), cor)


static func _pedra_cor(
	g: Object, img: Image, rng: RandomNumberGenerator, paleta: Array[Color], risco: String
) -> void:
	## Mesma pedra com relevo do bloco "pedra", em outra paleta (basalto).
	var n: PackedFloat32Array = g._fbm(rng)
	for y: int in range(L):
		for x: int in range(L):
			var v: float = n[y * L + x]
			var relevo: float = v - n[posmod(y + 1, L) * L + posmod(x + 1, L)]
			img.set_pixel(x, y, g._tom(paleta, clampf((v - 0.25) * 1.6 + relevo * 4.0, 0.0, 0.999)))
	for i: int in range(4):
		var p := Vector2i(rng.randi_range(0, L - 1), rng.randi_range(0, L - 1))
		for passo: int in range(rng.randi_range(6, 12)):
			g._ponto(img, p.x, p.y, Color.html(risco))
			p += Vector2i(rng.randi_range(-1, 1), 1 if rng.randf() < 0.6 else 0)


static func _franja_cor(
	g: Object, img: Image, rng: RandomNumberGenerator, tons: Array[Color]
) -> void:
	## Como a franja de grama, em outra cor (neve, grama escura).
	var alturas: PackedFloat32Array = g._ruido(rng, 8)
	for x: int in range(L):
		var fundo: int = 5 + int(alturas[x] * 6.0)
		for y: int in range(fundo):
			var cor: Color = tons[1] if (x + y) % 3 else tons[0]
			if y == 0:
				cor = tons[2]
			elif y == fundo - 1:
				cor = tons[3]
			img.set_pixel(x, y, cor)


static func _magma(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	## Crosta escura com veios incandescentes (o brilho próprio vem do bloco).
	var n: PackedFloat32Array = g._fbm(rng)
	for y: int in range(L):
		for x: int in range(L):
			var v: float = n[y * L + x]
			var cor := Color.html("3a1a12")
			if v > 0.62:
				cor = Color.html("ffd24a")
			elif v > 0.55:
				cor = Color.html("ff8a1e")
			elif v > 0.47:
				cor = Color.html("d2401a")
			elif v > 0.4:
				cor = Color.html("6a2214")
			img.set_pixel(x, y, cor)


static func _neve(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	g._pintar_ruido(img, rng, g._paleta(["e8f1f8", "f4f9fd", "ffffff", "cfdeea"]))
	_salpicar(g, img, rng, 10, Color.html("b8d4ec"))
	_salpicar(g, img, rng, 8, Color.html("ffffff"))


static func _lodo(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	## Lama roxa do pântano com bolhas claras.
	g._pintar_ruido(img, rng, g._paleta(["5a2f6e", "6c3a84", "8450a0", "40204f"]))
	for i: int in range(6):
		g._bolha(
			img,
			rng.randi_range(0, L - 1),
			rng.randi_range(0, L - 1),
			rng.randf_range(1.0, 2.0),
			g._paleta(["a46cc4", "c08ade", "e4c4f4", "7a4496"])
		)


static func _arenito(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	## Camadas horizontais de arenito avermelhado (cânions).
	var tons: Array[Color] = g._paleta(["c0703e", "d2834a", "e3a066", "a45a30"])
	var n: PackedFloat32Array = g._fbm(rng)
	for y: int in range(L):
		for x: int in range(L):
			var camada: float = sin((y + n[y * L + x] * 3.0) * TAU / 10.0) * 0.25
			var v: float = n[y * L + x] * 0.6 + 0.3 + camada
			img.set_pixel(x, y, g._tom(tons, clampf(v, 0.0, 0.999)))


static func _marmore(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	## Mármore claro com veios lilás (ruínas do Jardim dos Sonhos).
	g._pedra_lisa(img, rng, g._paleta(["e6e2ee", "f0edf6", "fbfaff", "cfc8de"]))
	for i: int in range(3):
		var p := Vector2i(rng.randi_range(0, L - 1), rng.randi_range(0, L - 1))
		for passo: int in range(14):
			g._ponto(img, p.x, p.y, Color.html("b49ad6"))
			p += Vector2i(1, rng.randi_range(-1, 1))


static func _placa_metal(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	## Chapa de aço escovado com rebites nos cantos.
	var n: PackedFloat32Array = g._ruido(rng, 16)
	for y: int in range(L):
		for x: int in range(L):
			var v: float = 0.55 + n[y * L + x] * 0.2 + sin(y * 1.7) * 0.03
			var cor := Color.html("8a929e").lerp(Color.html("c4ccd6"), v)
			var borda: int = mini(mini(x, L - 1 - x), mini(y, L - 1 - y))
			if borda == 0:
				cor = Color.html("5c636e")
			img.set_pixel(x, y, cor)
	for c: Vector2i in [
		Vector2i(3, 3), Vector2i(L - 4, 3), Vector2i(3, L - 4), Vector2i(L - 4, L - 4)
	]:
		g._ponto(img, c.x, c.y, Color.html("e8eef4"))
		g._ponto(img, c.x + 1, c.y + 1, Color.html("4a5059"))


static func _painel_energia(g: Object, img: Image, _rng: RandomNumberGenerator) -> void:
	## Painel escuro com trilhas de circuito acesas em amarelo elétrico.
	img.fill(Color.html("23262e"))
	for y: int in range(L):
		for x: int in range(L):
			var trilha: bool = (y % 8 == 3 and x % 16 < 12) or (x % 8 == 5 and y % 16 > 4)
			if trilha:
				img.set_pixel(x, y, Color.html("ffe14a"))
			elif mini(mini(x, L - 1 - x), mini(y, L - 1 - y)) == 0:
				img.set_pixel(x, y, Color.html("3a3f4c"))
	for c: Vector2i in [Vector2i(5, 3), Vector2i(13, 11), Vector2i(21, 19), Vector2i(29, 27)]:
		for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
			g._ponto(img, c.x + d.x, c.y + d.y, Color.html("fffbd0"))


static func _cristal(
	g: Object, img: Image, rng: RandomNumberGenerator, paleta: Array[Color]
) -> void:
	## Facetas diagonais com brilho (cristal rosa da Fada, ametista do Dragão).
	for y: int in range(L):
		for x: int in range(L):
			var faceta: int = posmod(x + y, 12) / 4 + posmod(x - y, 16) / 8
			img.set_pixel(x, y, paleta[clampi(faceta, 0, 2)] if faceta < 3 else paleta[3])
	for i: int in range(5):
		var p := Vector2i(rng.randi_range(0, L - 1), rng.randi_range(0, L - 1))
		g._ponto(img, p.x, p.y, Color.html("ffffff"))
		g._ponto(img, p.x + 1, p.y, paleta[2])


static func _tatame(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	## Tatame do dojo: palha clara em trama com borda verde-escura.
	g._pintar_ruido(img, rng, g._paleta(["c8b878", "d4c688", "e2d69c", "b0a062"]))
	for y: int in range(L):
		for x: int in range(L):
			if y % 3 == 0:
				img.set_pixel(x, y, img.get_pixel(x, y).darkened(0.06))
			if y < 3 or y > L - 4:
				img.set_pixel(x, y, Color.html("2f5a3a"))
