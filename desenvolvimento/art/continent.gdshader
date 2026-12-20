shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform vec3 grass:source_color;
uniform vec3 soil:source_color;
uniform float dusk;
uniform float width;
uniform int zone;
uniform float storm;
float elevation(vec2 v){
 vec2 q=abs(v);
 float d=min(min(q.x,q.y),min(abs(q.x-17.94),abs(q.y-13.12)));
 d=min(d,abs(v.x-9.-1.32*sin(v.y*.24))-width);
 float scale=(zone==2 || zone==9)?2.45:(zone==7?1.85:.95);
 return (zone==0 || zone==3 || zone==8)?0.:scale*smoothstep(1.6,5.75,d)*(.71+.32*sin(v.x*.57+v.y*.27)+.23*cos(v.y*.62));
}
uniform bool city;
varying vec2 p;
void vertex(){p=VERTEX.xz;VERTEX.y+=elevation(p);}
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
 if(zone==6)c=mix(c,vec3(.68,.29,.13),smoothstep(.55,.84,n)*.65);
 if(zone==7)c*=.96+.04*sin(p.y*12.+sin(p.x*2.)+n);
 if(zone==9)c+=vec3(.15)*smoothstep(.51,.7,n);
 if(zone==5 && d<0.)c=mix(vec3(.48,.046,.04),vec3(1.,.54,.1),n+.18*sin(TIME*2.+p.y*6.));
 if(zone==8 && length(p*vec2(.033,.043))>.94+.053*n){
  float wave=sin(p.y*12.+sin(p.x*2.)+TIME*1.85);
  c=mix(vec3(.04,.37,.46),vec3(.26,.76,.74),.53+.28*wave);
  c+=vec3(.55)*(1.-smoothstep(.97,1.03,length(p*vec2(.033,.043))-.03*n));
 }
 if(zone==0 || zone==3){
  float lamp_dist=length(vec2(q.x-1.62,mod(q.y-2.8,3.8)-1.9));
  c+=vec3(.94,.39,.06)*exp(-lamp_dist*lamp_dist*.46)*dusk;
 }
 c*=1.-.2*storm;
 if(zone==5){float fissure=1.-smoothstep(.012,.042,abs(noise(p*1.34)-.52));c+=vec3(1.,.27,.043)*fissure*smoothstep(.28,.66,n);}
 ALBEDO=c*mix(vec3(1.),vec3(.34,.48,.72),dusk);
 if(zone==5){ALBEDO+=vec3(.84,.18,.025)*exp(-max(0.,d)*2.2)*(.81+.18*sin(p.y*4.+TIME*2.));}
}

void light(){
 DIFFUSE_LIGHT+=vec3(.52,.60,.7)+vec3(.48,.40,.30)*ATTENUATION;
}
