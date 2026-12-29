class_name PokeRadar
extends RefCounted
## PokéRadar do minimapa (consolidação 08/nov). Regras puras: dos Pokémon
## selvagens que existem agora no mundo (os que o CreatureSpawner criou, grupo
## "creature"), quais aparecem no radar e o que a ficha diz. Quem desenha é a
## CamadaMapa.
##
## Raio: RAIO_BLOCOS = 32. O spawner cria selvagens entre 10 e 24 blocos do
## jogador e some com eles a 48; 32 cobre todo nascimento recente e quem andou
## um pouco, sem virar um mapa de tudo o que existe. No minimapa pequeno (64 px
## de textura, 2 blocos por pixel = 128 blocos de lado) o círculo ocupa metade
## da largura.
##
## Não revela: animais, o companheiro, Pokémon dentro dos prédios de ginásio e
## Pokémon do outro lado do Muro das Colinas enquanto ele está fechado.
## Comuns (comum, incomum) e raros (rara, lendária, mítica) têm desenhos
## diferentes. Espécie só aparece pelo nome se já foi vista ou capturada na
## Pokédex; senão a ficha mostra "?".

const RAIO_BLOCOS: float = 32.0
const RARIDADES_RARAS: Array[String] = ["rara", "lendaria", "mitica"]
const DIRECOES: Array[String] = [
	"leste", "sudeste", "sul", "sudoeste", "oeste", "noroeste", "norte", "nordeste"
]


static func detectar(origem: Vector3, criaturas: Array) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var zona := Zonas.zona_de(origem.x, origem.z)
	var aberta := Zonas.divisa_aberta()
	for no: Variant in criaturas:
		var criatura := no as Creature
		if criatura == null or criatura.companheiro or criatura.especie == null:
			continue
		var def := criatura.especie
		if def.eh_animal or def.numero_dex <= 0:
			continue
		var p := criatura.global_position
		var dx := p.x - origem.x
		var dz := p.z - origem.z
		var distancia := Vector2(dx, dz).length()
		if distancia > RAIO_BLOCOS:
			continue
		if not aberta and Zonas.zona_de(p.x, p.z) != zona:
			continue
		if PlantaGinasio.dentro_de_algum(floori(p.x), floori(p.z)):
			continue
		(
			lista
			. append(
				{
					"especie_id": def.especie_id,
					"nome": def.nome,
					"raro": RARIDADES_RARAS.has(def.raridade),
					"conhecido": conhecido(def.especie_id),
					"x": p.x,
					"z": p.z,
					"distancia": distancia,
					"direcao": direcao(dx, dz),
				}
			)
		)
	return lista


static func conhecido(especie_id: String) -> bool:
	return (
		GameState.especies_vistas.has(especie_id) or GameState.especies_capturadas.has(especie_id)
	)


## Rosa dos ventos de 8 pontas; norte = -z (o minimapa tem o norte para cima).
static func direcao(dx: float, dz: float) -> String:
	if absf(dx) < 0.5 and absf(dz) < 0.5:
		return "aqui"
	var setor := posmod(roundi(atan2(dz, dx) / (PI / 4.0)), 8)
	return DIRECOES[setor]


static func texto_ficha(achado: Dictionary) -> String:
	var tipo := "raro" if bool(achado["raro"]) else "comum"
	var onde := "a uns %d blocos, %s" % [roundi(float(achado["distancia"])), achado["direcao"]]
	if achado["direcao"] == "aqui":
		onde = "bem aqui"
	if bool(achado["conhecido"]):
		return "PokéRadar: %s (%s), %s." % [achado["nome"], tipo, onde]
	return "PokéRadar: ? Pokémon desconhecido (%s), %s. Chegue perto para ver." % [tipo, onde]
