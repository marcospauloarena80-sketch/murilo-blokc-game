extends RefCounted
# gdlint: disable=max-file-lines,max-line-length
## Pixel art própria 32 x 32 dos itens do Cobblemon (W5, plano §10.1), desenhada
## por código a partir do campo "icone" de data/pokemon/itens_cobblemon.json
## (gerado por tools/pokemon/gerar_itens.py): {"forma", "cores", "v", ...}.
## Cada família tem uma silhueta própria; variante (v) e cores dão o detalhe de
## cada item. Formas são pintadas como máscaras e sombreadas (luz no alto à
## esquerda, sombra embaixo à direita); o contorno escuro vem de gerar_icones.gd.
## Nenhuma textura do Cobblemon é usada. Só para ferramenta (-s), sem autoloads.

const L: int = 32
const BRANCO := Color(1, 1, 1)
const MARROM := Color("6b4423")
const ESCURO := Color("2a2430")

## Símbolos 5 x 5 dos tipos (gemas): "#" pinta.
const GLIFOS: Dictionary = {
	"normal": [".###.", "#...#", "#...#", "#...#", ".###."],
	"fogo": ["..#..", ".##..", ".###.", "#####", ".###."],
	"agua": ["..#..", ".###.", "#####", "#####", ".###."],
	"planta": ["...##", "..###", ".###.", "###..", "#...."],
	"eletrico": ["..##.", ".##..", "#####", "..##.", ".##.."],
	"gelo": ["#.#.#", ".###.", "#####", ".###.", "#.#.#"],
	"lutador": [".###.", "#####", "#####", "####.", ".##.."],
	"venenoso": [".###.", "#.#.#", "#####", ".###.", ".#.#."],
	"terrestre": [".....", "..#..", ".###.", "#####", "#####"],
	"voador": ["#....", "##...", "####.", "#####", "..###"],
	"psiquico": [".###.", "#...#", "#.#.#", "#..#.", ".##.."],
	"inseto": ["#...#", ".###.", "#####", ".###.", "#.#.#"],
	"pedra": [".##..", "####.", "#####", "#####", ".###."],
	"fantasma": [".###.", "#.#.#", "#####", "#####", "#.#.#"],
	"dragao": ["#...#", "##.##", "#####", ".###.", "..#.."],
	"sombrio": [".###.", "##...", "#....", "##...", ".###."],
	"aco": [".###.", "#####", "##.##", "#####", ".###."],
	"fada": ["..#..", "..#..", "#####", ".#.#.", "#...#"],
}

# --- entrada -------------------------------------------------------------------


func desenhar(img: Image, spec: Dictionary) -> void:
	var cores: Array[Color] = []
	for h: Variant in spec.get("cores", []):
		cores.append(Color.html(String(h)))
	while cores.size() < 3:
		cores.append(cores[0].lightened(0.5) if not cores.is_empty() else Color.MAGENTA)
	var v := String(spec.get("v", ""))
	var forma := String(spec.get("forma", ""))
	var metodo := "_f_" + forma
	assert(has_method(metodo), "forma de ícone desconhecida: " + forma)
	match forma:
		"berry":
			_f_berry(
				img,
				cores[0],
				cores[1],
				Color.html(String(spec.get("folha", "3f8f2a"))),
				v,
				String(spec.get("padrao", ""))
			)
		"gema_tipo":
			_f_gema_tipo(img, cores[0], String(spec.get("tipo", "normal")))
		_:
			call(metodo, img, cores[0], cores[1], v)


# --- utilidades ----------------------------------------------------------------


func _camada() -> Image:
	return Image.create(L, L, false, Image.FORMAT_RGBA8)


func _p(img: Image, x: int, y: int, cor: Color) -> void:
	if x >= 0 and y >= 0 and x < L and y < L:
		img.set_pixel(x, y, cor)


func _sobre(img: Image, x: int, y: int, cor: Color) -> void:
	## Pinta só onde já há desenho (detalhes não vazam da silhueta).
	if x >= 0 and y >= 0 and x < L and y < L and img.get_pixel(x, y).a > 0.0:
		img.set_pixel(x, y, cor)


func _ret(img: Image, x0: int, y0: int, x1: int, y1: int, cor: Color) -> void:
	for y: int in range(y0, y1 + 1):
		for x: int in range(x0, x1 + 1):
			_p(img, x, y, cor)


func _elipse(img: Image, c: Vector2, rx: float, ry: float, cor: Color) -> void:
	for y: int in range(L):
		for x: int in range(L):
			var d := Vector2((x + 0.5 - c.x) / rx, (y + 0.5 - c.y) / ry)
			if d.length_squared() <= 1.0:
				img.set_pixel(x, y, cor)


func _disco(img: Image, c: Vector2, r: float, cor: Color) -> void:
	_elipse(img, c, r, r, cor)


func _linha(img: Image, a: Vector2, b: Vector2, esp: float, cor: Color) -> void:
	var passos: int = maxi(1, ceili(a.distance_to(b) * 2.0))
	for k: int in range(passos + 1):
		var p := a.lerp(b, float(k) / passos)
		if esp <= 1.0:
			_p(img, floori(p.x), floori(p.y), cor)
		else:
			_disco(img, p, esp / 2.0, cor)


func _poli(img: Image, pontos: Array, cor: Color) -> void:
	var pv := PackedVector2Array()
	for p: Variant in pontos:
		pv.append(Vector2(p[0], p[1]))
	for y: int in range(L):
		for x: int in range(L):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pv):
				img.set_pixel(x, y, cor)


func _anel(img: Image, c: Vector2, r_fora: float, r_dentro: float, cor: Color) -> void:
	for y: int in range(L):
		for x: int in range(L):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c)
			if d <= r_fora and d >= r_dentro:
				img.set_pixel(x, y, cor)


func _estrela(
	img: Image,
	c: Vector2,
	r_fora: float,
	r_dentro: float,
	pontas: int,
	cor: Color,
	giro: float = -PI / 2
) -> void:
	var pts: Array = []
	for i: int in range(pontas * 2):
		var r := r_fora if i % 2 == 0 else r_dentro
		var a := giro + i * PI / pontas
		pts.append([c.x + cos(a) * r, c.y + sin(a) * r])
	_poli(img, pts, cor)


func _pintar(img: Image, m: Image, cor: Color, luz: float = 0.4, sombra: float = 0.4) -> void:
	## Copia a máscara m na cor, com sombra embaixo/direita e luz em cima/esquerda.
	for y: int in range(L):
		for x: int in range(L):
			if m.get_pixel(x, y).a == 0.0:
				continue
			var c := cor
			if not _em(m, x + 1, y) or not _em(m, x, y + 1):
				c = cor.darkened(sombra)
			elif not _em(m, x - 1, y) or not _em(m, x, y - 1):
				c = cor.lightened(luz)
			elif not _em(m, x + 2, y + 2):
				c = cor.darkened(sombra * 0.45)
			elif not _em(m, x - 2, y - 2):
				c = cor.lightened(luz * 0.45)
			img.set_pixel(x, y, c)


func _em(m: Image, x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < L and y < L and m.get_pixel(x, y).a > 0.0


func _brilho(img: Image, x: int, y: int) -> void:
	_sobre(img, x, y, BRANCO)
	_sobre(img, x + 1, y, BRANCO.darkened(0.08))
	_sobre(img, x, y + 1, BRANCO.darkened(0.08))


func _caule_folha(img: Image, topo: Vector2, folha: Color) -> void:
	_linha(img, topo + Vector2(0, 4), topo, 1.6, MARROM)
	var m := _camada()
	_poli(
		m,
		[
			[topo.x + 1, topo.y + 1],
			[topo.x + 5, topo.y - 3],
			[topo.x + 9, topo.y - 2],
			[topo.x + 6, topo.y + 2]
		],
		BRANCO
	)
	_pintar(img, m, folha, 0.3, 0.3)


# --- frutas ----------------------------------------------------------------------


func _f_berry(img: Image, cor: Color, cor2: Color, folha: Color, v: String, padrao: String) -> void:
	var m := _camada()
	var topo := Vector2(16, 8)
	match v:
		"oval":
			_elipse(m, Vector2(16, 18), 8, 11, BRANCO)
		"gota":
			_disco(m, Vector2(16, 20.5), 8.5, BRANCO)
			_poli(m, [[16, 5], [8.5, 18], [23.5, 18]], BRANCO)
			topo = Vector2(16, 5)
		"pera":
			_disco(m, Vector2(16, 22), 8, BRANCO)
			_disco(m, Vector2(16, 12.5), 5.5, BRANCO)
			topo = Vector2(16, 7)
		"alongada":
			_linha(m, Vector2(9, 25), Vector2(14, 14), 9.0, BRANCO)
			_linha(m, Vector2(14, 14), Vector2(23, 7), 7.0, BRANCO)
			topo = Vector2(24, 5)
		"pimenta":
			_elipse(m, Vector2(16, 13), 8, 6, BRANCO)
			_poli(m, [[8.5, 13], [23.5, 13], [19, 27], [16, 30], [13, 24]], BRANCO)
			topo = Vector2(16, 7)
		"espinhosa":
			_disco(m, Vector2(16, 18), 8.5, BRANCO)
			for i: int in range(9):
				var a := i * TAU / 9 - PI / 2 + 0.35
				var base := Vector2(16, 18) + Vector2(cos(a), sin(a)) * 7.0
				var ponta := Vector2(16, 18) + Vector2(cos(a), sin(a)) * 12.5
				var lado := Vector2(-sin(a), cos(a)) * 2.4
				_poli(
					m,
					[
						[base.x + lado.x, base.y + lado.y],
						[ponta.x, ponta.y],
						[base.x - lado.x, base.y - lado.y]
					],
					BRANCO
				)
			topo = Vector2(16, 6)
		"estrela":
			_estrela(m, Vector2(16, 18), 12.5, 6.0, 5, BRANCO)
			topo = Vector2(16, 6)
		"cacho":
			## Cada bago sombreado à parte, de trás para a frente.
			for p: Vector2 in [
				Vector2(12, 13),
				Vector2(20, 13),
				Vector2(9, 20),
				Vector2(23, 20),
				Vector2(16, 18),
				Vector2(16, 25)
			]:
				var bago := _camada()
				_disco(bago, p, 4.4, BRANCO)
				_pintar(img, bago, cor, 0.4, 0.35)
				_p(img, int(p.x) - 2, int(p.y) - 2, cor2)
			topo = Vector2(16, 6)
		"coracao":
			_disco(m, Vector2(11.5, 15), 6.0, BRANCO)
			_disco(m, Vector2(20.5, 15), 6.0, BRANCO)
			_poli(m, [[5.8, 17], [26.2, 17], [16, 29]], BRANCO)
			topo = Vector2(16, 8)
		"coroa":
			_elipse(m, Vector2(16, 20), 8, 9.5, BRANCO)
		"cabaca":
			_elipse(m, Vector2(16, 18), 13, 10, BRANCO)
		"espiga":
			_elipse(m, Vector2(16, 17), 6.5, 12, BRANCO)
			topo = Vector2(16, 4)
		"sino":
			_elipse(m, Vector2(16, 14), 7, 8, BRANCO)
			_poli(m, [[9, 15], [23, 15], [25, 22], [28, 27], [4, 27], [7, 22]], BRANCO)
			for x: int in [7, 13, 19, 25]:
				_disco(m, Vector2(x, 27), 2.6, BRANCO)
			topo = Vector2(16, 6)
		"folhosa":
			## Corpo redondo envolto por três folhas largas da mesma cor.
			for f: Array in [
				[Vector2(16, 17), Vector2(6, 6)],
				[Vector2(16, 17), Vector2(26, 6)],
				[Vector2(16, 17), Vector2(16, 3)]
			]:
				var folha_m := _camada()
				_linha(folha_m, f[0], f[1], 7.0, BRANCO)
				_pintar(img, folha_m, cor.darkened(0.12), 0.3, 0.35)
				_linha(
					img,
					(f[0] as Vector2).lerp(f[1], 0.25),
					(f[1] as Vector2).lerp(f[0], 0.15),
					1.0,
					cor2
				)
			_elipse(m, Vector2(16, 21), 8.5, 8, BRANCO)
			topo = Vector2(16, 3)
		"flor":
			for i: int in range(5):
				var a := i * TAU / 5 - PI / 2
				_disco(m, Vector2(16, 17) + Vector2(cos(a), sin(a)) * 6.5, 5.0, BRANCO)
			topo = Vector2(16, 5)
		"dupla":
			_disco(m, Vector2(11, 20), 6.2, BRANCO)
			_disco(m, Vector2(21, 20), 6.2, BRANCO)
		"castanha":
			_disco(m, Vector2(16, 20), 9.0, BRANCO)
			_poli(m, [[9, 16], [16, 5], [23, 16]], BRANCO)
			topo = Vector2(16, 5)
		"raio":
			_poli(m, [[18, 3], [7, 18], [15, 18], [11, 30], [25, 13], [17, 13], [22, 3]], BRANCO)
			topo = Vector2(20, 3)
		_:  # redonda
			_disco(m, Vector2(16, 18.5), 10.0, BRANCO)
	_pintar(img, m, cor)
	_padrao_berry(img, cor, cor2, v, padrao)
	if v == "dupla":
		_linha(img, Vector2(10, 14), Vector2(16, 5), 1.4, MARROM)
		_linha(img, Vector2(22, 14), Vector2(16, 5), 1.4, MARROM)
		_caule_folha(img, Vector2(16, 4), folha)
	elif v == "coroa":
		var c := _camada()
		for i: int in range(5):
			var x := 9.0 + i * 3.5
			_poli(
				c, [[x - 2, 12], [x + (i - 2) * 1.2, 2.0 + absf(i - 2) * 1.5], [x + 2, 12]], BRANCO
			)
		_pintar(img, c, folha, 0.3, 0.3)
	elif v != "folhosa" and v != "raio":
		_caule_folha(img, topo, folha)
	if padrao != "brilho":
		_brilho(img, 10 if v != "alongada" else 8, 13 if v != "alongada" else 21)


func _padrao_berry(img: Image, cor: Color, cor2: Color, v: String, padrao: String) -> void:
	match padrao:
		"pontos":
			for p: Vector2i in [
				Vector2i(12, 15),
				Vector2i(19, 13),
				Vector2i(21, 20),
				Vector2i(14, 22),
				Vector2i(17, 26),
				Vector2i(9, 19),
				Vector2i(24, 16)
			]:
				_sobre(img, p.x, p.y, cor2)
				_sobre(img, p.x + 1, p.y, cor2.darkened(0.15))
		"listras":
			for x0: int in [10, 15, 20]:
				for y: int in range(L):
					var dx := int(round(sin(y * 0.35) * 1.0))
					_sobre(img, x0 + dx, y, cor2)
		"manchas":
			for p: Vector2 in [Vector2(13, 20), Vector2(20, 15), Vector2(19, 24)]:
				for y: int in range(-2, 3):
					for x: int in range(-2, 3):
						if x * x + y * y <= 4:
							_sobre(img, int(p.x) + x, int(p.y) + y, cor2)
		"xadrez":
			for y: int in range(L):
				for x: int in range(L):
					if (x + y) % 5 == 0 or (x - y + 40) % 5 == 0:
						_sobre(img, x, y, cor.darkened(0.3))
					elif (x + y) % 5 == 2 and (x - y + 40) % 5 == 2:
						_sobre(img, x, y, cor2)
		"ponta":
			for y: int in range(L):
				for x: int in range(L):
					if y < 12 and x > 17:
						_sobre(img, x, y, cor2)
		"coroinha":
			for x: int in range(13, 20):
				_sobre(img, x, 9, cor.darkened(0.45))
			for x: int in [13, 16, 19]:
				_p(img, x, 8, cor.darkened(0.45))
				_p(img, x, 7, cor.darkened(0.45))
		"brilho":
			_disco(img, Vector2(11.5, 13.5), 2.2, cor2)
			_brilho(img, 10, 12)
			_sobre(img, 20, 23, cor2)
		"onda":
			for x: int in range(L):
				var y := 18 + int(round(sin(x * 0.6) * 2.0))
				_sobre(img, x, y, cor2)
				_sobre(img, x, y + 1, cor2.darkened(0.1))
		"escamas":
			for y: int in range(10, 30, 4):
				for x: int in range(6 + (y / 4 % 2) * 2, 28, 4):
					_sobre(img, x, y, cor2)
					_sobre(img, x + 1, y + 1, cor2)
		"espiral":
			for i: int in range(40):
				var a := i * 0.4
				var r := 1.0 + i * 0.17
				_sobre(img, int(16 + cos(a) * r), int(18.5 + sin(a) * r), cor2)
		"pelos":
			for p: Vector2i in [
				Vector2i(11, 14),
				Vector2i(17, 12),
				Vector2i(22, 17),
				Vector2i(13, 21),
				Vector2i(19, 23),
				Vector2i(9, 18)
			]:
				_sobre(img, p.x, p.y, cor2)
				_sobre(img, p.x + 1, p.y - 1, cor2)
	if v == "espiga":
		for y: int in range(7, 29, 3):
			for x: int in range(11, 22, 3):
				_sobre(img, x, y, cor2)


func _f_apricorn(img: Image, cor: Color, _c2: Color, _v: String) -> void:
	var m := _camada()
	_disco(m, Vector2(16, 18.5), 10.5, BRANCO)
	_pintar(img, m, cor)
	## Tampa escura de cima com borda em ondinha, cabinho e folha.
	var tampa := cor.darkened(0.35) if cor.get_luminance() > 0.25 else cor.lightened(0.25)
	for x: int in range(L):
		var borda := 15 + int(round(sin(x * 0.9) * 1.2))
		for y: int in range(0, borda):
			_sobre(img, x, y, tampa if y > 9 else tampa.darkened(0.2))
		_sobre(img, x, borda, cor.lightened(0.35))
	_anel(img, Vector2(16, 11), 2.6, 1.4, tampa.darkened(0.4))
	_linha(img, Vector2(16, 9), Vector2(17, 4), 2.0, MARROM)
	_caule_folha(img, Vector2(17, 5), Color("3f8f2a"))
	_brilho(img, 10, 15)


func _f_folha_menta(img: Image, cor: Color, _c2: Color, _v: String) -> void:
	var m := _camada()
	_poli(m, [[5, 27], [8, 15], [15, 7], [26, 4], [24, 14], [17, 23]], BRANCO)
	_pintar(img, m, cor, 0.3, 0.35)
	_linha(img, Vector2(5, 27), Vector2(23, 7), 1.0, cor.darkened(0.35))
	for k: int in range(3):
		var b := Vector2(10 + k * 5, 21 - k * 5)
		_linha(img, b, b + Vector2(5, 1), 1.0, cor.darkened(0.25))
		_linha(img, b, b + Vector2(-1, -5), 1.0, cor.darkened(0.25))
	_linha(img, Vector2(3, 29), Vector2(6, 26), 1.4, Color("3f6f2a"))


func _f_menta(img: Image, sobe: Color, desce: Color, _v: String) -> void:
	## Raminho: duas folhas grandes da cor do atributo que sobe e uma pequena
	## da cor do que desce.
	_linha(img, Vector2(16, 30), Vector2(16, 6), 1.8, Color("3f6f2a"))
	var folhas := [
		[Vector2(16, 20), -1, 9.0, sobe],
		[Vector2(16, 13), 1, 9.0, sobe],
		[Vector2(16, 25), 1, 5.5, desce]
	]
	for f: Array in folhas:
		var base: Vector2 = f[0]
		var lado: int = f[1]
		var tam: float = f[2]
		var m := _camada()
		_poli(
			m,
			[
				[base.x, base.y],
				[base.x + lado * tam * 0.5, base.y - tam * 0.75],
				[base.x + lado * tam * 1.25, base.y - tam * 0.45],
				[base.x + lado * tam * 0.7, base.y + 1]
			],
			BRANCO
		)
		_pintar(img, m, f[3], 0.3, 0.35)
		_linha(
			img,
			base,
			base + Vector2(lado * tam * 0.9, -tam * 0.5),
			1.0,
			(f[3] as Color).darkened(0.3)
		)
	var topo := _camada()
	_poli(topo, [[16, 2], [13, 8], [16, 10], [19, 8]], BRANCO)
	_pintar(img, topo, sobe.lerp(desce, 0.3), 0.3, 0.3)


# --- doces, vitaminas --------------------------------------------------------------


func _f_doce_xp(img: Image, embalagem: Color, doce: Color, v: String) -> void:
	var tam := {"xs": 4.5, "s": 5.5, "m": 6.5, "l": 7.5, "xl": 8.5}.get(v, 6.0) as float
	var m := _camada()
	for lado: int in [-1, 1]:
		var b := 16.0 + lado * (tam + 0.5)
		var f := 16.0 + lado * (tam + 6.5)
		_poli(m, [[b, 16], [f, 16 - tam * 0.9], [f - lado, 16], [f, 16 + tam * 0.9]], BRANCO)
	_pintar(img, m, embalagem, 0.35, 0.35)
	var c := _camada()
	_elipse(c, Vector2(16, 16), tam + 1.5, tam, BRANCO)
	_pintar(img, c, doce)
	## Listras do doce: uma por tamanho (XS 1 ... XL 5).
	var n: int = {"xs": 1, "s": 2, "m": 3, "l": 4, "xl": 5}.get(v, 1)
	for k: int in range(n):
		var x := int(16 - (n - 1) + k * 2)
		for y: int in range(L):
			_sobre_cor(img, x, y, doce, doce.lightened(0.45))
	_brilho(img, int(16 - tam * 0.6), int(16 - tam * 0.55))


func _sobre_cor(img: Image, x: int, y: int, alvo: Color, cor: Color) -> void:
	## Pinta só pixels cuja cor está perto de "alvo" (detalhe dentro de uma peça).
	if x < 0 or y < 0 or x >= L or y >= L:
		return
	var atual := img.get_pixel(x, y)
	if atual.a > 0.0 and absf(atual.h - alvo.h) < 0.06 and absf(atual.v - alvo.v) < 0.45:
		img.set_pixel(x, y, cor)


func _f_doce_raro(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	for lado: int in [-1, 1]:
		_poli(
			m,
			[[16 + lado * 8, 16], [16 + lado * 15, 9], [16 + lado * 13, 16], [16 + lado * 15, 23]],
			BRANCO
		)
	_pintar(img, m, cor2, 0.3, 0.35)
	var c := _camada()
	_poli(c, [[16, 6], [24, 11], [24, 21], [16, 26], [8, 21], [8, 11]], BRANCO)
	_pintar(img, c, cor)
	## Facetas e estrelinha branca no meio.
	_linha(img, Vector2(16, 7), Vector2(16, 25), 1.0, cor.lightened(0.2))
	_linha(img, Vector2(9, 12), Vector2(23, 20), 1.0, cor.darkened(0.15))
	_estrela(img, Vector2(16, 16), 4.0, 1.6, 4, Color("fff8d0"), 0.0)
	_p(img, 16, 16, BRANCO)


func _f_doce_treino(img: Image, cor: Color, _c2: Color, v: String) -> void:
	var m := _camada()
	_ret(m, 8, 7, 23, 25, BRANCO)
	_disco(m, Vector2(8.5, 9.5), 2.5, BRANCO)
	_disco(m, Vector2(23.5, 9.5), 2.5, BRANCO)
	_ret(m, 6, 9, 25, 23, BRANCO)
	var base := cor if v == "sobe" else cor.darkened(0.25).lerp(Color("8a8a8a"), 0.35)
	_pintar(img, m, base)
	var seta := BRANCO if v == "sobe" else ESCURO
	if v == "sobe":
		_poli(img, [[16, 10], [22, 17], [18, 17], [18, 22], [14, 22], [14, 17], [10, 17]], seta)
	else:
		_poli(img, [[16, 22], [22, 15], [18, 15], [18, 10], [14, 10], [14, 15], [10, 15]], seta)
		_linha(img, Vector2(7, 12), Vector2(11, 16), 1.0, ESCURO)
		_linha(img, Vector2(11, 16), Vector2(9, 20), 1.0, ESCURO)
	_brilho(img, 8, 9)


func _f_doce_alcremie(img: Image, cor: Color, creme: Color, v: String) -> void:
	## Base de creme em espiral e o enfeite de cima que dá nome ao doce.
	var m := _camada()
	_elipse(m, Vector2(16, 25), 11, 4.5, BRANCO)
	_elipse(m, Vector2(16, 20.5), 8.5, 4, BRANCO)
	_elipse(m, Vector2(16, 16.5), 5.5, 3.5, BRANCO)
	_pintar(img, m, creme, 0.2, 0.15)
	for y: int in [23, 19]:
		_linha(img, Vector2(8, y), Vector2(24, y + 1), 1.0, creme.darkened(0.15))
	var t := _camada()
	match v:
		"morango":
			_poli(t, [[11, 7], [21, 7], [16, 16]], BRANCO)
			_disco(t, Vector2(16, 8), 5.0, BRANCO)
		"amor":
			_disco(t, Vector2(13, 8), 3.6, BRANCO)
			_disco(t, Vector2(19, 8), 3.6, BRANCO)
			_poli(t, [[9.5, 9], [22.5, 9], [16, 16]], BRANCO)
		"fruta":
			_disco(t, Vector2(16, 10), 5.0, BRANCO)
		"trevo":
			for p: Vector2 in [Vector2(13, 9), Vector2(19, 9), Vector2(16, 5)]:
				_disco(t, p, 3.4, BRANCO)
		"flor":
			for i: int in range(5):
				var a := i * TAU / 5 - PI / 2
				_disco(t, Vector2(16, 9) + Vector2(cos(a), sin(a)) * 3.5, 2.6, BRANCO)
		"estrela":
			_estrela(t, Vector2(16, 9), 7.0, 3.0, 5, BRANCO)
		"laco":
			_poli(t, [[16, 10], [8, 5], [8, 15]], BRANCO)
			_poli(t, [[16, 10], [24, 5], [24, 15]], BRANCO)
			_disco(t, Vector2(16, 10), 2.4, BRANCO)
	_pintar(img, t, cor, 0.35, 0.35)
	match v:
		"morango":
			for p: Vector2i in [
				Vector2i(14, 9), Vector2i(18, 10), Vector2i(16, 12), Vector2i(13, 6)
			]:
				_sobre(img, p.x, p.y, Color("ffe080"))
			_ret(img, 14, 2, 18, 3, Color("3f8f2a"))
		"fruta":
			_ret(img, 15, 4, 16, 5, Color("3f8f2a"))
		"trevo":
			_linha(img, Vector2(16, 10), Vector2(17, 15), 1.0, Color("2a6a2a"))
		"flor":
			_disco(img, Vector2(16, 9), 1.6, Color("f8f0a0"))
	_brilho(img, 11, 23)


func _f_vitamina(img: Image, cor: Color, tampa: Color, v: String) -> void:
	var m := _camada()
	_ret(m, 9, 9, 22, 28, BRANCO)
	_disco(m, Vector2(10.5, 10.5), 2, BRANCO)
	_disco(m, Vector2(20.5, 10.5), 2, BRANCO)
	_pintar(img, m, cor)
	var t := _camada()
	_ret(t, 11, 3, 20, 8, BRANCO)
	_pintar(img, t, tampa if v == "pp" else Color("e8e8f0"), 0.3, 0.35)
	## Rótulo branco com a marca: cruz (vitamina) ou "PP".
	_ret(img, 10, 15, 21, 23, Color("f8f8f4"))
	_ret(img, 10, 23, 21, 23, Color("c8c8c0"))
	if v == "pp":
		for x0: int in [12, 17]:
			_ret(img, x0, 16, x0, 21, cor.darkened(0.2))
			_ret(img, x0, 16, x0 + 2, 16, cor.darkened(0.2))
			_ret(img, x0 + 2, 16, x0 + 2, 18, cor.darkened(0.2))
			_ret(img, x0, 18, x0 + 2, 18, cor.darkened(0.2))
	else:
		_ret(img, 15, 16, 16, 22, cor.darkened(0.15))
		_ret(img, 12, 18, 19, 19, cor.darkened(0.15))
	_ret(img, 11, 11, 11, 13, BRANCO)


func _f_mochi(img: Image, recheio: Color, _c2: Color, v: String) -> void:
	var m := _camada()
	_elipse(m, Vector2(16, 19), 12, 9, BRANCO)
	_pintar(img, m, Color("f6f2ea"), 0.15, 0.2)
	var r := _camada()
	_elipse(r, Vector2(16, 15.5), 6, 3.5, BRANCO)
	if v == "recomeco":
		var arco: Array[Color] = [
			Color("e0483c"), Color("f2c12e"), Color("4fd06a"), Color("3f6fe0"), Color("a050d8")
		]
		for i: int in range(arco.size()):
			_ret(img, 10 + i * 2, 13, 11 + i * 2, 17, arco[i])
	else:
		_pintar(img, r, recheio, 0.3, 0.3)
	_ret(img, 9, 26, 23, 26, Color("d8d0c0"))
	_brilho(img, 8, 15)


func _f_capsula(img: Image, cor: Color, cor2: Color, v: String) -> void:
	if v == "adesivo":
		var m := _camada()
		_ret(m, 6, 6, 25, 25, BRANCO)
		_pintar(img, m, Color("f0ece0"), 0.15, 0.25)
		_estrela(img, Vector2(16, 16), 8.0, 3.5, 5, cor)
		_estrela(img, Vector2(16, 16), 4.0, 1.8, 5, cor2)
		for p: Vector2i in [Vector2i(8, 8), Vector2i(23, 8), Vector2i(8, 23), Vector2i(23, 23)]:
			_p(img, p.x, p.y, Color("b8b0a0"))
		return
	var a := _camada()
	_linha(a, Vector2(9, 23), Vector2(16, 16), 9.0, BRANCO)
	_pintar(img, a, cor)
	var b := _camada()
	_linha(b, Vector2(16, 16), Vector2(23, 9), 9.0, BRANCO)
	_pintar(img, b, cor2)
	_linha(img, Vector2(12, 13), Vector2(19, 20), 1.0, ESCURO)
	_brilho(img, 20, 7)
	_brilho(img, 7, 20)


func _f_pena(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	_poli(m, [[6, 27], [9, 17], [15, 9], [24, 4], [27, 6], [22, 14], [14, 22]], BRANCO)
	_pintar(img, m, cor, 0.35, 0.35)
	_linha(img, Vector2(4, 29), Vector2(25, 5), 1.0, cor.lightened(0.6) if v != "fada" else cor2)
	## Recortes da pena.
	for p: Vector2i in [Vector2i(10, 20), Vector2i(18, 15), Vector2i(14, 12)]:
		_p(img, p.x, p.y, Color(0, 0, 0, 0))
		_p(img, p.x + 1, p.y + 1, Color(0, 0, 0, 0))
	if v == "fada":
		_estrela(img, Vector2(23, 22), 4.0, 1.5, 4, cor2, 0.0)


# --- gemas, fósseis, coleção --------------------------------------------------------


func _f_gema_tipo(img: Image, cor: Color, tipo: String) -> void:
	var m := _camada()
	_poli(m, [[10, 4], [22, 4], [28, 11], [28, 21], [22, 28], [10, 28], [4, 21], [4, 11]], BRANCO)
	_pintar(img, m, cor, 0.45, 0.4)
	## Mesa (face de cima) mais clara e facetas.
	_poli(
		img,
		[[11, 8], [21, 8], [24, 12], [24, 20], [21, 24], [11, 24], [8, 20], [8, 12]],
		cor.lightened(0.18)
	)
	_linha(img, Vector2(4, 11), Vector2(8, 12), 1.0, cor.lightened(0.4))
	_linha(img, Vector2(22, 28), Vector2(21, 24), 1.0, cor.darkened(0.35))
	_linha(img, Vector2(28, 21), Vector2(24, 20), 1.0, cor.darkened(0.35))
	var glifo: Array = GLIFOS.get(tipo, GLIFOS["normal"])
	var tinta := cor.darkened(0.55) if cor.get_luminance() > 0.55 else cor.lightened(0.7)
	for y: int in range(5):
		for x: int in range(5):
			if String(glifo[y])[x] == "#":
				_ret(img, 11 + x * 2, 11 + y * 2, 12 + x * 2, 12 + y * 2, tinta)
	_brilho(img, 10, 6)


func _laje(img: Image, cor: Color) -> void:
	var m := _camada()
	_poli(m, [[5, 9], [12, 4], [23, 5], [28, 12], [27, 23], [20, 28], [9, 27], [4, 19]], BRANCO)
	_pintar(img, m, cor, 0.25, 0.35)
	for p: Vector2i in [Vector2i(7, 12), Vector2i(25, 20), Vector2i(12, 25), Vector2i(22, 8)]:
		_sobre(img, p.x, p.y, cor.darkened(0.2))


func _f_fossil(img: Image, cor: Color, _c2: Color, v: String) -> void:
	if v == "ambar":
		var m := _camada()
		_disco(m, Vector2(16, 19), 9.5, BRANCO)
		_poli(m, [[16, 4], [8, 15], [24, 15]], BRANCO)
		_pintar(img, m, cor, 0.4, 0.35)
		## Mosquito preso no âmbar.
		var inseto := Color("4a2a10")
		_ret(img, 14, 18, 18, 19, inseto)
		_linha(img, Vector2(15, 18), Vector2(12, 15), 1.0, inseto)
		_linha(img, Vector2(17, 18), Vector2(20, 15), 1.0, inseto)
		_linha(img, Vector2(14, 19), Vector2(12, 22), 1.0, inseto)
		_linha(img, Vector2(18, 19), Vector2(20, 22), 1.0, inseto)
		_brilho(img, 11, 13)
		return
	_laje(img, cor)
	var o := cor.lightened(0.45)  # osso / concha clara
	var s := cor.darkened(0.45)  # sulco escuro
	match v:
		"helice":
			for i: int in range(90):
				var a := i * 0.22
				var r := 0.8 + i * 0.105
				_disco(img, Vector2(16 + cos(a) * r, 16 + sin(a) * r), 1.1, o)
			for i: int in range(90):
				var a := i * 0.22 + 0.6
				var r := 0.8 + i * 0.105
				_sobre(img, int(16 + cos(a) * r), int(16 + sin(a) * r), s)
		"domo":
			_elipse(img, Vector2(16, 18), 9, 7, o)
			_ret(img, 7, 18, 25, 19, s)
			for x: int in [11, 16, 21]:
				_linha(img, Vector2(x, 12), Vector2(x, 18), 1.0, s)
		"raiz":
			_disco(img, Vector2(16, 10), 3.5, o)
			for dx: int in [-6, -2, 2, 6]:
				_linha(img, Vector2(16, 12), Vector2(16 + dx, 25), 1.4, o)
		"garra":
			for k: int in range(3):
				var x := 10 + k * 6
				_linha(img, Vector2(x, 24), Vector2(x + 1, 13), 2.0, o)
				_linha(img, Vector2(x + 1, 13), Vector2(x + 4, 9), 1.4, o)
		"cranio":
			_elipse(img, Vector2(16, 14), 9, 7, o)
			_ret(img, 10, 18, 22, 23, o)
			_disco(img, Vector2(12, 14), 2.0, s)
			_disco(img, Vector2(20, 14), 2.0, s)
			for x: int in range(11, 22, 2):
				_p(img, x, 22, s)
		"armadura":
			_poli(img, [[8, 8], [24, 8], [24, 18], [16, 25], [8, 18]], o)
			_ret(img, 11, 12, 13, 13, s)
			_ret(img, 19, 12, 21, 13, s)
			_linha(img, Vector2(16, 9), Vector2(16, 23), 1.0, s)
		"casco":
			_elipse(img, Vector2(16, 16), 9, 8, o)
			for p: Vector2 in [
				Vector2(16, 16), Vector2(11, 13), Vector2(21, 13), Vector2(11, 19), Vector2(21, 19)
			]:
				_anel(img, p, 3.0, 2.0, s)
		"pluma":
			_linha(img, Vector2(8, 25), Vector2(24, 8), 1.0, s)
			for k: int in range(6):
				var b := Vector2(10, 23).lerp(Vector2(22, 10), k / 5.0)
				_linha(img, b, b + Vector2(-4, -3), 1.0, o)
				_linha(img, b, b + Vector2(3, 4), 1.0, o)
		"mandibula":
			_poli(img, [[7, 12], [25, 10], [25, 15], [10, 22]], o)
			for x: int in range(10, 25, 3):
				_p(img, x, 11, BRANCO)
				_p(img, x, 9, BRANCO)
				_p(img, x + 1, 10, BRANCO)
		"vela":
			_poli(img, [[7, 22], [12, 8], [17, 6], [24, 10], [26, 22]], o)
			for x: int in range(11, 25, 3):
				_linha(img, Vector2(x, 22), Vector2(x + 1, 9), 1.0, s)
		"ave":
			_disco(img, Vector2(11, 12), 3.5, o)
			_poli(img, [[14, 11], [19, 12], [14, 14]], o)
			_linha(img, Vector2(11, 15), Vector2(17, 24), 2.0, o)
			for k: int in range(4):
				_linha(img, Vector2(14, 18 + k), Vector2(25, 13 + k * 3), 1.0, o)
		"peixe":
			_linha(img, Vector2(6, 16), Vector2(22, 16), 1.6, o)
			_poli(img, [[22, 16], [27, 11], [27, 21]], o)
			_disco(img, Vector2(7, 16), 3.0, o)
			for x: int in range(10, 21, 3):
				_linha(img, Vector2(x, 11), Vector2(x, 21), 1.0, o)
		"draco":
			_poli(img, [[6, 14], [18, 9], [26, 13], [22, 20], [8, 19]], o)
			_disco(img, Vector2(18, 13), 1.5, s)
			for x: int in range(8, 20, 3):
				_p(img, x, 19, BRANCO)
				_p(img, x, 20, BRANCO)
		"dino":
			_linha(img, Vector2(6, 20), Vector2(26, 16), 2.0, o)
			for x: int in range(9, 24, 3):
				_linha(img, Vector2(x, 19), Vector2(x - 1, 12), 1.0, o)
			_disco(img, Vector2(25, 15), 2.5, o)


func _f_caco(img: Image, cor: Color, sulco: Color, v: String) -> void:
	var m := _camada()
	_poli(m, [[4, 10], [14, 4], [27, 7], [26, 20], [18, 28], [6, 24]], BRANCO)
	_pintar(img, m, cor, 0.25, 0.35)
	match v:
		"arco":
			_anel(img, Vector2(16, 20), 7, 5.5, sulco)
			_ret(img, 8, 20, 24, 21, sulco)
		"bola":
			_anel(img, Vector2(16, 16), 6.5, 5.2, sulco)
			_ret(img, 10, 16, 22, 16, sulco)
			_disco(img, Vector2(16, 16), 1.4, sulco)
		"domo":
			_elipse(img, Vector2(16, 18), 7, 5, sulco)
			_elipse(img, Vector2(16, 18), 5.5, 3.6, cor)
		"helice":
			for i: int in range(40):
				var a := i * 0.4
				_sobre(
					img, int(16 + cos(a) * (1 + i * 0.15)), int(16 + sin(a) * (1 + i * 0.15)), sulco
				)
		"olho":
			_elipse(img, Vector2(16, 16), 7, 3.5, sulco)
			_elipse(img, Vector2(16, 16), 5.5, 2.4, cor)
			_disco(img, Vector2(16, 16), 1.6, sulco)
		"interrogacao":
			_anel(img, Vector2(16, 12), 4.2, 2.8, sulco)
			_ret(img, 11, 12, 13, 15, cor)
			_ret(img, 16, 15, 17, 19, sulco)
			_ret(img, 16, 22, 17, 23, sulco)


func _f_moeda(img: Image, cor: Color, relevo: Color, _v: String) -> void:
	var m := _camada()
	_disco(m, Vector2(16, 16), 12, BRANCO)
	_pintar(img, m, cor, 0.35, 0.35)
	_anel(img, Vector2(16, 16), 10, 9, relevo)
	## Rosto antigo em relevo.
	_elipse(img, Vector2(16, 15), 4, 5, relevo)
	_ret(img, 13, 20, 19, 22, relevo)
	_p(img, 15, 14, cor)
	_brilho(img, 9, 8)


func _f_pedra_rolada(img: Image, cor: Color, _c2: Color, _v: String) -> void:
	var base := _camada()
	_elipse(base, Vector2(16, 25), 12, 5, BRANCO)
	_pintar(img, base, Color("7a7468"), 0.2, 0.35)
	for f: Array in [[16.0, 4.0, 4.0], [10.0, 10.0, 3.2], [22.0, 9.0, 3.0]]:
		var x: float = f[0]
		var topo: float = f[1]
		var meia: float = f[2]
		var c := _camada()
		_poli(
			c,
			[[x, topo], [x + meia, topo + 4], [x + meia, 24], [x - meia, 24], [x - meia, topo + 4]],
			BRANCO
		)
		_pintar(img, c, cor, 0.45, 0.35)
		_linha(img, Vector2(x, topo + 1), Vector2(x, 23), 1.0, cor.lightened(0.3))
	_brilho(img, 14, 7)


# --- remédios ---------------------------------------------------------------------


func _f_spray(img: Image, liquido: Color, tampa: Color, v: String) -> void:
	var largura := 7 if v == "max" else 6
	var m := _camada()
	_ret(m, 16 - largura, 12, 15 + largura, 29, BRANCO)
	_disco(m, Vector2(16 - largura + 1.5, 13.5), 2, BRANCO)
	_disco(m, Vector2(14 + largura + 0.5, 13.5), 2, BRANCO)
	_pintar(img, m, liquido)
	## Gatilho e bico do spray.
	var t := _camada()
	_ret(t, 12, 6, 19, 11, BRANCO)
	_ret(t, 19, 7, 25, 9, BRANCO)
	_ret(t, 11, 9, 13, 14, BRANCO)
	_pintar(img, t, tampa, 0.3, 0.35)
	## Rótulo.
	var rot := Color("f8f8f4")
	_ret(img, 16 - largura + 2, 17, 13 + largura, 25, rot)
	_ret(img, 16 - largura + 2, 25, 13 + largura, 25, rot.darkened(0.2))
	match v:
		"max":
			_ret(img, 16 - largura + 2, 20, 13 + largura, 22, liquido.darkened(0.2))
			_estrela(img, Vector2(16, 21), 3.5, 1.4, 4, tampa.lightened(0.2), 0.0)
		"veneno":
			_disco(img, Vector2(16, 20), 2.6, liquido.darkened(0.3))
			_ret(img, 15, 22, 17, 24, liquido.darkened(0.3))
			_p(img, 15, 20, rot)
			_p(img, 17, 20, rot)
		"sono":
			for q: Array in [[12, 19, 3], [17, 21, 2]]:
				_ret(img, q[0], q[1], q[0] + q[2], q[1], liquido.darkened(0.35))
				_linha(
					img,
					Vector2(q[0] + q[2], q[1]),
					Vector2(q[0], q[1] + q[2]),
					1.0,
					liquido.darkened(0.35)
				)
				_ret(img, q[0], q[1] + q[2], q[0] + q[2], q[1] + q[2], liquido.darkened(0.35))
		"fogo":
			_poli(
				img,
				[[16, 17], [19, 21], [18, 24], [14, 24], [13, 21], [15, 22]],
				liquido.darkened(0.2)
			)
		"raio":
			_poli(
				img,
				[[17, 17], [13, 21], [16, 21], [14, 25], [19, 20], [16, 20], [18, 17]],
				liquido.darkened(0.35)
			)
		"gelo":
			_ret(img, 15, 17, 16, 24, liquido.darkened(0.35))
			_linha(img, Vector2(12, 18), Vector2(19, 23), 1.0, liquido.darkened(0.35))
			_linha(img, Vector2(19, 18), Vector2(12, 23), 1.0, liquido.darkened(0.35))
		"status":
			_disco(img, Vector2(16, 21), 2.8, tampa)
			_p(img, 16, 21, rot)
		"x":
			_linha(img, Vector2(12, 18), Vector2(20, 24), 1.6, ESCURO)
			_linha(img, Vector2(20, 18), Vector2(12, 24), 1.6, ESCURO)
		"alvo":
			_anel(img, Vector2(16, 21), 3.8, 2.6, liquido.darkened(0.3))
			_p(img, 16, 21, liquido.darkened(0.3))
		"escudo":
			_poli(img, [[12, 18], [20, 18], [20, 22], [16, 25], [12, 22]], liquido.darkened(0.3))
		"garganta":
			for k: int in range(3):
				_anel(img, Vector2(12, 21), 2.0 + k * 2.0, 1.2 + k * 2.0, liquido.darkened(0.3))
		_:
			_ret(img, 15, 18, 16, 24, liquido.darkened(0.25))
			_ret(img, 12, 20, 19, 21, liquido.darkened(0.25))
	_ret(img, 16 - largura + 1, 14, 16 - largura + 1, 16, liquido.lightened(0.5))


func _f_frasco_pp(img: Image, cor: Color, tampa: Color, v: String) -> void:
	var centros: Array[Vector2] = [Vector2(16, 19)]
	if v == "duplo":
		centros = [Vector2(11, 20), Vector2(21, 18)]
	var raio := 7.5 if v != "duplo" else 5.5
	for c: Vector2 in centros:
		var m := _camada()
		_disco(m, c, raio, BRANCO)
		_ret(m, int(c.x) - 2, int(c.y - raio - 5), int(c.x) + 1, int(c.y - raio + 1), BRANCO)
		_pintar(img, m, Color("d8eef8"), 0.2, 0.3)
		var liq := _camada()
		_disco(liq, c + Vector2(0, 1.5), raio - 1.5, BRANCO)
		for y: int in range(L):
			for x: int in range(L):
				if y < c.y - 1:
					liq.set_pixel(x, y, Color(0, 0, 0, 0))
		_pintar(img, liq, cor, 0.3, 0.3)
		_ret(img, int(c.x) - 3, int(c.y - raio - 7), int(c.x) + 2, int(c.y - raio - 5), tampa)
		_brilho(img, int(c.x - raio * 0.6), int(c.y - raio * 0.5))
	if v != "duplo":
		## "PP" em bolinhas no líquido.
		_p(img, 13, 22, BRANCO)
		_p(img, 13, 23, BRANCO)
		_p(img, 18, 22, BRANCO)
		_p(img, 18, 23, BRANCO)
		_p(img, 14, 21, BRANCO)
		_p(img, 19, 21, BRANCO)


func _f_reviver(img: Image, cor: Color, luz: Color, v: String) -> void:
	if v == "max":
		_anel(img, Vector2(16, 16), 14, 12.2, Color("f2a81e"))
	var m := _camada()
	var r := 11.0 if v == "max" else 9.5
	_poli(m, [[16, 16 - r], [16 + r * 0.75, 16], [16, 16 + r], [16 - r * 0.75, 16]], BRANCO)
	_pintar(img, m, cor, 0.4, 0.35)
	_poli(img, [[16, 16 - r + 3], [16 + r * 0.4, 16], [16, 16 + r - 3], [16 - r * 0.4, 16]], luz)
	_linha(img, Vector2(16, 16 - r + 1), Vector2(16, 16 + r - 1), 1.0, cor.lightened(0.25))
	_brilho(img, 13, 10)


func _f_embrulho(img: Image, cor: Color, folha: Color, v: String) -> void:
	var n := int(v) if v.is_valid_int() else 1
	for k: int in range(n):
		var a := -0.6 + k * (1.2 / maxf(1, n - 1)) if n > 1 else 0.0
		var ponta := Vector2(16 + sin(a) * 11, 13 - cos(a) * 10)
		var f := _camada()
		_linha(f, Vector2(16, 13), ponta, 3.5, BRANCO)
		_pintar(img, f, folha.lightened(0.15), 0.3, 0.3)
	var m := _camada()
	_elipse(m, Vector2(16, 21), 10, 8, BRANCO)
	_poli(m, [[9, 18], [16, 11], [23, 18]], BRANCO)
	_pintar(img, m, cor, 0.25, 0.35)
	## Barbante amarrando a trouxinha.
	_ret(img, 7, 17, 25, 17, Color("e8d8a8"))
	_ret(img, 15, 15, 17, 19, Color("e8d8a8"))
	_linha(img, Vector2(10, 22), Vector2(14, 26), 1.0, folha.darkened(0.2))
	_linha(img, Vector2(21, 21), Vector2(19, 26), 1.0, folha.darkened(0.2))


func _f_po(img: Image, po: Color, papel: Color, v: String) -> void:
	var p := _camada()
	_poli(p, [[5, 26], [10, 9], [22, 7], [27, 24]], BRANCO)
	_pintar(img, p, papel.lightened(0.35) if v != "areia" else Color("d8c8a0"), 0.2, 0.3)
	_linha(img, Vector2(10, 9), Vector2(16, 16), 1.0, papel.darkened(0.1))
	_linha(img, Vector2(22, 7), Vector2(16, 16), 1.0, papel.darkened(0.1))
	var m := _camada()
	_elipse(m, Vector2(16, 23), 9, 5.5, BRANCO)
	_elipse(m, Vector2(16, 19.5), 5, 3.5, BRANCO)
	_pintar(img, m, po, 0.3, 0.3)
	match v:
		"brilho", "prata":
			for q: Vector2i in [Vector2i(24, 10), Vector2i(8, 13), Vector2i(26, 18)]:
				_p(img, q.x, q.y, BRANCO)
				_p(img, q.x + 1, q.y, po)
				_p(img, q.x - 1, q.y, po)
				_p(img, q.x, q.y + 1, po)
				_p(img, q.x, q.y - 1, po)
		"raio":
			_poli(
				img,
				[[18, 15], [13, 21], [16, 21], [14, 26], [20, 19], [17, 19], [19, 15]],
				Color("f8e060")
			)
		"metal":
			for x: int in range(10, 23, 3):
				_sobre(img, x, 22, po.darkened(0.3))
		"areia":
			for q: Vector2i in [
				Vector2i(12, 22), Vector2i(19, 24), Vector2i(15, 20), Vector2i(21, 21)
			]:
				_sobre(img, q.x, q.y, po.darkened(0.25))
	for q: Vector2i in [Vector2i(9, 27), Vector2i(23, 28), Vector2i(26, 26)]:
		_p(img, q.x, q.y, po)


func _f_raiz(img: Image, cor: Color, escuro: Color, _v: String) -> void:
	var m := _camada()
	_linha(m, Vector2(16, 4), Vector2(15, 14), 5.0, BRANCO)
	_linha(m, Vector2(15, 14), Vector2(10, 27), 4.0, BRANCO)
	_linha(m, Vector2(15, 14), Vector2(22, 26), 3.5, BRANCO)
	_linha(m, Vector2(13, 20), Vector2(5, 22), 2.0, BRANCO)
	_linha(m, Vector2(19, 20), Vector2(27, 17), 2.0, BRANCO)
	_pintar(img, m, cor, 0.3, 0.35)
	for y: int in range(6, 26, 4):
		_sobre(img, 15, y, escuro)
		_sobre(img, 16, y + 1, escuro)
	_ret(img, 14, 2, 18, 4, Color("5aa83a"))


func _f_erva(img: Image, topo: Color, folha: Color, v: String) -> void:
	_linha(img, Vector2(16, 30), Vector2(16, 10), 1.6, folha.darkened(0.3))
	for f: Array in [[22, -1], [18, 1], [14, -1]]:
		var y: float = f[0]
		var lado: int = f[1]
		var m := _camada()
		_poli(
			m,
			[[16, y], [16 + lado * 6, y - 5], [16 + lado * 11, y - 3], [16 + lado * 6, y + 1]],
			BRANCO
		)
		_pintar(img, m, folha, 0.3, 0.3)
	var c := _camada()
	match v:
		"espelho":
			_elipse(c, Vector2(16, 7), 5, 5, BRANCO)
		"poder":
			_estrela(c, Vector2(16, 7), 6.0, 2.6, 5, BRANCO)
		"branca", "flor":
			for i: int in range(5):
				var a := i * TAU / 5 - PI / 2
				_disco(c, Vector2(16, 7) + Vector2(cos(a), sin(a)) * 3.2, 2.6, BRANCO)
		_:
			for p: Vector2 in [Vector2(13, 7), Vector2(19, 7), Vector2(16, 4), Vector2(16, 9)]:
				_disco(c, p, 2.4, BRANCO)
	_pintar(img, c, topo, 0.35, 0.3)
	if v == "espelho":
		_linha(img, Vector2(13, 9), Vector2(18, 4), 1.0, BRANCO)
	elif v == "branca" or v == "flor":
		_disco(img, Vector2(16, 7), 1.5, Color("f8d84a") if v == "branca" else Color("f8f8f0"))


# --- pedras e rochas ---------------------------------------------------------------


func _f_pedra_evo(img: Image, cor: Color, luz: Color, v: String) -> void:
	var m := _camada()
	_poli(m, [[9, 6], [20, 4], [27, 11], [26, 23], [18, 29], [8, 26], [4, 15]], BRANCO)
	_pintar(img, m, cor, 0.4, 0.4)
	match v:
		"agua":
			_disco(img, Vector2(16, 19), 4.5, luz)
			_poli(img, [[16, 9], [11.8, 18], [20.2, 18]], luz)
			_p(img, 14, 18, BRANCO)
		"folha":
			_poli(img, [[9, 23], [12, 14], [20, 9], [23, 10], [20, 18]], luz)
			_linha(img, Vector2(9, 23), Vector2(21, 11), 1.0, cor.darkened(0.3))
		"sol":
			_disco(img, Vector2(16, 16), 4.5, luz)
			for i: int in range(8):
				var a := i * TAU / 8
				_linha(
					img,
					Vector2(16, 16) + Vector2(cos(a), sin(a)) * 6,
					Vector2(16, 16) + Vector2(cos(a), sin(a)) * 9,
					1.0,
					luz
				)
	_brilho(img, 10, 8)


func _f_rocha(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	match v:
		"oval":
			_elipse(m, Vector2(16, 17), 10, 12, BRANCO)
		"turfa":
			_ret(m, 5, 9, 26, 27, BRANCO)
		"cristal":
			_poli(m, [[6, 26], [9, 12], [13, 18], [16, 3], [20, 16], [24, 9], [27, 26]], BRANCO)
		"lisa":
			_elipse(m, Vector2(16, 18), 12, 9, BRANCO)
		_:
			_poli(m, [[6, 12], [13, 5], [23, 6], [28, 14], [26, 25], [16, 29], [6, 24]], BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	match v:
		"gotas":
			for q: Vector2 in [Vector2(11, 14), Vector2(20, 18), Vector2(15, 23)]:
				_disco(img, q, 1.6, cor2)
				_p(img, int(q.x), int(q.y) - 2, cor2)
		"brasa":
			_linha(img, Vector2(9, 13), Vector2(15, 18), 1.0, cor2)
			_linha(img, Vector2(15, 18), Vector2(13, 25), 1.0, cor2)
			_linha(img, Vector2(15, 18), Vector2(23, 15), 1.0, cor2)
		"gelo":
			_linha(img, Vector2(9, 12), Vector2(22, 25), 1.0, cor2)
			_linha(img, Vector2(14, 7), Vector2(24, 15), 1.0, cor2)
			_brilho(img, 11, 9)
		"furos":
			for q: Vector2 in [
				Vector2(11, 12), Vector2(19, 10), Vector2(22, 19), Vector2(13, 21), Vector2(17, 16)
			]:
				_disco(img, q, 1.2, cor2)
		"faixa":
			for x: int in range(L):
				_sobre(img, x, 16 + int(round(sin(x * 0.3))), Color("8a8a96"))
				_sobre(img, x, 17 + int(round(sin(x * 0.3))), Color("8a8a96"))
		"dura":
			_linha(img, Vector2(10, 9), Vector2(16, 17), 1.0, cor.darkened(0.45))
			_linha(img, Vector2(16, 17), Vector2(24, 21), 1.0, cor.darkened(0.45))
			_linha(img, Vector2(16, 17), Vector2(14, 26), 1.0, cor.darkened(0.45))
		"oval":
			_brilho(img, 11, 9)
		"turfa":
			for y: int in range(11, 27, 3):
				_linha(img, Vector2(6, y), Vector2(25, y + 1), 1.0, cor2)
			_ret(img, 5, 9, 26, 10, Color("5a8a3a"))
		"cristal":
			_linha(img, Vector2(16, 5), Vector2(16, 25), 1.0, cor2)
			_linha(img, Vector2(9, 14), Vector2(10, 25), 1.0, cor2)
			_linha(img, Vector2(24, 11), Vector2(23, 25), 1.0, cor2)
		"lisa":
			for k: int in range(3):
				for x: int in range(6, 27):
					_sobre(
						img,
						x,
						14 + k * 4 + int(round(sin(x * 0.4 + k) * 1.0)),
						cor2 if k != 1 else cor.darkened(0.15)
					)
			_brilho(img, 9, 12)


func _f_orbe(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	_disco(m, Vector2(16, 16), 11.5, BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	match v:
		"vida":
			for i: int in range(36):
				var a := i * 0.45
				var r := 1.0 + i * 0.22
				_sobre(img, int(16 + cos(a) * r), int(16 + sin(a) * r), cor2)
		"chama":
			_poli(img, [[16, 7], [21, 15], [20, 22], [16, 25], [12, 22], [11, 15], [14, 17]], cor2)
			_poli(img, [[16, 14], [18, 20], [16, 23], [14, 20]], Color("fff4c0"))
		"toxico":
			for q: Array in [[12, 13, 3.0], [19, 18, 4.0], [13, 21, 2.0], [20, 10, 2.0]]:
				_anel(img, Vector2(q[0], q[1]), q[2], q[2] - 1.2, cor2)
		"luz":
			_disco(img, Vector2(16, 16), 6.0, cor2)
			_disco(img, Vector2(16, 16), 3.0, BRANCO)
		"ferro":
			_ret(img, 4, 15, 27, 17, cor.darkened(0.3))
			for x: int in [8, 13, 18, 23]:
				_p(img, x, 16, cor2)
			_anel(img, Vector2(16, 3), 2.5, 1.2, cor.darkened(0.2))
		"fumaca":
			for q: Vector2 in [Vector2(12, 12), Vector2(19, 14), Vector2(14, 20), Vector2(21, 21)]:
				_disco(img, q, 3.0, cor2)
				_sobre(img, int(q.x) - 1, int(q.y) - 1, BRANCO)
	_brilho(img, 9, 8)


# --- itens segurados ---------------------------------------------------------------


func _f_faixa(img: Image, cor: Color, cor2: Color, v: String) -> void:
	## Faixa de cabeça vista em perspectiva, com as pontas do nó caindo.
	var m := _camada()
	for y: int in range(L):
		for x: int in range(L):
			var d := Vector2((x + 0.5 - 16) / 12.5, (y + 0.5 - 12) / 7.0)
			var dentro := Vector2((x + 0.5 - 16) / 9.0, (y + 0.5 - 12) / 3.8)
			m.set_pixel(
				x, y, BRANCO if d.length() <= 1.0 and dentro.length() > 1.0 else Color(0, 0, 0, 0)
			)
	_poli(m, [[22, 18], [27, 29], [23, 29], [20, 20]], BRANCO)
	_poli(m, [[20, 19], [17, 30], [14, 29], [18, 19]], BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	_disco(img, Vector2(20, 19), 2.4, cor2 if v == "nó" else cor.darkened(0.2))
	if v != "nó":
		for x: int in range(5, 28):
			_sobre_cor(
				img,
				x,
				12 + int(round(sqrt(maxf(0.0, 1.0 - pow((x - 16) / 11.0, 2.0))) * 5.0)),
				cor,
				cor2
			)


func _f_cachecol(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	if v == "faixa":
		## Faixa transpassada em V com laço e pontas caídas.
		_elipse(m, Vector2(16, 9), 11, 6, BRANCO)
		_elipse(m, Vector2(16, 8), 7, 3, Color(0, 0, 0, 0))
		_linha(m, Vector2(8, 12), Vector2(15, 20), 5.0, BRANCO)
		_linha(m, Vector2(24, 12), Vector2(17, 20), 5.0, BRANCO)
		_linha(m, Vector2(15, 21), Vector2(14, 30), 3.0, BRANCO)
		_linha(m, Vector2(17, 21), Vector2(19, 29), 3.0, BRANCO)
	else:
		## Cachecol enrolado: laço em cima e duas pontas com franja.
		_elipse(m, Vector2(16, 11), 11, 5.5, BRANCO)
		_ret(m, 9, 12, 14, 27, BRANCO)
		_ret(m, 17, 13, 22, 25, BRANCO)
	_pintar(img, m, cor, 0.3, 0.4)
	if v == "faixa":
		_linha(img, Vector2(9, 13), Vector2(14, 18), 1.0, cor2)
		_linha(img, Vector2(23, 13), Vector2(18, 18), 1.0, cor2)
		var no := _camada()
		_disco(no, Vector2(16, 20), 3.2, BRANCO)
		_pintar(img, no, cor.darkened(0.15), 0.3, 0.4)
		return
	_elipse(img, Vector2(16, 11), 6, 2, cor.darkened(0.3))
	for x: int in range(9, 15):
		_p(img, x, 28, cor2 if x % 2 == 0 else Color(0, 0, 0, 0))
	for x: int in range(17, 23):
		_p(img, x, 26, cor2 if x % 2 == 1 else Color(0, 0, 0, 0))
	for y: int in [17, 21]:
		_ret(img, 9, y, 14, y, cor2)
		_ret(img, 17, y - 1, 22, y - 1, cor2)
	if v == "seda":
		_linha(img, Vector2(10, 14), Vector2(10, 26), 1.0, BRANCO)


func _f_oculos(img: Image, armacao: Color, lente: Color, v: String) -> void:
	if v == "protecao":
		var faixa := _camada()
		_ret(faixa, 2, 13, 29, 18, BRANCO)
		_pintar(img, faixa, armacao.darkened(0.2), 0.2, 0.3)
	for cx: int in [9, 23]:
		var m := _camada()
		if v == "sabios":
			_ret(m, cx - 6, 10, cx + 6, 21, BRANCO)
		elif v == "redondos" or v == "protecao":
			_disco(m, Vector2(cx, 16), 6.5, BRANCO)
		else:
			_elipse(m, Vector2(cx, 16), 6.5, 5, BRANCO)
		_pintar(img, m, armacao, 0.3, 0.35)
		var l := _camada()
		if v == "sabios":
			_ret(l, cx - 4, 12, cx + 4, 19, BRANCO)
		elif v == "redondos" or v == "protecao":
			_disco(l, Vector2(cx, 16), 4.6, BRANCO)
		else:
			_elipse(l, Vector2(cx, 16), 4.8, 3.3, BRANCO)
		_pintar(img, l, lente, 0.35, 0.25)
		_p(img, cx - 2, 14, BRANCO)
	_ret(img, 15, 14, 17, 15, armacao)
	if v != "protecao":
		_linha(img, Vector2(3, 15), Vector2(1, 12), 1.0, armacao)
		_linha(img, Vector2(29, 15), Vector2(30, 12), 1.0, armacao)


func _f_lente(img: Image, moldura: Color, vidro: Color, v: String) -> void:
	var c := Vector2(13, 13)
	var r := 10.0 if v == "ampla" else 8.5
	if v == "zoom":
		var tubo := _camada()
		_linha(tubo, Vector2(15, 15), Vector2(26, 26), 8.0, BRANCO)
		_pintar(img, tubo, moldura.darkened(0.2), 0.3, 0.4)
	else:
		_linha(img, Vector2(19, 19), Vector2(28, 28), 3.0, MARROM)
	var m := _camada()
	_disco(m, c, r, BRANCO)
	_pintar(img, m, moldura, 0.35, 0.4)
	var l := _camada()
	_disco(l, c, r - 2.2, BRANCO)
	_pintar(img, l, vidro, 0.3, 0.2)
	if v == "mira":
		_ret(img, int(c.x), int(c.y - r + 3), int(c.x), int(c.y + r - 3), moldura.darkened(0.2))
		_ret(img, int(c.x - r + 3), int(c.y), int(c.x + r - 3), int(c.y), moldura.darkened(0.2))
	_brilho(img, int(c.x) - 4, int(c.y) - 4)


func _f_cinto(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	for x: int in range(2, 30):
		var y := 13 + int(round(sin((x - 2) / 28.0 * PI) * 4.0))
		_ret(m, x, y, x, y + 6, BRANCO)
	_pintar(img, m, cor, 0.3, 0.4)
	if v == "faixa":
		## Nó da faixa de arte marcial com as pontas.
		var n := _camada()
		_ret(n, 13, 15, 19, 22, BRANCO)
		_poli(n, [[14, 22], [10, 30], [13, 30], [16, 23]], BRANCO)
		_poli(n, [[18, 22], [22, 30], [19, 30], [16, 23]], BRANCO)
		_pintar(img, n, cor, 0.35, 0.4)
	else:
		var f := _camada()
		_ret(f, 11, 14, 21, 25, BRANCO)
		_pintar(img, f, cor2, 0.35, 0.4)
		_ret(img, 14, 17, 18, 22, cor)
	for x: int in range(4, 29, 4):
		_sobre(img, x, 16 + int(round(sin((x - 2) / 28.0 * PI) * 4.0)), cor.lightened(0.3))


func _f_sino(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	if v == "concha":
		_poli(m, [[16, 4], [26, 22], [22, 26], [10, 26], [6, 22]], BRANCO)
	else:
		_poli(m, [[12, 7], [20, 7], [23, 16], [27, 24], [5, 24], [9, 16]], BRANCO)
		_disco(m, Vector2(16, 8), 4.5, BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	if v == "concha":
		for x: int in [10, 13, 16, 19, 22]:
			_linha(img, Vector2(16, 6), Vector2(x, 25), 1.0, cor.darkened(0.25))
	_ret(img, 5, 23, 27, 24, cor2.darkened(0.15))
	_disco(img, Vector2(16, 27), 2.2, cor2)
	_anel(img, Vector2(16, 3), 2.2, 1.0, cor2)
	_brilho(img, 11, 11)


func _f_etiqueta(img: Image, papel: Color, tinta: Color, v: String) -> void:
	var m := _camada()
	match v:
		"cartao":
			_ret(m, 8, 4, 24, 28, BRANCO)
			_pintar(img, m, papel, 0.3, 0.4)
			_ret(img, 11, 7, 21, 25, papel.lightened(0.15))
			_disco(img, Vector2(16, 16), 3.0, tinta)
			return
		"bandeja":
			_elipse(m, Vector2(16, 24), 13, 3.5, BRANCO)
			_pintar(img, m, papel, 0.3, 0.35)
			var c := _camada()
			_elipse(c, Vector2(16, 20), 9, 9, BRANCO)
			for y: int in range(20, L):
				for x: int in range(L):
					c.set_pixel(x, y, Color(0, 0, 0, 0))
			_pintar(img, c, tinta.darkened(0.05), 0.3, 0.3)
			_disco(img, Vector2(16, 10), 1.6, papel)
			return
	_poli(m, [[9, 6], [23, 6], [23, 28], [9, 28]], BRANCO)
	_pintar(img, m, papel, 0.2, 0.3)
	_disco(img, Vector2(16, 9), 1.4, Color(0, 0, 0, 0))
	_linha(img, Vector2(16, 8), Vector2(20, 2), 1.0, MARROM)
	if v == "feitico":
		_elipse(img, Vector2(16, 19), 4, 5, tinta)
		_p(img, 15, 18, papel)
		_p(img, 17, 18, papel)
		for x: int in range(12, 21, 2):
			_p(img, x, 24, tinta)
	else:
		for y: int in [14, 18, 22, 25]:
			_ret(img, 12, y, 20, y, tinta)


func _f_papel(img: Image, papel: Color, tinta: Color, v: String) -> void:
	var m := _camada()
	_poli(m, [[7, 4], [20, 4], [25, 9], [25, 28], [7, 28]], BRANCO)
	_pintar(img, m, papel, 0.15, 0.3)
	_poli(img, [[20, 4], [25, 9], [20, 9]], papel.darkened(0.15))
	for y: int in [8, 11, 14]:
		_ret(img, 10, y, 18, y, Color("8a8a96"))
	if v == "x":
		_linha(img, Vector2(11, 18), Vector2(20, 26), 2.0, tinta)
		_linha(img, Vector2(20, 18), Vector2(11, 26), 2.0, tinta)
	else:
		_poli(img, [[15, 17], [21, 23], [18, 23], [18, 27], [12, 27], [12, 23], [9, 23]], tinta)


func _f_garra(img: Image, cor: Color, cor2: Color, v: String) -> void:
	for k: int in range(3):
		var m := _camada()
		var x := 7.0 + k * 7.5
		var dobra := 3.0 if v == "aperto" else 5.0
		_linha(m, Vector2(x, 28), Vector2(x + 1, 16), 4.5 - k * 0.3, BRANCO)
		_linha(m, Vector2(x + 1, 16), Vector2(x + dobra, 8), 3.0, BRANCO)
		_linha(m, Vector2(x + dobra, 8), Vector2(x + dobra + 2, 5), 1.5, BRANCO)
		_pintar(img, m, cor, 0.4, 0.35)
		_linha(img, Vector2(x - 1, 26), Vector2(x, 17), 1.0, cor2)
	if v == "aperto":
		_ret(img, 4, 26, 28, 29, cor.darkened(0.35))


func _f_presa(img: Image, cor: Color, cor2: Color, v: String) -> void:
	## Presa curva que afina até a ponta, com a raiz mais escura.
	var m := _camada()
	var pts: Array[Vector2] = [
		Vector2(12, 6), Vector2(13, 13), Vector2(15, 19), Vector2(19, 24), Vector2(25, 28)
	]
	for i: int in range(pts.size() - 1):
		_linha(m, pts[i], pts[i + 1], 9.0 - i * 2.0, BRANCO)
	_pintar(img, m, cor, 0.3, 0.4)
	var raiz := _camada()
	_elipse(raiz, Vector2(12, 6), 6, 3.5, BRANCO)
	_pintar(img, raiz, cor2 if v == "dragao" else cor.darkened(0.3), 0.3, 0.3)
	_linha(img, Vector2(10, 11), Vector2(16, 22), 1.0, cor.lightened(0.6))


func _f_coroa(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	if v == "galhos":
		## Coroa de galhos vista de lado (aro inclinado) com folhinhas.
		for y: int in range(L):
			for x: int in range(L):
				var d := Vector2((x + 0.5 - 16) / 13.0, (y + 0.5 - 14) / 9.0)
				var dentro := Vector2((x + 0.5 - 16) / 9.0, (y + 0.5 - 14) / 3.5)
				if d.length() <= 1.0 and dentro.length() > 1.0:
					m.set_pixel(x, y, BRANCO)
		_pintar(img, m, cor, 0.3, 0.4)
		for i: int in range(12):
			var a := i * TAU / 12
			var p := Vector2(16, 14) + Vector2(cos(a) * 11, sin(a) * 6.5)
			_linha(img, p, p + Vector2(cos(a + 1.2), sin(a + 1.2)) * 3, 1.0, cor2)
		for q: Vector2 in [Vector2(9, 20), Vector2(16, 22), Vector2(23, 20)]:
			_disco(img, q, 1.6, Color("5aa83a"))
		return
	_poli(
		m,
		[[5, 13], [10, 18], [13, 7], [16, 15], [19, 7], [22, 18], [27, 13], [25, 27], [7, 27]],
		BRANCO
	)
	_pintar(img, m, cor, 0.4, 0.35)
	_ret(img, 7, 22, 25, 23, cor.darkened(0.25))
	_disco(img, Vector2(16, 20), 2.4, cor2)
	_p(img, 15, 19, BRANCO)
	for x: int in [5, 13, 19, 27]:
		_disco(img, Vector2(x, 9 if x in [13, 19] else 12), 1.3, cor2)


func _f_ovo(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_elipse(m, Vector2(16, 17.5), 10, 12.5, BRANCO)
	_elipse(m, Vector2(16, 20), 11, 10, BRANCO)
	_pintar(img, m, cor, 0.2, 0.25)
	for q: Vector2 in [
		Vector2(11, 12), Vector2(20, 16), Vector2(13, 22), Vector2(21, 25), Vector2(17, 8)
	]:
		_disco(img, q, 2.0, cor2)
	_brilho(img, 10, 8)


func _f_cristal(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var pecas: Array = [[16.0, 3.0, 5.0], [9.0, 10.0, 3.5], [23.0, 9.0, 3.5]]
	if v == "gelo":
		pecas = [
			[16.0, 2.0, 4.5],
			[8.0, 9.0, 3.5],
			[24.0, 7.0, 3.5],
			[12.0, 14.0, 3.0],
			[21.0, 14.0, 3.0]
		]
	for f: Array in pecas:
		var x: float = f[0]
		var topo: float = f[1]
		var meia: float = f[2]
		var c := _camada()
		_poli(
			c,
			[
				[x, topo],
				[x + meia, topo + 5],
				[x + meia * 0.8, 28],
				[x - meia * 0.8, 28],
				[x - meia, topo + 5]
			],
			BRANCO
		)
		_pintar(img, c, cor, 0.45, 0.35)
		_linha(img, Vector2(x, topo + 2), Vector2(x, 26), 1.0, cor2)
	_brilho(img, 14, 6)


func _f_capacete(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	_elipse(m, Vector2(16, 17), 12, 12, BRANCO)
	for y: int in range(19, L):
		for x: int in range(L):
			m.set_pixel(x, y, Color(0, 0, 0, 0))
	_ret(m, 2, 19, 29, 22, BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	match v:
		"pedras":
			for q: Vector2 in [
				Vector2(10, 11), Vector2(16, 8), Vector2(22, 11), Vector2(13, 16), Vector2(20, 16)
			]:
				var p := _camada()
				_poli(p, [[q.x, q.y - 3], [q.x + 2.5, q.y + 1], [q.x - 2.5, q.y + 1]], BRANCO)
				_pintar(img, p, cor2, 0.35, 0.35)
		"concha":
			for x: int in [9, 13, 16, 19, 23]:
				_linha(img, Vector2(16, 6), Vector2(x, 19), 1.0, cor2)
	_ret(img, 2, 22, 29, 22, cor.darkened(0.45))
	_brilho(img, 9, 9)


func _f_colete(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_poli(m, [[7, 5], [12, 5], [16, 12], [20, 5], [25, 5], [27, 28], [5, 28]], BRANCO)
	_pintar(img, m, cor, 0.3, 0.4)
	_linha(img, Vector2(16, 12), Vector2(16, 28), 1.0, cor.darkened(0.4))
	for y: int in [16, 21]:
		_ret(img, 7, y, 12, y + 2, cor2)
		_ret(img, 20, y, 25, y + 2, cor2)
	for y: int in [15, 19, 23]:
		_p(img, 17, y, Color("e8c040"))


func _f_capa(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	if v == "pano":
		_poli(
			m,
			[[6, 5], [26, 5], [27, 20], [24, 28], [21, 22], [17, 29], [13, 22], [9, 28], [5, 20]],
			BRANCO
		)
		_pintar(img, m, cor, 0.35, 0.35)
		_disco(img, Vector2(13, 13), 1.6, cor2)
		_disco(img, Vector2(19, 13), 1.6, cor2)
		return
	_elipse(m, Vector2(16, 9), 7, 6, BRANCO)
	_poli(m, [[10, 10], [22, 10], [28, 29], [4, 29]], BRANCO)
	_pintar(img, m, cor, 0.3, 0.4)
	_elipse(img, Vector2(16, 10), 4, 4, ESCURO)
	_linha(img, Vector2(16, 15), Vector2(16, 28), 1.0, cor2)
	_ret(img, 13, 15, 19, 16, cor2)


func _f_bota(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_poli(m, [[9, 4], [19, 4], [19, 18], [27, 21], [27, 27], [7, 27], [9, 18]], BRANCO)
	_pintar(img, m, cor, 0.3, 0.4)
	_ret(img, 7, 25, 27, 27, cor2.darkened(0.3))
	_ret(img, 9, 4, 19, 6, cor2)
	for y: int in [10, 14]:
		_ret(img, 12, y, 16, y, cor2)


func _f_guarda_chuva(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_elipse(m, Vector2(16, 14), 13, 9, BRANCO)
	for y: int in range(14, L):
		for x: int in range(L):
			m.set_pixel(x, y, Color(0, 0, 0, 0))
	_pintar(img, m, cor, 0.3, 0.4)
	for x: int in [9, 16, 23]:
		_linha(img, Vector2(16, 5), Vector2(x, 14), 1.0, cor2)
	_linha(img, Vector2(16, 14), Vector2(16, 26), 1.4, Color("5a5a66"))
	_linha(img, Vector2(16, 26), Vector2(13, 28), 1.4, Color("5a5a66"))
	_p(img, 12, 27, Color("5a5a66"))


func _f_balao(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_elipse(m, Vector2(16, 12), 9.5, 10.5, BRANCO)
	_poli(m, [[14, 21], [18, 21], [16, 24]], BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	_disco(img, Vector2(11, 8), 2.5, cor2)
	_linha(img, Vector2(16, 24), Vector2(14, 28), 1.0, Color("5a5a66"))
	_linha(img, Vector2(14, 28), Vector2(17, 31), 1.0, Color("5a5a66"))


func _f_botao(img: Image, cor: Color, base: Color, _v: String) -> void:
	var b := _camada()
	_elipse(b, Vector2(16, 22), 13, 6, BRANCO)
	_pintar(img, b, base, 0.2, 0.35)
	var m := _camada()
	_elipse(m, Vector2(16, 17), 9, 6, BRANCO)
	_ret(m, 7, 17, 25, 21, BRANCO)
	_elipse(m, Vector2(16, 21), 9, 3, BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	_poli(img, [[16, 12], [20, 17], [12, 17]], BRANCO)


func _f_mochila(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_ret(m, 7, 8, 24, 28, BRANCO)
	_elipse(m, Vector2(15.5, 9), 8.5, 5, BRANCO)
	_pintar(img, m, cor, 0.3, 0.4)
	_ret(img, 10, 18, 21, 26, cor.darkened(0.2))
	_ret(img, 10, 18, 21, 19, cor2)
	_anel(img, Vector2(15.5, 4), 3.5, 2.2, cor2)
	_poli(img, [[15, 21], [19, 24], [15, 24]], Color("f2c12e"))


func _f_luva(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	if v == "almofada":
		for cx: int in [10, 22]:
			_elipse(m, Vector2(cx, 16), 6, 11, BRANCO)
		_pintar(img, m, cor, 0.25, 0.35)
		for cx: int in [10, 22]:
			for y: int in [10, 16, 22]:
				_ret(img, cx - 3, y, cx + 3, y, cor2)
		return
	_elipse(m, Vector2(17, 13), 10, 9, BRANCO)
	_elipse(m, Vector2(8, 15), 4, 5, BRANCO)
	_ret(m, 11, 20, 23, 28, BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	_ret(img, 11, 23, 23, 28, cor2)
	_linha(img, Vector2(11, 12), Vector2(11, 18), 1.0, cor.darkened(0.35))
	_brilho(img, 14, 7)


func _f_dado(img: Image, cor: Color, pinta: Color, _v: String) -> void:
	_poli(img, [[16, 3], [28, 9], [16, 15], [4, 9]], cor)
	_poli(img, [[4, 9], [16, 15], [16, 29], [4, 23]], cor.darkened(0.15))
	_poli(img, [[28, 9], [28, 23], [16, 29], [16, 15]], cor.darkened(0.3))
	_disco(img, Vector2(16, 9), 1.5, pinta)
	for q: Vector2 in [Vector2(8, 14), Vector2(12, 22), Vector2(10, 18)]:
		_disco(img, q, 1.2, pinta)
	for q: Vector2 in [Vector2(20, 18), Vector2(24, 22), Vector2(20, 24), Vector2(24, 15)]:
		_disco(img, q, 1.2, pinta)


func _f_metronomo(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_poli(m, [[12, 3], [20, 3], [27, 28], [5, 28]], BRANCO)
	_pintar(img, m, cor, 0.3, 0.4)
	_poli(img, [[12, 7], [20, 7], [23, 22], [9, 22]], cor.lightened(0.35))
	_linha(img, Vector2(16, 22), Vector2(21, 6), 1.4, cor2)
	_disco(img, Vector2(19.5, 11), 2.0, cor2)
	_ret(img, 5, 24, 27, 28, cor.darkened(0.2))


func _f_gosma(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_elipse(m, Vector2(16, 22), 13, 7, BRANCO)
	_disco(m, Vector2(13, 15), 6, BRANCO)
	_disco(m, Vector2(20, 17), 5, BRANCO)
	_pintar(img, m, cor, 0.4, 0.4)
	for q: Vector2 in [Vector2(11, 13), Vector2(20, 22), Vector2(14, 24)]:
		_anel(img, q, 2.0, 1.0, cor2)
	_disco(img, Vector2(26, 9), 1.8, cor)
	_brilho(img, 10, 11)


func _f_cauda(img: Image, cor: Color, ponta: Color, _v: String) -> void:
	var m := _camada()
	var pts: Array[Vector2] = [
		Vector2(5, 26), Vector2(11, 20), Vector2(14, 13), Vector2(19, 8), Vector2(25, 7)
	]
	for i: int in range(pts.size() - 1):
		_linha(m, pts[i], pts[i + 1], 7.0 - i * 0.6, BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	var p := _camada()
	_disco(p, Vector2(25, 7), 3.6, BRANCO)
	_pintar(img, p, ponta, 0.3, 0.3)


func _f_alvo(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	for k: int in range(5):
		_disco(img, Vector2(16, 16), 13.0 - k * 2.6, cor if k % 2 == 0 else cor2)
	_linha(img, Vector2(22, 10), Vector2(29, 3), 1.4, MARROM)
	_poli(img, [[27, 2], [30, 2], [30, 5]], Color("f2c12e"))


func _f_bulbo(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_disco(m, Vector2(16, 19), 9.5, BRANCO)
	_poli(m, [[12, 12], [16, 3], [20, 12]], BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	for x: int in [12, 16, 20]:
		_linha(img, Vector2(16, 7), Vector2(x, 27), 1.0, cor2)
	_linha(img, Vector2(10, 28), Vector2(8, 31), 1.0, Color("6b4423"))
	_linha(img, Vector2(22, 28), Vector2(24, 31), 1.0, Color("6b4423"))


func _f_bateria(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_ret(m, 9, 7, 22, 29, BRANCO)
	_pintar(img, m, cor2, 0.3, 0.4)
	_ret(img, 9, 7, 22, 15, cor)
	_ret(img, 13, 3, 18, 6, Color("c8c8d0"))
	_ret(img, 14, 9, 17, 9, cor2)
	_ret(img, 15, 8, 16, 11, cor2)
	_poli(img, [[17, 18], [13, 23], [16, 23], [14, 27], [19, 21], [16, 21], [18, 18]], cor)


func _f_musgo(img: Image, cor: Color, brilho: Color, _v: String) -> void:
	var m := _camada()
	for q: Vector2 in [
		Vector2(9, 20), Vector2(16, 16), Vector2(23, 20), Vector2(13, 23), Vector2(20, 24)
	]:
		_disco(m, q, 6.0, BRANCO)
	_pintar(img, m, cor, 0.3, 0.4)
	for q: Vector2i in [
		Vector2i(11, 16), Vector2i(17, 12), Vector2i(23, 17), Vector2i(15, 21), Vector2i(21, 23)
	]:
		_p(img, q.x, q.y, brilho)
		_p(img, q.x + 1, q.y, brilho.darkened(0.15))


func _f_concha(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	if v == "escama":
		_elipse(m, Vector2(16, 16), 10, 13, BRANCO)
		_pintar(img, m, cor, 0.4, 0.35)
		_elipse(img, Vector2(16, 13), 6, 7, cor2)
		_linha(img, Vector2(16, 6), Vector2(16, 27), 1.0, cor.darkened(0.2))
		_brilho(img, 12, 8)
		return
	if v == "casca":
		## Casca vazia de muda: corpo em gomos, olhos ocos e fenda nas costas.
		_elipse(m, Vector2(16, 18), 8, 12, BRANCO)
		_elipse(m, Vector2(16, 7), 6, 4, BRANCO)
		for lado: int in [-1, 1]:
			_linha(m, Vector2(16 + lado * 7, 14), Vector2(16 + lado * 12, 10), 2.0, BRANCO)
			_linha(m, Vector2(16 + lado * 7, 22), Vector2(16 + lado * 12, 26), 2.0, BRANCO)
		_pintar(img, m, cor, 0.3, 0.4)
		for y: int in [13, 18, 23, 27]:
			_linha(img, Vector2(9, y), Vector2(23, y), 1.0, cor.darkened(0.3))
		_disco(img, Vector2(13, 7), 1.5, cor.darkened(0.6))
		_disco(img, Vector2(19, 7), 1.5, cor.darkened(0.6))
		_linha(img, Vector2(16, 11), Vector2(16, 24), 1.0, ESCURO)
		_p(img, 15, 15, cor2)
		return
	_poli(m, [[16, 27], [4, 12], [8, 6], [16, 4], [24, 6], [28, 12]], BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	for x: int in [8, 12, 16, 20, 24]:
		_linha(img, Vector2(16, 26), Vector2(x, 6), 1.0, cor2)


func _f_colher(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	_linha(img, Vector2(6, 28), Vector2(14, 17), 2.4, cor)
	_linha(img, Vector2(14, 17), Vector2(17, 15), 2.0, cor.darkened(0.2))
	var m := _camada()
	_elipse(m, Vector2(21, 10), 6, 7.5, BRANCO)
	_pintar(img, m, cor, 0.45, 0.35)
	_elipse(img, Vector2(21, 10), 3.5, 5, cor.darkened(0.15))
	_brilho(img, 19, 7)
	_p(img, 7, 27, cor2)


func _f_ima(img: Image, cor: Color, ponta: Color, _v: String) -> void:
	var m := _camada()
	_anel(m, Vector2(16, 14), 11, 5, BRANCO)
	for y: int in range(14, L):
		for x: int in range(L):
			m.set_pixel(x, y, Color(0, 0, 0, 0))
	_ret(m, 5, 14, 10, 26, BRANCO)
	_ret(m, 22, 14, 27, 26, BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	_ret(img, 5, 22, 10, 27, ponta)
	_ret(img, 22, 22, 27, 27, ponta)
	_ret(img, 5, 27, 10, 27, ponta.darkened(0.35))
	_ret(img, 22, 27, 27, 27, ponta.darkened(0.35))
	## Faísca de atração entre as pontas.
	_poli(
		img, [[17, 13], [13, 18], [16, 18], [14, 23], [19, 17], [16, 17], [18, 13]], Color("f8e060")
	)


func _f_pingente(img: Image, cor: Color, cor2: Color, v: String) -> void:
	_anel(img, Vector2(16, 11), 10, 9, Color("c8a040") if v == "cristal" else Color("8a8a96"))
	for y: int in range(12, L):
		for x: int in range(L):
			if img.get_pixel(x, y).a > 0.0 and y > 13:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	var m := _camada()
	if v == "gota":
		_disco(m, Vector2(16, 22), 6.5, BRANCO)
		_poli(m, [[16, 11], [10.5, 20], [21.5, 20]], BRANCO)
	else:
		_poli(m, [[16, 12], [23, 20], [16, 30], [9, 20]], BRANCO)
	_pintar(img, m, cor, 0.45, 0.35)
	_ret(img, 14, 11, 17, 13, cor2)
	_brilho(img, 13, 18)


func _f_espinho(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	_poli(m, [[4, 28], [10, 18], [26, 3], [14, 22]], BRANCO)
	for k: int in range(3):
		var b := Vector2(9, 21).lerp(Vector2(20, 10), k / 2.0)
		_poli(m, [[b.x, b.y], [b.x - 5, b.y - 2], [b.x + 1, b.y - 3]], BRANCO)
	_pintar(img, m, cor, 0.4, 0.35)
	if v == "grudenta":
		for q: Vector2 in [Vector2(12, 24), Vector2(21, 14), Vector2(7, 27)]:
			_disco(img, q, 1.6, cor2)
	else:
		_linha(img, Vector2(6, 26), Vector2(24, 5), 1.0, cor2)


func _f_bico(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_poli(m, [[4, 10], [16, 6], [28, 16], [16, 15], [6, 18]], BRANCO)
	_pintar(img, m, cor, 0.4, 0.35)
	var b := _camada()
	_poli(b, [[6, 18], [16, 16], [24, 19], [14, 24], [7, 23]], BRANCO)
	_pintar(img, b, cor.darkened(0.15), 0.3, 0.35)
	_ret(img, 8, 11, 9, 12, cor2.darkened(0.6))


func _f_semente(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	_elipse(m, Vector2(16, 18), 9, 11, BRANCO)
	_poli(m, [[11, 10], [16, 4], [21, 10]], BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	match v:
		"broto":
			_linha(img, Vector2(16, 6), Vector2(16, 1), 1.4, Color("3f8f2a"))
			_disco(img, Vector2(19, 2), 1.8, Color("8ade63"))
			_disco(img, Vector2(13, 2), 1.8, Color("8ade63"))
		"raio":
			_poli(img, [[18, 10], [12, 19], [16, 19], [13, 27], [21, 16], [17, 16], [20, 10]], cor2)
		"grama":
			for x: int in [12, 16, 20]:
				_linha(img, Vector2(x, 25), Vector2(x + 1, 15), 1.4, cor2)
		"nevoa":
			for y: int in [14, 19, 24]:
				_linha(img, Vector2(10, y), Vector2(22, y), 1.4, cor2)
		"psiquica":
			for i: int in range(28):
				var a := i * 0.45
				_sobre(
					img, int(16 + cos(a) * (1 + i * 0.22)), int(19 + sin(a) * (1 + i * 0.22)), cor2
				)
	_brilho(img, 11, 12)


func _f_carvao(img: Image, cor: Color, brasa: Color, _v: String) -> void:
	var m := _camada()
	_linha(m, Vector2(7, 26), Vector2(25, 7), 7.0, BRANCO)
	_pintar(img, m, cor, 0.25, 0.4)
	for q: Vector2i in [Vector2i(22, 9), Vector2i(23, 10), Vector2i(21, 8), Vector2i(24, 7)]:
		_sobre(img, q.x, q.y, brasa)
	_sobre(img, 23, 8, Color("ffd04a"))
	for k: int in range(4):
		_sobre(img, 9 + k * 4, 22 - k * 4, cor.lightened(0.25))


func _f_escudo(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_poli(m, [[5, 5], [27, 5], [27, 16], [16, 29], [5, 16]], BRANCO)
	_pintar(img, m, cor, 0.4, 0.4)
	_poli(img, [[9, 9], [23, 9], [23, 15], [16, 24], [9, 15]], cor2)
	_estrela(img, Vector2(16, 14), 4.0, 1.7, 5, cor)


func _f_peso(img: Image, destaque: Color, metal: Color, v: String) -> void:
	## Itens do poder: peça de ferro escuro com a cor do atributo treinado.
	var m := _camada()
	match v:
		"haltere":
			_ret(m, 9, 14, 22, 17, BRANCO)
			_ret(m, 4, 8, 9, 23, BRANCO)
			_ret(m, 22, 8, 27, 23, BRANCO)
		"anel", "bracadeira":
			_anel(m, Vector2(16, 16), 12, 6.5, BRANCO)
		"faixa", "cinto":
			_ret(m, 3, 11, 28, 21, BRANCO)
		"lente":
			_disco(m, Vector2(16, 16), 12, BRANCO)
	_pintar(img, m, metal, 0.35, 0.4)
	match v:
		"haltere":
			_ret(img, 5, 14, 8, 17, destaque)
			_ret(img, 23, 14, 26, 17, destaque)
		"anel", "bracadeira":
			_anel(img, Vector2(16, 16), 9.5, 8.5, destaque)
			## Placa de peso presa no aro.
			var placa := _camada()
			_ret(placa, 11, 12, 20, 21, BRANCO)
			_pintar(img, placa, metal.lightened(0.15), 0.3, 0.4)
			_ret(img, 12, 16, 19, 17, destaque)
			if v == "bracadeira":
				for i: int in range(6):
					var a := i * TAU / 6
					_p(img, int(16 + cos(a) * 11), int(16 + sin(a) * 11), destaque.lightened(0.3))
		"faixa", "cinto":
			_ret(img, 3, 15, 28, 17, destaque)
			if v == "cinto":
				_ret(img, 13, 12, 19, 20, destaque.darkened(0.2))
				_ret(img, 15, 14, 17, 18, metal)
		"lente":
			_disco(img, Vector2(16, 16), 7.5, destaque)
			_brilho(img, 13, 12)


func _f_argila(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_poli(m, [[5, 20], [9, 11], [17, 7], [26, 11], [28, 21], [20, 27], [9, 27]], BRANCO)
	_pintar(img, m, cor, 0.3, 0.4)
	for q: Vector2i in [Vector2i(12, 14), Vector2i(20, 12), Vector2i(23, 19), Vector2i(14, 22)]:
		_p(img, q.x, q.y, cor2)
		_p(img, q.x + 1, q.y, BRANCO)
	_linha(img, Vector2(10, 17), Vector2(18, 15), 1.0, cor.darkened(0.25))


func _f_aparelho(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	if v == "fogo":
		_ret(m, 9, 6, 22, 28, BRANCO)
		_elipse(m, Vector2(15.5, 6), 6.5, 2.5, BRANCO)
		_pintar(img, m, cor, 0.35, 0.4)
		_ret(img, 9, 12, 22, 14, cor2)
		_ret(img, 9, 20, 22, 22, cor2)
		_poli(img, [[15, 3], [18, 0], [17, 4], [20, 3], [17, 7], [14, 7]], Color("ffd04a"))
		return
	_ret(m, 5, 7, 26, 27, BRANCO)
	_pintar(img, m, cor, 0.3, 0.4)
	_ret(img, 8, 10, 23, 18, Color("1e2a2a"))
	if v == "xp":
		_ret(img, 10, 15, 21, 16, cor2)
		_ret(img, 10, 12, 15, 13, Color("6af08a"))
		_disco(img, Vector2(11, 23), 2, cor2)
		_disco(img, Vector2(20, 23), 2, cor2)
	else:
		for x: int in range(9, 23, 3):
			for y: int in range(11, 18, 3):
				_p(img, x, y, cor2)
		_ret(img, 9, 21, 22, 23, cor2)
	_linha(img, Vector2(22, 7), Vector2(26, 2), 1.0, Color("8a8a96"))
	_p(img, 26, 2, Color("e0303a"))


func _f_disco(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_disco(m, Vector2(16, 16), 12.5, BRANCO)
	_pintar(img, m, cor, 0.35, 0.35)
	for y: int in range(L):
		for x: int in range(L):
			var a := atan2(y - 16.0, x - 16.0)
			if absf(sin(a * 2.0)) > 0.85:
				_sobre(img, x, y, cor2)
	_disco(img, Vector2(15, 15), 4.0, Color("d8d8e0"))
	_disco(img, Vector2(15, 15), 1.6, Color(0, 0, 0, 0))


func _f_cabo(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	for k: int in range(3):
		_anel(img, Vector2(16, 16), 10.0 - k * 2.5, 9.0 - k * 2.5, cor)
	for lado: int in [-1, 1]:
		var m := _camada()
		var x := 16 + lado * 10
		_ret(m, x - 3, 22, x + 2, 29, BRANCO)
		_pintar(img, m, cor.lightened(0.2), 0.3, 0.4)
		_ret(img, x - 2, 29, x + 1, 30, cor2)
		_ret(img, x - 1, 24, x, 26, cor2)
	_linha(img, Vector2(6, 16), Vector2(6, 22), 1.0, cor)
	_linha(img, Vector2(26, 16), Vector2(26, 22), 1.0, cor)
	## Presilha que segura o cabo enrolado.
	_ret(img, 13, 12, 18, 19, cor2.darkened(0.2))
	_ret(img, 14, 13, 17, 18, cor2)


func _f_maca_evo(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	_disco(m, Vector2(12, 19), 8.5, BRANCO)
	_disco(m, Vector2(20, 19), 8.5, BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	match v:
		"doce":
			for q: Vector2i in [
				Vector2i(9, 18),
				Vector2i(14, 24),
				Vector2i(21, 16),
				Vector2i(23, 23),
				Vector2i(17, 20)
			]:
				_sobre(img, q.x, q.y, cor2)
		"azeda":
			for x: int in [11, 16, 21]:
				for y: int in range(L):
					if (y + x) % 3 == 0:
						_sobre(img, x, y, cor2.lerp(cor, 0.5))
		"xarope":
			_poli(
				img,
				[[7, 14], [25, 14], [24, 18], [20, 17], [19, 24], [16, 18], [11, 19], [8, 18]],
				cor2
			)
	_linha(img, Vector2(16, 12), Vector2(17, 5), 1.6, MARROM)
	_caule_folha(img, Vector2(17, 6), Color("3f8f2a"))
	_brilho(img, 8, 15)


func _f_bule(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	_elipse(m, Vector2(15, 19), 10, 8, BRANCO)
	_linha(m, Vector2(23, 18), Vector2(29, 11), 2.6, BRANCO)
	_anel(m, Vector2(5, 19), 4, 2, BRANCO)
	_ret(m, 11, 9, 19, 12, BRANCO)
	_pintar(img, m, cor, 0.35, 0.4)
	_disco(img, Vector2(15, 8), 1.6, cor2)
	for x: int in range(7, 24, 3):
		_sobre(img, x, 19, cor2)
	if v == "lascado":
		_poli(img, [[19, 11], [22, 11], [21, 14]], Color(0, 0, 0, 0))
	else:
		_linha(img, Vector2(12, 14), Vector2(15, 20), 1.0, ESCURO)
		_linha(img, Vector2(15, 20), Vector2(13, 25), 1.0, ESCURO)


func _f_xicara(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	match v:
		"garrafa":
			_ret(m, 9, 11, 22, 29, BRANCO)
			_ret(m, 12, 4, 19, 11, BRANCO)
			_pintar(img, m, cor, 0.3, 0.35)
			_ret(img, 12, 2, 19, 4, cor2)
			_ret(img, 9, 17, 22, 23, cor2)
			_ret(img, 9, 17, 22, 17, cor2.lightened(0.3))
			_ret(img, 10, 13, 10, 27, cor.lightened(0.5))
			return
		"copo":
			_poli(m, [[7, 7], [25, 7], [22, 28], [10, 28]], BRANCO)
			_pintar(img, m, Color("d8eef8"), 0.2, 0.3)
			_poli(img, [[9, 12], [23, 12], [21, 27], [11, 27]], cor)
			_ret(img, 9, 12, 23, 12, cor.lightened(0.3))
			_linha(img, Vector2(19, 4), Vector2(16, 14), 1.4, cor2.darkened(0.2))
			return
	## Xícara com pires (fina) ou caneca de chá.
	_elipse(m, Vector2(15, 26), 13, 3.5, BRANCO)
	_pintar(img, m, cor2, 0.25, 0.35)
	var c := _camada()
	_poli(c, [[5, 10], [25, 10], [22, 24], [8, 24]], BRANCO)
	_anel(c, Vector2(26, 16), 4.5, 2.4, BRANCO)
	_pintar(img, c, cor, 0.35, 0.4)
	_elipse(img, Vector2(15, 11), 9.5, 2, cor2.darkened(0.35) if v == "cha" else Color("8a5a2a"))
	if v == "fina":
		for x: int in range(8, 23, 4):
			_sobre(img, x, 17, cor2)
			_sobre(img, x + 1, 18, cor2)
	elif v == "cha":
		for k: int in range(2):
			_linha(img, Vector2(12 + k * 5, 7), Vector2(13 + k * 5, 3), 1.0, Color("c8c0d0"))


func _f_pulseira(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	for y: int in range(L):
		for x: int in range(L):
			var d := Vector2((x + 0.5 - 16) / 13.0, (y + 0.5 - 13) / 8.0)
			var i := Vector2((x + 0.5 - 16) / 9.0, (y + 0.5 - 13) / 3.2)
			if d.length() <= 1.0 and i.length() > 1.0:
				m.set_pixel(x, y, BRANCO)
	_pintar(img, m, cor, 0.3, 0.4)
	for i: int in range(10):
		var a := i * TAU / 10
		_p(img, int(16 + cos(a) * 11), int(13 + sin(a) * 5.5), cor2)


func _f_lingote(img: Image, cor: Color, luz: Color, _v: String) -> void:
	_poli(img, [[8, 10], [24, 10], [28, 17], [4, 17]], luz)
	_poli(img, [[4, 17], [28, 17], [26, 25], [6, 25]], cor)
	_ret(img, 6, 24, 26, 25, cor.darkened(0.35))
	_linha(img, Vector2(9, 13), Vector2(20, 13), 1.0, BRANCO)
	for x: int in range(9, 24, 4):
		_p(img, x, 21, cor.lightened(0.2))


func _f_armadura(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_poli(
		m,
		[[6, 6], [12, 4], [16, 8], [20, 4], [26, 6], [28, 14], [24, 28], [8, 28], [4, 14]],
		BRANCO
	)
	_pintar(img, m, cor, 0.4, 0.4)
	_poli(img, [[12, 12], [20, 12], [19, 24], [13, 24]], cor2)
	_disco(img, Vector2(16, 16), 2.0, cor.lightened(0.4))
	for x: int in [7, 25]:
		_ret(img, x - 1, 10, x + 1, 12, cor2)


func _f_pergaminho(img: Image, papel: Color, selo: Color, _v: String) -> void:
	var m := _camada()
	_ret(m, 7, 7, 24, 25, BRANCO)
	_pintar(img, m, papel, 0.2, 0.3)
	for y: int in [5, 25]:
		var r := _camada()
		_ret(r, 5, y, 26, y + 3, BRANCO)
		_pintar(img, r, papel.darkened(0.2), 0.3, 0.35)
	for y: int in [11, 14, 21]:
		_ret(img, 10, y, 21, y, Color("8a7a6a"))
	_disco(img, Vector2(16, 17.5), 3.0, selo)
	_p(img, 15, 17, selo.lightened(0.4))


func _f_creme(img: Image, creme: Color, cor2: Color, _v: String) -> void:
	var m := _camada()
	_elipse(m, Vector2(16, 25), 12, 4.5, BRANCO)
	_elipse(m, Vector2(16, 19), 9, 4, BRANCO)
	_elipse(m, Vector2(16, 13.5), 6, 3.5, BRANCO)
	_poli(m, [[12, 12], [17, 3], [20, 12]], BRANCO)
	_pintar(img, m, creme, 0.2, 0.2)
	for y: int in [22, 16]:
		_linha(img, Vector2(7, y), Vector2(25, y + 1), 1.0, cor2)
	_disco(img, Vector2(16, 6), 1.6, cor2)


func _f_saquinho(img: Image, cor: Color, laco: Color, _v: String) -> void:
	var m := _camada()
	_elipse(m, Vector2(16, 21), 10, 8, BRANCO)
	_poli(m, [[11, 14], [8, 5], [16, 9], [24, 5], [21, 14]], BRANCO)
	_pintar(img, m, cor, 0.3, 0.4)
	_ret(img, 10, 13, 22, 14, laco)
	_disco(img, Vector2(16, 13.5), 2.0, laco)
	for q: Vector2 in [Vector2(12, 20), Vector2(19, 23), Vector2(16, 18)]:
		_estrela(img, q, 2.2, 0.9, 4, laco.lightened(0.3), 0.0)


func _f_sobras(img: Image, cor: Color, polpa: Color, _v: String) -> void:
	## Miolo de maçã mordida.
	var m := _camada()
	_elipse(m, Vector2(16, 17), 6, 10, BRANCO)
	_elipse(m, Vector2(16, 8), 8, 3.5, BRANCO)
	_elipse(m, Vector2(16, 26), 8, 3.5, BRANCO)
	_pintar(img, m, polpa, 0.2, 0.3)
	_ret(img, 8, 6, 24, 8, cor)
	_ret(img, 8, 26, 24, 28, cor)
	_p(img, 15, 15, MARROM)
	_p(img, 17, 19, MARROM)
	_linha(img, Vector2(16, 5), Vector2(17, 1), 1.4, MARROM)


func _f_alho_poro(img: Image, branco: Color, verde: Color, _v: String) -> void:
	var m := _camada()
	_linha(m, Vector2(6, 26), Vector2(18, 14), 5.0, BRANCO)
	_pintar(img, m, branco, 0.3, 0.35)
	for k: int in range(3):
		var f := _camada()
		_linha(f, Vector2(17, 15), Vector2(22 + k * 3, 3 + k * 2), 3.0, BRANCO)
		_pintar(img, f, verde, 0.3, 0.35)
	for d: Vector2 in [Vector2(4, 28), Vector2(5, 30), Vector2(3, 26)]:
		_linha(img, Vector2(6, 26), d, 1.0, Color("c8b890"))


func _f_comida(img: Image, cor: Color, cor2: Color, v: String) -> void:
	var m := _camada()
	match v:
		"sorvete":
			_poli(m, [[9, 15], [23, 15], [16, 30]], BRANCO)
			_pintar(img, m, cor2, 0.3, 0.35)
			for k: int in range(4):
				_linha(img, Vector2(10 + k * 3, 16), Vector2(16, 28), 1.0, cor2.darkened(0.25))
			var s := _camada()
			_disco(s, Vector2(16, 11), 7.5, BRANCO)
			_disco(s, Vector2(16, 5), 3.5, BRANCO)
			_pintar(img, s, cor, 0.1, 0.2)
		"biscoito":
			_disco(m, Vector2(16, 16), 12, BRANCO)
			_pintar(img, m, cor2, 0.3, 0.35)
			for q: Vector2 in [
				Vector2(11, 12), Vector2(20, 11), Vector2(15, 19), Vector2(22, 20), Vector2(10, 21)
			]:
				_disco(img, q, 1.6, cor)
		"rosquinha":
			## Bolinho frito redondo: açúcar por cima (malassada) ou geleia vazando.
			_elipse(m, Vector2(16, 18), 12.5, 10, BRANCO)
			_pintar(img, m, cor, 0.3, 0.4)
			if cor2.get_luminance() > 0.6:
				for q: Vector2i in [
					Vector2i(10, 13),
					Vector2i(14, 11),
					Vector2i(19, 12),
					Vector2i(23, 15),
					Vector2i(12, 17),
					Vector2i(17, 16),
					Vector2i(21, 19),
					Vector2i(9, 21),
					Vector2i(15, 22)
				]:
					_sobre(img, q.x, q.y, cor2)
			else:
				var g := _camada()
				_elipse(g, Vector2(17, 17), 5, 3.5, BRANCO)
				_poli(g, [[19, 18], [23, 18], [22, 24], [20, 22]], BRANCO)
				_pintar(img, g, cor2, 0.4, 0.3)
		"muffin":
			_poli(m, [[7, 16], [25, 16], [22, 29], [10, 29]], BRANCO)
			_pintar(img, m, cor2, 0.2, 0.35)
			for x: int in range(9, 24, 3):
				_linha(img, Vector2(x, 17), Vector2(x + 1, 28), 1.0, cor2.darkened(0.2))
			var t := _camada()
			_elipse(t, Vector2(16, 13), 11, 7, BRANCO)
			_pintar(img, t, cor, 0.3, 0.35)
		"galette":
			_elipse(m, Vector2(16, 19), 13, 8, BRANCO)
			_pintar(img, m, cor, 0.3, 0.4)
			_elipse(img, Vector2(16, 17), 8, 4, cor2)
			_poli(img, [[16, 17], [24, 13], [26, 19]], cor.darkened(0.15))
		"bolo":
			_ret(m, 5, 13, 26, 27, BRANCO)
			_pintar(img, m, cor, 0.25, 0.4)
			_ret(img, 5, 13, 26, 15, cor2)
			_ret(img, 5, 20, 26, 21, cor2)
			_disco(img, Vector2(16, 10), 2.5, Color("d8283a"))
		"tigela":
			_elipse(m, Vector2(16, 18), 13, 10, BRANCO)
			for y: int in range(L):
				for x: int in range(L):
					if y < 16:
						m.set_pixel(x, y, Color(0, 0, 0, 0))
			_pintar(img, m, cor2, 0.3, 0.4)
			var t := _camada()
			_elipse(t, Vector2(16, 16), 12, 4, BRANCO)
			_pintar(img, t, cor, 0.25, 0.3)
			for q: Vector2i in [Vector2i(11, 15), Vector2i(18, 14), Vector2i(21, 17)]:
				_p(img, q.x, q.y, cor.darkened(0.3))
		"barra":
			_poli(m, [[4, 14], [24, 8], [28, 16], [8, 22]], BRANCO)
			_pintar(img, m, cor, 0.3, 0.4)
			_poli(img, [[14, 11], [20, 9], [24, 17], [18, 19]], cor2)
			_linha(img, Vector2(15, 12), Vector2(21, 16), 1.0, cor.darkened(0.2))
		"curry":
			_elipse(m, Vector2(16, 20), 14, 8, BRANCO)
			_pintar(img, m, Color("f0f0f4"), 0.15, 0.3)
			_elipse(img, Vector2(12, 19), 7, 5, cor2)
			_elipse(img, Vector2(20, 20), 7, 5, cor)
			_ret(img, 18, 18, 23, 19, Color("f07ab4"))
		"sanduiche":
			_poli(m, [[4, 22], [16, 8], [28, 22], [16, 28]], BRANCO)
			_pintar(img, m, cor, 0.3, 0.4)
			_poli(img, [[8, 19], [16, 11], [24, 19], [16, 23]], cor2)
			for q: Vector2i in [Vector2i(13, 16), Vector2i(18, 17), Vector2i(15, 20)]:
				_p(img, q.x, q.y, Color("d8283a"))
		"maca":
			_disco(m, Vector2(16, 20), 9, BRANCO)
			_pintar(img, m, cor, 0.35, 0.4)
			_linha(img, Vector2(16, 13), Vector2(16, 1), 1.4, Color("c8a060"))
			for x: int in range(L):
				_sobre(img, x, 15 + int(round(sin(x * 0.8))), cor2)
			_brilho(img, 11, 16)
		"espeto":
			_linha(img, Vector2(4, 29), Vector2(27, 3), 1.2, Color("c8a060"))
			for k: int in range(3):
				var c := Vector2(9, 23).lerp(Vector2(21, 9), k / 2.0)
				var b := _camada()
				_disco(b, c, 4.0, BRANCO)
				_pintar(img, b, cor if k % 2 == 0 else cor2, 0.4, 0.35)
				_p(img, int(c.x) - 1, int(c.y) - 2, BRANCO)
		"mochi_comida":
			_elipse(m, Vector2(16, 19), 11, 8, BRANCO)
			_pintar(img, m, cor, 0.2, 0.3)
			_elipse(img, Vector2(16, 17), 6, 3, cor2)
		"onigiri":
			_poli(m, [[16, 4], [28, 24], [24, 28], [8, 28], [4, 24]], BRANCO)
			_pintar(img, m, cor, 0.1, 0.25)
			_ret(img, 10, 20, 22, 28, cor2)
			_brilho(img, 13, 10)
		"coracao_chocolate":
			_disco(m, Vector2(11, 13), 6.5, BRANCO)
			_disco(m, Vector2(21, 13), 6.5, BRANCO)
			_poli(m, [[4.7, 15], [27.3, 15], [16, 28]], BRANCO)
			_pintar(img, m, cor, 0.3, 0.4)
			_disco(img, Vector2(24, 7), 2.5, cor2)
			_brilho(img, 8, 10)
		"carolina":
			_elipse(m, Vector2(16, 19), 12, 8, BRANCO)
			_pintar(img, m, cor, 0.3, 0.4)
			_ret(img, 5, 17, 27, 19, cor2)
			for q: Vector2i in [Vector2i(11, 12), Vector2i(19, 13), Vector2i(15, 22)]:
				_p(img, q.x, q.y, cor.lightened(0.35))
		"graos":
			_linha(img, Vector2(16, 30), Vector2(16, 8), 1.4, cor.darkened(0.3))
			for k: int in range(6):
				var y := 6 + k * 3.0
				for lado: int in [-1, 1]:
					var g := _camada()
					_elipse(g, Vector2(16 + lado * 3, y), 2.5, 1.6, BRANCO)
					_pintar(img, g, cor, 0.4, 0.3)
		"alcachofra":
			for k: int in range(4):
				var g := _camada()
				_elipse(g, Vector2(16, 24 - k * 5), 10 - k * 2, 5, BRANCO)
				_pintar(img, g, cor.lightened(k * 0.08), 0.3, 0.4)
			_disco(img, Vector2(16, 6), 2.5, Color("a050c0"))
		"nozes":
			for c: Vector2 in [Vector2(11, 19), Vector2(21, 17), Vector2(16, 25)]:
				var n := _camada()
				_elipse(n, c, 5.5, 6.5, BRANCO)
				_pintar(img, n, cor, 0.3, 0.4)
				_linha(img, c + Vector2(0, -5), c + Vector2(0, 5), 1.0, cor.darkened(0.35))
			_caule_folha(img, Vector2(16, 6), Color("3f8f2a"))
		"alho_poro":
			_f_alho_poro(img, cor, cor2, "")


func _f_fita(img: Image, cor: Color, cor2: Color, _v: String) -> void:
	## Fio vermelho com laço apertado no meio (Nó do Destino).
	for lado: int in [-1, 1]:
		var m := _camada()
		_anel(m, Vector2(16 + lado * 7, 13), 6.5, 3.5, BRANCO)
		_pintar(img, m, cor, 0.35, 0.4)
	var n := _camada()
	_disco(n, Vector2(16, 14), 3.2, BRANCO)
	_linha(n, Vector2(15, 16), Vector2(9, 29), 2.4, BRANCO)
	_linha(n, Vector2(17, 16), Vector2(24, 28), 2.4, BRANCO)
	_pintar(img, n, cor.darkened(0.1), 0.35, 0.4)
	_p(img, 15, 13, cor2)
	_p(img, 10, 11, cor2)
	_p(img, 22, 11, cor2)
