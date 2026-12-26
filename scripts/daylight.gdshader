shader_type canvas_item;
uniform float daylight = 1.0;
void fragment() {
	vec3 sky = texture(TEXTURE, UV).rgb;
	float sun = smoothstep(0.77,0.98,sky.g);
	vec3 blue = mix(vec3(0.16,0.52,0.82),vec3(1.0,0.87,0.71), smoothstep(0.05,0.82,UV.y));
	blue += vec3(0.29,0.22,0.14) * max(0.0, sky.g - 0.15);
	blue = mix(blue,vec3(1.0,0.98,0.79),sun);
	COLOR.rgb = mix(COLOR.rgb, blue, daylight);
}
