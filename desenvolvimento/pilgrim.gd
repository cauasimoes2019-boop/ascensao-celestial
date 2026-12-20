extends RefCounted
# Transação de uma única conta. Somente o servidor cria ou altera a ficha.
const Spirit=preload("res://spirit.gd")
const RETREAT_NAMES=["Comum","Meditação profunda","Isolamento perfeito","Formação espiritual","Retiro sagrado"]
const RETREAT_MULT=[1.,1.5,2.,2.5,4.]
const RETREAT_REQ=[0,9,18,36,54]
const RETREAT_COST=[0,5,15,40,100]
var path=preload("res://path.gd").new()
var dao=preload("res://cultivation.gd").new()
var jade=preload("res://jade.gd").new()
var journey=preload("res://jornada.gd").new()
var land={"idx":-1}
var level=0
var choice=0
var qi=0
var scene=""
var audio
func play(_sound):pass
func save_progress():pass
func apply_settings():pass
func dress():pass
func change(next):scene=next
func run(p,op="",i=0,now=int(Time.get_unix_time_from_system())):
	audio=self
	path.bind(self)
	path.celestial=p.has("spirit")
	if not p.has("life"):
		p.life=path.data
		p.life.soul=dao.birth()
		var soul=p.life.soul
		soul.kind=p.root
		soul.elements=p.elements.duplicate()
		soul.gift=dao.MIX.find(soul.elements) if p.root>=5 else -1
		soul.stats.fill(p.level/9)
		p.life.paths.fill(mini(5,ceili(p.level/18.)))
		p.talent=randi_range(0,9)
		p.since=p.rest if p.rest>0 else now
		p.carry=0.
		p.cycle=[0,0,0,0]
		p.cool=0
		p.heat=50
		p.slot=0
		p.ritual=0
	if not p.has("eggs"):
		p.eggs=[]
		p.mount=false
		p.breed=0
	path.data=p.life
	var d=p.life
	level=p.level/9
	choice=p.weapon
	d.stage=p.level%9
	d.sect=p.sect
	d.coin=p.coin
	d.ore=p.ore
	d.retreat=p.rest
	dao.bind(self)
	dao.reveal()
	jade.bind(self)
	journey.bind(self)
	journey.s.xp=p.dao
	journey.s.karma=p.karma
	qi=p.qi
	p.retreat_mode=clampi(int(p.get("retreat_mode",0)),0,4) if p.rest else 0
	var extra=preload("res://ascension.gd").stats(p)
	var rate=(1.+extra[2]*.01+p.get("retreat_bonus",0)*.02)*path.retreat_rate()*(RETREAT_MULT[p.retreat_mode] if p.rest else .25)*(1.1 if p.talent==7 else 1.)
	var gain=clampi(now-p.since,0,43200)*rate+p.carry
	p.carry=gain-floor(gain)
	p.since=now
	qi=maxi(qi,mini(path.cap(),qi+int(gain)))
	if p.rest and op!="rest":path.say("Encerre o retiro para agir")
	elif op=="rest":
		if p.rest:
			d.retired+=1
			p.rest=0
			p.retreat_mode=0
			p.retreat_bonus=0
		elif i<0 or i>=RETREAT_NAMES.size():path.say("Retiro inválido")
		elif p.level<RETREAT_REQ[i]:path.say("Reino insuficiente")
		elif d.coin<RETREAT_COST[i]:path.say("Pedras insuficientes")
		elif qi<path.cap():
			d.coin-=RETREAT_COST[i]
			p.rest=now
			p.retreat_mode=i
			path.say(RETREAT_NAMES[i]+" iniciado")
		else:path.say("Qi cheio • faça a travessia")
	elif p.has("spirit") and op in Spirit.ACTIONS:
		p.qi=qi
		path.say(Spirit.action(p,op,i,now))
		qi=p.qi
	elif op=="advance":
		p.qi=qi
		var missing=Spirit.missing(p) if p.has("spirit") else ""
		if missing!="":path.say(missing)
		elif path.peak():path.say("Imortalidade plena")
		elif qi<path.cap():path.say("Encha o dantian")
		elif d.stage==8 and not dao.ready():path.say("Treine os atributos e canais")
		elif dao.s.hurt>now:path.say("Recupere-se da tribulação")
		elif d.stage==8 and p.ritual<trial_count(p):
			if i!=p.get("mark",0):
				p.ritual=0
				if p.has("spirit"):
					p.spirit.strain=mini(100,p.spirit.strain+25)
					p.spirit.scars+=1
					p.spirit.shadow=randi_range(0,2)
					dao.s.hurt=now+5
					path.say("O selo cedeu • supere a sombra. Seu Qi foi preservado.")
				else:
					dao.s.hurt=now+45
					path.say("Tribulação falhou • descanse 45 s")
			else:
				p.ritual+=1
				var last=p.get("mark",0)
				match level:
					0:p.mark=randi_range(0,2)
					1:p.mark=(last+1)%3
					2:p.mark=(last+2)%3
					3:p.mark=(p.ritual+int(p.elements[0]))%3
					4:p.mark=(last+p.ritual)%3
					5:p.mark=(p.ritual*2+int(p.weapon))%3
					6:p.mark=(last+randi_range(1,2))%3
					7:p.mark=(p.ritual*p.ritual+p.talent)%3
					_:p.mark=(p.ritual+last+int(p.life.soul.body))%3
				if p.ritual>=trial_count(p):
					dao.finish()
					p.ritual=0
		else:dao.finish()
	elif op=="meditate" and now>=p.cool:
		p.cool=now+3
		var focus=Spirit.meditate(p,now) if p.has("spirit") else 0
		path.add_qi(ceili(4.5*path.speed()*(1.+extra[2]*.01))+focus)
		if p.has("spirit"):path.say("Meditação ×%d • +%d Qi"%[p.spirit.streak,qi-p.qi])
		dao.experience(2 if p.talent==5 else 1)
	elif op=="gather" and now>=p.cool:
		p.cool=now+8
		d.herb+=2+int(p.talent==6 and randf()<.33)
		d.ore+=1
		d.collected+=2
		dao.gather()
		jade.gather()
		if p.talent==1 and randf()<.15:jade.s.rare+=1
	elif op=="train" and i<4 and now>=p.cool:
		p.cool=now+2
		dao.practice=i
		dao.cycles=p.cycle[i]
		dao.train()
		if p.talent==9:d.exp=mini(45,d.exp+1)
		p.cycle[i]=dao.cycles
		d.forms+=1
	elif op in ["daily","brew","elixir","buy","sell","donate","book","quest","insight","path0","path1","path2","style"]:path.activity(op)
	elif op=="travel" and i<6:
		if level>=[0,0,1,3,4,5][i]:
			d.map=i
			d.visited=maxi(i,d.visited)
		else:path.say("Reino insuficiente")
	elif op=="art" and i<12:
		dao.selected=i
		dao.receive("art")
	elif op=="manual" and i<6:dao.receive("manual/"+str(i))
	elif op in ["blood","purify","legacy","rebuild"]:dao.receive(op)
	elif (op in ["forge","up"] and i<10) or (op=="focus" and i<13) or op=="help":
		journey.pick=i
		journey.act(op)
	elif (op in ["gift","mentor"] and i<6) or (op in ["catch","feed"] and i<12) or (op in ["jbrew","use"] and i<3) or (op=="equip" and i<60) or op in ["trade","mission","promote","pot","hot","cold","slot","black"]:
		if op=="catch":p.mount=false
		jade.pick=i
		jade.heat=p.heat
		if op=="jbrew" and p.talent==2:jade.heat=40+20*i
		jade.slot=p.slot
		var old_herbs=d.herb
		jade.act("brew" if op=="jbrew" else op)
		if op=="feed" and p.talent==4 and jade.s.pets.has(i) and d.herb<old_herbs:jade.s.pets[i][1]=mini(30,jade.s.pets[i][1]+1)
		p.heat=jade.heat
		p.slot=jade.slot
	elif op=="breed" and i<12:
		if not jade.s.pets.has(i) or jade.s.pets.size()<2 or jade.s.pets[i][1]<5 or d.herb<5 or p.breed>now or p.eggs.size()>=4:path.say("Duas feras, vínculo 5, cinco ervas e 10 min de intervalo")
		else:
			var parents=jade.s.pets.keys()
			parents.erase(i)
			var mate=parents.pick_random()
			var child=(i+mate+1)%12
			d.herb-=5
			p.breed=now+600
			p.eggs.append([child,now+300,mini(5,1+(jade.s.pets[i][0]+jade.s.pets[mate][0])/2),jade.s.pets[i][2] or jade.s.pets[mate][2]])
	elif op=="hatch":
		if p.eggs.is_empty() or p.eggs[0][1]>now:path.say("O ovo leva cinco minutos para chocar")
		else:
			var egg=p.eggs.pop_front()
			if not jade.s.pets.has(egg[0]):jade.s.pets[egg[0]]=[egg[2],0,egg[3]]
			else:jade.s.pets[egg[0]][0]=maxi(jade.s.pets[egg[0]][0],egg[2])
			jade.s.pet=egg[0]
			p.mount=false
			path.say("Nasceu • "+jade.PET[egg[0]])
	elif op=="mount":
		if jade.s.pet>=0 and jade.s.pets[jade.s.pet][1]>=10:p.mount=not p.mount
		else:path.say("Requer vínculo 10 com a fera ativa")
	elif op=="look" and i<6:d.look[i]=(d.look[i]+1)%[2,3,6,6,4,3][i]
	elif op not in ["","sync"] and now<p.cool:path.say("Aguarde %d s"%(p.cool-now))
	if p.has("spirit") and level*9+d.stage>p.level:
		Spirit.crossing(p,p.level)
		path.say("Ascensão • "+path.REALMS[level]+" • estágio "+str(d.stage+1))
	p.level=level*9+d.stage
	p.qi=qi
	p.cap=path.cap()
	p.coin=d.coin
	p.ore=d.ore
	p.karma=journey.s.karma
	p.need=dao.demand()
	p.life.retreat=p.rest
	audio=null
	for part in [dao,path,jade,journey]:part.g=null
	return path.toast

static func trial_count(p):
	return maxi(2,3+int(p.level)/27-int(p.life.soul.body==7))
var vault=0
var sim=preload("res://dojo.gd").new()
var beast=false
var opponent=""
func battle(p,kind,index):
	audio=self
	for part in [path,dao,jade,journey]:part.g=self
	opponent=kind
	beast=kind=="boss"
	var wave=p.get("wave",1)
	if kind=="vault":
		vault=index
		wave=1+index*3+p.asc.depth[index]
		index=(wave+1)%6
		beast=p.asc.depth[vault]==2
	sim.start(choice,index if kind!="guardian" else wave%6,true,wave,level,0)
	sim.beast=beast
	var extra=preload("res://ascension.gd").stats(p)
	sim.strength=extra[0]+path.force()+p.forge+int(p.talent==0 and choice==0)*3
	sim.art=dao.s.art
	sim.art_level=dao.lv(sim.art)
	sim.thunder=dao.has(1) or p.talent==8
	sim.affinity=sim.art in dao.s.elements
	sim.style=path.data.style
	sim.fighters[0].maxhp+=extra[1]+path.heal()+int(p.talent==3)*15
	if kind=="npc":jade.pending=index
	if kind=="boss":
		journey.pick=index
		journey.pending=true
	jade.prepare()
	journey.prepare()
	sim.fighters[0].hp=sim.fighters[0].maxhp
	sim.countdown=1.5
func finish_battle(p,won):
	if won:
		jade.reward()
		journey.win()
		p.wins+=1
		p.coin+=12 if beast else 3+p.get("wave",1)
		if beast:p.boss+=1
		elif opponent=="guardian":p.wave=p.get("wave",1)%9+1
		path.data.mastery[choice]+=2
		if p.sect:path.data.merit+=5
		p.ore=path.data.ore
		p.karma=journey.s.karma
		p.dao=journey.s.xp
		p.life=path.data
		p.life.coin=p.coin
	audio=null
	for part in [path,dao,jade,journey]:part.g=null
