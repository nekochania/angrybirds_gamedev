shader_type canvas_item;
uniform bool living = false;
void fragment(){
	vec2 p = floor(UV*vec2(12.,52.));
	float grain = sin(p.x*2.+sin(p.y*.35+p.x)*.8);
	vec3 col = mix(vec3(.39,.2,.13),vec3(.69,.42,.22),step(.0,grain));
	if(mod(p.y,37.)<3.0) col=vec3(.29,.16,.12);
	if(living){
		float wave = sin(TIME*2.+p.y*.32);
		float vein = sin(p.x*.9+sin(p.y*.4)+wave*.4)*cos(p.y*.6);
		col=mix(vec3(.09,.24,.18),vec3(.19,.62,.27),step(-.3,vein));
		if(vein>.5) col=vec3(.59,.93,.32)*(.85+.15*wave);
	}
	COLOR=vec4(col,1.);
}
