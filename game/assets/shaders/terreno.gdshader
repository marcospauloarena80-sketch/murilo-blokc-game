shader_type spatial;
// Terreno (Ciclo 4, ADR-027). O ChunkMesher manda tudo na cor do vértice pra
// economizar arrays: r = oclusão de ambiente do canto, g = camada da textura
// no Texture2DArray / 255, b = direção da face / 255 (ordem do mesher: cima,
// baixo, norte, sul, leste, oeste) e a = luz. Cabe no renderizador
// Compatibility, o único da Web. Luz (ADR-046): a >= 0,5 é o brilho próprio do
// bloco ((a - 0,5) * 2); a < 0,5 é a luz das lanternas por perto (a * 2),
// calculada no mesher e acesa só à noite (luz_noturna), sem OmniLight.
// Animação (F0a parte 3, pedidos dos pilotos): além da cascata d'água, as
// camadas de "camadas_escorrem" (cascatas de lava, tóxica e de energia)
// descem como ela; as de "camadas_fluem" (magma, lodo) deslizam devagar e o
// brilho pulsa; "camada_folhas_floridas" balança como as folhas. -1 = sem
// camada. Custo: a escolha da camada animada e o deslocamento são calculados
// no VÉRTICE (uma vez por vértice, não por pixel); o fragmento só testa um
// varying plano ("rolagem" != 0) e soma o deslocamento, e nenhum pixel fora das
// camadas animadas paga nada além desse teste. "animacao_ligada" = 0 desliga
// tudo o que é novo (a cascata d'água original continua), para medir o custo.
render_mode cull_back, specular_disabled;

uniform sampler2DArray texturas : source_color, filter_nearest_mipmap, repeat_enable;
uniform float camada_folhas = 6.0;
uniform float vento = 0.045;
uniform float animacao_ligada = 1.0;
uniform float camada_cascata = -1.0;
uniform float camada_folhas_floridas = -1.0;
uniform vec4 camadas_escorrem = vec4(-1.0);
uniform vec4 camadas_fluem = vec4(-1.0);
uniform float luz_noturna = 0.0;
uniform vec3 cor_lanterna : source_color = vec3(1.0, 0.74, 0.42);

const vec3 NORMAIS[6] = vec3[6](
	vec3(0.0, 1.0, 0.0), vec3(0.0, -1.0, 0.0), vec3(0.0, 0.0, -1.0),
	vec3(0.0, 0.0, 1.0), vec3(1.0, 0.0, 0.0), vec3(-1.0, 0.0, 0.0)
);

varying float oclusao;
varying flat float camada;
varying float brilho;
varying float luz_local;
varying flat vec2 rolagem;

void vertex() {
	oclusao = COLOR.r;
	camada = floor(COLOR.g * 255.0 + 0.5);
	brilho = COLOR.a >= 0.5 ? (COLOR.a - 0.5) * 2.0 : 0.0;
	luz_local = COLOR.a < 0.5 ? COLOR.a * 2.0 : 0.0;
	NORMAL = NORMAIS[int(floor(COLOR.b * 255.0 + 0.5))];
	rolagem = vec2(0.0);
	if (camada == camada_cascata) {
		rolagem = vec2(0.0, -TIME * 0.9); // a água da cascata desce
	} else if (animacao_ligada > 0.5) {
		if (any(equal(vec4(camada), camadas_escorrem))) {
			rolagem = vec2(0.0, -TIME * 0.6); // lava, tóxica e energia descem
		} else if (any(equal(vec4(camada), camadas_fluem))) {
			rolagem = vec2(TIME * 0.05, TIME * 0.035); // magma e lodo deslizam
			brilho *= 0.85 + 0.15 * sin(TIME * 1.7);
		}
	}
	if (camada == camada_folhas || (animacao_ligada > 0.5 && camada == camada_folhas_floridas)) {
		vec3 mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float onda = sin(TIME * 1.7 + mundo.x * 0.6 + mundo.y * 0.3)
			+ 0.5 * sin(TIME * 2.6 + mundo.z * 0.8);
		VERTEX.x += onda * vento;
		VERTEX.z += onda * vento * 0.6;
	}
}

void fragment() {
	vec2 uv = UV;
	if (rolagem.y != 0.0) {
		uv.y = fract(uv.y + rolagem.y);
		if (rolagem.x != 0.0) {
			uv.x = fract(uv.x + rolagem.x);
		}
	}
	vec4 amostra = texture(texturas, vec3(uv, camada));
	if (amostra.a < 0.5) {
		discard; // vidro (8C): os furos do tile deixam ver através
	}
	vec3 cor = amostra.rgb;
	ALBEDO = cor * oclusao;
	EMISSION = cor * brilho * 1.6 + cor * cor_lanterna * luz_local * luz_noturna * 1.2;
}
