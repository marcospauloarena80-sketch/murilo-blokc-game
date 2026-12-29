shader_type canvas_item;
// Fundo das telas de menu (UI-DETALHE, 08/nov): desfoca o mundo atrás (13
// amostras em disco, funciona no renderizador Compatibility/Web), escurece
// com a cor do ColorRect e põe uma vinheta nas bordas.

uniform sampler2D tela : hint_screen_texture, filter_linear_mipmap;
uniform float raio_px = 6.0;
uniform float vinheta = 0.55;

void fragment() {
	vec2 passo = SCREEN_PIXEL_SIZE * raio_px;
	vec3 soma = texture(tela, SCREEN_UV).rgb * 2.0;
	float peso = 2.0;
	for (int i = 0; i < 12; i++) {
		float ang = float(i) * 0.5235988;
		float r = (i % 2 == 0) ? 1.0 : 2.0;
		vec2 d = vec2(cos(ang), sin(ang)) * passo * r;
		soma += texture(tela, SCREEN_UV + d).rgb;
		peso += 1.0;
	}
	vec3 borrado = soma / peso;
	vec2 c = UV - vec2(0.5);
	float v = 1.0 - smoothstep(0.35, 0.85, length(c)) * vinheta;
	vec3 cor = mix(borrado, COLOR.rgb, COLOR.a) * v;
	COLOR = vec4(cor, 1.0);
}
