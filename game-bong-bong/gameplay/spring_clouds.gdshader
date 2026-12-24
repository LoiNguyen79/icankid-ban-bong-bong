shader_type canvas_item;
render_mode unshaded;

varying vec4 paint;

void vertex() {
	paint = COLOR;
}

void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	// SkyBg marks cloud draws with R=0, G=1. The blue channel controls warmth.
	if (paint.g - paint.r > 0.99) {
		float light = dot(texel.rgb, vec3(0.2126, 0.7152, 0.0722));
		vec3 shadow = vec3(0.71, 0.87, 0.94);
		vec3 pearl = vec3(0.92, 0.97, 1.0);
		vec3 sunlit = vec3(1.0, 0.993, 0.925);
		vec3 cloud = mix(shadow, pearl, smoothstep(0.15, 0.87, light));
		cloud = mix(cloud, sunlit, smoothstep(0.82, 1.0, light));
		cloud = mix(vec3(0.77, 0.9, 0.96), cloud, smoothstep(0.42, 1.0, paint.b));
		cloud = mix(cloud, pearl, 0.45 * smoothstep(0.12, 0.95, UV.y));
		COLOR = vec4(cloud, texel.a * paint.a);
	} else {
		COLOR = texel * paint;
	}
}
