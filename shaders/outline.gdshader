shader_type canvas_item;

// pixel outline around the visible pixels of a sprite, turned on with `enabled`
// the quad is grown by `width` texels on every side so the outline isn't cut off at the texture edge

uniform bool enabled = false;
uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float width = 1.0;

// alpha of the texture at uv, 0 outside the texture
float alpha_at(sampler2D tex, vec2 uv) {
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) {
		return 0.0;
	}
	return texture(tex, uv).a;
}

void vertex() {
	if (enabled) {
		vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
		vec2 grow = (tex_size + 2.0 * width) / tex_size;
		VERTEX *= grow;
		UV = (UV - 0.5) * grow + 0.5;
	}
}

void fragment() {
	vec4 col = vec4(0.0);
	if (UV.x >= 0.0 && UV.y >= 0.0 && UV.x <= 1.0 && UV.y <= 1.0) {
		col = texture(TEXTURE, UV);
	}
	if (enabled && col.a < 0.5) {
		vec2 px = TEXTURE_PIXEL_SIZE * width;
		float a = alpha_at(TEXTURE, UV + vec2(px.x, 0.0))
			+ alpha_at(TEXTURE, UV - vec2(px.x, 0.0))
			+ alpha_at(TEXTURE, UV + vec2(0.0, px.y))
			+ alpha_at(TEXTURE, UV - vec2(0.0, px.y));
		if (a > 0.5) {
			col = outline_color;
		}
	}
	COLOR = col;
}
