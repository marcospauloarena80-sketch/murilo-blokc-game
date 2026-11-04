extends RefCounted
## Tiles do mobiliário das salas do Ginásio Normal (expansão, ADR-053), à parte
## de gerar_atlas.gd para o arquivo caber no limite de linhas. "g" é o gerador:
## de lá vêm as texturas-base (armário, pedra lisa, tábuas, lã e paletas).

const L: int = AtlasBlocos.LADO
const NOMES: Array[String] = [
	"armario_emblema",
	"espelho",
	"pia",
	"toalha",
	"prateleira_bolas",
	"cabide",
	"maquina_cura",
	"maquina_venda",
	"cruz",
	"seta",
]


static func desenhar(g: Object, nome: String, img: Image, rng: RandomNumberGenerator) -> void:
	match nome:
		"armario_emblema":
			_armario_emblema(g, img, rng)
		"espelho":
			_espelho(g, img, rng)
		"pia":
			_pia(g, img, rng)
		"toalha":
			_toalha(g, img, rng)
		"prateleira_bolas":
			_prateleira_bolas(g, img, rng)
		"cabide":
			_cabide(g, img, rng)
		"maquina_cura":
			_maquina_cura(g, img, rng)
		"maquina_venda":
			_maquina_venda(g, img, rng)
		"cruz":
			_cruz(g, img, rng)
		"seta":
			_seta(g, img, rng)


## Disco do símbolo do ginásio (metade vermelha em cima, faixa e botão) em (cx, cy).
static func _simbolo(img: Image, cx: float, cy: float, raio: float) -> void:
	for y: int in range(L):
		for x: int in range(L):
			var d := Vector2(x + 0.5 - cx, y + 0.5 - cy)
			var r := d.length()
			if r > raio:
				continue
			var cor := Color.html("d8302f") if d.y < 0.0 else Color.html("f2f2ee")
			if r > raio - 1.2 or absf(d.y) < 1.0 or r < raio * 0.36:
				cor = Color.html("1c1c1c")
			if r < raio * 0.24:
				cor = Color.html("f2f2ee")
			img.set_pixel(x, y, cor)


static func _armario_emblema(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	## Armário vermelho do vestiário com o símbolo na porta.
	g._armario(img, rng)
	_simbolo(img, 16.0, 24.0, 5.0)


static func _espelho(_g: Object, img: Image, _rng: RandomNumberGenerator) -> void:
	## Espelho com moldura acesa (camarim do vestiário).
	for y: int in range(L):
		for x: int in range(L):
			var borda: int = mini(mini(x, L - 1 - x), mini(y, L - 1 - y))
			var cor: Color
			if borda < 3:
				cor = Color.html("ffd27a") if (x + y) % 6 < 3 else Color.html("ffb348")
			else:
				cor = Color.html("cfe3ea").lerp(Color.html("8fb3c2"), float(y) / L)
				if absi(x - y) < 2 or absi(x - y - 8) < 1:
					cor = Color.html("f4fbff")
			img.set_pixel(x, y, cor)


static func _pia(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	## Bancada branca com cuba e torneira (vista de lado e de cima).
	g._pedra_lisa(img, rng, g._paleta(["e9e7e2", "f2f0ec", "dcd9d2", "f8f7f4"]))
	for y: int in range(10, 26):
		for x: int in range(6, 26):
			if Vector2((x - 15.5) / 10.0, (y - 17.5) / 8.0).length() < 1.0:
				img.set_pixel(x, y, Color.html("b9c4cc"))
	for y: int in range(4, 12):
		img.set_pixel(15, y, Color.html("8a9299"))
		img.set_pixel(16, y, Color.html("c6cdd3"))
	for x: int in range(15, 21):
		img.set_pixel(x, 4, Color.html("8a9299"))


static func _toalha(_g: Object, img: Image, _rng: RandomNumberGenerator) -> void:
	## Pilha de toalhas brancas com listras vermelhas.
	for y: int in range(L):
		for x: int in range(L):
			var cor := Color.html("f4f2ee")
			if y % 8 >= 5:
				cor = Color.html("c8282d")
			if y % 8 == 7 or x == 0 or x == L - 1:
				cor = Color.html("b8b2aa")
			img.set_pixel(x, y, cor)


static func _prateleira_bolas(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	## Prateleira de madeira com fileiras de bolas (loja e vestiário).
	g._tabuas_cor(
		img, rng, g._paleta(["4e3420", "5c3e26", "6e4c30", "3e2818"]), Color.html("26180c")
	)
	for fileira: int in range(2):
		for i: int in range(4):
			_simbolo(img, 4.5 + i * 8.0, 8.5 + fileira * 16.0, 3.6)
		for x: int in range(L):
			img.set_pixel(x, 13 + fileira * 16, Color.html("ffd27a"))


static func _cabide(_g: Object, img: Image, _rng: RandomNumberGenerator) -> void:
	## Arara com camisas e mochila (lado direito da loja da referência).
	for y: int in range(L):
		for x: int in range(L):
			img.set_pixel(x, y, Color.html("3a2a1c"))
	for x: int in range(L):
		img.set_pixel(x, 3, Color.html("9a9aa8"))
	var cores: Array[String] = ["f2f2ee", "c8282d", "f2f2ee"]
	for i: int in range(3):
		var x0: int = 2 + i * 10
		for y: int in range(5, 20):
			for x: int in range(x0, x0 + 8):
				var manga: bool = y < 9 or (x > x0 and x < x0 + 7)
				if manga:
					img.set_pixel(x, y, Color.html(cores[i]))
		img.set_pixel(x0 + 4, 9, Color.html("c8282d") if i != 1 else Color.html("f2f2ee"))
	for y: int in range(22, 31):
		for x: int in range(9, 23):
			img.set_pixel(x, y, Color.html("b8262b") if y > 24 else Color.html("8e1b20"))
	_simbolo(img, 16.0, 27.0, 2.6)


static func _maquina_cura(_g: Object, img: Image, _rng: RandomNumberGenerator) -> void:
	## Máquina de recuperação: cápsula de vidro azul acesa com o símbolo dentro.
	for y: int in range(L):
		for x: int in range(L):
			var borda: int = mini(mini(x, L - 1 - x), mini(y, L - 1 - y))
			var cor := (
				Color.html("e8e8ee")
				if borda < 3
				else Color.html("6fc3ff").lerp(Color.html("2f7fd6"), float(y) / L)
			)
			if borda >= 3 and (x + y) % 7 == 0:
				cor = cor.lightened(0.2)
			img.set_pixel(x, y, cor)
	_simbolo(img, 16.0, 16.0, 7.0)


static func _maquina_venda(_g: Object, img: Image, _rng: RandomNumberGenerator) -> void:
	## Máquina de venda vermelha com garrafas atrás do vidro.
	for y: int in range(L):
		for x: int in range(L):
			var cor := Color.html("c8282d")
			if x >= 3 and x <= 22 and y >= 3 and y <= 28:
				cor = Color.html("cfe3ea") if (y - 3) % 7 == 0 else Color.html("1e2a33")
				if (y - 3) % 7 > 1 and (x - 3) % 5 in [1, 2]:
					var garrafas: Array[String] = ["5fb3ff", "ff7a7a", "8be08b", "ffd27a"]
					cor = Color.html(garrafas[((x - 3) / 5) % 4])
			elif x >= 25 and x <= 28 and y >= 8 and y <= 18:
				cor = Color.html("1c1c1c") if y % 3 == 0 else Color.html("e6e6e6")
			img.set_pixel(x, y, cor)


static func _cruz(_g: Object, img: Image, _rng: RandomNumberGenerator) -> void:
	## Placa branca com a cruz vermelha do atendimento, com borda acesa.
	for y: int in range(L):
		for x: int in range(L):
			var borda: int = mini(mini(x, L - 1 - x), mini(y, L - 1 - y))
			var cor := Color.html("f4f2ee")
			if borda < 2:
				cor = Color.html("ffd27a")
			elif (
				(absi(x - 15) <= 3 or absi(y - 15) <= 3)
				and absi(x - 15) <= 10
				and absi(y - 15) <= 10
			):
				cor = Color.html("d8302f")
			img.set_pixel(x, y, cor)


static func _seta(g: Object, img: Image, rng: RandomNumberGenerator) -> void:
	## Tapete vermelho com divisa branca: o percurso começa aqui e vai para cima.
	g._la(img, rng, g._paleta(["b8262b", "c8302f", "a82126", "d03a36"]))
	for y: int in range(L):
		for x: int in range(L):
			var dx: int = absi(x - 15)
			var v: int = y - 6 - dx
			if (v >= 0 and v < 5) or (v >= 10 and v < 15):
				if dx < 12:
					img.set_pixel(x, y, Color.html("f4f2ee"))
