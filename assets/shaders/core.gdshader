shader_type canvas_item;
void fragment() {
	vec2 p = floor(UV*54.)-26.5;
	float r = length(p);
	float pulse = 0.5+0.5*sin(TIME*3.0);
	vec3 c = vec3(.16,.11,.24);
	if(max(abs(p.x),abs(p.y))>24. || abs(r-21.)<.6) c=vec3(.73,.59,.9);
	c+=vec3(.32,.08,.54)*exp(-abs(r-12.)/5.);
	if(r<12.+pulse) c=vec3(.78,.57,.97)+vec3(.16)*pulse;
	if(length(p+vec2(4.,4.))<5.) c=vec3(1.,.89,1.);
	COLOR=vec4(c,1.);
}
