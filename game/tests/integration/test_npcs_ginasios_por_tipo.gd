extends GutTest
## G-002 (Consolidação 2): para cada ginásio com JSON em
## data/campanha/ginasio_<tipo>.json, prova por tipo que
## 1) a enfermeira existe, é alcançável e cura pelo diálogo (o mesmo
##    GameState.curar_no_refugio do Refúgio);
## 2) existe NPC que abre o Laboratório (chave "laboratorio" do JSON, F-007)
##    e o diálogo dele emite EventBus.laboratorio_requested.
## Ginásio sem enfermeira ou sem a chave "laboratorio" vira pending com
## "LACUNA G-002" (não é falso verde): quem corrige é o integrador (G-001).

const DialogueScreenScene := preload("res://ui/dialogue_screen/dialogue_screen.tscn")
const NpcScene := preload("res://entities/npcs/npc.tscn")
const PASTA: String = "res://data/campanha"
const PREFIXO: String = "ginasio_"
const PASTA_MONUMENTAIS: String = "res://data/campanha/monumentais"
const SEM_LUGAR := Vector3i(-1, -1, -1)

var _pedidos: int = 0


static func tipos_com_json() -> Array:
	var tipos: Array = []
	for arquivo: String in DirAccess.get_files_at(PASTA):
		if arquivo.begins_with(PREFIXO) and arquivo.ends_with(".json"):
			tipos.append(arquivo.trim_prefix(PREFIXO).trim_suffix(".json"))
	tipos.sort()
	return tipos


func before_each() -> void:
	## I-001: o mundo de teste dos monumentais troca a planta do "normal" e o cache
	## de PlantaGinasio; este arquivo lê os JSON reais, em qualquer ordem da suíte.
	MundoTeste.definir("")
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.mudar_estado(GameState.State.PLAYING)
	_pedidos = 0


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()


func _ao_pedir() -> void:
	_pedidos += 1


func _abrir_dialogo(def: NpcDef) -> DialogueScreen:
	var npc := NpcScene.instantiate() as Npc
	add_child_autofree(npc)
	npc.configurar(def)
	var tela := DialogueScreenScene.instantiate() as DialogueScreen
	add_child_autofree(tela)
	tela._abrir(npc)
	return tela


func _cfg_da_enfermeira(tipo: String) -> Dictionary:
	var c := PlantaGinasio.config(tipo)
	for cfg: Dictionary in GinasioFisico.npcs_da_planta(c, tipo):
		if bool(cfg.get("cura", false)):
			return cfg
	return {}


func test_ha_os_18_ginasios_com_json() -> void:
	var tipos := tipos_com_json()
	assert_eq(tipos.size(), 18, "ginásios com JSON: %s" % [tipos])
	for tipo: String in tipos:
		assert_false(PlantaGinasio.config(tipo).is_empty(), "JSON válido: " + tipo)


func test_enfermeira_cura(p: Variant = use_parameters(tipos_com_json())) -> void:
	var tipo := String(p)
	var cfg := _cfg_da_enfermeira(tipo)
	if cfg.is_empty():
		pending('LACUNA G-002: ginásio %s sem enfermeira ("cura": true)' % tipo)
		return
	var def := GinasioFisico.def_do_npc(tipo, cfg)
	assert_true(def.cura_ao_interagir, tipo + ": enfermeira cura")
	assert_false(def.abre_laboratorio, tipo + ": enfermeira não é o Laboratório")
	assert_ne(PlantaGinasio.lugar_da_enfermeira(tipo), SEM_LUGAR, tipo + ": alcançável")
	var cubelin := CreatureInstance.new("geodude", 5)
	cubelin.vida_atual = 1
	GameState.equipe_cubelins = [cubelin]
	GameState.vida_atual = 1
	_abrir_dialogo(def)
	assert_eq(GameState.vida_atual, GameState.vida_maxima, tipo + ": jogador curado")
	assert_eq(cubelin.vida_atual, cubelin.vida_maxima_efetiva(), tipo + ": equipe curada")


func test_npc_abre_o_laboratorio(p: Variant = use_parameters(tipos_com_json())) -> void:
	var tipo := String(p)
	var c := PlantaGinasio.config(tipo)
	if not c.has("laboratorio"):
		pending('LACUNA G-002: ginásio %s sem a chave "laboratorio" no JSON' % tipo)
		return
	var lista := GinasioFisico.npcs_da_planta(c, tipo)
	var cfg: Dictionary = lista[-1]
	assert_eq(cfg["id"], tipo + GinasioFisico.SUFIXO_LABORATORIO)
	var def := GinasioFisico.def_do_npc(tipo, cfg)
	assert_true(def.abre_laboratorio, tipo + ": NPC abre o Laboratório")
	assert_false(def.cura_ao_interagir)
	var tela := _abrir_dialogo(def)
	for i in range(def.linhas_dialogo.size()):
		tela._ao_avancar()
	assert_true(tela._botao_laboratorio.visible, tipo + ": botão do Laboratório")
	EventBus.laboratorio_requested.connect(_ao_pedir)
	tela._ao_abrir_laboratorio()
	EventBus.laboratorio_requested.disconnect(_ao_pedir)
	assert_eq(_pedidos, 1, tipo + ": EventBus.laboratorio_requested emitido")


# --- Ginásios monumentais (F0a/F1): data/campanha/monumentais/ginasio_<tipo>.json.
# São as versões reformadas, jogadas no mundo de teste; entram no mundo real
# só na implantação (F-036). O Normal não está aqui: é a referência protegida.
static func monumentais() -> Array:
	var tipos: Array = []
	for arquivo: String in DirAccess.get_files_at(PASTA_MONUMENTAIS):
		if arquivo.begins_with(PREFIXO) and arquivo.ends_with(".json"):
			tipos.append(arquivo.trim_prefix(PREFIXO).trim_suffix(".json"))
	tipos.sort()
	return tipos


static func _config_monumental(tipo: String) -> Dictionary:
	var caminho := "%s/%s%s.json" % [PASTA_MONUMENTAIS, PREFIXO, tipo]
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	return dados if dados is Dictionary else {}


func test_ha_17_monumentais_sem_o_normal() -> void:
	var tipos := monumentais()
	assert_eq(tipos.size(), 17, "monumentais: %s" % [tipos])
	assert_false(tipos.has("normal"), "o Normal não é gerado como monumental")


func test_monumental_enfermeira_cura(p: Variant = use_parameters(monumentais())) -> void:
	var tipo := String(p)
	var c := _config_monumental(tipo)
	assert_false(c.is_empty(), tipo + ": JSON monumental válido")
	var achou := {}
	for cfg: Dictionary in GinasioFisico.npcs_da_planta(c, tipo):
		if bool(cfg.get("cura", false)):
			achou = cfg
	assert_false(achou.is_empty(), tipo + ": monumental tem enfermeira")
	if achou.is_empty():
		return
	var def := GinasioFisico.def_do_npc(tipo, achou)
	var cubelin := CreatureInstance.new("geodude", 5)
	cubelin.vida_atual = 1
	GameState.equipe_cubelins = [cubelin]
	GameState.vida_atual = 1
	_abrir_dialogo(def)
	assert_eq(GameState.vida_atual, GameState.vida_maxima, tipo + ": jogador curado")
	assert_eq(cubelin.vida_atual, cubelin.vida_maxima_efetiva(), tipo + ": equipe curada")


func test_monumental_abre_o_laboratorio(p: Variant = use_parameters(monumentais())) -> void:
	var tipo := String(p)
	var c := _config_monumental(tipo)
	assert_true(c.has("laboratorio"), tipo + ': monumental tem a chave "laboratorio"')
	if not c.has("laboratorio"):
		return
	var cfg: Dictionary = GinasioFisico.npcs_da_planta(c, tipo)[-1]
	assert_eq(cfg["id"], tipo + GinasioFisico.SUFIXO_LABORATORIO)
	var def := GinasioFisico.def_do_npc(tipo, cfg)
	assert_true(def.abre_laboratorio, tipo + ": NPC abre o Laboratório")
	var tela := _abrir_dialogo(def)
	for i in range(def.linhas_dialogo.size()):
		tela._ao_avancar()
	EventBus.laboratorio_requested.connect(_ao_pedir)
	tela._ao_abrir_laboratorio()
	EventBus.laboratorio_requested.disconnect(_ao_pedir)
	assert_eq(_pedidos, 1, tipo + ": EventBus.laboratorio_requested emitido")
