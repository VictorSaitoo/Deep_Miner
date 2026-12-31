shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// Escuridão em quadradinhos de 4x4 pixels de arte (16 por bloco), com poucos degraus.
// O estado vem por bloco: um bloco oculto é sempre opaco, então nada escondido vaza.

uniform sampler2D cells : filter_nearest, repeat_disable;
uniform vec2 map_size;
uniform vec2 eye;      // em blocos
uniform float radius;  // em blocos
uniform vec3 lamps[4];  // fogueiras e lampiões: x, y e alcance, em blocos
uniform int lamp_count;
uniform float relief;  // 1.0 com o escurecimento reduzido

const float SUB = 4.0;
const vec3 VOID = vec3(0.02, 0.01, 0.03);
const vec3 GLOOM = vec3(0.05, 0.03, 0.12);

// 0 oculto, 1 explorado, 2 à vista, 3 céu aberto
int state(vec2 tile) {
	ivec2 at = ivec2(clamp(tile, vec2(0.0), map_size - 1.0));
	return int(round(texelFetch(cells, at, 0).r * 3.0));
}

void fragment() {
	vec2 point = (floor(UV * map_size * SUB) + 0.5) / SUB;
	vec2 tile = floor(point);
	int here = state(tile);
	if (here == 0) {
		COLOR = vec4(VOID, 1.0);
	} else {
		float dark = 0.0;
		vec3 glow = vec3(0.0);
		if (here == 1) {
			dark = mix(0.68, 0.36, relief);
		} else if (here == 2) {
			float ring = floor(clamp(distance(point, eye) / (radius + 0.5), 0.0, 0.99) * 5.0);
			dark = ring * mix(0.125, 0.06, relief);
			glow = vec3(0.075, 0.04, 0.0) * max(1.0 - ring / 3.0, 0.0);
			for (int i = 0; i < lamp_count; i++) {
				float far = floor(clamp(distance(point, lamps[i].xy) / (lamps[i].z + 0.5), 0.0, 0.99) * 5.0);
				dark = min(dark, far * mix(0.125, 0.06, relief) + step(3.5, far) * 0.2);
				glow = max(glow, vec3(0.11, 0.055, 0.0) * max(1.0 - far / 3.0, 0.0));
			}
		}
		// Borda: perto do oculto escurece em dois degraus.
		vec2 inside = floor((point - tile) * SUB);
		float edge = SUB;
		if (state(tile + vec2(-1.0, 0.0)) == 0) edge = min(edge, inside.x);
		if (state(tile + vec2(1.0, 0.0)) == 0) edge = min(edge, SUB - 1.0 - inside.x);
		if (state(tile + vec2(0.0, -1.0)) == 0) edge = min(edge, inside.y);
		if (state(tile + vec2(0.0, 1.0)) == 0) edge = min(edge, SUB - 1.0 - inside.y);
		if (edge < 0.5) dark = max(dark, mix(dark, 1.0, 0.55));
		else if (edge < 1.5) dark = max(dark, mix(dark, 1.0, 0.25));
		COLOR = vec4(GLOOM * dark + glow * (1.0 - dark), dark);
	}
}
