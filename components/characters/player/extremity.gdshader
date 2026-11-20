shader_type canvas_item;

global uniform float global_time_msec;
uniform float period_msec = 1000.0;
uniform int num_peaks = 5;
uniform float max_height = 5.0;

void vertex() {
	// float delta = max_height * sin(num_peaks * TAU * (time % period));
	float delta = max_height * sin(float(num_peaks) * TAU * (period_msec - period_msec * float(int(global_time_msec / period_msec))));
	// VERTEX.x += delta;
	// VERTEX.y += delta;
	float r = sqrt(VERTEX.x * VERTEX.x + VERTEX.y * VERTEX.y);
	float theta = atan(VERTEX.y, VERTEX.x);
	VERTEX.x = ((r + delta) * cos(theta));
	VERTEX.y = ((r + delta) * sin(theta));
}

void fragment() {
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
