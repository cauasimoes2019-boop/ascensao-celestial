shader_type spatial;
render_mode ambient_light_disabled,specular_disabled,cull_disabled;
uniform vec3 tint:source_color;
uniform bool tile;
varying vec2 p;
void vertex(){p=VERTEX.xz;}
void fragment(){
 vec2 q=p*vec2(.87,1.56);
 q.x+=.5*mod(floor(q.y),2.);
 float n=fract(sin(dot(floor(q),vec2(41.7,63.91)))*714.);
 vec2 edge=abs(fract(q)-.5);
 float f=tile?.78+n*.18-.23*smoothstep(.45,.5,max(edge.x,edge.y)):.73+.115*sin(p.x*3.+sin(4.*p.y))+.09*sin(p.y*6.+sin(3.*p.x));
 vec3 c=tint*f;
 c+=vec3(.28,.15,.05)*exp(-length(vec2(abs(p.x)-5.36,mod(p.y+10.75,3.5)-1.75)));
 ALBEDO=c;
}
void light(){DIFFUSE_LIGHT+=vec3(.55)+.45*ATTENUATION;}
