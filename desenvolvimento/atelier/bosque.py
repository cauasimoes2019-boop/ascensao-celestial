# Blender 4.3 | Ascensão Celestial | model, skin, motion and scenery
import bpy,os,math,random
from math import sin,cos,pi,tau,radians as rad
from mathutils import Vector as V, Euler, Matrix
from collections import defaultdict
base=os.path.dirname(os.path.realpath(__file__))
out=os.path.join(os.path.dirname(base),'art')
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.render.fps=30
scene.render.fps_base=1
scene.unit_settings.system='METRIC'
rnd=random.Random(722)
ink='142338';deep='152e47';teal='147579';jade='23b6aa';mint='80f4d3';silk='ffefd2';gold='edb75d';lit='ffe39b';bronze='9c5f37';skin='ffcda1';rosy='ec946f';hair='18192c';lock='2d2e49';coal='141324';red='bc3845'
def xyz(p):return p[0],-p[2],p[1]
def linear(c):
 return tuple(((int(c[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4))+(1.,)
def obj(n,data):
 o=bpy.data.objects.new(n,data);scene.collection.objects.link(o);return o
mat=bpy.data.materials.new('Enamel');mat.use_nodes=True;mat.use_backface_culling=False
vcol=mat.node_tree.nodes.new('ShaderNodeVertexColor');vcol.layer_name='Dye'
mat.node_tree.links.new(vcol.outputs[0],mat.node_tree.nodes['Principled BSDF'].inputs[0])
class Mesh:
 def __init__(self,name,bone='Root'):
  self.name=name;self.b=bone;self.v=[];self.f=[];self.c=[];self.skin=defaultdict(list);self.smooth=[]
 def vert(self,p,c):
  i=len(self.v);self.v.append(xyz(p));self.skin[self.b].append(i);self.c.append(c);return i
 def face(self,vs,smooth=False):
  self.f.append(vs);self.smooth.append(smooth)
 def poly(self,pts,c):
  self.face([self.vert(p,c) for p in pts])
 def band(self,a,b,c,closed=False,smooth=False):
  x=[self.vert(p,c) for p in a];y=[self.vert(p,c) for p in b]
  for i in range(0 if closed else 1,len(x)): self.face([x[i-1],x[i],y[i],y[i-1]],smooth)
 def lathe(self,rows,c,n=16,sm=True):
  prev=None
  for row in rows:
   x,h,z,rx,rz=row[:5]
   col=row[5] if len(row)>5 else c
   loop=[self.vert((x+sin(tau*j/n)*rx,h,z+cos(tau*j/n)*rz),col) for j in range(n)]
   if prev:
    for j in range(n):self.face([prev[j-1],prev[j],loop[j],loop[j-1]],sm)
   else:self.face(loop[::-1])
   prev=loop
  self.face(prev)
 def ball(self,p,r,c,n=10,k=6,sm=True):
  if isinstance(r,(float,int)):r=(r,r,r)
  self.lathe([(p[0],p[1]+r[1]*sin(a),p[2],r[0]*cos(a),r[2]*cos(a)) for a in [(i/k-.5)*3.12 for i in range(k+1)]],c,n,sm)
 def tube(self,ps,r,c,n=7,sm=True):
  ps=list(map(V,ps));prev=None;u=None
  for i,p in enumerate(ps):
   dr=(ps[min(len(ps)-1,i+1)]-ps[max(0,i-1)]).normalized()
   if u==None:u=V((1,0,0)) if abs(dr.x)<.93 else V((0,0,1))
   v=dr.cross(u).normalized();u=v.cross(dr).normalized()
   size=r[i] if isinstance(r,list) else r
   if not isinstance(size,tuple):size=(size,size)
   loop=[self.vert(p+u*size[0]*cos(j*tau/n)+v*size[1]*sin(j*tau/n),c) for j in range(n)]
   if prev:
    for j in range(n):self.face([prev[j-1],prev[j],loop[j],loop[j-1]],sm)
   else:self.face(loop[::-1])
   prev=loop
  self.face(prev)
 def strip(self,ps,width,c):
  a=[V(p)-V((width[i],0,0)) for i,p in enumerate(ps)];b=[V(p)+V((width[i],0,0)) for i,p in enumerate(ps)]
  self.band(a,b,c,False,True)
 def finish(self,skin=True):
  me=bpy.data.meshes.new(self.name)
  me.from_pydata(self.v,[],self.f);me.update()
  colors=me.color_attributes.new(name="Dye",type='BYTE_COLOR',domain="POINT")
  for a,c in zip(colors.data,self.c):a.color=linear(c)
  for f,s in zip(me.polygons,self.smooth):f.use_smooth=s
  me.materials.append(mat);o=obj(self.name,me)
  if skin:
   for k,ids in self.skin.items():o.vertex_groups.new(name=k).add(ids,1.,'REPLACE')
   o.parent=arm;o.modifiers.new("Silk","ARMATURE").object=arm
  return o
def export(n,anim):
 bpy.ops.export_scene.gltf(filepath=os.path.join(out,n+'.glb'),export_format='GLB',export_animations=anim,export_animation_mode='ACTIONS',export_force_sampling=True,export_vertex_color='ACTIVE',export_normals=True,export_optimize_animation_size=True,export_yup=True)
wood='8c3633';roof='244157';edge='428488';copper='c5874d';wood2='572639';light='ffda78'
def box(m,p,w,h,l,c):
 x,y,z=p
 m.lathe([(x,y,z,w*.707,l*.707),(x,y+h,z,w*.707,l*.707)],c,4,False) if False else None
 a=[(x+i*w*.5,y,z+j*l*.5) for i,j in [(-1,1),(1,1),(1,-1),(-1,-1)]]
 b=[(u,v+h,w) for u,v,w in a]
 m.band(a,b,c,True);m.poly(a[::-1],c);m.poly(b,c)
def lantern(m,x,y,z,r):
 def ring(a,b,w,c):
  m.lathe([(x,y+a*r,z,r*w,r*w),(x,y+b*r,z,r*w,r*w)],c,8,False)
 m.lathe([(x,y-r*1.14,z,r*.62,r*.62),(x,y-r*.64,z,r,r),(x,y+r*.64,z,r,r),(x,y+r*1.14,z,r*.62,r*.62)],'ff793c',8,False)
 for a in [-1.18,1.04]:ring(a,a+.17,.74,wood2)
 for a in [-.8,.76]:ring(a,a+.066,1,gold)
 ring(-.58,.58,1.01,light)
 ring(-1.55,-1.24,.14,gold);ring(-2.35,-1.55,.2,red)
def eave(m,y,w,h):
 for j in range(4):
  sn=sin(j*pi/2);co=cos(j*pi/2)
  def loc(x,a,t=0):
   depth=w*(1-.84*a)
   return (co*x*depth+sn*depth,y+h*(a*a+.22*a+.42*abs(x)**3*(1-a)+t),co*depth-sn*x*depth)
  for r in range(12):
   u=r/6-1;v=(r+1)/6-1
   m.band([loc(u,i/4) for i in range(5)],[loc(v,i/4) for i in range(5)],roof if r%2 else '284d60')
   m.tube([loc(u,i/4,.02) for i in range(5)],.009*w,edge,4)
   m.poly([loc(u,0),loc(v,0),loc(v,0,-.107),loc(u,0,-.107)],copper)
   m.poly([loc(u,0,-.107),loc(v,0,-.107),loc(v,.4,-.15),loc(u,.4,-.15)],wood2)
  m.tube([loc(-1,1,.12),loc(-1,.49,.08),loc(-1,.14,.083),loc(-1,0,.12),loc(-1,-.115,.27)],[.03*w,.034*w,.048*w,.04*w,.002],edge,6)
  m.tube([loc(-1,0,.1),loc(-1,-.07,.19),loc(-1,-.115,.29)],.019*w,gold,5)
  if w>.83:
   x,p,z=loc(-1,.045)
   m.tube([(x,p,z),(x,p-.28*w,z)],.008,wood2,4)
   lantern(m,x,p-.27*w,z,w*.069)

# Casa de chá de dois andares com lanternas, beirais e gelosias.
m=Mesh("TeaHouse")
for floor in range(2):
 y=floor*1.94
 box(m,(0,y,0),3.52,.18,3.34,'43313a')
 box(m,(0,y+.18,0),2.77,1.51,2.55,'f2ce99')
 for d in (-1,1):
  for x in (-1.44,0,1.44):
   box(m,(x,y,d*1.4),.13,1.87,.13,'763232')
   box(m,(1.45*d,y,x*.93),.15,1.87,.15,'773b32')
   box(m,(x,y+.16,d*1.4),.18,.12,.18,gold)
  for x in (-.74,.74):
   box(m,(x,y+.52,d*1.315),1.08,.86,.056,'ffd78b')
   for j in range(7):box(m,(x-.54+j*.18,y+.52,d*1.36),.03,.9,.04,'632c29')
   for j in range(4):box(m,(x,y+.52+j*.29,d*1.36),1.08,.045,.05,'632c29')
  for a in (.35,1.42,1.64):box(m,(0,y+a,d*1.38),3.38,.09,.12,wood)
  box(m,(1.53*d,y+.24,0),.09,.34,3.21,wood)
 box(m,(0,y+1.68,0),3.6,.19,3.56,wood2)
 eave(m,y+1.82,2.12 if floor else 2.34,1.13 if floor else .63)
for x in [-1.16,1.16]:lantern(m,x,1.38,1.78,.17)
box(m,(0,.17,1.52),1.11,1.42,.13,wood2)
for j in range(7):box(m,(-.45+.15*j,.25,1.61),.037,1.22,.04,'a55b3f')
box(m,(0,1.46,1.72),1.32,.4,.11,bronze)
box(m,(0,1.49,1.79),1.24,.34,.08,deep)
for x in [-.36,0,.36]:m.ball((x,1.65,1.85),(.1,.12,.036),gold,4,2)
m.finish(False)

# Ramos inclinados, folhas lanceoladas e nós no colmo.
m=Mesh("Bamboo")
for j in range(5):
 angle=j*2.4
 h=rnd.uniform(3.8,6.9)
 axis=V((cos(angle),0,sin(angle)))
 def pos(t):return axis*(.21+t*t*.62)+V((0,h*t,0))
 m.tube([pos(t/6) for t in range(7)],[.081,.08,.075,.069,.063,.046,.018],['336750','487958','609451'][j%3],6)
 for i in range(1,10):
  t=i*.1
  m.tube([pos(t),pos(t+.007)],.09-.044*t,'afbf77',6)
  if i<4:continue
  a=angle+2.63*i
  v=V((cos(a),.29,sin(a)))
  p=pos(t)
  m.tube([p,p+v*.74],[.025,.004],'536d39',4)
  for k in range(8):
   d=a+(-1 if k%2 else 1)*rnd.uniform(.42,1.24)
   b=p+v*(.2+.075*k)
   tip=V((cos(d),rnd.uniform(-.6,.32),sin(d)))*rnd.uniform(.33,.67)
   q=V((-sin(d),0,cos(d)))*.069
   m.poly([b,b+tip*.47+q+V((0,.09,0)),b+tip,b+tip*.47-q+V((0,.09,0))],rnd.choice(['477f51','69a350','a7c555','327052']))
m.finish(False)
m=Mesh("Cherry")
m.tube([(0,-.35,0),(.16,.55,0),(-.25,1.54,0),(.32,2.8,.17)],[.43,.27,.23,.12],'50303a')
for j in range(9):
 a=j*2.4
 v=V((cos(a),0,sin(a)))
 top=v*(2.34-.16*j)+V((0,2.13+j*.28,0))
 m.tube([(-.18,1.41,0),v*.86+V((0,1.67+.12*j,0)),top],[.144,.105,.023],'56333a',6)
 for k in range(10):
  p=top+V((rnd.uniform(-.82,.82),rnd.uniform(-.33,.48),rnd.uniform(-.78,.78)))
  hue='de5877' if p.y<top.y else rnd.choice(['ff95a3','ffbaa8','ffcfbe'])
  m.ball(p,(.58,.45,.55),hue,7,5,True)
  for r in range(13):
   axis=V((cos(2.4*r),rnd.uniform(-.63,.81),sin(2.4*r)))
   b=p+axis*rnd.uniform(.44,.61)
   q=V((axis.z,.34,-axis.x))*.14
   m.poly([b-q,b+axis*.16+V((0,.13,0)),b+q,b-V((0,.1,0))],rnd.choice([hue,'ffdec2','ff8499']))
m.finish(False)

m=Mesh("Weaver")
for d in [-1,1]:
 for s in [-1,1]:box(m,(d*1.02,0,s*.47),.088,2.06,.088,'742f28')
box(m,(0,.19,0),2.28,.59,1.27,'8e4731')
for j in range(11):
 x=(j-5)*.22
 c=teal if j%2 else 'ffe3a0'
 m.poly([(x-.11,2.16,-.65),(x+.11,2.16,-.65),(x+.11,1.84,.88),(x-.11,1.84,.88)],c)
 box(m,(x,1.69,.88),.22,.16,.02,c)
for j in range(6):
 x=-.9+.36*j
 m.tube([(x,.91,-.38),(x,.91,.44)],.132,[red,gold,teal,mint,bronze,rosy][j])
lantern(m,1.03,1.33,.66,.16)
m.finish(False)
# Manto preso ao osso do peito. A barra usa a coordenada vertical local.
m=Mesh("Mantle")
def cape(x,t):
 return (x*(.245+.117*t),.31-.99*t-.056*x*x-.09*t*(1.-abs(x)),-.179-.22*t+.12*x*x+.033*cos(x*12.)*t)
for i in range(20):
 x=i/10-1
 for j in range(14):
  t=j/14
  color='147579' if (i//2)%2 else '15686b'
  if i in (0,19) or j in (1,12):color=gold
  if j<1 or j==13:color=deep
  m.poly([cape(x,t),cape(x+.1,t),cape(x+.1,t+1/14),cape(x,t+1/14)],color)
for d in (-1,1):
 m.ball((d*.215,.27,-.116),(.091,.062,.072),bronze,10,4)
 m.ball((d*.21,.29,-.16),(.063,.053,.051),gold,9,4)
 for j in range(6):
  u=j*.18
  m.tube([(d*(.192+.055*sin(u*5)),-u*.47+.19,-.19-u*.18),(d*(.192+.055*sin((u+.18)*5)),-(u+.18)*.47+.19,-.19-(u+.18)*.18)],.009,gold,4)
m.finish(False)
export("bosque",False)
