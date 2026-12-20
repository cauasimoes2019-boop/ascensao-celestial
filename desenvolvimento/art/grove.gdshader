shader_type spatial;
render_mode cull_disabled,unshaded;
uniform float dusk=0.0;
uniform float wind=1.0;
varying vec3 dye;
varying float glow;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec3 c=pow(max(vec3(0.),COLOR.rgb),vec3(.45454));
 float tip=smoothstep(.6,4.8,VERTEX.y);
 float wave=sin(p.x*.87+TIME*1.24+p.z*.53)+.31*sin(p.y*3.5+TIME*2.27);
 VERTEX.x+=wave*wind*tip*.11;
 VERTEX.z+=cos(TIME*1.13+p.z)*wind*tip*.06;
 dye=c*(.84+.16*smoothstep(.15,2.,p.y));
 glow=step(.93,c.r)*step(.49,c.g)*(1.-step(.64,c.b));
}
void fragment(){
 vec3 n=normalize(NORMAL);
 float shade=.73+.28*abs(dot(n,normalize(vec3(-.45,.91,.42))));
 vec3 color=dye*shade*mix(vec3(1.),vec3(.34,.46,.68),dusk);
 ALBEDO=mix(color,dye*vec3(1.16,.9,.77),glow*.93);
}
