shader_type spatial;
render_mode cull_disabled, unshaded;
uniform vec3 cloth:source_color;
uniform float speed;
uniform float dusk;
uniform float phase;
varying vec3 base;
void vertex(){
 float k=smoothstep(-.28,.72,-VERTEX.y);
 float u=TIME*(3.+speed*3.)+VERTEX.y*5.+phase;
 VERTEX.x+=k*(.038+.064*speed)*sin(u+VERTEX.x*4.);
 VERTEX.z-=k*(.08+.42*speed+(.045+.09*speed)*sin(u+1.5));
 VERTEX.y+=k*(.20*speed+.042*sin(u));
 vec3 tint=pow(max(COLOR.rgb,vec3(0.)),vec3(.45454));
 base=tint.r>.56?tint:cloth*(.5+tint.g+.18*sin(VERTEX.x*32.));
}
void fragment(){
 float shade=.71+.3*abs(dot(normalize(NORMAL),normalize(vec3(-.33,.75,.61))));
 ALBEDO=base*shade*mix(vec3(1.),vec3(.59,.68,.82),dusk);
}
