shader_type canvas_item;

uniform sampler2D bg_texture : source_color, repeat_enable, filter_linear;
uniform sampler2D overlay_texture : source_color, hint_default_transparent, filter_linear;
uniform vec2 bg_size = vec2(128.0, 128.0);

// Shape dimensions
uniform float sphere_radius = 0.5;

// Borders
uniform vec4 border_color : source_color = vec4(0.0, 0.0, 0.0, 0.5);
uniform float border_px = 5.0;

varying vec2 world_pos;
varying vec2 overlay_uv;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;		// sphere local -> global
	overlay_uv = VERTEX / (2.0 * sphere_radius) + 0.5;			// sphere local -> projection
}

void fragment() {
	vec2 uv = world_pos / bg_size;
	vec4 bg = texture(bg_texture, uv);						// Locked to world
	vec4 overlay = texture(overlay_texture, overlay_uv);	// Follows the mesh

	vec2 q = overlay_uv * 2.0 - 1.0;
	float r = length(q);
	float d = (1.0 - r) / length(vec2(dFdx(r), dFdy(r)));	// px to the edge

	float outer = clamp(d, 0.0, 1.0);
	float border = 1.0 - clamp(d - border_px, 0.0, 1.0);	// 1 inside the border band

	vec3 rgb = mix(bg.rgb, overlay.rgb, overlay.a);					// Overlay > background
	rgb = mix(rgb, border_color.rgb, border_color.a * border);		// Border > overlay
	COLOR = vec4(rgb, outer);
}
