shader_type canvas_item;


uniform float progress : hint_range(0.0, 1.0);
uniform bool fading_out = true;
uniform float feather : hint_range(0.1, 1.0) = 0.5;
uniform float angle : hint_range(0.0, 1.0);


void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
	float start_edge = progress * (1.0 + feather) - feather;
	float end_edge = start_edge + feather;
	float val = UV.x * (1.0 - angle) + UV.y * angle;
	if (fading_out) {
		COLOR.a *= 1.0 - smoothstep(start_edge, end_edge, val);
	} else {
		COLOR.a *= smoothstep(start_edge, end_edge, val);
	}
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
