class_name Bolas
extends RefCounted
## As 48 Poké Bolas do Cobblemon (ADR-060, data/pokemon/bolas.json, gerado por
## tools/pokemon/gerar_bolas.py). Multiplicador de captura por regra e contexto
## da batalha: {turno, noite, caverna, na_agua, fora_de_batalha, habitat,
## ja_capturada, maior_nivel_equipe}. Pura: o contexto vem sempre de fora.

const CAMINHO: String = "res://data/pokemon/bolas.json"
const PADRAO: float = 1.0
## Ultracriaturas (Cobblemon label ultra_beast): toda bola que não é a Fera vale 0,1x.
const ULTRACRIATURAS: Array[String] = [
	"nihilego",
	"buzzwole",
	"pheromosa",
	"xurkitree",
	"celesteela",
	"kartana",
	"guzzlord",
	"poipole",
	"naganadel",
	"stakataka",
	"blacephalon"
]

static var _por_id: Dictionary = {}
static var _ordem: Array[String] = []


static func _carregar() -> void:
	if not _por_id.is_empty():
		return
	var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
	if not (lido is Dictionary):
		push_error("bolas.json inválido")
		return
	for bola: Dictionary in (lido as Dictionary)["bolas"]:
		_por_id[String(bola["id"])] = bola
		_ordem.append(String(bola["id"]))


static func existe(id: String) -> bool:
	_carregar()
	return _por_id.has(id)


static func dados(id: String) -> Dictionary:
	_carregar()
	return _por_id.get(id, {})


## Ids na ordem do catálogo (básicas primeiro, raras e antigas no fim).
static func ids() -> Array[String]:
	_carregar()
	return _ordem


static func garantida(id: String) -> bool:
	return String(dados(id).get("regra", "")) == "garantida"


static func multiplicador(id: String, alvo: RefCounted, contexto: Dictionary = {}) -> float:
	var bola := dados(id)
	if bola.is_empty():
		return PADRAO
	var regra := String(bola["regra"])
	if regra == "garantida":
		return 255.0
	var p: Dictionary = bola["parametros"]
	var ultra := alvo != null and ULTRACRIATURAS.has(alvo.especie_id)
	if regra == "fera":
		return float(p["x"]) if ultra else float(p["x_outros"])
	if ultra:
		return 0.1
	return _por_regra(regra, p, alvo, contexto)


static func _por_regra(regra: String, p: Dictionary, alvo: RefCounted, ctx: Dictionary) -> float:
	var def: CreatureDef = alvo.especie_def() if alvo != null else null
	match regra:
		"fixo":
			return float(p.get("x", 1.0))
		"fora_de_batalha":
			return float(p["x"]) if bool(ctx.get("fora_de_batalha", false)) else 1.0
		"velocidade":
			return (
				float(p["x"]) if def != null and def.stat_base("spe") >= int(p["min_spe"]) else 1.0
			)
		"nivel":
			var maior := int(ctx.get("maior_nivel_equipe", 0))
			var nivel := maxi(1, alvo.nivel)
			if maior > 4 * nivel:
				return 4.0
			if maior > 2 * nivel:
				return 3.0
			return 2.0 if maior > nivel else 1.0
		"peso":
			var hg := float(ctx.get("peso_hg", 0.0))
			if hg >= 3000.0:
				return 4.0
			if hg >= 2000.0:
				return 2.5
			return 1.5 if hg >= 1000.0 else 1.0
		"lua":
			return float(p["x_noite"]) if bool(ctx.get("noite", false)) else 1.0
		"bioma":
			return float(p["x"]) if (p["habitats"] as Array).has(ctx.get("habitat", "")) else 1.0
		"tipo":
			for tipo: String in alvo.tipos():
				if (p["tipos"] as Array).has(tipo):
					return float(p["x"])
			return 1.0
		"agua":
			return float(p["x"]) if bool(ctx.get("na_agua", false)) else 1.0
		"ninho":
			return clampf((41.0 - alvo.nivel) / 10.0, 1.0, 4.0) if alvo.nivel < 30 else 1.0
		"repeticao":
			return float(p["x"]) if bool(ctx.get("ja_capturada", false)) else 1.0
		"tempo":
			return minf(float(p["max"]), 1.0 + float(p["por_turno"]) * int(ctx.get("turno", 0)))
		"escuro":
			var noite := bool(ctx.get("noite", false))
			var caverna := bool(ctx.get("caverna", false))
			if noite and caverna:
				return float(p["x_escuro"])
			return float(p["x_meia_luz"]) if noite or caverna else 1.0
		"primeiro_turno":
			return float(p["x"]) if int(ctx.get("turno", 0)) <= 0 else 1.0
		"dormindo":
			return float(p["x"]) if alvo.status == "dormindo" else 1.0
	return 1.0  ## "isca" e "amor": sem pesca nem gênero no jogo (registrado)


## Efeitos depois da captura: Amiga (amizade 150), Luxo (registrado no
## Pokémon) e Cura (vida, PP e status cheios).
static func aplicar_pos_captura(id: String, capturado: RefCounted) -> void:
	var p: Dictionary = dados(id).get("parametros", {})
	capturado.bola_captura = id
	if p.has("amizade_inicial"):
		capturado.amizade = maxi(capturado.amizade, int(p["amizade_inicial"]))
	if bool(p.get("cura_total", false)):
		capturado.curar_tudo()


## Cor da superfície da bola na direção `n` (normal unitária; +Y topo, +Z
## frente do botão). Usada pelo ícone 32 px (gerar_icones.gd) e pelo modelo
## voxel 3D (PokebolaVoxel): a mesma arte própria nos dois.
static func cor_da_superficie(id: String, n: Vector3) -> Color:
	var b := dados(id)
	if b.is_empty():
		b = dados("poke_bola")
	var c: Dictionary = b["cores"]
	var topo := Color.html(String(c["topo"]))
	var base := Color.html(String(c["base"]))
	var faixa := Color.html(String(c["faixa"]))
	var botao := Color.html(String(c["botao"]))
	var detalhe := Color.html(String(c["detalhe"]))
	var padrao := String(b["padrao"])
	var meia_faixa := 0.14 if padrao == "madeira" else 0.09
	var frente := acos(clampf(n.z, -1.0, 1.0))  ## ângulo até o centro do botão
	if frente < 0.26:
		return botao
	if frente < 0.36:
		return faixa
	if absf(n.y) < meia_faixa:
		return faixa
	if n.y < 0.0:
		return base
	var lon := atan2(n.x, n.z)  ## 0 = frente, ±PI = trás
	var y := n.y
	var detalhe_aqui := _padrao(padrao, lon, y)
	match detalhe_aqui:
		1:
			return detalhe
		2:
			return Color.html("e3350d")
		3:
			return Color.html("f4f4f4")
		4:
			return topo.darkened(0.25)
	return topo


## 0 = cor do topo; 1 = detalhe; 2 = vermelho; 3 = branco; 4 = topo escuro.
static func _padrao(padrao: String, lon: float, y: float) -> int:
	var alon := absf(lon)
	match padrao:
		"asas":
			return 2 if alon > 0.9 and alon < 1.9 and y > 0.18 and y < 0.62 else 0
		"h":
			return 1 if alon > 0.95 and alon < 1.35 else 0
		"m":
			if alon > 1.0 and alon < 1.5 and y > 0.42 and y < 0.78:
				return 1
			var m := alon < 0.32 and y > 0.3 and y < 0.62
			var traco := absf(alon - 0.28) < 0.06 or absf(alon - (0.62 - y) * 0.8) < 0.05
			return 3 if m and traco else 0
		"manchas", "bolhas", "pontos":
			var cel := Vector2(floor(lon * 3.0), floor(y * 6.0))
			var h := fposmod(sin(cel.x * 12.9898 + cel.y * 78.233) * 43758.5453, 1.0)
			return 1 if h > 0.62 else 0
		"aletas":
			var setor := int(floor((lon + PI) / (TAU / 3.0))) % 3
			return [1, 2, 0][setor]
		"metades":
			return 4 if lon > 0.0 else 0
		"faixas":
			return 1 if (y > 0.34 and y < 0.44) or (y > 0.6 and y < 0.7) else 0
		"chapa":
			return 1 if alon < 0.6 and y > 0.2 and y < 0.55 else 0
		"coracao":
			var p := Vector2(lon / 0.45, (y - 0.42) / 0.2)
			var coracao := pow(p.x * p.x + p.y * p.y - 1.0, 3.0) - p.x * p.x * pow(p.y, 3.0) <= 0.0
			return 1 if coracao and alon < 0.6 else 0
		"folhas":
			return 2 if absf(alon - 1.55) < 0.35 and y > 0.2 and y < 0.7 else 0
		"lua":
			var lua := Vector2(lon, y - 0.45).length() < 0.24
			var sombra := Vector2(lon - 0.12, y - 0.5).length() < 0.2
			return 1 if lua and not sombra else 0
		"costura":
			return 1 if absf(alon - PI / 2.0) < 0.06 or absf(y - 0.55) < 0.04 else 0
		"rede":
			return 1 if fposmod(lon * 2.0, 1.0) < 0.14 or fposmod(y * 7.0, 1.0) < 0.16 else 0
		"ondas":
			return 1 if absf(y - (0.42 + 0.1 * sin(lon * 4.0))) < 0.07 else 0
		"anel":
			return 1 if y > 0.48 and y < 0.6 else 0
		"aneis":
			return 1 if (y > 0.3 and y < 0.38) or (y > 0.55 and y < 0.63) else 0
		"relogio":
			return 1 if fposmod(lon + 0.1, PI / 2.0) < 0.2 else 0
		"faixas_douradas":
			return 1 if y > 0.4 and y < 0.48 else 0
		"chamas":
			return 1 if y < 0.28 + 0.14 * absf(sin(lon * 5.0)) else 0
		"cruz":
			return (
				3
				if alon < 0.5 and y > 0.2 and y < 0.7 and (alon < 0.12 or absf(y - 0.45) < 0.08)
				else 0
			)
		"raios":
			return 1 if fposmod(lon * 1.6 + y * 2.5, 1.0) < 0.22 and y > 0.15 else 0
		"fera":
			var olho := Vector2(alon - 0.45, y - 0.42).length() < 0.12
			return 1 if olho or (alon < 0.07 and y > 0.15) else 0
		"madeira":
			return 4 if fposmod(y * 9.0 + sin(lon * 3.0) * 0.4, 1.0) < 0.18 else 0
	return 0
