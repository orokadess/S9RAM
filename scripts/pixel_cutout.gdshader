shader_type canvas_item;
void fragment() {
	// Keep only the solid pixels of the fabric or character.
	if (COLOR.a < 0.90) { discard; }
	COLOR.a = 1.0;
}
