shader_type canvas_item;
uniform vec4 light : source_color = vec4(0.48,0.39,0.57,1.0);

void fragment(){
	vec2 p = floor(UV * vec2(660.,360.))*2.;
	float x = abs(mod(p.x+20., 220.)-110.);
	float y = p.y;
	vec3 ink = vec3(.082,.066,.103);
	vec3 wall = vec3(.155,.125,.166);
	vec3 col = wall;
	float arch = length(vec2(x+42.,min(y-310.,0.)));
	float joint = mod(y,32.);
	if(joint<2. || mod(p.x+floor(y/32.)*36.,72.)<2.) col *= .89;
	if(arch<142.) col = vec3(.22,.18,.224);
	if(arch<138.) col = vec3(.174,.144,.19);
	if(arch<126.) col = ink;
	if(arch<118. && y<479.){
		float pane = step(3.,mod(x+14.,28.))*step(3.,mod(y,78.));
		float falloff = smoothstep(0.,240.,480.-y);
		col += light.rgb * falloff * (.09+.15*pane);
	}
	if(arch>124. && arch<146. && abs(y-310.)<7.) col = vec3(.31,.234,.224);
	if(y>480.) col = mix(col,ink,.60);
	float flicker = 1.+.09*sin(TIME*3.+p.x*.006)+.035*sin(TIME*8.);
	float glow = length(vec2(110.-x,y-242.));
	col+=vec3(.29,.145,.04)*exp(-glow/43.)*flicker;
	if(110.-x<2. && y<240.) col = ink;
	if(110.-x<8. && abs(y-242.)<17.) col = vec3(.42,.26,.16);
	if(110.-x<4. && abs(y-242.)<12.) col = vec3(.97,.72,.36);
	if(y<86.) col = mix(ink,wall,y/270.);
	if(y>=620.) col = mix(ink,wall,(720.-y)/120.);
	float shaft = max(0.,cos((p.x+.27*y)*.02856+sin(TIME*.32)*.09));
	col += light.rgb*pow(shaft,5.)*.07*smoothstep(230.,330.,y)*(1.-smoothstep(390.,610.,y));
	col *= 1.-.23*dot(UV-.5,UV-.5);
	COLOR = vec4(col,1.);
}
