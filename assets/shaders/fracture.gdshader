shader_type canvas_item;
uniform vec2 dimensions = vec2(32.,32.);
uniform int stage = 0;
uniform bool frost = false;
uniform float corrosion = 0.;

uniform bool heated = false;
uniform bool saturated = false;
void fragment() {
	vec2 cell = floor(UV * dimensions / 3.);
	float noise = fract(sin(dot(cell,vec2(12.9898,78.233)))*43758.54);
	vec2 local = (cell*3.-dimensions*.5)/3.;
	vec2 p = dimensions.x > dimensions.y ? local : local.yx;
	vec4 result = vec4(0.);
	if(heated) {
		float fire = sin(TIME*7.+cell.x*1.6+cell.y*.52);
		result=vec4(1.,.26+.2*fire,.04,.48+.21*fire);
		if(noise>.83) result = vec4(1.,.75,.15,.95);
	}
	if(saturated) result = vec4(.53,1.,.14,.36+.28*sin(TIME*3.+local.y));
	if (frost) {
		result = vec4(.32,.75,1.,.51);
		if(noise>.83 || abs(p.y)>min(dimensions.x,dimensions.y)/6.-1.5){
			result=vec4(.8,.98,1.,.93);
		}
	}
	if(stage>0){
		float line = floor(p.y*.55 + sin(p.y*1.6)*1.5);
		float spacing = stage==2 ? 19. : 41.;
		float shift = mod(p.x-line+spacing*.5, spacing)-spacing*.5;
		if(abs(shift)<.55 || (stage==2 && shift>0. && shift<6. && abs(p.y+shift*.5)<.65)){
			result=vec4(.09,.07,.12,.87);
		}
	}
	if(corrosion>0. && noise < corrosion){
		result = noise > corrosion-.24 ? vec4(.72,1.,.27,1.) : vec4(.15,.26,.1,.91);
	}
	COLOR = result;
}
