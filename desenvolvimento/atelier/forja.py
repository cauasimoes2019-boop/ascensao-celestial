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
bones={}
def joint(name,origin,parent=None,length=.13):
 bones[name]=(origin,parent,length)
joint('Root',(0,.997,0),None,.22); joint('Chest',(0,1.23,0),'Root',.36);joint('Head',(0,1.645,0),'Chest',.31)
joint('Tail',(0,1.99,-.17),'Head')
for d,s in [(-1,'R'),(1,'L')]:
 joint('Arm'+s,(.238*d,1.506,0),'Chest',.25)
 joint('Elbow'+s,(.291*d,1.205,.01),'Arm'+s,.22)
 joint('Palm'+s,(.32*d,.94,.062),'Elbow'+s)
 joint('Thigh'+s,(.121*d,.967,0),'Root',.32)
 joint('Knee'+s,(.14*d,.532,.035),'Thigh'+s,.29)
 joint('Foot'+s,(.14*d,.112,0),'Knee'+s)
 joint('Train'+s,(.13*d,1.08,-.087),'Root')
 joint('Tie'+s,(d*.067,1.57,-.116),'Chest')
arm=obj('Jade',bpy.data.armatures.new('CelestialRig'));bpy.context.view_layer.objects.active=arm;arm.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
for n,(p,parent,l) in bones.items():
 b=arm.data.edit_bones.new(n);b.head=xyz(p);b.tail=b.head+V((0,0,l))
 if parent:b.parent=arm.data.edit_bones[parent]
bpy.ops.object.mode_set(mode='OBJECT')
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
def gem(m,p,size,col):
 x,h,z=p
 for c,scale in [(gold,1),(col,.70)]:
  z+=.004
  a=size*scale
  m.poly([(x-a,h,z),(x,h-a*1.55,z),(x+a,h,z),(x,h+a*1.55,z)],c)
def stem(m,rows,c,n=18):
 m.lathe([(0,y,0,x,z) for y,x,z in rows],c,n)
sides=[(-1,'R'),(1,'L')]
m=Mesh('Hanfu')
stem(m,[(.787,.262,.184),(.96,.236,.174),(1.14,.18,.142),(1.26,.198,.155)],deep)
m.b='Chest'
stem(m,[(1.145,.193,.15),(1.26,.208,.162),(1.445,.266,.181),(1.535,.251,.136),(1.576,.122,.102)],teal,24)
stem(m,[(1.49,.11,.09),(1.64,.076,.074),(1.735,.088,.085)],skin)
stem(m,[(1.525,.132,.126),(1.63,.101,.103)],ink)
for d,s in sides:
 # Wrapped silk lapels
 p=[(.104*d,1.62,.085),(.143*d,1.56,.13),(.097*d,1.48,.184),(-.04*d,1.33,.181),(-.151*d,1.20,.15)]
 p=[(x,y,z+.009*(1+d)) for x,y,z in p]
 m.strip(p,[.026,.064,.061,.047,.05],silk)
 m.strip([(x+d*.04,y,z+.012) for x,y,z in p],[.01,.024,.022,.022,.014],gold)
 m.strip([(x+d*.036,y,z+.016) for x,y,z in p],[.005,.015,.013,.012,.006],deep)
 # silhouette of the back embroidery
 for j in range(3):
  m.tube([(0,1.3+.035*j,-.177),(d*.085,1.344+.04*j,-.176),(d*.174,1.488+.029*j,-.136)],[.001,.012,.002],gold,4)
 m.b='Tie'+s
 ribbon=[(.065*d,1.56,-.119),(.167*d,1.35,-.25),(.278*d,1.04,-.268),(.39*d,.91,-.38),(.48*d,.82,-.49)]
 m.strip(ribbon,[.046,.056,.04,.032,.002],jade)
 m.tube(ribbon,[.006,.006,.004,.003,.001],lit,4)
 m.b='Chest'
m.b='Root'
for h,w,rz,c in [(1.047,.224,.185,ink),(1.158,.214,.172,gold),(1.046,.228,.19,gold),(1.114,.222,.185,red)]:
 stem(m,[(h,w,rz),(h+(.12 if c==ink else .018),w-.004,rz)],c,24)
gem(m,(0,1.112,.193),.054,jade)
for d,s in sides:
 m.b='Train'+s
 # Gold-edged split overskirt, patterned lining, long tapered swallow tails
 def cloth(t,u):
  theta=.4+u*2.65
  return (d*(.228+.255*t)*sin(theta),1.068-t*(.58+.27*sin(u*pi*.74)+.10*u)+.04*t*cos(u*4*pi),(.191+.164*t)*cos(theta)-.17*t*t)
 for j in range(14):
  a=j/14;b=(j+1)/14
  m.band([cloth(t,a) for t in [0,.32,.74,.95,1]],[cloth(t,b) for t in [0,.32,.74,.95,1]], [teal,deep,ink,deep,deep,deep,teal][j//2])
  m.band([cloth(.94,u) for u in [a,b]],[cloth(.96,u) for u in [a,b]],gold)
 for u in [0,.135,.99]:
  m.tube([cloth(j/6,u) for j in range(7)],.007,gold,4)
 m.strip([(d*.075,1.033,.188),(d*.098,.805,.225),(d*.14,.51,.246),(d*.18,.327,.26)],[.076,.083,.068,.002],teal)
 m.tube([(d*.016,1.033,.198),(d*.028,.85,.23),(d*.088,.51,.25),(d*.18,.327,.26)],[.008,.008,.008,.002],gold,5)
 gem(m,(.138*d,.553,.256),.034,deep)
 if d==1:
  m.tube([(.178,1.15,.124),(.226,1.016,.179),(.254,.92,.192)],.009,red)
  m.ball((.254,.91,.192),(.034,.048,.027),mint)
  m.tube([(.254,.884,.192),(.26,.75,.217)],[.014,.04],red)
 m.b='Thigh'+s
 m.lathe([(.14*d,.48,.024,.08,.088),(.14*d,.57,.022,.109,.111),(.132*d,.744,0,.129,.136),(.115*d,.97,0,.122,.145)],ink,12)
 m.b='Knee'+s
 m.lathe([(.14*d,.086,0,.066,.075),(.14*d,.193,0,.071,.073),(.14*d,.378,.012,.091,.097),(.14*d,.506,.026,.092,.093),(.14*d,.554,.04,.079,.081)],deep,12)
 for h in [.18,.39,.44]:
  r=.078 if h<.3 else .096
  m.lathe([(.14*d,h,.016,r,r),(.14*d,h+.017,.016,r,r)],gold,12)
 m.b='Foot'+s
 for h,col in [(.014,bronze),(.038,ink)]:
  m.lathe([(.14*d,h,.062,.084,.147),(.14*d,h+.025,.062,.088,.15),(.14*d,h+.048,.062,.085,.142),(.14*d,h+.11,.008,.073,.08)],col,12)
 m.b='Arm'+s
 m.lathe([(.29*d,1.157,.003,.107,.121),(.283*d,1.24,-.012,.142,.158),(.272*d,1.442,-.008,.108,.126),(.235*d,1.54,0,.083,.09)],teal,14)
 for j in range(3):
  m.lathe([((.249+j*.011)*d,1.497-j*.049,0,.141-j*.005,.153-j*.005),(.232*d,1.567-j*.049,0,.102,.108),(.21*d,1.592-j*.049,0,.056,.065)],deep if j!=1 else ink,12,False)
  m.lathe([((.249+j*.011)*d,1.492-j*.049,0,.145-j*.005,.158-j*.005),((.249+j*.011)*d,1.508-j*.049,0,.137-j*.005,.153-j*.005)],gold,12)
 gem(m,(.258*d,1.505,.163),.027,jade)
 m.b='Elbow'+s
 m.lathe([(.32*d,.922,.06,.069,.072),(.307*d,1.13,.034,.083,.092),(.292*d,1.233,.012,.1,.102)],ink,12)
 for h in [.949,1.024,1.105,1.156]:
  r=.072+(h-.94)*.13;z=(1.25-h)*.175
  m.lathe([((.32-(h-.94)*.115)*d,h,z,r,r+.003),((.32-(h-.94)*.115)*d,h+.017,z,r,r+.003)],gold,12)
 m.b='Palm'+s
 m.ball((d*.32,.884,.072),(.057,.081,.059),skin)
 for j in range(4):
  m.ball((d*.342,.844,.033+j*.028),(.031,.047,.018),skin,7,4)
 m.ball((d*.271,.883,.111),(.026,.05,.026),skin,7,5)
m.finish()
# Each vestment shares the original joints and the saved fabric index.
for style in range(6):
 m=Mesh("Robe"+str(style),"Chest")
 accent=[mint,'fd8d49','98e5ff',gold,'f99ccd','e8b260'][style]
 trim=[gold,bronze,silk,gold,silk,gold][style]
 for d,s in sides:
  m.b='Chest'
  # Little scalloped lining with a knot at the clavicle.
  for j in range(2):
   m.tube([(d*.106,1.594,.122),(d*.162,1.526,.174),(d*.096,1.431,.21),(d*.022,1.385-j*.025,.217)],.007,trim,5)
  m.b='Root'
  for j in range(5):
   x=.043*j
   m.ball((d*x,1.08+.012*j,.197-.0018*j*j),(.019,.022,.012),trim,6,3)
  m.b="Arm"+s
  if style in (1,5):
   for j in range(4):
    y=1.54-j*.057
    m.lathe([(.262*d,y,0,.174,.187),(.252*d,y+.024,0,.166,.186),(.246*d,y+.09,0,.122,.15)],deep if j%2 else ink,10,False)
    m.lathe([(.262*d,y,0,.177,.19),(.262*d,y+.013,0,.178,.19)],trim,10,False)
   for j in range(3):
    m.tube([(.34*d,1.5,-.09+j*.09),((.51-.037*j)*d,1.77-j*.067,-.19+j*.075)],[.066,.002],trim if j==1 else deep,6)
  if style in (0,2,3,4):
   for j in range(5):
    a=j*.65-.9
    v=V((d*.319,1.48,.069))
    u=V((d*.135,.08+.06*cos(a),-.16+.115*j/4))
    m.tube([v+V((0,.017*j,0)),v+u*.6+V((0,j*.022,0)),v+u+V((d*.029*j,.029*j,0))],[.044,.032,.001],trim if j%2 else accent,6)
  m.b="Elbow"+s
  if style in (0,3,4):
   for y,sz,c in [(.91,.126,teal),(.918,.134,trim),(.952,.133,deep),(.98,.127,trim)]:
    m.lathe([(.32*d,y,.043,sz,sz*1.15),(.32*d,y+.027,.043,sz-.006,sz*1.12)],c,14)
   m.lathe([(.32*d,.986,.05,.119,.134),(.299*d,1.167,.03,.101,.117)],teal,14)
  m.b="Train"+s
  for j in range(4):
   t=.25+j*.14
   x=d*(.093+t*.115)
   m.tube([(x,.995-.69*t,.241),(x+d*.04,.93-.69*t,.264),(x,.88-.69*t,.27)],[.002,.014,.001],trim,5)
  m.b="Head"
  if style==0:
   for j in range(3):
    m.tube([(d*.076,2.01,-.067),(d*(.14+.043*j),2.16-.05*j,-.118)],[.03,.002],accent if j==1 else trim)
  if style==1:
   for j in range(4):
    m.tube([(d*.125,1.922,-.074),(d*.187,2.02,-.11),(d*(.156+j*.056),2.264-j*.064,-.145)],[.032,.034,.001],trim if j%2 else accent)
  if style==2:
   if d==1:
    m.lathe([(0,1.981,0,.474,.465),(0,2.018,0,.471,.46),(0,2.168,-.045,.145,.131),(0,2.216,-.064,.031,.035)],deep,32,False)
    m.lathe([(0,1.986,0,.48,.47),(0,2.003,0,.48,.47)],gold,32)
    for i in range(24):
     a=i*tau/24
     m.tube([(.47*cos(a),2.012,.47*sin(a)),(.14*cos(a),2.169,-.045+.13*sin(a))],.005,accent,4)
   m.tube([(d*.362,1.99,.25),(d*.39,1.73,.22)],.005,trim)
   m.ball((d*.39,1.72,.22),.027,accent)
  if style in (3,4):
   for j in range(6):
    a=j*tau/6
    m.ball((d*(.151+.046*cos(a)),1.94+.047*sin(a),.069),(.032,.031,.022),accent,7,4)
   m.ball((d*.151,1.94,.09),.026,trim)
   for j in range(3):
    x=d*(.176+j*.021)
    m.tube([(d*.155,1.958,.063),(x,1.804,.056),(x,1.69+.04*j,.051)],.004,trim,4)
    m.ball((x,1.679+.04*j,.051),(.009,.017,.009),accent,6,3)
  if style==5:
   m.tube([(d*.06,2.,-.05),(d*.19,2.07,-.089),(d*.27,2.22,-.194)],[.059,.042,.001],gold,7)
   m.tube([(d*.154,1.735,.079),(d*.077,1.687,.169),(0,1.695,.201)],[.032,.056,.053],deep,8)
   m.tube([(d*.135,1.742,.109),(0,1.724,.238)],.006,gold)
 m.finish()

for version in range(2):
 m=Mesh('Face'+str(version),'Head')
 # Chin, cheeks, brow. Draw eye whites, pupils and lashes on the face.
 m.lathe([(0,1.631,.063,.032,.055),(0,1.652,.055,.084-.019*version,.087),(0,1.70,.027,.129-.015*version,.126),(0,1.761,.015,.154-.007*version,.15),(0,1.85,0,.163,.164),(0,1.934,-.01,.146,.134),(0,1.989,-.018,.082,.099)],skin,24)
 m.tube([(0,1.787,.161),(0,1.727,.177),(0,1.715,.16)],[.005,.014,.011],skin,6)
 m.tube([(-.035,1.688,.150),(0,1.685,.154),(.035,1.688,.15)],[.001,.004,.001],'a4544c' if version==0 else 'b53643',6)
 for d,s in sides:
  m.ball((.148*d,1.747,0),(.026,.049,.034),skin,10,6)
  m.ball((.158*d,1.705,.021),.014,gold,8,4)
  m.tube([(.158*d,1.70,.021),(.165*d,1.611,.026)],.004,gold,5)
  m.ball((.165*d,1.607,.026),(.013,.032,.013),jade,6,4,False)
  def face(x,h,l=0):return (x*d,h,.169-.003*abs(h-1.77)*30-x*x*3.58+l)
  eyel=[(.025,1.762),(.049,1.779),(.088,1.783+version*.006),(.112,1.78+version*.008),(.091,1.749-version*.006),(.052,1.749-version*.004)]
  for j in range(6):m.poly([face(*eyel[j]),face(*eyel[j-1]),face(.069,1.766)],'fff8e7')
  for r,c,z in [(.020,coal,.005),(.015,jade if version==0 else 'c45b39',.008),(.009,coal,.011)]:
   m.ball(face(.067,1.765,z),(r,r*1.03,.005),c,10,5)
  m.ball(face(.06,1.773,.017),.0055,'ffffff',6,4)
  m.tube([face(x,y,.007) for x,y in eyel[:4]+[(.127,1.791+version*.008)]],[.001,.005,.007,.006,.0004],hair,6)
  m.tube([face(.026,1.794+version*.017,.005),face(.075,1.814+version*.012,.006),face(.116,1.813,.005)],[.004,.008,.001],hair,5)
  m.tube([face(.032,1.754,.005),face(.069,1.744,.008),face(.113,1.766,.006)],[.0001,.002,.003],hair,5)
  for j in range(3):
   m.ball(face(.083+.009*j,1.728-.004*j,.006),(.006,.002,.003),'efab8d',5,3)
 if version:gem(m,(0,1.821,.17),.01,red)
 m.finish()
m=Mesh("Fringe","Head")
m.ball((0,1.882,-.039),(.18,.166,.188),hair,20,10)
for i in range(9):
 x=(i-4)*.041
 m.tube([(x*.2,2.015,-.077),(x*.71,2.00,.068),(x*.91,1.937,.118-.032*abs(i-4)/4),(x,1.844+.02*sin(i*2),.157-2.85*x*x)],[(.039,.035),(.051,.045),(.043,.045),(.003,.003)],hair if i%3 else lock,8)
for d,s in sides:
 for i in range(3):
  m.tube([(.02*d,2.013,.014),(.109*d,1.959,.103),((.127+.022*i)*d,1.818,.113-i*.046),((.145+.028*i)*d,1.687,.089-i*.043),((.111+.043*i)*d,1.522-.042*i,.137-i*.086)],[.043,.062,.031,.019,.001],hair if i!=1 else lock,8)
m.tube([(-.132,1.956,.075),(-.034,1.936,.151),(.033,1.881,.174),(.075,1.799,.16)],[(.057,.038),(.054,.037),(.029,.026),.001],hair,9)
m.tube([(-.045,1.969,.135),(-.104,1.88,.155),(-.105,1.768,.125)],[.04,.03,.001],lock)
m.finish()
for style in range(3):
 m=Mesh('Hair'+str(style),'Head')
 if style!=2:
  m.ball((0,2.042,-.094),(.096,.103,.099),hair,14)
  for h in [2.003,2.042]:
   m.lathe([(0,h,-.085,.101,.098),(0,h+.02,-.085,.108,.098)],gold,14)
  m.tube([(-.23,2.031,-.079),(.204,2.086,-.079)],.011,gold)
  gem(m,(0,2.062,.026),.031,mint)
 else:
  for d,s in sides:
   m.ball((d*.153,1.96,-.106),(.085,.091,.089),hair)
   m.tube([(.145*d,1.896,-.08),(.278*d,2.035,-.126)],[.013,.006],gold)
   for j in range(5):m.ball((d*.181+.039*sin(tau*j/5),1.94+.036*cos(tau*j/5),-.01),.023,red,7,4)
 m.b='Tail'
 for i in range(-3,4):
  x=i*.038
  if style==0: ps=[(x*.15,2.06,-.12),(x*.39,2.075,-.24),(x*.63,1.94,-.33),(x*.72+.043,1.65,-.339),(x+.08,1.365,-.426),(x+.17,1.087+.066*sin(i*2),-.466)]
  else:ps=[(x,1.935,-.118),(x*1.16,1.787,-.142),(x*1.32,1.54,-.217),(x*1.47,1.28,-.24),(x*1.71,.92+.125*sin(i*3),-.337)]
  if style==1: ps=ps[:3]+[(x*1.6,1.395+.07*cos(i),-.248)]
  m.tube(ps,[.055]*(len(ps)-2)+[.042,.001],hair if i%3 else lock,7)
 m.finish()
# Weapon axis from the palm to the tip; palm rotations are keyed independently.
for k in range(6):
 m=Mesh("Gear"+str(k),"PalmR")
 for d,s in sides if k in (2,5) else [sides[0]]:
  m.b='Palm'+s
  grip=V((d*.32,.867,.085))
  u=V((d*(.20 if k in (1,4) else .66),1,.48 if k in (1,4) else .38)).normalized()
  v=V((u.y,-u.x,0)).normalized()
  def w(a,b=0,z=0):return grip+a*u+b*v+V((0,0,z))
  if k==2:
   m.ball(grip,(.088,.106,.099),deep)
   for j in range(3):m.ball(grip+V((.025*d,-.043,.079-j*.05)),.036,gold,7,4)
   gem(m,grip+V((0,0,.105)),.028,mint)
   continue
  length=[.165,1.13,0,.155,1.1,.117][k]
  low=-.76 if k in (1,4) else -.165
  m.tube([w(low),w(length)],.023,ink if k!=1 else red,9)
  for a in [low,low+.05,length-.057,length]:
   m.tube([w(a-.009),w(a+.01)],.029,gold,8)
  m.ball(w(low),.034,gold)
  if k==4:
   for side in [-1,1]:
    m.tube([w(1.03),w(1.24,.133*side),w(1.368,.094*side),w(1.46,.021*side)],[.041,.021,.014,.001],gold)
   m.ball(w(1.27),.079,mint,10,6,False)
  else:
   b=length
   l=[1.12,.386,0,.95,0,.48][k]
   width=[.049,.08,0,.082,0,.041][k]
   m.tube([w(b+.055,-.157),w(b,-.08),w(b+.012),w(b,.08),w(b+.055,.157)],[.002,.025,.038,.025,.002],gold)
   m.ball(w(b),.044,jade,8,4)
   def off(t):return d*t*t*.21 if k==3 else 0
   for side in [-1,1]:
    line=[0,.35,.8,1]
    edge=[w(b+l*t,off(t)+side*width*f) for t,f in zip(line,[.76,1,.76 if k!=3 else 1.38,0])]
    for face in [-1,1]:
     spine=[w(b+l*t,off(t),.016*face) for t in line]
     m.band(edge,spine,silk if side==1 else '79c4d8')
    m.tube(edge,.004,lit,4)
   m.tube([w(b+l*t,off(t),.018) for t in [.09,.38,.8]],[.006,.005,.001],teal)
 m.finish()
m=Mesh("Dragon","Head")
for d,s in sides:
 m.tube([(.111*d,1.85,.03),(.26*d,2.033,-.045),(.242*d,2.201,-.063),(.29*d,2.304,.016)],[.093,.054,.032,.002],gold,8,False)
 m.tube([(.024*d,1.791,.163),(.126*d,1.802,.111),(.246*d,1.837,.112)],[.012,.018,.001],red)
m.ball((0,1.671,.131),(.121,.107,.086),ink,9,5,False)
gem(m,(0,1.68,.223),.039,red)
m.finish()
# Joint space is converted from the author's Y-up coordinates.
conv=Matrix(((1,0,0),(0,0,-1),(0,1,0)))
def key(n,x=0,y=0,z=0,offset=(0,0,0)):
 b=arm.pose.bones[n]
 rot=Euler(tuple(map(rad,(x,y,z))),'YXZ').to_matrix()
 if lotus and (n.startswith("Thigh") or n.startswith("Knee") or n.startswith("Foot")):
  side=1 if n[-1]=='L' else -1
  a=Matrix.Rotation(rad(56*side),3,'Y')@Matrix.Rotation(rad(-78),3,'X')
  lower=Matrix.Rotation(rad(-63*side),3,'Y')@Matrix.Rotation(rad(-88),3,'X')
  rot=a if n.startswith('Thigh') else (a.inverted()@lower if n.startswith("Knee") else Matrix.Rotation(rad(64),3,'X'))
 rest=b.bone.matrix_local.to_3x3()
 c=rest.inverted()@conv
 b.rotation_quaternion=(c@rot@c.inverted()).to_quaternion()
 b.location=c@V(offset)
 b.keyframe_insert("rotation_quaternion",frame=frame)
 if n=='Root':b.keyframe_insert("location",frame=frame)
arm.animation_data_create()
for clip,frames,samples in [("Crescent",15,15),("Pierce",13,13),("Comet",22,22),("Focus",70,14),("Survey",108,18),('Breathe',120,12),('Run',20,10),('Walk',32,16),('Lotus',120,12),('Guard',48,8),('Evade',9,9),('Flinch',10,10),('Victory',60,15),('Fall',24,12)]+[('Strike'+str(k),12,12) for k in range(6)]:
 action=bpy.data.actions.new(clip);action.use_fake_user=True;arm.animation_data.action=action
 for i in range(samples+1):
  frame=1+round(i*frames/samples)
  t=i/samples;f=t*tau;beat=sin(f);breath=cos(f)
  run=1 if clip=='Run' else (.50 if clip=='Walk' else 0)
  lotus=clip=='Lotus';guard=clip=='Guard'
  dash=sin(t*pi) if clip=='Evade' else 0
  hurt=sin(t*pi)*(1-t)*1.55 if clip=='Flinch' else 0
  win=sin(pi*t)**2 if clip=='Victory' else 0
  fall=1-cos(t*pi/2) if clip=='Fall' else 0
  k=int(clip[-1]) if clip.startswith('Strike') else -1
  variant={"Crescent":0,"Pierce":1,"Comet":3}.get(clip,-1)
  if variant>=0:k=variant
  blow=sin(pi*t)**1.32 if k>=0 else 0
  turn=sin((t-.22)*pi*1.78)*blow
  root_y=-.733+.014*breath if lotus else -.036*abs(beat)*run-.057*blow-.17*dash-.871*fall-.049*guard
  if variant>=0:
   blow=sin(pi*t)**2
   turn=(-1.15 if variant==0 else .24 if variant==1 else 1.3)*sin(tau*(t-.1))*blow
   root_y+=.155*blow if variant==3 else -.085*blow
  key('Root',-77*fall,run*beat*8+turn*16,0,(0,root_y,.137*blow))
  key('Chest',1+run*13+dash*37+blow*14-19*hurt-4*win+2*breath,(-24*beat*run+turn*[52,22,40,57,-56,52][k]),-13*dash-7*hurt,(0,0,0))
  key('Head',(-7*run-6*blow+8*lotus-8*hurt-2*breath),(23 if clip=="Survey" else 4)*sin(f)-turn*23,2*beat)
  key('Tail',17*sin(f-.68)*run+7*breath+run*23+21*blow,8*beat,10*beat)
  for d,s in sides:
   step=d*beat*run; knee=max(0,d*cos(f))*run
   key('Thigh'+s,(-74 if lotus else -43*step-20*knee-13*blow*d-20*guard*d-33*d*dash),d*(63 if lotus else 3),d*(5+2*run+blow*14))
   key('Knee'+s,131 if lotus else 63*knee+14*blow+18*guard+28*dash,0,0)
   key('Foot'+s,-15 if lotus else -17*knee,d*6,0)
   key('Train'+s,21*run+10*knee+4*beat+blow*23+(-5 if lotus else 0),d*(4+4*beat+18*blow),d*(5+run*6+blow*12))
   key('Tie'+s,11+22*run+beat*10+28*blow,5*beat,d*(5+12*breath))
   arm_x=34*step-4+2*beat+29*dash-15*hurt
   arm_z=d*(10+2*breath+9*run+17*dash+22*hurt)
   fore=-11-52*run-3*breath
   palm=0;twist=0
   if guard:arm_x=-27;arm_z=d*12;fore=-105;twist=-d*29
   if lotus:arm_x=-15;arm_z=d*10;fore=-64;twist=-d*65
   if d==-1:
    arm_x-=blow*[80,75,83,119,88,65][k]+win*134
    fore-=blow*[16,5,0,15,31,23][k]
    arm_z-=blow*[33,8,5,15,51,36][k]
    twist+=turn*[21,6,17,34,51,18][k]
    palm+=blow*[163,172,20,194,158,140][k]
   else:
    fore-=blow*[40,41,88,53,55,32][k]
    arm_z+=blow*37
    arm_x+=blow*[28,-32,-28,28,-31,-47][k]
    palm+=129*blow
   if clip=='Focus':
    arm_x=-24;arm_z=d*(18+3*breath);fore=-94;twist=-d*37
   if variant==0:arm_z+=d*36*blow;twist-=45*blow
   if variant==1:fore+=blow*19;arm_z-=d*20*blow
   if variant==3:arm_x-=34*blow;fore-=blow*24
   key('Arm'+s,arm_x,twist,arm_z)
   key('Elbow'+s,fore,0,0)
   key('Palm'+s,palm,0,0)
arm.animation_data.action=bpy.data.actions['Breathe']
scene.frame_start=1;scene.frame_end=121;scene.frame_set(1)
for o in scene.objects:
 if o.name.startswith(('Gear','Hair','Face','Dragon','Robe')) and o.name not in ['Gear0','Hair0','Face0','Robe0']:o.hide_set(True)
if '--hero-only' not in __import__('sys').argv:bpy.ops.wm.save_as_mainfile(filepath=os.path.join(base,'Cultivador.blend'),compress=True)
if '--blend-only' in __import__('sys').argv:raise SystemExit(0)
for o in scene.objects:o.hide_set(False)
def export(n,anim):
 bpy.ops.export_scene.gltf(filepath=os.path.join(out,n+'.glb'),export_format='GLB',export_animations=anim,export_animation_mode='ACTIONS',export_force_sampling=True,export_vertex_color='ACTIVE',export_normals=True,export_optimize_animation_size=True,export_yup=True)
export('cultivador',True)
if '--hero-only' in __import__('sys').argv:raise SystemExit(0)
# Set pieces for the Vale of Lanterns.
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
mat=bpy.data.materials.new('Lacquer')
mat.use_nodes=True;mat.use_backface_culling=False
vcol=mat.node_tree.nodes.new('ShaderNodeVertexColor');vcol.layer_name='Dye'
mat.node_tree.links.new(vcol.outputs[0],mat.node_tree.nodes['Principled BSDF'].inputs[0])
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
def building(n,floors):
 m=Mesh(n);y=0
 for j in range(floors):
  s=.88**j;h=1.45*s
  box(m,(0,y,0),1.99*s,h,1.99*s,wood2)
  for side in [-1,1]:
   for x in [-.7,-.34,0,.34,.7]:
    for p in [(x*s,y+.26*s,side*s),(side*s,y+.26*s,x*s)]:box(m,p,.299*s,.88*s,.299*s,light if j%2 else 'ffaf5b')
   for k in [-1,1]:
    m.tube([(side*1.24*s,y,1.24*k*s),(side*1.24*s,y+h,1.24*k*s)],.084*s,wood,8)
    for q in [0,.26,1.24]:
     box(m,(side*1.31*s,y+q*s,0),.065*s,.074*s,2.68*s,wood)
     box(m,(0,y+q*s,side*1.31*s),2.68*s,.074*s,.065*s,wood)
   for q in [.32,.86,1.05]:
    box(m,(0,y+q*s,side*1.154*s),2.03*s,.047*s,.03*s,wood)
    box(m,(side*1.154*s,y+q*s,0),.03*s,.047*s,2.03*s,wood)
  box(m,(0,y-.058*s,0),2.78*s,.103*s,2.78*s,wood)
  box(m,(0,y+h-.16*s,0),3.05*s,.15*s,3.05*s,wood)
  eave(m,y+h,1.89*s,1.01*s)
  y+=2.02*s
 m.tube([(0,y-.63*s,0),(0,y+.73*s,0),(0,y+1.81*s,0)],[.35*s,.1*s,.008],gold)
 for j in range(4):m.ball((0,y+s*(.62+.24*j),0),(.25*s,.073*s,.25*s),bronze,8,4,False)
 m.finish(False)
building("Pagoda",5)
building("Pavilion",1)
m=Mesh('Arch')
for d in [-1,1]:
 for v in [-1,1]:
  x=1.46*d;z=v*.32
  m.tube([(x,0,z),(x,3.85,z)],.128,wood)
  for a,b,c in [(0,.37,roof),(.37,.45,copper),(3.25,3.34,gold),(3.79,3.92,bronze)]:
   m.tube([(x,a,z),(x,b,z)],.18,c)
 box(m,(0,3.21,0),4.72,.19,1.05,wood)
 box(m,(0,3.72,0),4.28,.25,1.08,wood)
 lantern(m,1.814*d,2.78,0,.178)
eave(m,4.05,2.3,1.08)
box(m,(0,3.12,.598),1.36,.75,.075,gold)
box(m,(0,3.164,.64),1.26,.664,.061,roof)
gem(m,(0,3.5,.682),.19,mint)
m.finish(False)
m=Mesh("Lotus")
for ring in range(3):
 for j in range(9):
  t=tau*(j+ring*.5)/9
  d=V((sin(t),0,cos(t)));s=V((cos(t),0,-sin(t)))
  def flower(f):
   return d*(.06+f*(.72-.2*ring))+V((0,f**2*(.32+.22*ring),0))
  for side in [1,-1]:
   m.band([flower(f) for f in [0,.37,.7,1]],[flower(f)+s*side*width+V((0,.066*width,0)) for f,width in [(0,0),(.37,.16),(.7,.18),(1,0)]],['e3678c','ffafaf','ffe5ce'][ring])
m.ball((0,.33,0),(.187,.137,.187),light)
m.finish(False)
m=Mesh("Festival")
for i in range(6):
 a=i*pi/3
 def arc(t):return (6*sin(a)+4*t*cos(a),4.17+1.36*t*t,6*cos(a)-4*t*sin(a))
 m.tube([arc(j/8) for j in range(-8,9)],.017,wood2,4)
 for j in range(-3,4):
  x,y,z=arc(j/4)
  lantern(m,x,y-.16,z,.155)
m.finish(False)
for j,o in enumerate(scene.objects):o.location.x=j*6
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(base,'Vale.blend'),compress=True)
for o in scene.objects:o.location.x=0
export('vale',False)
