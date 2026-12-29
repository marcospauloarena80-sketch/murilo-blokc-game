class_name EfeitosGolpe
extends Node3D
# gdlint: disable=max-file-lines
## Animação própria por golpe (BATALHA-UI, 08/nov/2026). Toca uma família de
## CatalogoGolpesVisuais: o atacante faz o movimento do corpo (por cima da
## animação physical/special do modelo, quando existe), o efeito viaja até o
## alvo, o impacto estoura no tempo certo, o alvo reage e o som toca. Tudo com
## meshes simples (unshaded, sem sombra) de um pool reaproveitado — nada é
## criado nem liberado a cada golpe depois do aquecimento. Coordenadas no
## espaço da Arena3D (pai deste nó).

signal impacto(lado_alvo: int)

const POOL_INICIAL: int = 48
const POOL_MAXIMO: int = 120
const PASSO_JATO_S: float = 0.035
const VIAGEM_JATO_S: float = 0.32

var intensidade: float = 1.0  ## 1 = batalha comum; maior nas batalhas de líder
## Chamado no impacto com a força do tremor (a Arena3D sacode a câmera).
var tremer_camera: Callable = Callable()

var _livres: Array[MeshInstance3D] = []
var _em_uso: Array[MeshInstance3D] = []
var _malhas: Dictionary = {}
var _tweens: Array[Tween] = []
var _rng := RandomNumberGenerator.new()
var _sons: Dictionary = {}
var _tocadores: Array[AudioStreamPlayer] = []


func _ready() -> void:
	_rng.seed = 2611
	for i in range(POOL_INICIAL):
		_livres.append(_nova_peca())


## Peças em uso agora (testes: o pool volta a zero quando o golpe termina).
func pecas_em_uso() -> int:
	return _em_uso.size()


func pecas_no_pool() -> int:
	return _livres.size() + _em_uso.size()


func cancelar() -> void:
	for tween: Tween in _tweens:
		if tween.is_valid():
			tween.kill()
	_tweens.clear()
	for peca: MeshInstance3D in _em_uso.duplicate():
		_devolver(peca)


## Toca o golpe. atacante/alvo: corpos da arena (alvo pode ser o próprio para
## golpes de status); base_*: posições de repouso; sentido: +1 para +X.
## Devolve a duração total em segundos.
func tocar(
	visual: Dictionary,
	atacante: Node3D,
	alvo: Node3D,
	cena: Dictionary,
	atraso: float,
	acertou: bool,
) -> float:
	var duracao := float(visual.get("duracao_s", 1.0))
	var t_hit := duracao * float(visual.get("impacto_em", 0.5))
	var roteiro := create_tween()
	_tweens.append(roteiro)
	roteiro.set_parallel(true)
	roteiro.tween_interval(atraso + duracao)
	var ctx := {
		"v": visual,
		"r": roteiro,
		"atraso": atraso,
		"dur": duracao,
		"hit": t_hit,
		"a": atacante,
		"b": alvo,
		"base_a": cena["base_a"],
		"base_b": cena["base_b"],
		"sentido": float(cena["sentido"]),
		"alt_a": float(cena.get("alt_a", 0.8)),
		"alt_b": float(cena.get("alt_b", 0.8)),
		"lado_b": int(cena.get("lado_b", 1)),
		"cor": visual.get("cor", Color.WHITE),
		"acertou": acertou,
	}
	var anim := String(visual.get("anim", ""))
	if anim != "" and atacante.has_method("tocar"):
		_em(ctx, 0.0, func() -> void: atacante.call("tocar", anim, true))
	if String(visual.get("brilho", "")) == "metal":
		_em(ctx, 0.0, _brilhar.bind(atacante, Color(0.85, 0.9, 1.0), t_hit + 0.1))
	_mover_corpo(ctx)
	_efeito(ctx)
	var no_alvo := String(visual.get("impacto", "")) + String(visual.get("reacao", "")) != ""
	if acertou and no_alvo:
		_em(ctx, t_hit, _no_impacto.bind(ctx))
	_em(ctx, duracao, _repousar.bind(ctx))
	return duracao


## --- Roteiro ---


func _em(ctx: Dictionary, t: float, acao: Callable) -> void:
	(ctx["r"] as Tween).tween_callback(acao).set_delay(float(ctx["atraso"]) + maxf(t, 0.0))


## Propriedade de de -> para entre t e t + dur (tempos relativos ao golpe).
func _mover(
	ctx: Dictionary, obj: Object, prop: String, de: Variant, para: Variant, t: float, dur: float
) -> void:
	(
		(ctx["r"] as Tween)
		. tween_property(obj, prop, para, maxf(dur, 0.01))
		. from(de)
		. set_delay(float(ctx["atraso"]) + maxf(t, 0.0))
		. set_trans(Tween.TRANS_QUAD)
		. set_ease(Tween.EASE_OUT)
	)


func _repousar(ctx: Dictionary) -> void:
	for chave: String in ["a", "b"]:
		var corpo := ctx[chave] as Node3D
		if not is_instance_valid(corpo):
			continue
		var base: Vector3 = ctx["base_a"] if chave == "a" else ctx["base_b"]
		corpo.position = base
		corpo.rotation = Vector3(0.0, corpo.get_meta("giro_base", corpo.rotation.y), 0.0)
		corpo.scale = Vector3.ONE * float(corpo.get_meta("escala_base", 1.0))
		corpo.visible = true


## --- Pontos de origem ---


# gdlint: disable=max-returns
func _ponto(ctx: Dictionary, nome: String) -> Vector3:
	var base_a: Vector3 = ctx["base_a"]
	var base_b: Vector3 = ctx["base_b"]
	var s: float = ctx["sentido"]
	var alt_a: float = ctx["alt_a"]
	var alt_b: float = ctx["alt_b"]
	match nome:
		"boca":
			return base_a + Vector3(s * 0.35, alt_a * 0.68, 0.0)
		"cabeca":
			return base_a + Vector3(s * 0.2, alt_a * 0.9, 0.0)
		"frente":
			return base_a + Vector3(s * 0.45, alt_a * 0.5, 0.0)
		"cauda":
			return base_a + Vector3(-s * 0.35, alt_a * 0.35, 0.0)
		"chao":
			return base_a + Vector3(s * 0.3, 0.05, 0.0)
		"ceu":
			return base_b + Vector3(0.0, alt_b + 3.0, 0.0)
		"alvo":
			return base_b + Vector3(0.0, alt_b * 0.5, 0.0)
		"alvo_frente":
			return base_b + Vector3(-s * 0.3, alt_b * 0.5, 0.0)
		"alvo_chao":
			return base_b + Vector3(0.0, 0.05, 0.0)
		_:
			return base_a + Vector3(0.0, alt_a * 0.5, 0.0)


## --- Movimento do corpo do atacante ---


func _mover_corpo(ctx: Dictionary) -> void:
	var corpo := ctx["a"] as Node3D
	var base: Vector3 = ctx["base_a"]
	var s: float = ctx["sentido"]
	var hit: float = ctx["hit"]
	var dur: float = ctx["dur"]
	var volta := maxf(dur - hit - 0.05, 0.12)
	var distancia := absf((ctx["base_b"] as Vector3).x - base.x)
	var contato := base + Vector3(s * maxf(distancia - 0.85, 0.2), 0.0, 0.0)
	var giro_y: float = corpo.get_meta("giro_base", corpo.rotation.y)
	match String((ctx["v"] as Dictionary).get("corpo", "")):
		"investida":
			var atras := base - Vector3(s * 0.15, 0.0, 0.0)
			_mover(ctx, corpo, "position", base, atras, 0.0, hit * 0.3)
			_mover(ctx, corpo, "position", atras, contato, hit * 0.3, hit * 0.7)
			_mover(ctx, corpo, "position", contato, base, hit + 0.05, volta)
		"cabecada":
			var atras := base - Vector3(s * 0.25, 0.0, 0.0)
			_mover(ctx, corpo, "position", base, atras, 0.0, hit * 0.4)
			_mover(ctx, corpo, "rotation:x", 0.0, 0.35, 0.0, hit * 0.4)
			_mover(ctx, corpo, "rotation:x", 0.35, -0.55, hit * 0.4, hit * 0.6)
			_mover(ctx, corpo, "position", atras, contato, hit * 0.4, hit * 0.6)
			_mover(ctx, corpo, "rotation:x", -0.55, 0.0, hit + 0.05, volta)
			_mover(ctx, corpo, "position", contato, base, hit + 0.05, volta)
		"giro_cauda":
			var meio := base.lerp(contato, 0.7)
			_mover(ctx, corpo, "position", base, meio, 0.0, hit * 0.5)
			_mover(ctx, corpo, "rotation:y", giro_y, giro_y + TAU, hit * 0.35, hit * 0.75)
			_mover(ctx, corpo, "position", meio, base, hit + 0.1, volta - 0.05)
		"garra", "soco", "mordida", "rajada", "agarrar":
			_mover(ctx, corpo, "position", base, contato, 0.0, hit * 0.85)
			_golpes_curtos(ctx, corpo, contato, hit)
			_mover(ctx, corpo, "position", contato, base, hit + 0.12, volta - 0.07)
		"chute":
			var no_ar := contato + Vector3(0.0, 0.45, 0.0)
			_mover(ctx, corpo, "position", base, no_ar, 0.0, hit)
			_mover(ctx, corpo, "rotation:z", 0.0, -s * 0.7, hit * 0.5, hit * 0.5)
			_mover(ctx, corpo, "rotation:z", -s * 0.7, 0.0, hit + 0.05, volta)
			_mover(ctx, corpo, "position", no_ar, base, hit + 0.05, volta)
		"salto":
			_arco(ctx, corpo, base, contato, 1.3, 0.0, hit)
			_mover(ctx, corpo, "position", contato, base, hit + 0.12, volta - 0.07)
		"giro":
			_mover(ctx, corpo, "rotation:y", giro_y, giro_y + TAU * 2.0, 0.0, hit)
			_mover(ctx, corpo, "position", base, contato, 0.0, hit)
			_mover(ctx, corpo, "position", contato, base, hit + 0.05, volta)
		"voo":
			var alto := base + Vector3(-s * 0.3, 1.2, 0.0)
			_mover(ctx, corpo, "position", base, alto, 0.0, hit * 0.45)
			_mover(ctx, corpo, "rotation:x", 0.0, -0.6, hit * 0.45, hit * 0.2)
			_mover(ctx, corpo, "position", alto, contato, hit * 0.45, hit * 0.55)
			_mover(ctx, corpo, "rotation:x", -0.6, 0.0, hit + 0.05, volta)
			_mover(ctx, corpo, "position", contato, base, hit + 0.05, volta)
		"vulto":
			_em(ctx, hit * 0.2, func() -> void: corpo.visible = false)
			_em(ctx, hit - 0.08, func() -> void: corpo.visible = true)
			_mover(ctx, corpo, "position", base, contato, hit * 0.2, hit * 0.7)
			_mover(ctx, corpo, "position", contato, base, hit + 0.1, volta - 0.05)
		"pisotear":
			var alto := base + Vector3(0.0, 0.55, 0.0)
			_mover(ctx, corpo, "position", base, alto, 0.0, hit * 0.7)
			_mover(ctx, corpo, "position", alto, base, hit * 0.7, hit * 0.3)
		_:
			_postura(ctx, corpo, base)


## Movimentos que ficam no lugar (golpes à distância e de status).
func _postura(ctx: Dictionary, corpo: Node3D, base: Vector3) -> void:
	var s: float = ctx["sentido"]
	var hit: float = ctx["hit"]
	var dur: float = ctx["dur"]
	var esc: float = corpo.get_meta("escala_base", 1.0)
	match String((ctx["v"] as Dictionary).get("corpo", "")):
		"lancar", "sopro", "rugido":
			var frente := base + Vector3(s * 0.15, 0.0, 0.0)
			_mover(ctx, corpo, "rotation:x", 0.0, 0.3, 0.0, hit * 0.35)
			_mover(ctx, corpo, "rotation:x", 0.3, -0.18, hit * 0.35, hit * 0.25)
			_mover(ctx, corpo, "position", base, frente, hit * 0.35, hit * 0.25)
			_mover(ctx, corpo, "rotation:x", -0.18, 0.0, hit + 0.1, dur - hit - 0.15)
			_mover(ctx, corpo, "position", frente, base, hit + 0.1, dur - hit - 0.15)
		"abrir":
			var alto := base + Vector3(0.0, 0.3, 0.0)
			_mover(ctx, corpo, "position", base, alto, 0.0, hit * 0.5)
			_mover(ctx, corpo, "position", alto, base, hit * 0.5, hit * 0.5)
		"concentrar", "inflar":
			var grande := 1.35 if ctx["v"]["corpo"] == "inflar" else 1.12
			_mover(ctx, corpo, "scale", Vector3.ONE * esc, Vector3(esc, esc * 0.85, esc), 0.0, 0.2)
			_mover(
				ctx,
				corpo,
				"scale",
				Vector3(esc, esc * 0.85, esc),
				Vector3.ONE * esc * grande,
				0.2,
				hit - 0.2
			)
			_mover(ctx, corpo, "scale", Vector3.ONE * esc * grande, Vector3.ONE * esc, hit, 0.25)
		"canto", "sacudir":
			var amp := 0.2 if ctx["v"]["corpo"] == "canto" else 0.3
			var passos := 3 if ctx["v"]["corpo"] == "canto" else 5
			var passo := hit / float(passos)
			for i in range(passos):
				var lado := amp if i % 2 == 0 else -amp
				_mover(ctx, corpo, "rotation:z", -lado, lado, passo * i, passo)
			_mover(ctx, corpo, "rotation:z", amp, 0.0, hit, 0.15)
		"sumir":
			var baixo := base - Vector3(0.0, 0.25, 0.0)
			_mover(ctx, corpo, "position", base, baixo, 0.0, hit * 0.5)
			_mover(ctx, corpo, "position", baixo, base, hit, dur - hit - 0.05)


## Dois ou três golpes curtos no contato (soco, garra, mordida, rajada).
func _golpes_curtos(ctx: Dictionary, corpo: Node3D, contato: Vector3, hit: float) -> void:
	var s: float = ctx["sentido"]
	var tipo := String((ctx["v"] as Dictionary)["corpo"])
	if tipo == "mordida":
		var esc: float = corpo.get_meta("escala_base", 1.0)
		var estica := Vector3(esc * 0.9, esc * 1.15, esc * 1.15)
		_mover(ctx, corpo, "scale", Vector3.ONE * esc, estica, hit * 0.6, hit * 0.3)
		_mover(ctx, corpo, "scale", estica, Vector3.ONE * esc, hit, 0.12)
		return
	if tipo == "agarrar":
		_mover(ctx, corpo, "rotation:y", corpo.rotation.y, corpo.rotation.y + PI, hit, 0.3)
		return
	var golpes := 3 if tipo == "rajada" else 2
	for i in range(golpes):
		var t := hit - 0.1 * float(golpes - i)
		var perto := contato + Vector3(s * 0.15, 0.0, 0.0)
		_mover(ctx, corpo, "position", contato, perto, t, 0.05)
		_mover(ctx, corpo, "position", perto, contato, t + 0.05, 0.05)
	if tipo == "garra":
		_mover(ctx, corpo, "rotation:z", 0.0, s * 0.35, hit - 0.15, 0.15)
		_mover(ctx, corpo, "rotation:z", s * 0.35, 0.0, hit, 0.15)


## Salto em arco (corpo ou peça) de de até para, com altura no meio.
func _arco(
	ctx: Dictionary, obj: Node3D, de: Vector3, para: Vector3, altura: float, t: float, dur: float
) -> void:
	var mover := func(f: float) -> void:
		if is_instance_valid(obj):
			obj.position = de.lerp(para, f) + Vector3(0.0, altura * 4.0 * f * (1.0 - f), 0.0)
	(ctx["r"] as Tween).tween_method(mover, 0.0, 1.0, maxf(dur, 0.01)).set_delay(
		float(ctx["atraso"]) + maxf(t, 0.0)
	)


## --- Efeito até o alvo ---


func _efeito(ctx: Dictionary) -> void:
	var v: Dictionary = ctx["v"]
	var forma := String(v.get("forma", "esfera"))
	var hit: float = ctx["hit"]
	var origem := _ponto(ctx, String(v.get("origem", "corpo")))
	var alvo := _ponto(ctx, "alvo")
	var qtd := int(v.get("quantidade", 1))
	match String(v.get("efeito", "")):
		"jato":
			var inicio := hit * 0.25
			var passos := int((hit + 0.15 - inicio) / PASSO_JATO_S)
			for i in range(passos):
				var t := inicio + i * PASSO_JATO_S
				_em(ctx, t, _gota_de_jato.bind(ctx, forma, origem, alvo))
		"projetil", "projetil_arco":
			var arco := 0.9 if v["efeito"] == "projetil_arco" else 0.0
			for i in range(qtd):
				var viagem := 0.4
				var t := hit - viagem - 0.07 * float(qtd - 1 - i)
				var desvio := _espalhar(0.18) if qtd > 1 else Vector3.ZERO
				_em(ctx, t, _lancar.bind(forma, ctx["cor"], origem, alvo + desvio, viagem, arco))
		"esfera":
			_em(ctx, hit * 0.15, _carregar_esfera.bind(ctx, forma, origem, alvo))
		"raio":
			_em(ctx, hit - 0.3, _feixe.bind(ctx, origem, alvo, 0.55))
		"relampago":
			_em(ctx, hit - 0.15, _relampago.bind(ctx, origem, alvo))
		"relampago_do_ceu":
			_em(ctx, hit - 0.15, _relampago.bind(ctx, _ponto(ctx, "ceu"), alvo))
		"do_ceu":
			for i in range(qtd):
				var t := hit - 0.45 + 0.08 * i
				var queda := alvo + _espalhar(0.35)
				var topo := queda + Vector3(0.0, 3.2, 0.0)
				_em(ctx, t, _lancar.bind(forma, ctx["cor"], topo, queda, 0.45, 0.0))
		"onda":
			for i in range(3):
				_em(ctx, hit - 0.45 + 0.13 * i, _anel_viajante.bind(ctx, origem, alvo, 0.45))
		"parede":
			_em(ctx, hit - 0.6, _parede.bind(ctx))
		"redemoinho":
			for i in range(qtd):
				_em(ctx, hit - 0.45 + 0.06 * i, _helice.bind(ctx, forma, origem, alvo, i))
		"nuvem":
			for i in range(8):
				var destino := alvo + _espalhar(0.4)
				_em(
					ctx,
					hit * 0.2 + 0.05 * i,
					_lancar.bind(forma, ctx["cor"], origem, destino, 0.7, 0.3)
				)
		"drenar":
			for i in range(6):
				var de := alvo + _espalhar(0.3)
				var para := _ponto(ctx, "corpo")
				_em(
					ctx,
					hit + 0.1 + 0.07 * i,
					_lancar.bind("esfera", ctx["cor"], de, para, 0.5, 0.5)
				)
		"tremor":
			_em(ctx, hit - 0.3, _ondas_no_chao.bind(ctx))
		"contato", "contato_multiplo":
			pass  ## o impacto já sai no ponto de contato (alvo_frente)
		"aura_rastro":
			for i in range(int(hit / 0.06)):
				_em(ctx, 0.06 * i, _rastro.bind(ctx, forma))
		"presas":
			_em(ctx, hit - 0.2, _presas.bind(ctx))
		"corte":
			_em(ctx, hit - 0.05, _cortes.bind(ctx, alvo))
		"chicote":
			_em(ctx, hit - 0.3, _chicote.bind(ctx, origem, alvo))
		"sombra":
			for i in range(8):
				var de := _ponto(ctx, "alvo_chao") + _espalhar(0.35)
				_em(ctx, hit - 0.5 + 0.05 * i, _subir.bind(forma, Color(0.25, 0.1, 0.35), de, 1.4))
		"brilhos":
			for i in range(8):
				var p := alvo + _espalhar(0.55)
				_em(ctx, hit - 0.4 + 0.06 * i, _brilho_no_ponto.bind(forma, ctx["cor"], p))
		"explosao_propria":
			_em(ctx, hit - 0.3, _flash.bind(_ponto(ctx, "corpo"), Color(1, 0.95, 0.7), 2.4, 0.5))
		"bumerangue":
			_em(ctx, hit - 0.4, _lancar.bind(forma, ctx["cor"], origem, alvo, 0.4, 0.4, true))
			_em(ctx, hit, _lancar.bind(forma, ctx["cor"], alvo, origem, 0.45, 0.4, true))
		"aura":
			for i in range(10):
				var de := _ponto(ctx, "chao") + _espalhar(0.4)
				_em(ctx, 0.07 * i, _subir.bind(forma, ctx["cor"], de, 1.3))
			_em(ctx, 0.1, _anel_no_corpo.bind(ctx))
		"barreira":
			_em(ctx, 0.15, _bolha.bind(ctx))
		"cura":
			for i in range(10):
				var de := _ponto(ctx, "chao") + _espalhar(0.45)
				_em(ctx, 0.08 * i, _subir.bind(forma, Color(0.45, 1.0, 0.55), de, 1.5))
		"clima":
			for i in range(18):
				var x := lerpf(-2.4, 2.4, _rng.randf())
				var topo := Vector3(x, 3.0, _rng.randf_range(-0.6, 0.6))
				var chao := Vector3(x, 0.05, topo.z)
				_em(ctx, 0.05 * i, _lancar.bind(forma, ctx["cor"], topo, chao, 0.7, 0.0))
		"clarao":
			_em(ctx, hit - 0.1, _flash.bind(origem, Color(1, 1, 1), 1.2, 0.35))
			_em(ctx, hit, _flash.bind(alvo, ctx["cor"], 1.0, 0.35))


## --- Impacto e reação do alvo ---


func _no_impacto(ctx: Dictionary) -> void:
	var v: Dictionary = ctx["v"]
	var tipo_impacto := String(v.get("impacto", ""))
	var ponto := _ponto(ctx, "alvo_frente" if v.get("efeito") in ["contato"] else "alvo")
	var cor: Color = ctx["cor"]
	match tipo_impacto:
		"fogo":
			_estouro(ponto, "chama", Color(1.0, 0.55, 0.1), 10, 0.7)
			_flash(ponto, Color(1.0, 0.8, 0.3), 1.1, 0.3)
		"explosao":
			_estouro(ponto, "esfera", cor, 10, 0.9)
			_flash(ponto, cor.lerp(Color.WHITE, 0.5), 1.6, 0.35)
		"respingo":
			_estouro(ponto, "gota", cor, 10, 0.8, 0.6)
		"faiscas":
			_estouro(ponto, "faisca", Color(1.0, 0.95, 0.3), 12, 0.8)
			_flash(ponto, Color(1, 1, 0.6), 1.0, 0.2)
		"metal":
			_estouro(ponto, "faisca", Color(0.9, 0.93, 1.0), 12, 0.8)
			_flash(ponto, Color(0.85, 0.9, 1.0), 1.3, 0.25)
			_anel_fixo(ponto, Color(0.8, 0.85, 0.95), 1.4)
		"estrela":
			_estouro(ponto, "estrela", Color(1, 1, 0.85), 6, 0.6)
			_flash(ponto, cor.lerp(Color.WHITE, 0.6), 0.9, 0.2)
		"poeira":
			_estouro(ponto - Vector3(0, 0.3, 0), "pedra", Color(0.6, 0.48, 0.32), 10, 0.7, 0.4)
		"cristais":
			_estouro(ponto, "cristal", Color(0.75, 0.92, 1.0), 10, 0.8)
		"corte":
			_cortes(ctx, ponto)
		"pulso":
			_anel_fixo(ponto, cor, 1.6)
		"nuvem":
			_estouro(ponto, "po", cor, 8, 0.5)
	if tipo_impacto != "" and tremer_camera.is_valid():
		var forte := tipo_impacto in ["explosao", "poeira", "metal"]
		tremer_camera.call((0.12 if forte else 0.06) * intensidade)
	_som(String(v.get("som", "")))
	_reagir(ctx)
	impacto.emit(int(ctx["lado_b"]))


func _reagir(ctx: Dictionary) -> void:
	var alvo := ctx["b"] as Node3D
	if alvo == ctx["a"] or not is_instance_valid(alvo):
		return
	var base: Vector3 = ctx["base_b"]
	var s: float = ctx["sentido"]
	var esc: float = alvo.get_meta("escala_base", 1.0)
	var tw := create_tween()
	_tweens.append(tw)
	match String((ctx["v"] as Dictionary).get("reacao", "")):
		"recuo":
			var longe := base + Vector3(s * 0.45 * intensidade, 0.0, 0.0)
			tw.tween_property(alvo, "position", longe, 0.1).set_trans(Tween.TRANS_QUAD)
			tw.parallel().tween_property(alvo, "rotation:x", 0.3, 0.1)
			tw.tween_property(alvo, "position", base, 0.3)
			tw.parallel().tween_property(alvo, "rotation:x", 0.0, 0.3)
		"tremer", "flutuar":
			var y := 0.35 if (ctx["v"] as Dictionary)["reacao"] == "flutuar" else 0.0
			for i in range(4):
				var dx := 0.08 if i % 2 == 0 else -0.08
				tw.tween_property(alvo, "position", base + Vector3(dx, y, 0.0), 0.05)
			tw.tween_property(alvo, "position", base, 0.15)
		"salto":
			tw.tween_property(alvo, "position:y", base.y + 0.45, 0.15).set_trans(Tween.TRANS_QUAD)
			tw.tween_property(alvo, "position:y", base.y, 0.2).set_trans(Tween.TRANS_BOUNCE)
		"cambalear":
			tw.tween_property(alvo, "rotation:z", 0.3, 0.12)
			tw.tween_property(alvo, "rotation:z", -0.3, 0.2)
			tw.tween_property(alvo, "rotation:z", 0.0, 0.12)
		"encolher":
			tw.tween_property(alvo, "scale", Vector3.ONE * esc * 0.85, 0.12)
			tw.tween_property(alvo, "scale", Vector3.ONE * esc, 0.25)
		"achatar":
			tw.tween_property(alvo, "scale", Vector3(esc * 1.25, esc * 0.5, esc * 1.25), 0.08)
			tw.tween_property(alvo, "scale", Vector3.ONE * esc, 0.3).set_trans(Tween.TRANS_ELASTIC)
		"arremessado":
			tw.tween_property(alvo, "position", base + Vector3(s * 0.4, 0.9, 0.0), 0.2)
			tw.parallel().tween_property(alvo, "rotation:z", s * 1.2, 0.2)
			tw.tween_property(alvo, "position", base, 0.18).set_trans(Tween.TRANS_BOUNCE)
			tw.parallel().tween_property(alvo, "rotation:z", 0.0, 0.25)
		_:
			tw.tween_interval(0.01)


## --- Peças (pool) ---


func _nova_peca() -> MeshInstance3D:
	var peca := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	peca.material_override = mat
	peca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	peca.visible = false
	add_child(peca)
	return peca


func _pegar(forma: String, cor: Color, pos: Vector3, escala: float) -> MeshInstance3D:
	var peca: MeshInstance3D
	if not _livres.is_empty():
		peca = _livres.pop_back()
	elif _em_uso.size() < POOL_MAXIMO:
		peca = _nova_peca()
	else:
		return null
	_em_uso.append(peca)
	peca.mesh = _malha(forma)
	(peca.material_override as StandardMaterial3D).albedo_color = cor
	peca.position = pos
	peca.rotation = Vector3.ZERO
	peca.scale = Vector3.ONE * escala * intensidade
	peca.visible = true
	return peca


func _devolver(peca: MeshInstance3D) -> void:
	if not is_instance_valid(peca) or not _em_uso.has(peca):
		return
	_em_uso.erase(peca)
	peca.visible = false
	_livres.append(peca)


func _malha(forma: String) -> Mesh:
	if _malhas.has(forma):
		return _malhas[forma]
	var malha: Mesh
	match forma:
		"pedra", "faisca":
			var caixa := BoxMesh.new()
			caixa.size = Vector3(0.35, 0.3, 0.3) if forma == "pedra" else Vector3(0.12, 0.12, 0.4)
			malha = caixa
		"lamina", "folha", "pena", "vinha", "agulha", "osso", "feixe":
			var placa := BoxMesh.new()
			match forma:
				"lamina":
					placa.size = Vector3(0.7, 0.05, 0.2)
				"folha", "pena":
					placa.size = Vector3(0.3, 0.04, 0.18)
				"vinha", "feixe":
					placa.size = Vector3(1.0, 1.0, 1.0)
				"agulha":
					placa.size = Vector3(0.4, 0.05, 0.05)
				"osso":
					placa.size = Vector3(0.55, 0.12, 0.12)
			malha = placa
		"cristal", "presa", "estrela":
			var prisma := PrismMesh.new()
			prisma.size = (
				Vector3(0.25, 0.45, 0.25) if forma != "estrela" else Vector3(0.3, 0.3, 0.1)
			)
			malha = prisma
		"anel":
			var toro := TorusMesh.new()
			toro.inner_radius = 0.42
			toro.outer_radius = 0.5
			toro.rings = 16
			toro.ring_segments = 6
			malha = toro
		_:
			var esfera := SphereMesh.new()
			var raio := 0.5 if forma == "esfera_grande" else 0.18
			esfera.radius = raio
			esfera.height = raio * (2.6 if forma == "gota" else 2.0)
			esfera.radial_segments = 8
			esfera.rings = 4
			malha = esfera
	_malhas[forma] = malha
	return malha


## Peça viajando de -> para em dur s (arco = altura no meio); some no fim.
func _lancar(
	forma: String,
	cor: Color,
	de: Vector3,
	para: Vector3,
	dur: float,
	arco: float = 0.0,
	girar: bool = false
) -> void:
	var peca := _pegar(forma, cor, de, 1.0)
	if peca == null:
		return
	peca.look_at_from_position(de, para + Vector3(0.0001, 0.0, 0.0001), Vector3.UP)
	var tw := create_tween()
	_tweens.append(tw)
	var mover := func(f: float) -> void:
		peca.position = de.lerp(para, f) + Vector3(0.0, arco * 4.0 * f * (1.0 - f), 0.0)
		if girar:
			peca.rotation.y = f * TAU * 3.0
	tw.tween_method(mover, 0.0, 1.0, dur)
	tw.tween_callback(_devolver.bind(peca))


func _gota_de_jato(ctx: Dictionary, forma: String, origem: Vector3, alvo: Vector3) -> void:
	var cor: Color = ctx["cor"]
	if forma == "chama":
		cor = Color(1.0, 0.85, 0.25).lerp(Color(1.0, 0.3, 0.05), _rng.randf())
	var peca := _pegar(forma, cor, origem, 0.5)
	if peca == null:
		return
	var destino := alvo + _espalhar(0.12)
	var tw := create_tween()
	_tweens.append(tw)
	tw.set_parallel(true)
	tw.tween_property(peca, "position", destino, VIAGEM_JATO_S)
	tw.tween_property(peca, "scale", Vector3.ONE * 1.8 * intensidade, VIAGEM_JATO_S)
	var mat := peca.material_override as StandardMaterial3D
	tw.tween_property(mat, "albedo_color:a", 0.0, VIAGEM_JATO_S * 0.4).set_delay(
		VIAGEM_JATO_S * 0.6
	)
	tw.chain().tween_callback(_devolver.bind(peca))


func _carregar_esfera(ctx: Dictionary, forma: String, origem: Vector3, alvo: Vector3) -> void:
	var peca := _pegar(forma, ctx["cor"], origem, 0.1)
	if peca == null:
		return
	var carga := float(ctx["hit"]) * 0.85 - 0.4
	var tw := create_tween()
	_tweens.append(tw)
	tw.tween_property(peca, "scale", Vector3.ONE * 0.8 * intensidade, maxf(carga, 0.1))
	tw.tween_property(peca, "position", alvo, 0.4).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(_devolver.bind(peca))


## Caixa esticada entre dois pontos (feixe/raio/chicote), alinhada em X local.
func _segmento(cor: Color, de: Vector3, para: Vector3, largura: float) -> MeshInstance3D:
	var peca := _pegar("feixe", cor, (de + para) / 2.0, 1.0)
	if peca == null:
		return null
	var d := para - de
	peca.basis = Basis.looking_at(
		d.normalized(), Vector3.UP if absf(d.y) < d.length() * 0.95 else Vector3.RIGHT
	)
	peca.scale = Vector3(largura, largura, d.length())
	return peca


func _feixe(ctx: Dictionary, origem: Vector3, alvo: Vector3, dur: float) -> void:
	var largura := 0.22 * intensidade
	var peca := _segmento(ctx["cor"], origem, alvo, 0.01)
	var miolo := _segmento(Color(1, 1, 1, 0.9), origem, alvo, 0.01)
	var tw := create_tween()
	_tweens.append(tw)
	tw.set_parallel(true)
	for p: MeshInstance3D in [peca, miolo]:
		if p == null:
			continue
		var w := largura if p == peca else largura * 0.4
		var comprido: float = p.scale.z
		tw.tween_property(p, "scale", Vector3(w, w, comprido), 0.12)
		tw.tween_property(p, "scale", Vector3(0.01, 0.01, comprido), 0.15).set_delay(dur - 0.15)
		tw.tween_callback(_devolver.bind(p)).set_delay(dur)


func _relampago(ctx: Dictionary, de: Vector3, para: Vector3) -> void:
	var pontos: Array[Vector3] = [de]
	for i in range(1, 5):
		pontos.append(de.lerp(para, i / 5.0) + _espalhar(0.25))
	pontos.append(para)
	var cor := Color(1.0, 0.95, 0.4)
	var tw := create_tween()
	_tweens.append(tw)
	tw.set_parallel(true)
	for i in range(pontos.size() - 1):
		var seg := _segmento(cor, pontos[i], pontos[i + 1], 0.07 * intensidade)
		if seg == null:
			continue
		for k in range(3):
			tw.tween_callback(func() -> void: seg.visible = k % 2 == 0).set_delay(0.07 * k)
		tw.tween_callback(_devolver.bind(seg)).set_delay(0.3)
	_flash(para, ctx["cor"], 0.8, 0.2)


func _anel_viajante(ctx: Dictionary, de: Vector3, para: Vector3, dur: float) -> void:
	var peca := _pegar("anel", ctx["cor"], de, 0.4)
	if peca == null:
		return
	peca.rotation = Vector3(0.0, 0.0, PI / 2.0)
	var tw := create_tween()
	_tweens.append(tw)
	tw.set_parallel(true)
	tw.tween_property(peca, "position", para, dur)
	tw.tween_property(peca, "scale", Vector3.ONE * 1.6 * intensidade, dur)
	var mat := peca.material_override as StandardMaterial3D
	tw.tween_property(mat, "albedo_color:a", 0.0, dur * 0.4).set_delay(dur * 0.6)
	tw.chain().tween_callback(_devolver.bind(peca))


func _anel_fixo(ponto: Vector3, cor: Color, escala: float) -> void:
	var peca := _pegar("anel", cor, ponto, 0.3)
	if peca == null:
		return
	peca.rotation = Vector3(0.0, 0.0, PI / 2.0)
	var tw := create_tween()
	_tweens.append(tw)
	tw.set_parallel(true)
	tw.tween_property(peca, "scale", Vector3.ONE * escala * intensidade, 0.3)
	tw.tween_property(peca.material_override, "albedo_color:a", 0.0, 0.3)
	tw.chain().tween_callback(_devolver.bind(peca))


func _anel_no_corpo(ctx: Dictionary) -> void:
	var peca := _pegar("anel", ctx["cor"], _ponto(ctx, "chao"), 1.6)
	if peca == null:
		return
	var tw := create_tween()
	_tweens.append(tw)
	tw.set_parallel(true)
	tw.tween_property(peca, "position:y", float(ctx["alt_a"]) * 1.1, 0.7)
	tw.tween_property(peca.material_override, "albedo_color:a", 0.0, 0.7)
	tw.chain().tween_callback(_devolver.bind(peca))


func _parede(ctx: Dictionary) -> void:
	var s: float = ctx["sentido"]
	var base_a: Vector3 = ctx["base_a"]
	var base_b: Vector3 = ctx["base_b"]
	var de := base_a + Vector3(s * 0.3, 0.0, 0.0)
	var para := base_b + Vector3(s * 0.4, 0.0, 0.0)
	var cor: Color = ctx["cor"]
	cor.a = 0.75
	var peca := _pegar("feixe", cor, de, 1.0)
	if peca == null:
		return
	peca.scale = Vector3(0.3, 0.1, 2.2) * intensidade
	var tw := create_tween()
	_tweens.append(tw)
	tw.set_parallel(true)
	tw.tween_property(peca, "position", para + Vector3(0.0, 0.6, 0.0), 0.6)
	tw.tween_property(peca, "scale", Vector3(0.35, 1.6, 2.4) * intensidade, 0.35)
	tw.tween_property(peca.material_override, "albedo_color:a", 0.0, 0.25).set_delay(0.6)
	tw.chain().tween_callback(_devolver.bind(peca))


func _helice(ctx: Dictionary, forma: String, de: Vector3, para: Vector3, indice: int) -> void:
	var peca := _pegar(forma, ctx["cor"], de, 1.0)
	if peca == null:
		return
	var fase := indice * TAU / 4.0
	var tw := create_tween()
	_tweens.append(tw)
	var mover := func(f: float) -> void:
		var ang := fase + f * TAU * 2.0
		peca.position = de.lerp(para, f) + Vector3(0.0, sin(ang), cos(ang)) * 0.3
		peca.rotation.y = ang * 2.0
	tw.tween_method(mover, 0.0, 1.0, 0.45)
	tw.tween_callback(_devolver.bind(peca))


func _ondas_no_chao(ctx: Dictionary) -> void:
	var de := _ponto(ctx, "chao")
	var para := _ponto(ctx, "alvo_chao")
	for i in range(3):
		var peca := _pegar("anel", Color(0.6, 0.45, 0.3, 0.9), de.lerp(para, i / 3.0), 0.5)
		if peca == null:
			continue
		var tw := create_tween()
		_tweens.append(tw)
		tw.set_parallel(true)
		tw.tween_property(peca, "scale", Vector3(3.0, 1.0, 3.0) * intensidade, 0.3).set_delay(
			0.08 * i
		)
		tw.tween_property(peca.material_override, "albedo_color:a", 0.0, 0.3).set_delay(0.08 * i)
		tw.chain().tween_callback(_devolver.bind(peca))
	if tremer_camera.is_valid():
		tremer_camera.call(0.18 * intensidade)


func _rastro(ctx: Dictionary, forma: String) -> void:
	var corpo := ctx["a"] as Node3D
	if not is_instance_valid(corpo):
		return
	var cor: Color = ctx["cor"]
	cor.a = 0.7
	var p := corpo.position + Vector3(0.0, float(ctx["alt_a"]) * 0.5, 0.0) + _espalhar(0.2)
	var peca := _pegar(forma, cor, p, 0.9)
	if peca == null:
		return
	var tw := create_tween()
	_tweens.append(tw)
	tw.set_parallel(true)
	tw.tween_property(peca, "scale", Vector3.ONE * 0.1, 0.35)
	tw.tween_property(peca.material_override, "albedo_color:a", 0.0, 0.35)
	tw.chain().tween_callback(_devolver.bind(peca))


func _presas(ctx: Dictionary) -> void:
	var alvo := _ponto(ctx, "alvo_frente")
	var cor := Color(1, 1, 1)
	for lado: float in [1.0, -1.0]:
		var de := alvo + Vector3(0.0, 0.45 * lado, 0.0)
		var peca := _pegar("presa", cor, de, 1.2)
		if peca == null:
			continue
		peca.rotation.z = 0.0 if lado < 0.0 else PI
		var tw := create_tween()
		_tweens.append(tw)
		tw.tween_property(peca, "position", alvo + Vector3(0.0, 0.08 * lado, 0.0), 0.2)
		tw.tween_interval(0.12)
		tw.tween_callback(_devolver.bind(peca))


func _cortes(ctx: Dictionary, ponto: Vector3) -> void:
	for i in range(3):
		var peca := _pegar("lamina", Color(1, 1, 1, 0.95), ponto + _espalhar(0.1), 0.2)
		if peca == null:
			continue
		peca.rotation = Vector3(PI / 2.0, 0.0, -0.8 + 0.8 * i)
		var tw := create_tween()
		_tweens.append(tw)
		tw.tween_property(peca, "scale", Vector3(1.4, 1.0, 1.0) * intensidade, 0.08).set_delay(
			0.05 * i
		)
		tw.tween_property(peca.material_override, "albedo_color:a", 0.0, 0.2)
		tw.tween_callback(_devolver.bind(peca))
	if ctx.has("cor"):
		_flash(ponto, ctx["cor"], 0.6, 0.15)


func _chicote(ctx: Dictionary, origem: Vector3, alvo: Vector3) -> void:
	var cor: Color = ctx["cor"]
	var peca := _segmento(cor.darkened(0.2), origem, origem.lerp(alvo, 0.05), 0.08)
	if peca == null:
		return
	var tw := create_tween()
	_tweens.append(tw)
	var esticar := func(f: float) -> void:
		var ponta := origem.lerp(alvo, f) + Vector3(0.0, sin(f * PI) * 0.4, 0.0)
		var d := ponta - origem
		peca.position = (origem + ponta) / 2.0
		peca.basis = Basis.looking_at(d.normalized(), Vector3.UP)
		peca.scale = (
			Vector3(0.08, 0.08, maxf(d.length(), 0.05)) * Vector3(intensidade, intensidade, 1)
		)
	tw.tween_method(esticar, 0.05, 1.0, 0.3)
	tw.tween_method(esticar, 1.0, 0.05, 0.25)
	tw.tween_callback(_devolver.bind(peca))


func _subir(forma: String, cor: Color, de: Vector3, altura: float) -> void:
	var peca := _pegar(forma, cor, de, 0.6)
	if peca == null:
		return
	var tw := create_tween()
	_tweens.append(tw)
	tw.set_parallel(true)
	tw.tween_property(peca, "position:y", de.y + altura, 0.6)
	tw.tween_property(peca.material_override, "albedo_color:a", 0.0, 0.3).set_delay(0.3)
	tw.chain().tween_callback(_devolver.bind(peca))


func _brilho_no_ponto(forma: String, cor: Color, p: Vector3) -> void:
	var peca := _pegar(forma, cor.lerp(Color.WHITE, 0.4), p, 0.1)
	if peca == null:
		return
	var tw := create_tween()
	_tweens.append(tw)
	tw.tween_property(peca, "scale", Vector3.ONE * 1.2 * intensidade, 0.12)
	tw.parallel().tween_property(peca, "rotation:z", PI, 0.3)
	tw.tween_property(peca, "scale", Vector3.ONE * 0.05, 0.18)
	tw.tween_callback(_devolver.bind(peca))


func _bolha(ctx: Dictionary) -> void:
	var cor: Color = ctx["cor"]
	cor.a = 0.35
	var centro := _ponto(ctx, "corpo") + Vector3(0.0, 0.1, 0.0)
	var peca := _pegar("esfera_grande", cor, centro, 0.2)
	if peca == null:
		return
	var tw := create_tween()
	_tweens.append(tw)
	var cheio := Vector3.ONE * maxf(float(ctx["alt_a"]) * 1.6, 1.4) * intensidade
	tw.tween_property(peca, "scale", cheio, 0.25).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(0.5)
	tw.tween_property(peca.material_override, "albedo_color:a", 0.0, 0.25)
	tw.tween_callback(_devolver.bind(peca))


func _flash(ponto: Vector3, cor: Color, escala: float, dur: float) -> void:
	var c := cor
	c.a = 0.85
	var peca := _pegar("esfera_grande", c, ponto, 0.1)
	if peca == null:
		return
	var tw := create_tween()
	_tweens.append(tw)
	tw.set_parallel(true)
	tw.tween_property(peca, "scale", Vector3.ONE * escala * intensidade, dur)
	tw.tween_property(peca.material_override, "albedo_color:a", 0.0, dur)
	tw.chain().tween_callback(_devolver.bind(peca))


## Pedaços saindo do ponto em todas as direções (gravidade = quanto caem).
func _estouro(
	ponto: Vector3, forma: String, cor: Color, qtd: int, raio: float, gravidade: float = 0.0
) -> void:
	for i in range(int(qtd * clampf(intensidade, 1.0, 1.6))):
		var dir := Vector3(
			_rng.randf_range(-1, 1), _rng.randf_range(-0.4, 1), _rng.randf_range(-1, 1)
		)
		var para := ponto + dir.normalized() * raio * intensidade - Vector3(0.0, gravidade, 0.0)
		var peca := _pegar(forma, cor, ponto, 0.7)
		if peca == null:
			return
		var tw := create_tween()
		_tweens.append(tw)
		tw.set_parallel(true)
		tw.tween_property(peca, "position", para, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(
			Tween.EASE_OUT
		)
		tw.tween_property(peca, "scale", Vector3.ONE * 0.1, 0.35)
		tw.tween_property(peca, "rotation", Vector3(2.0, 3.0, 1.0), 0.35)
		tw.chain().tween_callback(_devolver.bind(peca))


## Camada brilhante por cima das malhas do corpo (cauda de ferro: brilho metálico).
func _brilhar(corpo: Node3D, cor: Color, dur: float) -> void:
	if not is_instance_valid(corpo):
		return
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(cor, 0.0)
	var malhas := corpo.find_children("*", "MeshInstance3D", true, false)
	for malha: Node in malhas:
		(malha as MeshInstance3D).material_overlay = mat
	var tw := create_tween()
	_tweens.append(tw)
	for i in range(3):
		tw.tween_property(mat, "albedo_color:a", 0.65, dur / 6.0)
		tw.tween_property(mat, "albedo_color:a", 0.15, dur / 6.0)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.1)
	tw.tween_callback(
		func() -> void:
			for malha: Node in malhas:
				if is_instance_valid(malha) and (malha as MeshInstance3D).material_overlay == mat:
					(malha as MeshInstance3D).material_overlay = null
	)


func _espalhar(raio: float) -> Vector3:
	return Vector3(
		_rng.randf_range(-raio, raio), _rng.randf_range(-raio, raio), _rng.randf_range(-raio, raio)
	)


## --- Som (sintetizado, como todo som do jogo — ADR-028) ---


func _som(nome: String) -> void:
	if nome == "" or DisplayServer.get_name() == "headless":
		return
	if not _sons.has(nome):
		_sons[nome] = _gerar_som(nome)
	var tocador: AudioStreamPlayer = null
	for t: AudioStreamPlayer in _tocadores:
		if not t.playing:
			tocador = t
			break
	if tocador == null:
		if _tocadores.size() >= 4:
			tocador = _tocadores[0]
		else:
			tocador = AudioStreamPlayer.new()
			tocador.bus = "SFX"
			tocador.volume_db = -6.0
			add_child(tocador)
			_tocadores.append(tocador)
	tocador.stream = _sons[nome]
	tocador.play()


static func _gerar_som(nome: String) -> AudioStreamWAV:
	match nome:
		"chiado":
			return Sintetizador.ruido(0.45, "queda", 5)
		"estalo":
			return Sintetizador.ruido(0.08, "queda", 9)
		"estrondo":
			return Sintetizador.varredura(140.0, 40.0, 0.5, "quadrada")
		"pancada":
			return Sintetizador.varredura(220.0, 70.0, 0.14, "triangulo")
		"bolha":
			return Sintetizador.varredura(300.0, 900.0, 0.15, "seno")
		"zap":
			return Sintetizador.varredura(1600.0, 300.0, 0.25, "serra")
		"zumbido":
			return Sintetizador.varredura(220.0, 520.0, 0.4, "triangulo")
		"grito":
			return Sintetizador.varredura(500.0, 750.0, 0.35, "quadrada")
		"vento":
			return Sintetizador.ruido(0.4, "plano", 3)
		"sopro":
			return Sintetizador.ruido(0.3, "queda", 7)
		"corte":
			return Sintetizador.varredura(2000.0, 600.0, 0.1, "serra")
		"metal":
			return Sintetizador.tom(1250.0, 0.45, "triangulo", "sino")
		"sino":
			return Sintetizador.tom(1040.0, 0.5, "seno", "sino")
		"sobe":
			return Sintetizador.varredura(300.0, 1200.0, 0.4, "triangulo")
		_:
			return Sintetizador.ruido(0.1, "queda", 1)
