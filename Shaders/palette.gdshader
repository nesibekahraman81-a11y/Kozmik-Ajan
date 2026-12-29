shader_type canvas_item;
// Arka plan katmanı: yana kayar ve istenirse üç renge göre yeniden boyanır.
// Renkleri Inspector'da Material > Shader Parameters altından değiştirebilirsin.

uniform vec3 dark_color : source_color = vec3(0.2);
uniform vec3 mid_color : source_color = vec3(0.5);
uniform vec3 light_color : source_color = vec3(0.9);
uniform float darkest = 0.3; // Çizimdeki en koyu parlaklık
uniform float lightest = 0.8; // Çizimdeki en açık parlaklık
uniform float amount : hint_range(0.0, 1.0) = 0.0; // 0: özgün renkler
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform float scroll = 0.0; // Parallax.gd her karede değiştirir
uniform bool mirror_repeat = false; // Kenarları birleşmeyen çizimler için

void fragment() {
	float width = 1.0 / TEXTURE_PIXEL_SIZE.x;
	float x = UV.x + floor(scroll * width) / width;
	x = mirror_repeat ? 1.0 - abs(mod(x, 2.0) - 1.0) : fract(x);
	x = mirror_repeat ? mix(0.006, 0.994, x) : x; // Çizimin boş kenar sütunlarını atla
	vec4 source = textureLod(TEXTURE, vec2(x, UV.y), 0.0);
	float value = dot(source.rgb, vec3(0.3, 0.59, 0.11));
	float t = clamp((value - darkest) / (lightest - darkest), 0.0, 1.0);
	vec3 painted = t < 0.5 ? mix(dark_color, mid_color, t * 2.0) : mix(mid_color, light_color, t * 2.0 - 1.0);
	COLOR = vec4(mix(source.rgb, painted, amount), source.a * opacity);
}
