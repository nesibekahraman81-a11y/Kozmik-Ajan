shader_type canvas_item;
// Galaktik su: dalgalı yüzey, akan ışık çizgileri, yükselen kabarcıklar ve yıldızlar.
// Tamamı kodla çizilir, bu yüzden suyun her yeri hareket eder.

uniform vec3 deep_color : source_color = vec3(0.2, 0.1, 0.4);
uniform vec3 body_color : source_color = vec3(0.4, 0.25, 0.7);
uniform vec3 light_color : source_color = vec3(0.9, 0.8, 1.0);
uniform float pixel = 2.0; // Piksel boyutu, karolarla aynı
uniform float speed = 1.0;

varying vec2 local;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec2 p = floor(local / pixel);
	float time = floor(TIME * speed * 12.0) / 12.0; // Piksel oyununa uygun, kesikli hareket

	float crest = 4.0 + 1.6 * sin(p.x * 0.10 + time * 2.1) + 1.2 * sin(p.x * 0.23 - time * 1.5);
	float depth = p.y - floor(crest);

	// Derine indikçe basamak basamak koyulaşır
	float shade = clamp(depth / 34.0, 0.0, 1.0);
	shade = floor(shade * 5.0 + mod(p.x + p.y, 2.0) * 0.5) / 5.0;
	vec3 color = mix(body_color, deep_color, clamp(shade, 0.0, 1.0));

	// Büyük dalga gölgeleri
	float swell = sin(p.x * 0.07 + 1.8 * sin(p.y * 0.16 + time * 0.8) + time * 1.1);
	color = mix(color, body_color, step(0.55, swell) * 0.45);

	// Akan ışık çizgileri: her sıra farklı hızda kayar
	float row = floor(p.y / 4.0);
	float drift = p.x + time * (7.0 + 9.0 * hash(vec2(row, 3.0))) * (mod(row, 2.0) * 2.0 - 1.0);
	float cell = floor(drift / 22.0);
	float dash_length = 5.0 + 11.0 * hash(vec2(cell, row));
	float dash = step(mod(drift, 22.0), dash_length) * step(0.62, hash(vec2(cell + 7.0, row)));
	dash *= step(mod(p.y, 4.0), 0.5) * step(5.0, depth);
	color = mix(color, light_color, dash * 0.38);

	// Yükselen kabarcıklar
	vec2 rising = vec2(p.x + floor(1.5 * sin(p.y * 0.3 + time)), p.y + floor(time * 9.0));
	vec2 bubble_cell = floor(rising / vec2(19.0, 23.0));
	vec2 bubble_at = floor(vec2(hash(bubble_cell), hash(bubble_cell + 4.0)) * vec2(17.0, 21.0));
	vec2 from_bubble = abs(mod(rising, vec2(19.0, 23.0)) - bubble_at);
	color = mix(color, light_color, step(max(from_bubble.x, from_bubble.y), 0.5) * step(7.0, depth) * 0.6);

	// Yanıp sönen yıldızlar
	float star = step(0.9965, hash(p)) * (0.5 + 0.5 * sin(time * 3.0 + hash(p.yx) * 40.0));
	color = mix(color, light_color, star * step(6.0, depth) * 0.9);

	// Köpük ve hemen altındaki parlak şerit
	color = mix(color, mix(body_color, light_color, 0.45), step(depth, 3.5));
	color = mix(color, light_color, step(depth, 1.5));
	COLOR = vec4(color, step(0.0, depth));
}
