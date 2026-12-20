shader_type spatial;
render_mode cull_disabled, unshaded;
uniform vec3 fabric:source_color=vec3(0.06,0.42,0.44);
uniform vec3 trim:source_color=vec3(0.12,0.77,0.69);
uniform vec3 tress:source_color=vec3(0.1,0.1,0.16);
uniform vec3 complexion:source_color=vec3(1.0,0.8,0.64);
uniform vec3 spirit:source_color;
uniform float power;
uniform float hit=0.;
uniform float dusk=0.;
varying vec3 pigment;
void vertex(){
 vec3 c=pow(max(COLOR.rgb,vec3(0.0)),vec3(.4545));
 if (distance(c,vec3(.08,.46,.48))<.071) c=fabric;
 else if(distance(c,vec3(.14,.71,.67))<.055) c=trim;
 else if(distance(c,vec3(.08,.18,.28))<.076) c=mix(fabric,vec3(.04,.05,.14),.68);
 else if(distance(c,vec3(.1,.1,.17))<.064) c=tress;
 else if(distance(c,vec3(.18,.18,.29))<.061) c=tress*1.28+.04;
 else if(distance(c,vec3(1.,.80,.63))<.045) c=complexion;
 if(c.r<.1 && c.g<.14 && c.b<.21 && VERTEX.y>1.54){
  VERTEX.x+=.012*sin(TIME*2.2+VERTEX.y*9.)*smoothstep(.13,.38,abs(VERTEX.z));
 }
 pigment=c;
}
void fragment(){
 vec3 normal=normalize(NORMAL);
 if(dot(normal,VIEW)<0.)normal=-normal;
 float sun=dot(normal,normalize(vec3(-.56,.75,.52)));
 vec3 light=mix(vec3(.59,.60,.73),vec3(1.1,1.03,.99),smoothstep(-.25,.47,sun));
 float rim=pow(clamp(1.-dot(normal,VIEW),0.,1.),3.);
 vec3 tint=mix(vec3(1.),vec3(.75,.86,1.1),dusk);
 ALBEDO=mix(pigment*light*tint+power*rim*spirit*.65+rim*vec3(.4,.34,.22)*smoothstep(-.4,.75,normal.x+.25),vec3(1.,.67,.35),hit);
}
