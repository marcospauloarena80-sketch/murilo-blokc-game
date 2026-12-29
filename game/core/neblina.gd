class_name Neblina
extends RefCounted
## Neblina localizada (ADR-054): longe do Ginásio Normal a neblina fica como
## sempre (esconde a borda do mundo, ADR-027); dentro da pegada do ginásio ela
## recua para a fachada, as torres e os telhados aparecerem inteiros, com
## transição suave numa faixa em volta. Só muda a distância desenhada: o mundo
## inteiro já está carregado, então nada de carga ou colisão depende disso.

const PADRAO := Vector2(24.0, 72.0)
const GINASIO := Vector2(90.0, 260.0)
const FAIXA := 40.0
## F-019: dentro de um prédio de ginásio fora do vale só existe o que o
## ChunkManager carregou (a pegada e MARGEM_GINASIO_CHUNKS em volta), então a
## neblina recua menos que no Normal para não mostrar a borda do carregado.
const GINASIO_JORNADA := Vector2(80.0, 170.0)

static var _areas_jornada: Array[Rect2] = []
static var _chave_areas: String = ""


## Início e fim da neblina (x, y) para o jogador em "pos" e a pegada "area"
## (x/z do mundo).
static func distancias(pos: Vector3, area: Rect2, perto: Vector2 = GINASIO) -> Vector2:
	var p := Vector2(pos.x, pos.z)
	var fora := Vector2(
		maxf(0.0, maxf(area.position.x - p.x, p.x - area.end.x)),
		maxf(0.0, maxf(area.position.y - p.y, p.y - area.end.y))
	)
	var t := clampf(1.0 - fora.length() / FAIXA, 0.0, 1.0)
	return PADRAO.lerp(perto, t * t * (3.0 - 2.0 * t))


## Pegadas dos 17 prédios fora do vale (refeito se mudar a semente da ordem ou a
## geometria).
static func areas_da_jornada() -> Array[Rect2]:
	var chave := "%d/%d" % [Zonas.semente(), Zonas.geometria()]
	if chave != _chave_areas:
		_chave_areas = chave
		_areas_jornada.clear()
		for tipo: String in PlantaGinasio.FISICOS:
			var c := PlantaGinasio.config(tipo)
			if tipo == "normal" or c.is_empty():
				continue
			var o := PlantaGinasio.origem(tipo)
			_areas_jornada.append(Rect2(o.x, o.y, float(c["largura"]), float(c["profundidade"])))
	return _areas_jornada


## Neblina na posição: a do Normal no vale, a de GINASIO_JORNADA nos prédios das
## zonas, o padrão no resto.
static func distancias_do_mundo(pos: Vector3) -> Vector2:
	var melhor := distancias(pos, area_do_ginasio())
	for area: Rect2 in areas_da_jornada():
		var v := distancias(pos, area, GINASIO_JORNADA)
		if v.y > melhor.y:
			melhor = v
	return melhor


## Pegada do Ginásio Normal no mundo (vazia se a planta não existir).
static func area_do_ginasio() -> Rect2:
	var c := PlantaGinasio.config("normal")
	if c.is_empty():
		return Rect2()
	var o := PlantaGinasio.origem("normal")
	return Rect2(o.x, o.y, float(c["largura"]), float(c["profundidade"]))
