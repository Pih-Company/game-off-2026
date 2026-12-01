shader_type canvas_item;

uniform sampler2D bg_texture : source_color, repeat_enable, filter_linear;
uniform sampler2D overlay_texture : source_color, hint_default_transparent, filter_linear;
uniform vec2 bg_size = vec2(128.0, 128.0);

// Shape dimensions
uniform float radius = 0.5;  // radius of the end caps
uniform float height = 2.0;  // total height, caps included (height >= 2 * radius)

// Borders
uniform vec4 border_color : source_color = vec4(0.0, 0.0, 0.0, 0.5);
uniform float border_px = 5.0;

varying vec2 world_pos;
varying vec2 local_pos;
varying vec2 overlay_uv;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;	// capsule local -> global
	local_pos = VERTEX;										// capsule local, for the SDF
	overlay_uv = VERTEX / vec2(2.0 * radius, height) + 0.5;	// bounding box -> [0, 1]^2
}

void fragment() {
	vec2 uv = world_pos / bg_size;
	vec4 bg = texture(bg_texture, uv);						// Locked to world
	vec4 overlay = texture(overlay_texture, overlay_uv);	// Follows the mesh

	// Capsule SDF in local units (< 0 inside), long axis on y
	float a = max(0.5 * height - radius, 0.0);				// half-length of the core segment
	vec2 p = abs(local_pos);
	float sdf = length(vec2(p.x, max(p.y - a, 0.0))) - radius;

	// Local units -> px to the nearest edge
	float d = -sdf / max(length(vec2(dFdx(sdf), dFdy(sdf))), 1e-6);

	float outer = clamp(d, 0.0, 1.0);
	float border = 1.0 - clamp(d - border_px, 0.0, 1.0);		// 1 inside the border band

	vec3 rgb = mix(bg.rgb, overlay.rgb, overlay.a);				// Overlay > background
	rgb = mix(rgb, border_color.rgb, border_color.a * border);	// Border > overlay
	COLOR = vec4(rgb, outer);
}
