extends RefCounted
const DAO=["Espada","Punho","Fogo","Água","Terra","Metal","Madeira","Vento","Trovão","Vida","Morte","Espaço","Tempo"]
const STEPS=["Percepção","Entendimento","Intenção","Domínio","Lei","Grande Dao"]
const PARTS=["Arma principal","Arma secundária","Vestimenta","Botas","Luvas","Colar","Anel esquerdo","Anel direito","Talismã","Artefato"]
const BOSSES=["Dragão das Nove Tempestades","Fênix do Fogo Eterno","Serpente do Abismo","Tigre Branco Celestial","Imperador dos Ossos","Guardião do Vazio"]
const SKY=["Céu aberto","Chuva","Neblina","Tempestade"]
var g
var s
var tab=0
var pick=0
var boss=-1
var pending=false
func bind(owner):
	g=owner
	var d=g.path.data
	if d.journey.is_empty():
		d.journey={"karma":0,"craft":0,"gear":[null,null,null,null,null,null,null,null,null,null],"xp":[0,0,0,0,0,0,0,0,0,0,0,0,0],"wins":[0,0,0,0,0,0],"focus":0,"evil":0,"help":0}
	s=d.journey
func weather():return (g.path.now()/300+g.path.data.map)%4
func learn(i,n=1):s.xp[i]=mini(150,s.xp[i]+n)
func level(i):return mini(5,s.xp[i]/30)
func way():
	if s.karma< -9:return "Demoníaco"
	if s.karma>=10:return "Ortodoxo"
	if level(1)>1:return "Corporal"
	if level(s.focus)>1:return "Espiritual"
	return "Independente"
func value(i):
	var a=s.gear[i]
	if a==null or a[0]>g.level+1:return 0
	return a[1]+a[2]+int(a[3] in g.dao.s.elements)*2
func prepare():
	boss=pick if pending else -1
	pending=false
	var a=g.sim.fighters[0]
	var b=g.sim.fighters[1]
	for i in 10:
		if i in [2,3,5,7]:a.maxhp+=value(i)*3
		else:g.sim.strength+=value(i)
	g.sim.strength+=level(s.focus)*2+int(way()=="Demoníaco")*6
	a.maxhp+=int(way()=="Ortodoxo")*24
	a.hp=a.maxhp
	if boss>=0:
		b.kind=boss
		b.maxhp=310+boss*155+s.wins[boss]*15
		b.hp=b.maxhp
		g.sim.wave=4+boss
func win():
	learn(1 if g.choice==2 else 0,2)
	learn(s.focus,3)
	if boss>=0:
		s.wins[boss]+=1
		g.path.data.ore+=boss+2
		g.jade.s.rare+=1
		learn([8,2,6,5,10,11][boss],5)
		s.karma+=2
func act(op):
	var d=g.path.data
	if op.begins_with("tab"):
		tab=int(op.right(1))
		pick=0
		g.change("journey")
		return
	match op:
		"prev","next":pick=posmod(pick+(1 if op=="next" else -1),[13,10,6][tab])
		"focus":s.focus=pick
		"help":
			if d.herb<2:return g.path.say("Requer duas ervas")
			d.herb-=2
			s.karma+=2
			learn(9,2)
		"forge":
			if d.ore<3 or d.coin<5:return g.path.say("Requer 3 minérios e 5 pedras")
			d.ore-=3
			d.coin-=5
			var q=mini(6,mini(g.level+1,randi_range(0,2+s.craft/6)))
			s.gear[pick]=[q,randi_range(1,3)+q,0,randi()%6]
			s.craft+=1
		"up":
			if s.gear[pick]==null or s.gear[pick][2]>=10:return
			if d.ore<2 or d.coin<3:return g.path.say("Requer 2 minérios e 3 pedras")
			d.ore-=2
			d.coin-=3
			s.gear[pick][2]+=1
		"fight":
			if d.retreat or g.level<pick:return g.path.say("Confira o reino ou encerre o retiro")
			pending=true
			g.start_solo(true)
	g.save_progress()
func draw(h):
	var x=h.w*.5-470
	var y=h.h*.5-310
	h.box(Rect2(x-30,y-12,1000,650),Color("0a222df9"),h.GOLD)
	for i in 3:h.button(Rect2(x+317*i,y+22,302,64),["Dao e karma","Forja","Masmorras"][i],"r/tab"+str(i),tab==i)
	h.txt(way()+"   •   Karma %d   •   "%s.karma+SKY[weather()]+"   •   %d minérios   /   %d pedras"%[g.path.data.ore,g.path.data.coin],x,y+140,22,h.JADE)
	h.button(Rect2(x,y+187,80,70),"‹","r/prev")
	h.button(Rect2(x+854,y+187,80,70),"›","r/next")
	h.txt([DAO,PARTS,BOSSES][tab][pick],x+470,y+234,32,h.GOLD,true)
	var note=""
	var actions=[]
	if tab==0:
		note=STEPS[level(pick)]+"   •   %d/150   •   Em estudo "%s.xp[pick]+DAO[s.focus]
		actions=[["Estudar nas batalhas","focus"],["Doar 2 ervas • +2 karma","help"]]
	elif tab==1:
		var a=s.gear[pick]
		note=("Vazio" if a==null else g.jade.CLASS[a[0]]+" • "+g.dao.ELEMENT[a[3]]+" • +%d • Poder %d"%[a[2],value(pick)])+"   /   Forjas %d"%s.craft
		actions=[["Substituir • 3 minérios / 5 pedras" if a else "Criar • 3 minérios / 5 pedras","forge"],["Refinar • 2 minérios / 3 pedras","up"]]
	else:
		note=g.path.REALMS[pick]+"   •   Vitórias %d   •   Erva rara e minério"%s.wins[pick]
		actions=[["Desafiar guardião","fight"]]
	h.txt(note,x+470,y+335,25,h.CREAM,true)
	for i in actions.size():h.button(Rect2(x+i*477,y+410,457,75),actions[i][0],"r/"+actions[i][1],i==0,22)
	h.button(Rect2(x,y+530,934,66),"Voltar","back")

var sigil
func insignia():
	if is_instance_valid(sigil):sigil.queue_free()
	if boss<0 or not g.sim.solo:return
	var geo=preload("res://shapes.gd").new()
	var color=["91dfff","ff853d","74e39a","ffefcc","c398ff","5660dd"][boss]
	for side in [-1,1]:
		for i in (boss+3):
			var angle=.23+1.6*(i+1)/(boss+3)
			var start=Vector3(.18*side,.1,.0)
			var tip=Vector3(side*sin(angle),cos(angle),-.16)*(.85+.16*cos(i*PI))
			geo.beam(start,tip,.076,.012,color,5)
			geo.rock(tip,Vector3.ONE*.055,"ffeda9",5)
	sigil=geo.build(g.rival)
	sigil.position=Vector3(0,1.27,-.28)
func animate(t):
	if is_instance_valid(sigil):
		sigil.rotation.z=.12*sin(2.5*t)
		sigil.scale=Vector3.ONE*(1.0+.07*sin(t*4.)+float(g.jade.phase)*.25)
