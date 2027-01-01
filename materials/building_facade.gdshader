shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 wall_color : source_color = vec4(0.45, 0.38, 0.32, 1.0);
uniform vec4 window_color : source_color = vec4(0.13, 0.22, 0.28, 1.0);
uniform float window_columns = 4.0;
uniform float window_rows = 6.0;

void fragment() {
	vec2 cell = fract(UV * vec2(window_columns, window_rows));
	vec2 grid = floor(UV * vec2(window_columns, window_rows));
	float frame = step(0.13, cell.x) * step(0.12, cell.y) * step(cell.x, 0.87) * step(cell.y, 0.84);
	float lit = step(0.72, fract(grid.x * 0.37 + grid.y * 0.61));
	vec3 glass = mix(window_color.rgb, window_color.rgb * 1.65, lit * 0.22);
	ALBEDO = mix(wall_color.rgb, glass, frame);
	ROUGHNESS = 0.82;
}
