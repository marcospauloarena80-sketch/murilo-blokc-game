class_name TelaCheia
extends RefCounted
## Tela cheia (pedido 6 do dono): um objeto compartilhado (instancia(), sem
## autoload novo — limite de autoloads) usado pelo botão do menu de pausa, das
## opções e pelo ícone do HUD. alternar(), esta_em_tela_cheia() e o sinal
## mudou(ativa).
##
## Nativo: DisplayServer.window_set_mode (FULLSCREEN / WINDOWED).
## Web: Fullscreen API do navegador via JavaScriptBridge sobre o
## document.documentElement (a página inteira; com canvas_resize_policy=2 o
## canvas acompanha a janela e o HUD se refaz por anchors / size_changed).
## Gesto do usuário: o navegador só aceita requestFullscreen dentro de um gesto.
## No build Web sem threads (export_presets: thread_support=false) o Godot trata
## o mouse dentro do próprio evento do navegador, então o clique num Button já
## chama o pedido no mouseup (ainda com a ativação do mousedown). No toque o HUD
## recebe o dedo no touchstart, que não conta como gesto: por isso o JS guarda
## um pedido pendente (1,5 s) e o completa no próximo pointerup/touchend/click
## (escutados na captura do document) — o mesmo toque termina o pedido.
## Quem sai com ESC é o próprio navegador; o jogo só escuta fullscreenchange
## (callback guardado em _callback_js) e avisa mudou(false) para os rótulos.

signal mudou(ativa: bool)

const TEXTO_ENTRAR: String = "Tela cheia"
const TEXTO_SAIR: String = "Sair da tela cheia"
const JS_INSTALAR: String = """
(function () {
	if (window.muriloTelaCheia) { return true; }
	var d = document;
	var api = {
		pendenteAte: 0,
		suportada: function () {
			var e = d.documentElement;
			return !!(d.fullscreenEnabled || d.webkitFullscreenEnabled)
				&& !!(e.requestFullscreen || e.webkitRequestFullscreen);
		},
		ativa: function () { return !!(d.fullscreenElement || d.webkitFullscreenElement); },
		pedir: function () {
			var e = d.documentElement;
			try {
				var p = e.requestFullscreen ? e.requestFullscreen() : e.webkitRequestFullscreen();
				if (p && p.then) { p.then(function () { api.pendenteAte = 0; }, function () {}); }
			} catch (erro) {}
		},
		entrar: function () { api.pendenteAte = Date.now() + 1500; api.pedir(); },
		sair: function () {
			api.pendenteAte = 0;
			if (!api.ativa()) { return; }
			try {
				var p = d.exitFullscreen ? d.exitFullscreen() : d.webkitExitFullscreen();
				if (p && p.catch) { p.catch(function () {}); }
			} catch (erro) {}
		}
	};
	function completar() {
		if (Date.now() < api.pendenteAte && !api.ativa()) { api.pedir(); }
	}
	['pointerup', 'touchend', 'click'].forEach(function (t) {
		d.addEventListener(t, completar, true);
	});
	window.muriloTelaCheia = api;
	return true;
})();
"""

static var _compartilhada: TelaCheia

var web: bool = false
## Se o botão aparece (Fullscreen API ausente no iPhone; sem janela no headless).
var suportada: bool = false
## Nativo, injetáveis nos testes: aplicar(cheia: bool) e ler() -> bool.
var aplicar_nativo: Callable = _aplicar_nativo_padrao
var ler_nativo: Callable = _ler_nativo_padrao
var _documento: JavaScriptObject
var _callback_js: JavaScriptObject


func _init() -> void:
	web = OS.has_feature("web")
	if web:
		_instalar_web()
	else:
		suportada = DisplayServer.get_name() != "headless"


static func instancia() -> TelaCheia:
	if _compartilhada == null:
		_compartilhada = TelaCheia.new()
	return _compartilhada


## Troca o objeto compartilhado (testes); null volta ao padrão na próxima chamada.
static func substituir(nova: TelaCheia) -> void:
	_compartilhada = nova


static func rotulo(ativa: bool) -> String:
	return TEXTO_SAIR if ativa else TEXTO_ENTRAR


func esta_em_tela_cheia() -> bool:
	if web:
		return bool(JavaScriptBridge.eval("window.muriloTelaCheia.ativa()", true))
	return bool(ler_nativo.call())


func alternar() -> void:
	definir(not esta_em_tela_cheia())


func definir(cheia: bool) -> void:
	if web:
		## O sinal sai do fullscreenchange, quando o navegador confirmar.
		var comando := "entrar" if cheia else "sair"
		JavaScriptBridge.eval("window.muriloTelaCheia.%s()" % comando, true)
		return
	aplicar_nativo.call(cheia)
	mudou.emit(esta_em_tela_cheia())


func _instalar_web() -> void:
	JavaScriptBridge.eval(JS_INSTALAR, true)
	suportada = bool(JavaScriptBridge.eval("window.muriloTelaCheia.suportada()", true))
	_documento = JavaScriptBridge.get_interface("document")
	_callback_js = JavaScriptBridge.create_callback(_ao_mudar_no_navegador)
	for evento: String in ["fullscreenchange", "webkitfullscreenchange"]:
		_documento.call("addEventListener", evento, _callback_js)


func _ao_mudar_no_navegador(_args: Array) -> void:
	mudou.emit(esta_em_tela_cheia())


static func _aplicar_nativo_padrao(cheia: bool) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if cheia else DisplayServer.WINDOW_MODE_WINDOWED
	)


static func _ler_nativo_padrao() -> bool:
	var modo := DisplayServer.window_get_mode()
	return (
		modo == DisplayServer.WINDOW_MODE_FULLSCREEN
		or modo == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	)
