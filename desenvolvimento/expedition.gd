extends RefCounted
const A=preload("res://continent.gd")
const C=A.C
const HALF=Vector2(54,42)
const ROOM=Vector2(11,13)
const SCALE=Vector2(.78,.82)
const EXTRA=[Vector2(-40,23),Vector2(38,-24),Vector2(39,24),Vector2(-39,-23),Vector2(25,-33),Vector2(-25,32),Vector2(0,9),Vector2(-12,-35),Vector2(48,-9),Vector2(-48,10),Vector2(16,34),Vector2(-34,-8),Vector2(-37,8)]
const SECTS=["","Lótus Eterno","Espada Celestial","Ferreiros Celestiais","Vale das Sombras","Abismo Escarlate","Trovão Divino","Dragão de Jade","","Palácio Glacial"]
const LORDS=["","Matriarca da Lua","Roc de Safira","Leão do Trono","Guardião de Basalto","Serpente de Cinzas","Tigre Escarlate","Escorpião Solar","Leviatã","Fênix Branca","Dragão do Vazio"]
const CITIES=["Porto das Lanternas","","","Capital de Cinábrio","","","","","Baía das Pérolas",""]
const SECRET=["Jardim esquecido","Poço de âmbar","Túmulo sem nome","Espelho lunar","Arquivo perdido"]
const DENS=["","Raízes Profundas","Coração da Serra","Cripta Imperial","Câmara dos Ecos","Fenda Escura","Forja Rubra","Sepulcro Solar","Santuário Submerso","Palácio da Aurora"]
const ALT=["","Ninho de Seda","Passo dos Ventos","Torre do Sino","Lago sem Reflexo","Cárcere de Jade","Salão do Desafio"]
static var walls={}
static func kind(z,i):
	if i==0 or (i==7 and z in [0,4]):return "Vila"
	if i==1:return "Mosteiro"
	if i==2:return "Ruínas"
	if i in [3,4]:return "Caverna"
	if (i==5 and z>0) or (i==6 and z in [1,2,3,4,5,6]):return "Masmorra"
	if (i==9 and z>0) or (i==6 and z==9):return "Chefe"
	if i==8 and CITIES[z]!="":return "Cidade"
	if (i==7 and z in [1,2,3,5,6,7,9]) or (i==8 and z==4):return "Seita"
	if i==10:return "Formação"
	if i==16:return "Cume"
	if i>=11:return "Segredo"
	return "Veio de Qi"
static func title(z,i):
	match kind(z,i):
		"Seita":return SECTS[z]
		"Cidade":return CITIES[z]
		"Chefe":return LORDS[10 if i==6 else z]
		"Segredo":return SECRET[i-11]
		"Masmorra":return DENS[z] if i==5 else ALT[z]
		"Caverna":return ("Gruta " if i==3 else "Mina ")+A.NAMES[z]
		"Vila":return ("Aldeia " if i==7 else "Vila ")+A.NAMES[z]
		"Veio de Qi":return "Nascente "+str(i)+" "+A.NAMES[z]
	return kind(z,i)+" "+A.NAMES[z]
static func point(z,i):
	if i<4:return C+A.SITES[i]
	var v=EXTRA[i-4]
	if i in [11,12,13,14,15]:v+=Vector2.from_angle(z*2.4+i)*2.5
	return C+v
static func battle(z,i):
	return i==-1 or kind(z,i) in ["Masmorra","Chefe"]
static func near(z,p):
	for i in 17:
		if point(z,i).distance_squared_to(p)<=4.:return i
	return -1
static func step_gate(z,p):
	return A.gate(z,C+(p-C).clamp(-HALF,HALF)) if absf(p.x-C.x)>=HALF.x or absf(p.y-C.y)>=HALF.y else -1
static func init(p):
	if not p.has("journeys"):
		p.journeys={"known":[],"cleared":[],"won":[]}
		for z in 10:
			p.journeys.known.append((p.atlas.flags>>(4*z))&15)
			p.journeys.cleared.append(0)
			p.journeys.won.append(0)
static func known(p,z,i):
	return (int(p.journeys.known[z])&(1<<i))!=0
static func done(p,z,i):
	return (int(p.journeys.cleared[z])&(1<<i))!=0
static func pay(p,n):
	p.coin+=n
	p.life.coin=p.coin
static func goal(z,i,k):
	var flip=-1 if (z+i)%2 else 1
	return C+[Vector2(-6*flip,4),Vector2(6*flip,-4),Vector2(0,-10)][k]
static func gate_pos(z,i):
	return C+Vector2(0,10)
static func obstacles(z,room):
	var key=z*100+room
	if walls.has(key):return walls[key]
	var out=[]
	if room>=0:
		var d=-1 if (z+room)%2 else 1
		if kind(z,room) in ["Caverna","Masmorra","Ruínas"]:
			out=[Rect2(-3,6,14,1),Rect2(-11,-2,8,1),Rect2(3,-2,8,1),Rect2(-11,-8,14,1)]
			if kind(z,room)=="Masmorra":
				out=[Rect2(-4,6,15,1),Rect2(-11,0,4,1),Rect2(-4,-2,8,1),Rect2(7,0,4,1),Rect2(-11,-8,13,1)]
				if room==6:out.append(Rect2(-2,-6,1,4))
			elif kind(z,room)=="Ruínas":
				out=[]
				for x in [-7,0,7]:
					for y in [-7,0,7]:out.append(Rect2(x-1,y-1,2,2))
			if d==-1:
				for j in out.size():
					var b=out[j]
					out[j]=Rect2(-b.end.x,b.position.y,b.size.x,b.size.y)
		elif kind(z,room)=="Chefe":
			for x in [-9,9]:
				for y in [-7,7]:out.append(Rect2(x-1,y-1,2,2))
		else:
			for x in [-9,9]:
				for y in [-8,0,8]:out.append(Rect2(x-1.65,y-2,3.3,4))
	else:
		for d in [-1,1]:
			for j in 3:out.append(Rect2(A.SITES[0]+Vector2(4*d,4.2*(j-1))/SCALE-Vector2(1.65,1.65),Vector2(3.3,3.3)))
			out.append(Rect2(A.SITES[1]+Vector2(3.7*d,-3)/SCALE-Vector2(1.7,1.7),Vector2(3.4,3.4)))
			if z==1:
				out.append(Rect2(Vector2(3.7*d,-3.2)/SCALE-Vector2(.56,.56),Vector2(1.12,1.12)))
			if z in [0,3]:
				for j in (6 if z==0 else 5):
					var pos=Vector2(6.8*d,-12+j*4.8) if z==0 else Vector2(d*5.9,-9.+4.6*j)
					out.append(Rect2(pos/SCALE-Vector2(1.68,1.68),Vector2(3.36,3.36)))
		if z in [2,5,7,9]:
			for a in rifts():out.append(a)
		if z==3:
			for x in [-35.5,1.3]:out.append(Rect2(x,-20.7,34.2,2.4))
		for i in [4,5,6,7,8,9]:
			out.append(Rect2(point(z,i)-C+Vector2(-1.95,-4.4),Vector2(3.9,2.8)))
		for v in trees(z):out.append(Rect2(v-Vector2(.52,.52),Vector2(1.04,1.04)))
		for v in preload("res://solids.gd").PROPS[z]:
			var p=Vector2(v.x,v.y)
			if absf(absf(p.x)-23)<1.8 or absf(absf(p.y)-16)<1.4:continue
			out.append(Rect2(p-Vector2.ONE*v.z,Vector2.ONE*2*v.z))
		for d in [-1,1]:
			for j in 4:out.append(Rect2(A.SITES[2]+Vector2(2.7*d,2.2*j-3)/SCALE-Vector2.ONE*.56,Vector2.ONE*1.12))
			out.append(Rect2(A.SITES[3]+Vector2(4.3*d,-2.4)-Vector2(1.65,3.8),Vector2(3.3,7.6)))
	walls[key]=out
	return out
static func rifts():
	return [Rect2(-49,-29,12,3),Rect2(-34,-29,8,3)]
static func trees(z):
	var out=[]
	for j in 38:
		var v=Vector2((j*17+z*7)%93-46,(j*29+z*13)%69-34)
		if absf(v.x)<4 or absf(v.y)<4 or absf(absf(v.x)-23)<3 or absf(absf(v.y)-16)<3 or absf(v.x*.78-9.)<4:continue
		if near(z,C+v)<0 and v.length()>12:out.append(v)
	return out
static func blocked(z,i,p):
	for r in obstacles(z,i):
		if r.grow(.24).has_point(p-C):return true
	return false
static func slide(z,i,from,to,air=false):
	var half=ROOM if i>=0 else HALF
	var q=to.clamp(C-half,C+half)
	if air and i<0:return q
	var at=from
	var count=maxi(1,ceili(q.distance_to(from)/.38))
	var v=(q-from)/count
	for n in count:
		var x=at+Vector2(v.x,0)
		if not blocked(z,i,x):at=x
		var y=at+Vector2(0,v.y)
		if not blocked(z,i,y):at=y
	return at.clamp(C-half,C+half)
static func water(z,p):
	var v=(p-C)*SCALE
	if z==8 and (v*Vector2(.033,.043)).length()>1.:return true
	return z!=5 and absf(v.x-9.-1.32*sin(.24*v.y))<(2.66 if z==8 else .65 if z==7 else 1.38) and absf(v.y)>1.2 and absf(absf(v.y)-13.12)>1.2
static func climb(z,p):
	return clampf(1.-point(z,16).distance_to(p)/6.,0.,1.)
static func rate(z,i,p,hero,fly,run):
	if i>=0:return 4.8 if run else 3.6
	if fly:return 8.6 if hero.get("mount",false) else 7.5
	if water(z,p) and hero.level<27:return 2.45
	if climb(z,p)>0.:return 2.7
	return 6.9 if hero.get("mount",false) else 5.65 if run else 3.6
static func grid(z,i):
	var map=AStarGrid2D.new()
	var size=Vector2i(ROOM if i>=0 else HALF)
	map.region=Rect2i(-size,2*size+Vector2i.ONE)
	map.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	map.update()
	for box in obstacles(z,i):
		var rect=box.grow(.35)
		for x in range(floori(rect.position.x),ceili(rect.end.x)+1):
			for y in range(floori(rect.position.y),ceili(rect.end.y)+1):
				if map.is_in_bounds(x,y) and rect.has_point(Vector2(x,y)):map.set_point_solid(Vector2i(x,y))
	return map
static func path(map,p,q):
	var cells=[]
	for pos in [p,q]:
		var cell=Vector2i((pos-C).round())
		var best=INF
		var choice=cell
		for dx in range(-2,3):
			for dy in range(-2,3):
				var candidate=cell+Vector2i(dx,dy)
				var d=(Vector2(candidate)+C).distance_squared_to(pos)
				if d<best and map.is_in_boundsv(candidate) and not map.is_point_solid(candidate):
					choice=candidate
					best=d
		if best==INF:return PackedVector2Array()
		cells.append(choice)
	return map.get_point_path(cells[0],cells[1])
