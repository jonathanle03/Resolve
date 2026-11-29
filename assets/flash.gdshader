shader_type canvas_item;

instance uniform float intensity : hint_range(0.0, 1.0);
instance uniform vec3 flash_color : source_color;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
	vec3 added_color = flash_color - COLOR.rgb;
	COLOR.rgb += added_color * intensity;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
