extends SceneTree
## Gera assets/textures/insignias.png: as 18 insígnias dos ginásios (10.7, D18)
## em pixel art própria 32 x 32 desenhada por código, numa grade de COLUNAS
## colunas na ordem do campo "indice" de data/campanha/insignias.json.
## Cada insígnia = silhueta da "forma" (contorno escuro, chanfro claro em cima e
## escuro embaixo, brilho) + o emblema do tipo desenhado por cima com contorno.
## Determinístico; não usa autoloads nem classes do jogo (roda com -s).
## Uso: godot --headless --path . -s res://tools/gerar_insignias.gd [-- --prancha=/caminho.png]

const ARQUIVO: String = "res://data/campanha/insignias.json"
const SAIDA: String = "res://assets/textures/insignias.png"
const L: int = 32
const COLUNAS: int = 6

## Emblemas: '#' cor do emblema (ganha contorno escuro automático), 'x' cor
## escura, 'o' cor da insígnia (recorte), '+' branco. Centralizados na forma.
const EMBLEMAS: Dictionary = {
	"estrela":
	[
		".......##.......",
		"......####......",
		"......####......",
		".....######.....",
		"################",
		".##############.",
		"..############..",
		"...##########...",
		"....########....",
		"....########....",
		"...####..####...",
		"...###....###...",
		"..###......###..",
		"..##........##..",
	],
	"gota":
	[
		".......##.......",
		"......####......",
		"......####......",
		".....######.....",
		"....########....",
		"...##########...",
		"...#+########...",
		"..##+#########..",
		"..##+#########..",
		"..###+########..",
		"..############..",
		"...##########...",
		"....########....",
		"......####......",
	],
	"raio":
	[
		"........#####...",
		".......#####....",
		"......#####.....",
		".....#####......",
		"....#####.......",
		"...###########..",
		"..###########...",
		"......#####.....",
		".....#####......",
		"....####........",
		"....###.........",
		"...###..........",
		"...##...........",
		"..##............",
	],
	"chama":
	[
		".......#........",
		"......##........",
		"......###.......",
		".....####...#...",
		".....#####..##..",
		"..#..######.##..",
		"..##.#########..",
		"..############..",
		".######o######..",
		".#####ooo#####..",
		".####ooooo####..",
		".####oo+oo####..",
		"..###o+++o###...",
		"...###+++###....",
		".....#####......",
	],
	"folha":
	[
		"...........####.",
		"........#######.",
		"......########..",
		".....######x##..",
		"....######x###..",
		"...######x####..",
		"...#####x####...",
		"..#####x#####...",
		"..####x#####....",
		"..###x#####.....",
		"..##x#####......",
		"...x####........",
		"..x.............",
		".x..............",
	],
	"asa":
	[
		"............##..",
		"..........####..",
		"........######..",
		"......#######...",
		"....########....",
		"..#########.....",
		".#xxxx####......",
		"###########.....",
		".#xxxx###.......",
		"..#######.......",
		"...xxx##........",
		"....###.........",
	],
	"rocha":
	[
		"......####......",
		"....###++###....",
		"...##+++####x...",
		"..##++####xx##..",
		"..#++###xx#####.",
		".##+###x########",
		".##############x",
		".##x###########x",
		"#####x####xx###x",
		"######x##x#####x",
		"########x######.",
		".############xx.",
		"..##########x...",
	],
	"floco":
	[
		".......##.......",
		"....#..##..#....",
		".....#.##.#.....",
		"..#...####...#..",
		"...#...##...#...",
		".#..##.##.##..#.",
		"..#..######..#..",
		"################",
		"..#..######..#..",
		".#..##.##.##..#.",
		"...#...##...#...",
		"..#...####...#..",
		".....#.##.#.....",
		"....#..##..#....",
		".......##.......",
	],
	"inseto":
	[
		".....#....#.....",
		"......#..#......",
		"......xxxx......",
		".....xxxxxx.....",
		".#..###xx###..#.",
		"..#####xx#####..",
		"...#xx#xx#xx#...",
		".#.#xx#xx#xx#.#.",
		"..#####xx#####..",
		".#.####xx####.#.",
		"...#xx#xx#xx#...",
		"....###xx###....",
		".....##xx##.....",
	],
	"montanha":
	[
		".....#..........",
		"....###.........",
		"...#####........",
		"...##+##x.......",
		"..##++##xx...#..",
		"..#######xx.###.",
		".########xxx##x#",
		".#########xx##xx",
		"###########x###x",
		"################",
	],
	"olho":
	[
		".....######.....",
		"...##########...",
		"..####xxxx####..",
		".####xxxxxx####.",
		"####xxx++xxx####",
		"####xxx++xxx####",
		".####xxxxxx####.",
		"..####xxxx####..",
		"...##########...",
		".....######.....",
	],
	"fantasma":
	[
		".....######.....",
		"....########....",
		"...##########...",
		"..############..",
		"..###xx##xx###..",
		"..###xx##xx###..",
		"..############..",
		"..#####xx#####..",
		"..#####xx#####..",
		"..############..",
		"..############..",
		"..############..",
		"..##.####.###...",
		"..#...##...#....",
	],
	"dragao":
	[
		"...........#....",
		"..........##.##.",
		".........######.",
		"......#########.",
		"....######x####.",
		"..#############.",
		"################",
		"#.+.+.##########",
		".........#######",
		"#.+.+.##########",
		"##############..",
		".############...",
	],
	"lua":
	[
		".....#####.....",
		"...#####.......",
		"..####.........",
		".####..........",
		".###........+..",
		"####.......+++.",
		"####........+..",
		"####...........",
		"####...........",
		".####..........",
		".#####.......#.",
		"..#######..###.",
		"...##########..",
		".....######....",
	],
	"fada":
	[
		".......#.......",
		".......#.......",
		"......###......",
		"......###......",
		".....#####.....",
		"...#########...",
		"###############",
		"...#########...",
		".....#####.....",
		"......###......",
		"..#...###...#..",
		".###...#...###.",
		"..#....#....#..",
	],
	"punho":
	[
		"...##.##.##.....",
		"..###x##x##x##..",
		"..###x##x##x###.",
		"..###x##x##x###.",
		"..############..",
		".#xxxxxxx#####..",
		".########x####..",
		".#############..",
		"..############..",
		"...##########...",
		"....########....",
		"....########....",
		"....########....",
	],
	"veneno":
	[
		"..........##....",
		".........#..#...",
		"..........##....",
		".......#........",
		"......###...##..",
		"......###..#..#.",
		".....#####..##..",
		"....#######.....",
		"...#########....",
		"...#+#######....",
		"...#+##xx###....",
		"...#########....",
		"....#######.....",
		".....#####......",
	],
	"porca":
	[
		".....######.....",
		"....########....",
		"...##########...",
		"..####xxxx####..",
		".####x....x####.",
		".###x......x###.",
		".###x......x###.",
		".####x....x####.",
		"..####xxxx####..",
		"...##########...",
		"....########....",
		".....######.....",
	],
}


func _initialize() -> void:
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	var linhas := ceili(dados.size() / float(COLUNAS))
	var folha := Image.create(COLUNAS * L, linhas * L, false, Image.FORMAT_RGBA8)
	for tipo: String in dados:
		var d: Dictionary = dados[tipo]
		var i := int(d["indice"])
		folha.blit_rect(desenhar(d), Rect2i(0, 0, L, L), Vector2i(i % COLUNAS * L, i / COLUNAS * L))
	var erro := folha.save_png(ProjectSettings.globalize_path(SAIDA))
	print("insignias: %d desenhadas -> %s (%s)" % [dados.size(), SAIDA, error_string(erro)])
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--prancha="):
			_salvar_prancha(folha, arg.trim_prefix("--prancha="))
	quit()


static func desenhar(d: Dictionary) -> Image:
	var forma := String(d["forma"])
	var base := Color(String(d["cor"]))
	var escura := Color(String(d["cor_escura"]))
	var img := Image.create(L, L, false, Image.FORMAT_RGBA8)
	var dentro: Array[bool] = []
	dentro.resize(L * L)
	for y in L:
		for x in L:
			dentro[y * L + x] = _dentro(forma, x + 0.5 - L / 2.0, y + 0.5 - L / 2.0)
	var contorno := escura.darkened(0.45)
	for y in L:
		for x in L:
			if not dentro[y * L + x]:
				continue
			var cor := base.lightened(0.18).lerp(base.darkened(0.15), y / float(L))
			if not _em(dentro, x - 1, y - 1) or not _em(dentro, x, y - 2):
				cor = base.lightened(0.45)  ## chanfro de luz em cima/esquerda
			if not _em(dentro, x + 1, y + 1) or not _em(dentro, x, y + 2):
				cor = escura  ## chanfro de sombra embaixo/direita
			if not (
				_em(dentro, x - 1, y)
				and _em(dentro, x + 1, y)
				and _em(dentro, x, y - 1)
				and _em(dentro, x, y + 1)
			):
				cor = contorno
			img.set_pixel(x, y, cor)
	_brilho(img, dentro)
	_emblema(img, d, forma)
	return img


static func _em(dentro: Array[bool], x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < L and y < L and dentro[y * L + x]


## Brilho: pequeno arco branco no alto à esquerda, só no miolo da forma.
static func _brilho(img: Image, dentro: Array[bool]) -> void:
	for p: Vector2i in [
		Vector2i(8, 7), Vector2i(9, 6), Vector2i(10, 6), Vector2i(7, 8), Vector2i(7, 9)
	]:
		var ok := true
		for v: Vector2i in [
			Vector2i(-2, 0), Vector2i(2, 0), Vector2i(0, -2), Vector2i(0, 2), Vector2i(-2, -2)
		]:
			ok = ok and _em(dentro, p.x + v.x, p.y + v.y)
		if ok:
			img.set_pixel(p.x, p.y, img.get_pixel(p.x, p.y).lerp(Color.WHITE, 0.8))


## Coordenadas centradas (-16..16); verdadeiro se o ponto está na silhueta.
static func _dentro(forma: String, x: float, y: float) -> bool:
	var r := Vector2(x, y).length()
	match forma:
		"circulo":
			return r <= 15.2
		"gota":
			if Vector2(x, y - 4.5).length() <= 10.8:
				return true
			return y >= -15.5 and y < 4.5 and absf(x) <= 10.8 * pow((y + 15.5) / 20.0, 1.3)
		"losango":
			return absf(x) / 14.5 + absf(y) / 15.8 <= 1.0
		"escudo":
			if y < -14.5 or absf(x) > 14.2:
				return false
			if y <= 1.0:
				return not (y < -11.5 and absf(x) > 11.0 + (y + 14.5))
			return absf(x) <= 14.2 * (1.0 - pow((y - 1.0) / 14.8, 2.0))
		"folha":
			var p := (x - y) * 0.7071
			var q := (x + y) * 0.7071
			return absf(q) <= 10.5 * (1.0 - pow(p / 21.5, 2.0)) and absf(p) <= 21.5
		"triangulo":
			return y >= -15.5 and y <= 13.5 and absf(x) <= 15.5 * (y + 15.5) / 29.0
		"triangulo_invertido":
			return y <= 15.5 and y >= -13.5 and absf(x) <= 15.5 * (15.5 - y) / 29.0
		"hexagono":
			return absf(x) <= 13.8 and absf(x) * 0.5774 + absf(y) <= 15.8
		"floco":
			var cima := y >= -15.8 and y <= 8.0 and absf(x) <= 13.8 * (y + 15.8) / 23.8
			var baixo := y <= 15.8 and y >= -8.0 and absf(x) <= 13.8 * (15.8 - y) / 23.8
			return cima or baixo
		"oval":
			return pow(x / 12.5, 2.0) + pow(y / 15.8, 2.0) <= 1.0
		"trapezio":
			return y >= -12.0 and y <= 15.5 and absf(x) <= 8.5 + 7.2 * (y + 12.0) / 27.5
		"lente":
			return absf(y) <= 12.5 * (1.0 - pow(x / 15.8, 2.0))
		"arco":
			if y < -2.0:
				return Vector2(x, y + 2.0).length() <= 13.8
			if absf(x) > 13.8:
				return false
			var dente := int(floor((x + 16.0) / 4.6)) % 2 == 0
			return y <= (15.5 if dente else 11.5)
		"pentagono":
			var cy := y - 1.5
			for k in 5:
				var a := -PI / 2.0 + TAU * (k + 0.5) / 5.0
				if x * cos(a) + cy * sin(a) > 13.6:
					return false
			return true
		"quadrado":
			var dx := maxf(absf(x) - 9.5, 0.0)
			var dy := maxf(absf(y) - 9.5, 0.0)
			return Vector2(dx, dy).length() <= 5.0
		"coracao":
			var hx := x / 12.5
			var hy := -(y - 0.5) / 12.5
			return pow(hx * hx + hy * hy - 1.0, 3.0) - hx * hx * pow(hy, 3.0) <= 0.0
		"octogono":
			return absf(x) <= 15.2 and absf(y) <= 15.2 and absf(x) + absf(y) <= 21.0
		"engrenagem":
			var dente := fposmod(atan2(y, x) * 8.0 / TAU + 0.25, 1.0) < 0.5
			return r <= (15.6 if dente else 12.4)
	return r <= 15.0


static func _emblema(img: Image, d: Dictionary, forma: String) -> void:
	var arte: Array = EMBLEMAS[String(d["emblema"])]
	var cor := Color(String(d["cor_emblema"]))
	var escura := Color(String(d["cor_escura"]))
	var base := Color(String(d["cor"]))
	var h := arte.size()
	var w := 0
	for linha: String in arte:
		w = maxi(w, linha.length())
	var centro := Vector2(16, 16)
	match forma:
		"gota":
			centro.y = 19
		"triangulo":
			centro.y = 21
		"triangulo_invertido":
			centro.y = 12
		"trapezio":
			centro.y = 18
		"coracao":
			centro.y = 15
	var x0 := int(round(centro.x - w / 2.0))
	var y0 := int(round(centro.y - h / 2.0))
	var cheio := func(cx: int, cy: int) -> bool:
		if cy < 0 or cy >= h or cx < 0:
			return false
		var linha: String = arte[cy]
		return cx < linha.length() and linha[cx] != "."
	## Contorno do emblema primeiro (8-vizinhança), depois o preenchimento.
	for cy in range(-1, h + 1):
		for cx in range(-1, w + 1):
			if cheio.call(cx, cy):
				continue
			for v: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if cheio.call(cx + v.x, cy + v.y):
					_pintar(img, x0 + cx, y0 + cy, escura.darkened(0.35))
					break
	for cy in h:
		var linha: String = arte[cy]
		for cx in linha.length():
			var c: String = linha[cx]
			var cor_px := Color.TRANSPARENT
			match c:
				"#":
					cor_px = (
						cor
						if cy > 0 and arte[cy - 1].length() > cx and arte[cy - 1][cx] != "."
						else cor.lightened(0.3)
					)
				"x":
					cor_px = escura
				"o":
					cor_px = base
				"+":
					cor_px = Color.WHITE
			if cor_px.a > 0.0:
				_pintar(img, x0 + cx, y0 + cy, cor_px)


static func _pintar(img: Image, x: int, y: int, cor: Color) -> void:
	if x >= 0 and y >= 0 and x < L and y < L:
		img.set_pixel(x, y, cor)


## Prancha de revisão: cada insígnia ampliada ×6, colorida e como silhueta
## bloqueada (como a tela mostra), sobre fundo cinza.
static func _salvar_prancha(folha: Image, caminho: String) -> void:
	var z := 6
	var n := (folha.get_width() / L) * (folha.get_height() / L)
	var cel := L * z + 8
	var prancha := Image.create(
		COLUNAS * cel * 2, ceili(n / float(COLUNAS)) * cel, false, Image.FORMAT_RGBA8
	)
	prancha.fill(Color(0.32, 0.33, 0.38))
	for i in n:
		var origem := Vector2i(i % COLUNAS * L, i / COLUNAS * L)
		for y in L:
			for x in L:
				var c := folha.get_pixelv(origem + Vector2i(x, y))
				if c.a <= 0.0:
					continue
				var sil := Color(0.12, 0.12, 0.15)
				for yy in z:
					for xx in z:
						prancha.set_pixel(
							i % COLUNAS * cel + 4 + x * z + xx,
							i / COLUNAS * cel + 4 + y * z + yy,
							c
						)
						prancha.set_pixel(
							(COLUNAS + i % COLUNAS) * cel + 4 + x * z + xx,
							i / COLUNAS * cel + 4 + y * z + yy,
							sil
						)
	prancha.save_png(caminho)
	print("prancha -> %s" % caminho)
