extends RefCounted
const A=preload("res://continent.gd")
const X=preload("res://expedition.gd")
const ROLE=["Discípula","Mercador","Guarda","Mestra","Errante","Bandido","Caçadora"]
const NAME=["Lian","Bao","Ren","Yue","Jin","Mo","Shu"]
const DAILY=["Treino","Caravana","Patrulha","Recrutamento","Coleta","Emboscada","Caçada"]
const NIGHT=["Meditação","Pousada","Ronda","Vigília","Retiro","Saque","Perseguição"]
const HELP=["Treinar juntos","Comprar 3 ervas","Fazer a ronda","Virar aprendiz","Trocar saberes","Dar cobertura","Entregar o bando"]
const OTHER=["Provocar duelo","Furtar a bolsa","Distrair a guarda","Desafiar","Tomar a coleta","Denunciar","Ocultar pistas"]
const STORY=["Meu corte ainda se abre na volta. Treina comigo?","Trago ervas da serra. Dou desconto aos amigos.","Há rastros na estrada. Vigie a ponte comigo.","Procuro discípulos. A vila precisa confiar em você.","Ouço as raízes sob o solo. Dividimos a descoberta?","A guarda passou. Preciso de olhos no portão.","Mo deixou pegadas. Diga por onde foi o bando."]
const EVENTS=["Invasão demoníaca","Cerco à vila","Tesouro soterrado","Dimensão secreta","Leilão de minérios","Torneio das lâminas","Guerra das seitas","Tempestade espiritual","Mestre sem nome","Herança perdida","Besta ancestral"]
const TASK=["Derrube o invasor","Proteja a estrada","Escave as ruínas","Cruze o portal","Dispute 5 minérios","Vença duas caçadas","Defenda o estandarte","Absorva a descarga","Ouça o mestre","Recupere o legado","Abata a ancestral"]
const SIDE=["Recolher cinzas","Saquear provisões","Vender o mapa","Colher cristais","Vender 1 minério","Vender suprimentos","Tomar espólios","Coletar fulgurita","Vender rumores","Fundir a relíquia","Colher escamas"]
const CYCLE=240
const HUNT=[0,1,5,6,10]
const BASE=[0,2,9,11,7,10,8,5,6,4]
const BEAST=["Cervo","Raposa","Lince","Corvo","Grou","Leopardo","Carpa","Serpente","Fênix","Qilin","Dragão","Lobo"]
var routes={}
var crowds={}
static func init(p):
	if not p.has("living"):
		p.living={"rep":0,"mentor":-1,"friends":{},"book":{},"total":0,"catch":[]}
static func kind(z,epoch):
	var k=(epoch+3*z)%11
	return [2,3,4,7,8,9][epoch%6] if z==0 else k
static func camp(z,epoch):return 1 if kind(z,epoch)==1 else 1+(epoch+z)%4
static func home(sector):
	# Two camps overlap the edge of a stone foundation in the baked scenery.
	return A.camp(sector/10)+(Vector2.UP if sector in [26,39] else Vector2.ZERO)
static func spot(z,epoch):
	var k=kind(z,epoch)
	if k in HUNT:return home(z+10*camp(z,epoch))
	return X.point(z,[0,0,2,3,0,1,1,10,1,2,3][k])
static func level(record):return 1+mini(19,int(record[1])/2)
static func price(rep,bond):return clampi(4-int(rep>=3)-int(bond>=2)+int(rep<0),2,5)
static func record(s,z,i):return s.friends.get(str(z*10+i),[0,0,-1,-1])
static func entry(s,z,epoch):
	var row=s.book.get(str(z),[])
	return row if row.size() and row[0]==epoch else [epoch,-1,0]
func route(z,i):
	var key=z*10+i
	if routes.has(key):return routes[key]
	if not routes.has(z+100):routes[z+100]=X.grid(z,-1)
	var stops=[Vector2(-1,1),Vector2(-2,2),Vector2(3,1),Vector2(2,-3),Vector2(-4,-4),Vector2(-12,-8),Vector2(-10,-7)]
	var ends=[Vector2(-2,0),A.SITES[0],Vector2(2,-15),A.SITES[1],A.SITES[2],Vector2(-21,-15),Vector2(-20,-14)]
	var path=X.path(routes[z+100],A.C+stops[i],A.C+ends[i])
	routes[key]=path
	return path
func at(z,i,time):
	var path=route(z,i)
	var t=fposmod(time+90.,360.)
	var progress=clampf(minf(t,360.-t)/85.,0.,1.)
	if i in [0,1,4]:progress=1.-progress
	if i==2:progress=absf(fposmod(time/14.,2.)-1.)
	if i in [5,6]:progress=clampf(1.-progress+.11*sin(time*.22+i),0.,1.)
	var f=(path.size()-1)*progress
	return A.C+path[int(f)].lerp(path[mini(int(f)+1,path.size()-1)],f-int(f))
static func species(z,sector):
	if sector>=100:
		var i=(sector-100)/10
		return [0,1,3,0,9,7,8,5,6,4][z] if i==9 else 10 if i==6 and z==9 else (z+i)%12
	return [BASE[z],11,0,5,[8,9,10][z%3]][sector/10]
static func variant(sector,a):
	return 2 if a.elite or (sector>=40 and sector<50 and a.round%2==1) else 1 if sector>=40 and sector<50 else 0
func crowd(z,epoch):
	if not crowds.has(z) or crowds[z][0]!=epoch:crowds[z]=[epoch,0,0,0]
	return crowds[z]
func frame(c,f):
	var epoch=int(Time.get_unix_time_from_system())/CYCLE
	var sector=f.sector(c)
	var a=f.area(sector)
	return [crowd(c.zone,epoch),sector,variant(sector,a),a.get("phase",1),a.get("intent","Vigia")]
static func victory(p,z,sector,a,epoch):
	var s=p.living
	if sector<50:
		s.catch=[z,epoch,species(z,sector),variant(sector,a)]
	var row=entry(s,z,epoch)
	if row[1]!=0 or kind(z,epoch) not in HUNT or sector!=z+10*camp(z,epoch):return
	row[2]=mini(2,row[2]+1)
static func gain(p,n):
	p.ore+=n
	p.life.ore=p.ore
static func trust(s,n):s.rep=clampi(s.rep+n,-50,50)
func talk(p,z,i,choice,time,pos):
	var epoch=int(time)/CYCLE
	if i<0 or i>=ROLE.size() or choice not in [0,1] or pos.distance_to(at(z,i,time))>3.:return ""
	var s=p.living
	var r=record(s,z,i)
	if r[2]>=epoch:return ""
	var value=level(r)
	var positive=choice==0
	var honest=positive!=(i==5)
	if positive:
		match i:
			0:p.spirit.wisdom+=1+int(s.mentor==z)
			1:
				var cost=price(s.rep,r[0])
				if p.coin<cost:return ""
				X.pay(p,-cost)
				p.life.herb+=3
			2:X.pay(p,2+value)
			3:
				if s.rep<2:return ""
				s.mentor=z
				p.spirit.essence+=2
			4:p.spirit.essence+=value
			5:X.pay(p,6)
			6:
				var rival=record(s,z,5)
				if rival[3]!=0:return ""
				X.pay(p,4+level(rival))
				rival[0]-=2
				rival[3]=1
	else:
		if i==4:p.life.herb+=2
		elif i==3 or i==0:p.qi=mini(p.cap,p.qi+6)
		else:X.pay(p,3)
	trust(s,1 if honest else -2)
	r[0]=clampi(r[0]+(1 if positive else -2),-20,20)
	r[1]+=1
	r[2]=epoch
	r[3]=choice
	s.friends[str(z*10+i)]=r
	return NAME[i]+" • "+("aliado" if r[0]>0 else "rival" if r[0]<0 else "neutro")+" • fama %d"%s.rep
static func tame(p,z,epoch):
	var s=p.living
	var v=s.catch
	if v.size()!=4 or v[0]!=z or v[1]!=epoch or p.life.herb<1:return ""
	var j=p.life.jade
	var id=v[2]
	var pet=j.pets.get(id,[1,0,false])
	pet[0]=maxi(pet[0],1+2*v[3])
	pet[1]=mini(30,pet[1]+1)
	pet[2]=pet[2] or v[3]>0
	j.pets[id]=pet
	p.life.pet=maxi(1,p.life.pet)
	p.life.herb-=1
	s.catch=[]
	return BEAST[id]+" • vínculo formado no Bestiário"
static func resolve(p,z,site,epoch,pos,choice):
	var k=kind(z,epoch)
	var s=p.living
	var row=entry(s,z,epoch)
	if choice not in [0,1,2] or row[1]>0:return ""
	var inside=site==3 and k==3 and row[1]==0
	var goal=X.goal(z,3,2) if inside else spot(z,epoch)
	if (site>=0 and not inside) or pos.distance_to(goal)>3.:return ""
	if row[1]==0 and choice!=0:return ""
	if choice==0:
		if k==4:return ""
		if k in HUNT or k==3:
			if row[1]<0 or (k==3 and not inside):
				row[1]=0
				s.book[str(z)]=row
				return "Portal aberto" if k==3 else "Caçada iniciada • lute junto ao sinal"
			if k in HUNT and row[2]<(2 if k==5 else 1):return ""
		match k:
			2:gain(p,4)
			3:p.spirit.essence+=5
			7:
				if p.qi<5:return ""
				p.qi-=5
				p.spirit.essence+=3
			8:p.spirit.wisdom+=3
			9:p.spirit.wisdom+=2
			_:X.pay(p,8+z)
		trust(s,2)
		s.total+=1
	elif choice==1:p.spirit.wisdom+=1
	else:
		if k==4:
			if p.ore<1:return ""
			gain(p,-1)
			X.pay(p,5)
		elif k in [0,3,7,9,10]:gain(p,2)
		else:X.pay(p,4)
		if k in [1,6,8]:trust(s,-2)
	row[1]=choice+1
	s.book[str(z)]=row
	return ["Concluído • +2 fama","Observação • +1 sabedoria","Oportunidade aproveitada"][choice]
