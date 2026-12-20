shader_type spatial;
render_mode cull_disabled,unshaded;
uniform float dusk;
uniform float rain;
uniform float detail;
varying vec2 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 float t=TIME;
 float x=p.x-9.-1.32*sin(p.y*.24);
 float v=sin(5.*x+2.1*sin(p.y*1.8-t))+sin(13.*p.y-t*1.45+sin(x*4.+t));
 float edge=abs(x)+.057*v;
 if(edge>1.55)discard;
 float swell=sin(p.y*22.-t*3.8+sin(x*3.+t)+v*.83);
 vec3 jade=mix(vec3(.028,.21,.265),vec3(.15,.61,.59),smoothstep(.08,1.6,edge));
 float reflection=sin(p.y*3.+swell*.3+v*.36)+sin(p.y*3.41+.8*x);
 jade+=vec3(.075,.094,.097)*reflection;
 jade+=vec3(.45,.54,.48)*smoothstep(1.69,2.,reflection)*smoothstep(.2,.94,swell);
 float foam=smoothstep(1.29,1.53,edge)+smoothstep(1.72,2.,v)*smoothstep(.6,1.,swell);
 if(detail>.5){
  vec2 q=fract(p*2.3)-.5;
  float a=fract(t*1.48+sin(dot(floor(p*2.3),vec2(24.,75.)))*79.);
  foam+=rain*(1.-smoothstep(.01,.037,abs(length(q)-.42*a)))*(1.-a);
 }
 ALBEDO=mix(jade,vec3(.74,.94,.86),min(1.,foam))*mix(vec3(1.),vec3(.32,.55,.73),dusk);
}
