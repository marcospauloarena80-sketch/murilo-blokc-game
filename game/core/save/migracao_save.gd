class_name MigracaoSave
extends RefCounted
## Passos da cadeia de migração do save (ADR-006). Puros: recebem o
## dicionário lido e devolvem uma cópia migrada; o original nunca é alterado.
##
## v2 -> v3 (F-016, Proposta A, zonas de 368): o conteúdo das zonas >= 3 desloca
## 208 x (n - 2) blocos ao norte (delta_blocos, baus, jogador_posicao,
## ponto_respawn); vale e zonas 1 e 2 não se movem. Nada é descartado: item sem
## mapa ABORTA (`ok` = false, `dados` vazio) e o chamador mantém o save antigo.
## A volta v3 -> v2 desfaz o deslocamento e o que a migração acrescentou.

const LISTAS_DE_POKEMON: Array[String] = ["equipe_cubelins", "deposito_cubelins"]
const LISTAS_DE_ESPECIES: Array[String] = ["especies_vistas", "especies_capturadas"]
const INVENTARIOS: Array[String] = ["hotbar", "mochila"]
const BAU_ID: int = PlantaGinasio.BAU_ID
const ID_AR: int = 0
const ID_TERRA: int = 2
const CHAVE_META: String = "migracao_v3"
const PRIMEIRA_ZONA: int = 1
const MSG_FAIXA_NOVA: String = (
	"%d itens na faixa nova (sem lugar no mundo antigo): a volta recusa; restaure o "
	+ "save_v2_antes_da_migracao"
)


## v1 (Cubelins, Cubos de Captura) -> v2 (Pokémon, Poké Bolas), ADR-040.
## Cada Cubelin vira o Pokémon correspondente no mesmo nível, com apelido.
## A vida antiga não tem equivalente na fórmula nova: quem estava de pé volta
## com a vida cheia, quem estava desmaiado continua desmaiado. A experiência
## parcial do nível é zerada (a curva mudou); golpes vêm do nível atual.
static func v1_para_v2(dados: Dictionary) -> Dictionary:
	var novo := dados.duplicate(true)
	for chave: String in LISTAS_DE_POKEMON:
		if novo.get(chave) is Array:
			var lista: Array = []
			for item: Variant in novo[chave]:
				if item is Dictionary:
					lista.append(_pokemon_v2(item))
			novo[chave] = lista
	for chave: String in LISTAS_DE_ESPECIES:
		if novo.get(chave) is Array:
			var ids: Array = []
			for id: Variant in novo[chave]:
				var mapeado := MigracaoCubelin.especie(String(id))
				if not ids.has(mapeado):
					ids.append(mapeado)
			novo[chave] = ids
	for chave: String in INVENTARIOS:
		if novo.get(chave) is Array:
			novo[chave] = _inventario_v2(novo[chave])
	if novo.get("baus") is Dictionary:
		var baus: Dictionary = novo["baus"]
		for posicao: Variant in baus:
			if baus[posicao] is Array:
				baus[posicao] = _inventario_v2(baus[posicao])
	novo["schema_version"] = 2
	return novo


static func _pokemon_v2(antigo: Dictionary) -> Dictionary:
	var novo: Dictionary = {
		"especie_id": MigracaoCubelin.especie(String(antigo.get("especie_id", ""))),
		"nivel": antigo.get("nivel", 1),
		"xp": 0,
	}
	if float(antigo.get("vida_atual", 1)) <= 0.0:
		novo["vida_atual"] = 0
	if antigo.has("apelido"):
		novo["apelido"] = antigo["apelido"]
	return novo


static func _inventario_v2(slots: Array) -> Array:
	var resultado: Array = []
	for slot: Variant in slots:
		if slot is Dictionary and (slot as Dictionary).has("item_id"):
			var copia: Dictionary = (slot as Dictionary).duplicate()
			copia["item_id"] = MigracaoCubelin.item(String(copia["item_id"]))
			resultado.append(copia)
		else:
			resultado.append(slot)
	return resultado


# --- v2 -> v3: mundo de zonas de 368 (F-016) -------------------------------------


## {"ok", "dados", "erros", "avisos", "perdas", "antes", "depois", ...}.
static func _resultado() -> Dictionary:
	return {
		"ok": false,
		"dados": {},
		"erros": [],
		"avisos": [],
		"perdas": 0,
		"antes": {},
		"depois": {},
		"relatorio_predios": {"edicoes": [], "baus": [], "portais_edicoes": [], "portais_baus": []},
	}


## "x,y,z" -> Vector3i, ou null se a chave não for três inteiros.
static func chave_para_posicao(chave: String) -> Variant:
	var partes := chave.split(",")
	if partes.size() != 3:
		return null
	for parte in partes:
		if not parte.is_valid_int():
			return null
	return Vector3i(int(partes[0]), int(partes[1]), int(partes[2]))


static func posicao_para_chave(p: Vector3i) -> String:
	return "%d,%d,%d" % [p.x, p.y, p.z]


static func _e_numero(valor: Variant) -> bool:
	return typeof(valor) == TYPE_INT or (typeof(valor) == TYPE_FLOAT and is_finite(valor))


static func _itens_do_bau(inventario: Variant) -> int:
	var total := 0
	if inventario is Array:
		for slot: Variant in inventario:
			if slot is Dictionary and (slot as Dictionary).has("item_id"):
				total += maxi(1, int((slot as Dictionary).get("quantidade", 1)))
	return total


static func _zonas_vazias() -> Dictionary:
	var zonas: Dictionary = {}
	for n in range(PRIMEIRA_ZONA, Zonas.ULTIMA_ZONA + 1):
		zonas[n] = {
			"edicoes": 0, "quebradas": 0, "postas": 0, "baus": 0, "baus_com_itens": 0, "itens": 0
		}
	return zonas


## Contagens por zona de um save na geometria `versao` (2 ou 3): edições
## (quebradas = ar, postas = o resto), baús, baús com itens, soma dos itens e a
## zona do jogador e do respawn. Em v3, o que a migração acrescentou fica de
## fora das edições e é contado à parte.
static func relatorio(dados: Dictionary, versao: int) -> Dictionary:
	var zonas := _zonas_vazias()
	var adicionados: Array = []
	if versao >= 3 and dados.get(CHAVE_META) is Dictionary:
		adicionados = (dados[CHAVE_META] as Dictionary).get("adicionados", [])
	var total_edicoes := 0
	var invalidas := 0
	var delta: Dictionary = dados.get("delta_blocos", {})
	for chave: Variant in delta:
		if adicionados.has(String(chave)):
			continue
		var p: Variant = chave_para_posicao(String(chave))
		if p == null:
			invalidas += 1
			continue
		var zona := Zonas.zona_de_na_versao(float((p as Vector3i).z), versao)
		var z: Dictionary = zonas[zona]
		z["edicoes"] += 1
		if _e_numero(delta[chave]) and int(delta[chave]) == ID_AR:
			z["quebradas"] += 1
		else:
			z["postas"] += 1
		total_edicoes += 1
	var total_baus := 0
	var total_itens := 0
	var baus: Dictionary = dados.get("baus", {})
	for chave: Variant in baus:
		var p: Variant = chave_para_posicao(String(chave))
		if p == null:
			invalidas += 1
			continue
		var zona := Zonas.zona_de_na_versao(float((p as Vector3i).z), versao)
		var z: Dictionary = zonas[zona]
		var itens := _itens_do_bau(baus[chave])
		z["baus"] += 1
		z["itens"] += itens
		if itens > 0:
			z["baus_com_itens"] += 1
		total_baus += 1
		total_itens += itens
	var pontos: Dictionary = {}
	for nome: String in ["jogador", "respawn"]:
		var lista: Variant = dados.get("jogador_posicao" if nome == "jogador" else "ponto_respawn")
		if lista is Array and (lista as Array).size() >= 3 and _e_numero((lista as Array)[2]):
			pontos[nome] = Zonas.zona_de_na_versao(float((lista as Array)[2]), versao)
		else:
			pontos[nome] = 0
	return {
		"zonas": zonas,
		"total_edicoes": total_edicoes,
		"total_baus": total_baus,
		"total_itens": total_itens,
		"pontos": pontos,
		"adicionadas_pela_migracao": adicionados.size(),
		"invalidas": invalidas,
	}


## Prédios antigos que deixam de ser gerados (molde 41 x 70 de cada zona >= 3 e
## o Pedra pequeno), no mundo antigo: Rect2i (x, z, largura, profundidade).
static func predios_antigos(dados: Dictionary) -> Array[Rect2i]:
	var predios: Array[Rect2i] = []
	var legado: Dictionary = Zonas.jornada().get("legado", {})
	var realocados: Dictionary = legado.get("realocados", {})
	for tipo: String in realocados:
		var o: Array = (realocados[tipo] as Dictionary).get("origem", [])
		var t := PlantaGinasio.tamanho_legado(tipo)
		if o.size() >= 2:
			predios.append(Rect2i(int(o[0]), int(o[1]), t.x, t.y))
	var sequencia: Array = []
	if dados.get("campanha") is Dictionary:
		sequencia = (dados["campanha"] as Dictionary).get("sequencia", [])
	if sequencia.size() < Zonas.ULTIMA_ZONA:
		sequencia = Campanha.gerar_sequencia(int(dados.get("seed", 0)))
	var x := int(Zonas.jornada().get("x_ginasio", 43))
	var recuo := int(Zonas.jornada().get("recuo_ginasio", 16))
	for n in range(3, mini(sequencia.size(), Zonas.ULTIMA_ZONA) + 1):
		var t := PlantaGinasio.tamanho_legado(String(sequencia[n - 1]))
		if t != Vector2i.ZERO:
			var z := Zonas.z_da_divisa_na_versao(n, Zonas.GEOMETRIA_LEGADA) + recuo
			predios.append(Rect2i(x, z, t.x, t.y))
	return predios


## F-036: a posição (chave nova, já no mundo v3) cai na guarita do portal de
## algum muro 1..17? Só entra no relatório: a edição é mantida, sem descarte.
static func _no_portal(chave_nova: String) -> bool:
	var p: Variant = chave_para_posicao(chave_nova)
	if p == null:
		return false
	var q: Vector3i = p
	for n in range(1, PortalZona.ULTIMO_MURO + 1):
		var area := PortalZona.area_no_muro(n).grow(PortalZona.FOLGA_PECAS)
		if area.has_point(Vector2i(q.x, q.z)):
			return true
	return false


static func _em_algum(predios: Array[Rect2i], p: Vector3i) -> bool:
	for r in predios:
		if r.has_point(Vector2i(p.x, p.z)):
			return true
	return false


static func v2_para_v3(dados: Dictionary) -> Dictionary:
	var r := _resultado()
	var erros: Array = r["erros"]
	if int(dados.get("schema_version", 1)) != 2:
		erros.append(
			"v2 -> v3 só migra schema_version 2 (veio %s)" % str(dados.get("schema_version"))
		)
		return r
	var z_minimo := Zonas.z_minimo_na_versao(Zonas.GEOMETRIA_LEGADA)
	var predios := predios_antigos(dados)
	var novo := dados.duplicate(true)
	var delta_novo: Dictionary = {}
	var baus_novo: Dictionary = {}
	var delta: Variant = dados.get("delta_blocos", {})
	var baus: Variant = dados.get("baus", {})
	if not (delta is Dictionary) or not (baus is Dictionary):
		erros.append("delta_blocos e baus precisam ser objetos")
		return r
	var origem_do_novo: Dictionary = {}  ## chave nova -> chave antiga (colisão)
	for chave: Variant in delta as Dictionary:
		var nova := _mapear_chave(String(chave), z_minimo, erros, "edição")
		if nova == "":
			continue
		if not _e_numero((delta as Dictionary)[chave]):
			erros.append("edição %s com valor que não é número" % chave)
			continue
		if origem_do_novo.has("d" + nova):
			erros.append(
				"edições %s e %s caem no mesmo bloco" % [chave, origem_do_novo["d" + nova]]
			)
			continue
		origem_do_novo["d" + nova] = chave
		delta_novo[nova] = (delta as Dictionary)[chave]
		var p: Vector3i = chave_para_posicao(String(chave))
		if _em_algum(predios, p):
			(r["relatorio_predios"]["edicoes"] as Array).append(String(chave))
		if _no_portal(nova):
			(r["relatorio_predios"]["portais_edicoes"] as Array).append(nova)
	for chave: Variant in baus as Dictionary:
		var nova := _mapear_chave(String(chave), z_minimo, erros, "baú")
		if nova == "":
			continue
		if not ((baus as Dictionary)[chave] is Array):
			erros.append("baú %s sem inventário" % chave)
			continue
		if origem_do_novo.has("b" + nova):
			erros.append("baús %s e %s caem na mesma posição" % [chave, origem_do_novo["b" + nova]])
			continue
		origem_do_novo["b" + nova] = chave
		baus_novo[nova] = (baus as Dictionary)[chave]
		if _em_algum(predios, chave_para_posicao(String(chave))):
			(r["relatorio_predios"]["baus"] as Array).append(String(chave))
		if _no_portal(nova):
			(r["relatorio_predios"]["portais_baus"] as Array).append(nova)
	for campo: String in ["jogador_posicao", "ponto_respawn"]:
		if not dados.has(campo):
			continue
		var lista: Variant = dados[campo]
		if not (lista is Array):
			erros.append("%s não é lista" % campo)
			continue
		if (lista as Array).size() < 3:
			continue  ## o menu usa o padrão do vale
		novo[campo] = _mapear_posicao(lista as Array, campo, z_minimo, erros)
	if not erros.is_empty():
		return r
	var adicionados: Array = []
	var valores: Dictionary = {}
	_materializar_baus(baus_novo, delta_novo, adicionados, valores, erros)
	if not erros.is_empty():
		return r
	novo["delta_blocos"] = delta_novo
	novo["baus"] = baus_novo
	novo["schema_version"] = 3
	novo[CHAVE_META] = {
		"de": 2,
		"extensao": Zonas.extensao_para_migracao(),
		"adicionados": adicionados,
		"valores_adicionados": valores,
	}
	r["dados"] = novo
	r["antes"] = relatorio(dados, 2)
	r["depois"] = relatorio(novo, 3)
	r["perdas"] = _contar_perdas(dados, novo, z_minimo)
	r["ok"] = r["perdas"] == 0
	if not r["ok"]:
		erros.append("a conferência final achou %d itens sem correspondente" % r["perdas"])
		r["dados"] = {}
	return r


## Chave antiga -> chave nova; "" (com erro anotado) se não houver mapa.
static func _mapear_chave(chave: String, z_minimo: int, erros: Array, o_que: String) -> String:
	var p: Variant = chave_para_posicao(chave)
	if p == null:
		erros.append('%s com chave ilegível: "%s"' % [o_que, chave])
		return ""
	var v: Vector3i = p
	if v.z < z_minimo:
		erros.append("%s %s fora do mundo antigo (z < %d)" % [o_que, chave, z_minimo])
		return ""
	return posicao_para_chave(Vector3i(v.x, v.y, Zonas.z_v2_para_v3(v.z)))


static func _mapear_posicao(lista: Array, campo: String, z_minimo: int, erros: Array) -> Array:
	for i in range(3):
		if not _e_numero(lista[i]):
			erros.append("%s: elemento %d não é número" % [campo, i])
			return lista
	var z := float(lista[2])
	if z < float(z_minimo):
		erros.append("%s fora do mundo antigo (z %s)" % [campo, str(z)])
		return lista
	var zona := Zonas.zona_de_na_versao(z, Zonas.GEOMETRIA_LEGADA)
	var copia := lista.duplicate()
	copia[2] = z - float(Zonas.extensao_para_migracao() * maxi(zona - 2, 0))
	return copia


## Baú com itens que perde o bloco gerado pelo prédio removido: o bloco entra
## como edição (com apoio embaixo e ar em cima), para o inventário seguir
## acessível. Registra o que acrescentou, para a volta tirar.
static func _materializar_baus(
	baus_novo: Dictionary,
	delta_novo: Dictionary,
	adicionados: Array,
	valores: Dictionary,
	erros: Array
) -> void:
	for chave: Variant in baus_novo:
		if _itens_do_bau(baus_novo[chave]) == 0:
			continue
		var p: Vector3i = chave_para_posicao(String(chave))
		var z_antigo: Variant = Zonas.z_v3_para_v2(p.z)
		var zona_antiga := (
			Zonas.zona_de_na_versao(float(z_antigo), Zonas.GEOMETRIA_LEGADA)
			if z_antigo != null
			else Zonas.zona_de_na_versao(float(p.z), 3)
		)
		if zona_antiga < 2:
			continue  ## o vale e o Normal seguem gerados do mesmo jeito
		var atual: Variant = delta_novo.get(String(chave))
		if atual != null:
			if _e_numero(atual) and int(atual) == BAU_ID:
				continue
			erros.append("baú com itens em %s sobre bloco %s: conflito" % [chave, str(atual)])
			continue
		_acrescentar(delta_novo, adicionados, valores, p, BAU_ID)
		_acrescentar_se_livre(delta_novo, adicionados, valores, p + Vector3i(0, -1, 0), ID_TERRA)
		_acrescentar_se_livre(delta_novo, adicionados, valores, p + Vector3i(0, 1, 0), ID_AR)
		_acrescentar_se_livre(delta_novo, adicionados, valores, p + Vector3i(0, 2, 0), ID_AR)


static func _acrescentar(
	delta: Dictionary, lista: Array, valores: Dictionary, p: Vector3i, id: int
) -> void:
	var chave := posicao_para_chave(p)
	delta[chave] = id
	lista.append(chave)
	valores[chave] = id


static func _acrescentar_se_livre(
	delta: Dictionary, lista: Array, valores: Dictionary, p: Vector3i, id: int
) -> void:
	if not delta.has(posicao_para_chave(p)) and p.y >= 0:
		_acrescentar(delta, lista, valores, p, id)


## Confere, item a item, que cada edição, baú e posição do save antigo tem o
## correspondente exato no novo. Devolve quantos faltam (zero esperado).
static func _contar_perdas(antigo: Dictionary, novo: Dictionary, z_minimo: int) -> int:
	var perdas := 0
	var delta_novo: Dictionary = novo["delta_blocos"]
	for chave: Variant in antigo.get("delta_blocos", {}):
		var nova := _mapear_chave(String(chave), z_minimo, [], "")
		if not delta_novo.has(nova) or delta_novo[nova] != antigo["delta_blocos"][chave]:
			perdas += 1
	var baus_novo: Dictionary = novo["baus"]
	for chave: Variant in antigo.get("baus", {}):
		var nova := _mapear_chave(String(chave), z_minimo, [], "")
		if not baus_novo.has(nova) or baus_novo[nova] != antigo["baus"][chave]:
			perdas += 1
	return perdas


# --- v3 -> v2: a volta -------------------------------------------------------------


## Desfaz v2_para_v3. Construção feita na faixa nova (que o mundo antigo não
## tem) não cabe: sem `descartar_faixa_nova` a volta RECUSA e lista; com ele,
## descarta e conta em `perdas`. O caminho de volta que nunca perde é restaurar
## a cópia `save_v2_antes_da_migracao`.
static func v3_para_v2(dados: Dictionary, descartar_faixa_nova: bool = false) -> Dictionary:
	var r := _resultado()
	var erros: Array = r["erros"]
	if int(dados.get("schema_version", 1)) != 3:
		erros.append(
			"v3 -> v2 só volta schema_version 3 (veio %s)" % str(dados.get("schema_version"))
		)
		return r
	var meta: Dictionary = dados.get(CHAVE_META, {})
	var valores: Dictionary = meta.get("valores_adicionados", {})
	var delta: Dictionary = dados.get("delta_blocos", {})
	var baus: Dictionary = dados.get("baus", {})
	var delta_antigo: Dictionary = {}
	var baus_antigo: Dictionary = {}
	var na_faixa_nova: Array = []
	for chave: Variant in delta:
		var k := String(chave)
		if valores.has(k) and _e_numero(delta[chave]) and int(delta[chave]) == int(valores[k]):
			continue  ## foi a migração que pôs: some na volta
		var nova: Variant = _chave_para_antiga(k, erros, "edição")
		if nova == null:
			na_faixa_nova.append(k)
			continue
		if nova == "":
			continue
		delta_antigo[nova] = delta[chave]
	for chave: Variant in baus:
		var k := String(chave)
		var nova: Variant = _chave_para_antiga(k, erros, "baú")
		if nova == null:
			na_faixa_nova.append(k)
			continue
		if nova == "":
			continue
		baus_antigo[nova] = baus[chave]
	var novo := dados.duplicate(true)
	for campo: String in ["jogador_posicao", "ponto_respawn"]:
		if (
			not dados.has(campo)
			or not (dados[campo] is Array)
			or (dados[campo] as Array).size() < 3
		):
			continue
		var lista: Array = (dados[campo] as Array).duplicate()
		if not _e_numero(lista[2]):
			erros.append("%s inválida" % campo)
			continue
		var antigo: Variant = Zonas.z_v3_para_v2(floori(float(lista[2])))
		if antigo == null:
			r["avisos"].append(
				"%s estava na faixa nova: volta para a borda do terreno antigo" % campo
			)
			var zona := Zonas.zona_de_na_versao(float(lista[2]), 3)
			antigo = Zonas.z_v3_para_v2(Zonas.z_costura(zona))
			lista[2] = float(antigo) + 0.5
		else:
			lista[2] = (
				float(lista[2])
				+ float(
					(
						Zonas.extensao_para_migracao()
						* maxi(Zonas.zona_de_na_versao(float(lista[2]), 3) - 2, 0)
					)
				)
			)
		novo[campo] = lista
	if not erros.is_empty():
		return r
	if not na_faixa_nova.is_empty():
		if not descartar_faixa_nova:
			erros.append(MSG_FAIXA_NOVA % na_faixa_nova.size())
			r["faixa_nova"] = na_faixa_nova
			return r
		r["perdas"] = na_faixa_nova.size()
	novo["delta_blocos"] = delta_antigo
	novo["baus"] = baus_antigo
	novo["schema_version"] = 2
	novo.erase(CHAVE_META)
	r["dados"] = novo
	r["antes"] = relatorio(dados, 3)
	r["depois"] = relatorio(novo, 2)
	r["ok"] = true
	return r


## Chave nova -> antiga; null se cair na faixa nova; "" (com erro) se ilegível.
static func _chave_para_antiga(chave: String, erros: Array, o_que: String) -> Variant:
	var p: Variant = chave_para_posicao(chave)
	if p == null:
		erros.append('%s com chave ilegível: "%s"' % [o_que, chave])
		return ""
	var v: Vector3i = p
	var antigo: Variant = Zonas.z_v3_para_v2(v.z)
	if antigo == null:
		return null
	return posicao_para_chave(Vector3i(v.x, v.y, int(antigo)))
