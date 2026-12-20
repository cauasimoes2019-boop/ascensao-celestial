shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 grass:source_color;
uniform vec3 soil:source_color;
uniform float dusk;
uniform float width;
uniform bool city;
varying vec2 p;
void vertex(){p=VERTEX.xz;}
float noise(vec2 x){
 vec2 i=floor(x),u=fract(x);
 u=u*u*(3.-2.*u);
 vec4 v=fract(sin(dot(i,vec2(13.21,41.6))+vec4(0.,13.21,41.6,54.81))*2194.);
 return mix(mix(v.x,v.y,u.x),mix(v.z,v.w,u.x),u.y);
}
void fragment(){
 vec2 q=abs(p);
 float n=noise(p*.64)*.6+noise(p*3.)*.3+noise(p*17.)*.1;
 float cloud=noise(p*.18+vec2(.034*TIME,0.));
 float path=min(q.x,q.y);
 float spur=min(length(max(abs(q-vec2(9.,13.12))-vec2(9.,0.),0.)),length(max(abs(q-vec2(17.94,6.56))-vec2(0.,6.56),0.)));
 float road=min(min(path,spur*1.45),min(length(p)-2.2,length(q-vec2(17.94,13.12))-1.54));
 float d=abs(p.x-9.0-1.32*sin(p.y*.24))-(width+n*.58);
 vec3 land=grass*(.72+n*.55)+vec3(.062,.042,.014)*smoothstep(.51,.77,n);
 vec3 way=soil*(.74+n*.53);
 if(city || length(p)<3.4){
  vec2 uv=p*vec2(1.28,2.6);
  uv.x+=.5*mod(floor(uv.y),2.);
  vec2 edge=abs(fract(uv)-.5);
  way*=.87+.22*noise(floor(uv))-.26*smoothstep(.45,.496,max(edge.x,edge.y));
 }
 vec3 c=mix(way,land,smoothstep(.82,1.35,road+n*.58));
 c*=.77+.26*cloud;
 c=mix(c,soil*.78,1.-smoothstep(.0,.45,d));
 if(d<0.){
  float flow=sin(p.y*14.-TIME*2.+1.6*sin(p.x*4.+TIME))*.6+sin(p.x*5.+p.y*23.-TIME*3.)*.4;
  c=mix(vec3(.056,.26,.35),vec3(.3,.73,.71),.4+.28*flow+.29*exp(d));
  c+=vec3(.56,.64,.64)*max(smoothstep(.89,1.,flow),smoothstep(-.18,.0,d));
 }
 ALBEDO=c*mix(vec3(1.),vec3(.34,.48,.72),dusk);
}
