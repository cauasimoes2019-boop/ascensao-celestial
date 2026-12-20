shader_type spatial;
render_mode cull_disabled,ambient_light_disabled, specular_disabled;
uniform float dusk;
uniform float rain;
uniform float detail;
uniform vec2 traveler;
varying vec2 p;
varying float height;
float noise(vec2 v){
 vec2 i=floor(v),u=fract(v);u=u*u*(3.-2.*u);
 vec4 r=fract(sin(dot(i,vec2(17.73,32.52))+vec4(0.,17.73,32.52,50.25))*3445.);
 return mix(mix(r.x,r.y,u.x),mix(r.z,r.w,u.x),u.y);
}
void vertex(){
 p=VERTEX.xz;
 vec2 q=abs(p);
 float d=min(min(q.x,q.y),min(abs(q.x-17.94),abs(q.y-13.12)));
 d=min(d,abs(p.x-9.-1.32*sin(.24*p.y))-1.6);
 height=smoothstep(1.55,5.9,d)*(.96+.54*sin(p.x*.57+p.y*.27)+.32*cos(p.y*.62));
 VERTEX.y+=height;
}
void fragment(){
 vec2 q=abs(p);
 float n=noise(p*1.5)*.51+noise(p*4.)*.31+.18*noise(p*19.);
 float cloud=noise(p*.29+vec2(TIME*.037,0.));
 float path=min(q.x,q.y);
 float spur=min(length(max(abs(q-vec2(9.,13.12))-vec2(9.,0.),0.)),length(max(abs(q-vec2(17.94,6.56))-vec2(0.,6.56),0.)));
 float road=min(min(path,spur*1.45),min(length(p)-1.84,length(q-vec2(17.94,13.12))-1.54));
 vec3 grass=mix(vec3(.065,.245,.235),vec3(.49,.65,.29),smoothstep(.28,.83,n+.14*height));
 vec3 stone=mix(vec3(.48,.37,.28),vec3(.85,.75,.56),n);
 vec2 uv=p*vec2(1.16,2.07)+.055*n;
 uv.x+=mod(floor(uv.y),2.)*.5;
 vec2 edge=abs(fract(uv)-.5);
 float block=noise(floor(uv)*3.);
 stone*=.84+.24*block-.31*smoothstep(.426,.498,max(edge.x,edge.y));
 stone=mix(stone,grass,.56*smoothstep(.62,.82,n+.14*block));
 vec3 col=mix(stone,grass,smoothstep(.71,1.3,road+.76*n));
 float shore=abs(p.x-9.-1.32*sin(.24*p.y));
 col=mix(vec3(.35,.47,.37)*(.6+n),col,smoothstep(1.45,1.88,shore+.16*n));
 col*=.72+.31*cloud;
 if(detail>.5){
  float foliage=noise(p*1.77+.07*sin(TIME+p.y))*.48+cloud*.52;
  col*=.79+.25*smoothstep(.38,.56,foliage);
 }
 vec2 projected=p-traveler-vec2(.19,.11);
 col*=.99-.52*(1.-smoothstep(.05,.64,length(projected*vec2(.86,1.33))));
 float leaves=length(vec2(q.x-3.7,p.y+3.2));
 col*=1.-.34*(1.-smoothstep(.37,2.58,leaves+.63*n));
 col*=1.-.25*rain;
 ALBEDO=col*mix(vec3(1.),vec3(.32,.49,.7),dusk);
 vec2 village=abs(p-vec2(-17.94,-13.12));
 vec2 post=vec2(q.x-1.62,mod(q.y-2.8,3.8)-1.9);
 float fire=exp(-.86*dot(post,post))*smoothstep(2.8,4.2,q.y);
 float row=mod(village.y+2.,4.)-2.;
 fire+=exp(-.38*(row*row+village.x*village.x*.18))*(1.-smoothstep(4.2,6.2,village.y));
 fire+=exp(-.6*dot(village-vec2(1.6,1.4),village-vec2(1.6,1.4)));
 ALBEDO+=vec3(.46,.223,.054)*fire*(.13+dusk*.8)*(.94+.05*sin(4.*TIME+p.x*.75));
}

void light(){
 DIFFUSE_LIGHT+=vec3(.52,.60,.7)+vec3(.48,.40,.30)*ATTENUATION;
}
