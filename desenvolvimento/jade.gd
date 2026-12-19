extends RefCounted
const PAGES=["Ordem","Pessoas","Biblioteca","Alquimia","Bestiário","Comércio","Arquivo"]
const PET=["Cervo","Raposa","Lince","Corvo","Grou","Leopardo","Carpa","Serpente","Fênix","Qilin","Dragão","Lobo"]
const PEOPLE=["Mei • paciente","Yan • ousado","Bo • austero","Lin • curiosa","An • gentil","Shen • rival"]
const CLASS=["Mortal","Espiritual","Profunda","Terrestre","Celestial","Divina","Primordial"]
const COLORS=["adbbc5","6ddda0","65bcff","c490ff","ffd277","ff8072","ffffff"]
const VERBS=["Lâmina","Selo","Tormenta","Garra","Lança","Sopro","Passo","Salto","Pacto","Abismo"]
const DEFAULT={"rank":0,"trials":0,"rep":[0,0,0],"bond":[0,0,0,0,0,0],"born":0,"mentor":-1,"cup":0,"pets":{},"pet":-1,"skills":[0,1,2,3],"ult":55,"book":30,"step":45,"xp":{},"rare":0,"pot":0,"tox":0,"brew":0,"recipes":1,"stock":0,"goods":3,"jade":0,"event":0,"proof":0,"dose":0,"doses":[0,0,0],"bid":0,"end":0,"wins":0}
var g
var d
var s
var page=0
var pick=0
var slot=0
var heat=50
var trial=-1
var pending=-1
var cd=[0.,0.,0.,0.,0.]
var phase=false
var last=-1
var glow=0.
var confirm=false
var token=""
func bind(game):
	g=game
	d=g.path.data
	s=d.jade
	var fresh=s.is_empty()
	if not s.has("missions"):s.missions=0
	for k in DEFAULT:
		if not s.has(k):s[k]=DEFAULT.duplicate(true)[k]
	if fresh:
		s.born=now()
		if d.sect:s.rank=mini(5,int(d.merit/30.))
		s.missions=s.rank
		g.save_progress()
func now():return g.path.now()
func say(t):g.path.say(t)
func title(i):
	if i>=55:return ["Sangue lunar","Fenda vazia","Alma partida","Sol negro","Fim dos céus"][i-55]
	if i>=45:return ["Passo","Salto"][(i-45)/5]+" • "+["Neblina","Trovão","Nuvem","Eco","Estrela"][(i-45)%5]
	if i>=30:return ["Cânone","Sutra","Livro"][(i-30)/5]+" • "+["Rio","Sol","Lua","Jade","Vazio"][i%5]
	return VERBS[i/6]+" • "+g.dao.ELEMENT[i%6]
func grade(i):
	if i>=55:return mini(6,(i-55)*6/4)
	if i>=45:return (i-45)*6/9
	if i>=30:return (i-30)*6/14
	return i*6/29
func xp(i):return mini(10,int(s.xp.get(i,0)/3.))
func train(i):s.xp[i]=s.xp.get(i,0)+1
func power(i):return grade(i)*2+xp(i)+int(i%6 in g.dao.s.elements)*3
func reward():
	train(s.book)
	train(s.step)
	s.tox=maxi(0,s.tox-8)
	if d.sect:s.rep[d.sect-1]+=1
	if trial>=0:
		s.trials+=1
		s.bond[trial]+=2
		if trial==5:
			s.jade+=1
			s.cup=now()+600
		trial=-1
func prepare():
	trial=pending
	pending=-1
	phase=false
	cd.fill(0.)
	last=-1
	glow=0.
	var a=g.sim.fighters[0]
	var b=g.sim.fighters[1]
	if trial>=0:
		b.maxhp+=npc(trial)*15+trial*8
		b.hp=b.maxhp
		b.kind=trial
		g.sim.wave=mini(9,1+npc(trial)+trial/2)
	if s.pet>=0:
		var p=s.pets[s.pet]
		g.sim.strength+=p[0]+p[1]/3+int(p[2])*3
	if d.sect==1:g.sim.strength+=3+s.rank+int(g.choice==0)*3
	if d.sect==1:g.sim.blade=true
	if d.sect==3:a.maxhp+=20+s.rank*6
	a.maxhp+=s.dose
	s.dose=0
	a.hp=a.maxhp
	g.sim.mobility=power(s.step)*.012
func tick(dt):
	for i in 5:cd[i]=maxf(0.,cd[i]-dt)
	glow=maxf(0.,glow-dt)
	var b=g.sim.fighters[1]
	if g.beast and not phase and b.hp<=b.maxhp*.5 and b.hp>0:
		phase=true
		g.sim.wave+=3
		b.guard=100
		b.hp+=b.maxhp*.12
		say("Fase II • Fúria da fera")
func cast(i):
	var sim=g.sim
	var a=sim.fighters[0]
	var b=sim.fighters[1]
	if cd[i]>0 or sim.countdown>0 or sim.ended>=0 or a.stun>0 or a.cd>0:return
	var id=s.ult if i==4 else s.skills[i]
	if a.p.distance_to(b.p)>4.+id%3:
		say("Aproxime-se do alvo")
		return
	if i==4 and a.hp<=15:
		say("O pacto exige 15 de vida")
		return
	if i==4:
		a.hp-=15
		g.journey.s.karma-=2
	g.journey.learn([3,7,2,4,6,5][id%6])
	cd[i]=18. if i==4 else 5.+id/6
	a.attack=.24
	a.cd=.48
	a.special=true
	glow=.48
	var dmg=12+power(id)+g.level*2+id/6+int(i==4)*22
	if last>=0 and [last%6,id%6] in [[0,1],[2,3],[1,2],[0,4],[2,5]]:dmg+=12
	last=id
	train(id)
	match id%6:
		0:a.guard=minf(100,a.guard+18)
		1:a.dash=0
		2:dmg+=7
		3:b.stun=.6
		4:a.hp=minf(a.maxhp,a.hp+7)
		5:b.guard=maxf(0,b.guard-45)
	b.last=mini(int(b.hp),dmg)
	b.hp=maxf(0,b.hp-dmg)
	b.flash=.3
func npc(i):return mini(9,i/2+int((now()-s.born)/86400.))
func gather():
	s.rare+=int(randf()<.18+d.map*.06)
	s.recipes=maxi(s.recipes,mini(3,1+d.map))
	if now()>=s.event:
		s.event=now()+180
		var event=randi()%3
		if event==0:s.rare+=1
		if event==1:d.coin+=5
		if event==2:s.tox=0
		say(["Chuva de lótus • erva rara","Caravana • +5 pedras","Fonte pura • toxinas eliminadas"][event])
func pay(c):
	if d.coin<c:
		say("Pedras insuficientes")
		return false
	d.coin-=c
	return true
func act(id):
	var n=id.substr(1).to_int()
	if id!="restore":confirm=false
	if id!="paste":token=""
	match id.left(1) if id.substr(1).is_valid_int() else "":
		"p":
			page=n
			pick=0
			g.change("jade")
			return
		"n":
			pick=posmod(pick+n,[1,6,60,3,12,1,1][page])
			return
	match id:
		"books":pick=30
		"moves":pick=45
		"forbidden":pick=55
		"arts":pick=0
		"sect":g.change("sect")
		"mission":
			if not d.sect:return say("Faça um juramento antes")
			if d.ore<2+s.missions:return say("Colete minério nos cristais")
			d.ore-=2+s.missions
			s.missions+=1
			d.merit+=15
			s.rep[d.sect-1]+=2
			say("Entrega • +15 mérito e +2 reputação")
		"promote":
			var r=s.rank+1
			if d.sect and r<=5 and d.merit>=30*r and g.level>=r and s.trials>=r and s.missions>=r and s.rep[d.sect-1]>=r*2:
				s.rank=r
				g.dress()
				say("Promoção • "+g.path.rank())
			else:say("Cumpra uma missão e um desafio por posto")
		"gift":
			if d.herb>=2:
				d.herb-=2
				s.bond[pick]+=2 if pick in [0,4] else 1
				s.rep[pick%3]+=1
			else:say("Faltam ervas")
		"mentor":
			if s.bond[pick]>=4:
				s.mentor=pick
				say("Mestre escolhido • +10% de Qi")
			else:say("Requer vínculo 4")
		"fight":
			if pick==5 and now()<s.cup:return say("Torneio encerrado por 10 minutos")
			if d.retreat:return say("Encerre o retiro")
			s.bond[pick]-=2 if pick==5 else 1
			pending=pick
			g.start_solo()
		"slot":slot=(slot+1)%4
		"equip":
			if grade(pick)>g.level:return say("Reino insuficiente")
			if pick>=55:s.ult=pick
			elif pick>=45:s.step=pick
			elif pick>=30:s.book=pick
			elif pick in s.skills:
				var old=s.skills.find(pick)
				s.skills[old]=s.skills[slot]
				s.skills[slot]=pick
			else:s.skills[slot]=pick
			say("Equipado • "+title(pick))
		"hot":heat=mini(100,heat+5)
		"cold":heat=maxi(0,heat-5)
		"pot":
			if s.pot<5 and pay(15):s.pot+=1
		"brew":
			if pick>=s.recipes:return say("Colete nas regiões seguintes")
			if d.herb<2 or s.rare<pick:return say("Ingredientes insuficientes")
			d.herb-=2
			s.rare-=pick
			var quality=100-absi(heat-(40+pick*20))*2+s.pot*4+mini(15,s.brew/3)+int(d.sect==2)*8
			if quality<randi_range(45,95):return fail_brew()
			s.brew+=1
			s.doses[pick]+=2 if quality>=110 else 1
			say("Pureza %d • "%quality+("dupla" if quality>=110 else "normal"))
		"use":
			if not s.doses[pick]:return say("Prepare uma pílula")
			if s.tox>=75 and pick!=2:return say("Purifique ou vença lutas")
			s.doses[pick]-=1
			s.tox+=25
			if pick==0:g.qi=mini(g.path.cap(),g.qi+35)
			if pick==1:s.dose=75 if d.sect==2 else 60
			if pick==2:s.tox=0
		"catch":
			if s.pets.has(pick):s.pet=pick
			elif d.map!=pick/2 or d.herb<3:return say("Viaje à região indicada com 3 ervas")
			else:
				d.herb-=3
				s.pets[pick]=[randi_range(1,5),0,randf()<.05]
				s.pet=pick
				d.pet=maxi(1,d.pet)
			g.land.idx=-1
		"feed":
			if s.pets.has(pick) and d.herb and s.pets[pick][1]<30:
				d.herb-=1
				s.pets[pick][1]+=1
				g.land.idx=-1
		"buy":
			if now()>=s.stock:
				s.stock=now()+300
				s.goods=3
			if d.gear<8 and s.goods and pay(5):
				s.goods-=1
				d.gear+=1
		"sell":
			if d.gear>0:
				d.gear-=1
				d.coin+=3
		"trade":
			if d.sect and d.merit>=10:
				d.merit-=10
				s.rare+=2
			else:say("Requer seita e 10 méritos")
		"black":
			if s.jade:
				s.jade-=1
				d.coin+=20
				s.tox+=10
			else:say("Vença o torneio para obter jade")
		"bid":
			if s.end and now()>=s.end:
				if s.bid>=s.wins and d.gear<=5:
					d.gear=mini(8,d.gear+3)
					say("Leilão vencido • +3 talismãs")
				else:
					d.coin+=s.bid
					say("Yan venceu • lance devolvido")
				s.end=0
				s.bid=0
			elif d.gear<=5 and pay(2):
				if not s.end:
					s.end=now()+30
					s.wins=randi_range(4,12)
				s.bid+=2
		"copy":
			DisplayServer.clipboard_set(transfer())
			return say("Código copiado • guarde em uma nota privada")
		"paste":
			var code=DisplayServer.clipboard_get().strip_edges()
			var z=decode(code)
			if z.is_empty():return say("Código de jade inválido")
			if token!=code:
				token=code
				return say("Toque novamente para importar • substitui o personagem")
			token=""
			g.save_progress()
			if DirAccess.copy_absolute("user://mirante.cfg","user://manual.cfg")!=OK:return say("Não foi possível criar cópia")
			g.wave=z[0]
			g.level=z[1]
			g.qi=z[2]
			g.choice=z[3]
			g.path.data=z[4]
			g.dao.bind(g)
			bind(g)
			g.journey.bind(g)
			g.hero.equip(g.choice)
			g.land.idx=-1
			g.dress()
			g.apply_settings()
			say("Personagem importado • cópia anterior disponível")
		"export":
			g.save_progress()
			var ok=DirAccess.copy_absolute("user://mirante.cfg","user://manual.cfg")==OK
			say("Cópia local criada" if ok else "Falha ao copiar")
		"restore":
			if not confirm:
				confirm=true
				return say("Toque novamente para substituir o personagem")
			confirm=false
			var c=ConfigFile.new()
			if c.load("user://manual.cfg")!=OK or not c.has_section_key("jade","progress"):return say("Crie uma cópia antes")
			if DirAccess.copy_absolute("user://manual.cfg","user://mirante.cfg")!=OK:return say("Falha ao restaurar")
			g.read_progress()
			g.land.idx=-1
			g.dao.bind(g)
			bind(g)
			g.journey.bind(g)
			g.dress()
			g.apply_settings()
			say("Cópia restaurada")
	g.save_progress()
func fail_brew():
	g.save_progress()
	say("A mistura queimou • ajuste o calor")
func panel(h):
	var x=h.w/2-560
	var y=h.h/2-330
	h.box(Rect2(0,0,h.w,h.h),Color("071c26eb"))
	h.box(Rect2(x,y,1120,660),Color("102e34"),Color("927b52"),14)
	h.txt("O Despertar das Seitas",x+40,y+69,37,h.GOLD,false,h.TITLE)
	h.txt("%d pedras   •   %d ervas   •   %d raras"%[d.coin,d.herb,s.rare],x+540,y+62,20,h.CREAM)
	h.button(Rect2(x+970,y+21,120,56),"Voltar","back",false,20)
	for i in 7:h.button(Rect2(x+32,y+107+74*i,227,61),PAGES[i],"j/p"+str(i),page==i,22)
	x+=303
	var t=""
	var lines=[]
	var opts=[]
	match page:
		0:
			t=g.path.SECTS[d.sect]
			var r=s.rank+1
			lines=[g.path.rank() if d.sect else "Cultivador independente","Mérito %d   •   Desafios vencidos %d"%[d.merit,s.trials],"Reputação   •   Espada %d   /   Elixires %d   /   Corpo %d"%s.rep,"Próximo posto • "+g.path.RANK[r] if r<=5 else "Posto máximo","Exige reino %d, mérito %d, desafios %d e reputação %d"%[r+1,r*30,r,2*r] if r<=5 else "Você lidera a ordem."]
			opts=[["Juramento e missões","sect"],["Pedir promoção","promote"],["Missão %d • entregar %d minérios"%[s.missions+1,2+s.missions],"mission"]]
		1:
			t=PEOPLE[pick]
			var b=s.bond[pick]
			lines=[g.path.SECTS[1+pick%3]+"   •   "+g.path.REALMS[npc(pick)],"Vínculo %d   •   "%b+("Inimigo" if b<0 else "Amigo" if b>=4 else "Conhecido"),"Mestre • "+(PEOPLE[s.mentor] if s.mentor>=0 else "Nenhum"),"Presenteie para aumentar sua reputação na ordem.","Torneio • prêmio de jade" if pick==5 else "Desafios valem para a promoção."]
			opts=[["Dar 2 ervas","gift"],["Pedir mentoria","mentor"],["Torneio" if pick==5 else "Desafiar","fight"]]
		2:
			t=title(pick)
			var typ="Combate" if pick<30 else "Manual" if pick<45 else "Movimento" if pick<55 else "Proibida"
			lines=[typ+"   •   "+CLASS[grade(pick)]+"   •   "+g.path.REALMS[grade(pick)],"Domínio %d/10   •   "%xp(pick)+g.dao.ELEMENT[pick%6]+"   •   "+(["Guarda","Esquiva","Dano","Atordoar","Cura","Ruptura"][pick%6] if pick<30 or pick>=55 else "Absorção de Qi" if pick<45 else "Velocidade"),"I   "+title(s.skills[0])+"     /     II   "+title(s.skills[1]),"III   "+title(s.skills[2])+"     /     IV   "+title(s.skills[3]),"Suprema • "+title(s.ult)+"   /   Custo 15 de vida"]
			opts=[["Espaço "+str(slot+1),"slot"],["Equipar","equip"],["Manuais","books"],["Passos","moves"],["Proibidas","forbidden"],["Combate","arts"]]
		3:
			t=["Orvalho • +35 Qi","Vigor • vida extra na próxima luta","Antídoto • remove toxinas"][pick]
			lines=["Caldeirão %d   •   Proficiência %d   •   Toxicidade %d"%[s.pot,s.brew,s.tox],"Receita • 2 ervas comuns e %d raras"%pick if pick<s.recipes else "Descubra coletando na região "+g.path.MAPS[pick],"Calor %d°   /   Ideal %d°"%[heat,40+20*pick],"Estoque • %d pílulas"%s.doses[pick],"Vença uma luta para reduzir toxinas."]
			opts=[["− 5°","cold"],["+ 5°","hot"],["Preparar","brew"],["Consumir","use"],["Caldeirão • 15 pedras","pot"]]
		4:
			t=PET[pick]
			lines=["Habitat • "+g.path.MAPS[pick/2],"Companheiro • "+(PET[s.pet] if s.pet>=0 else "Nenhum"),"Cada vínculo fortalece o ataque solo."]
			if s.pets.has(pick):
				var p=s.pets[pick]
				lines+=["Potencial %d   •   Afinidade %d/30   •   "%[p[0],p[1]]+("Dourada" if p[2] else "Comum"),["Filhote","Adulto","Ancestral","Celestial"][p[1]/10]]
			opts=[["Acompanhar" if s.pets.has(pick) else "Capturar • 3 ervas","catch"],["Alimentar • 1 erva","feed"]]
		5:
			t="Mercado imperial"
			lines=["Talismã +%d   •   Estoque %d   •   Jade %d"%[d.gear,3 if now()>=s.stock else s.goods,s.jade],"Leilão • 3 graus de talismã   /   Yan oferece %d"%s.wins,"Seu lance %d   •   Restam %d segundos"%[s.bid,maxi(0,s.end-now())],"Loja da ordem • 2 ervas raras por 10 méritos","Clandestino • 1 jade por 20 pedras e +10 toxinas"]
			opts=[["Comprar grau • 5","buy"],["Vender grau • 3","sell"],["Encerrar leilão" if s.end and now()>=s.end else "Lance +2","bid"],["Loja da ordem","trade"],["Clandestino","black"]]
		6:
			t="Memória de jade"
			lines=["Conteúdo ativo • "+g.get_node("/root/Updates").current_name,"0.7.0   /   Praça online, Dao e forja","0.6.0   /   Ordens, técnicas e seis regiões","Esta cópia guarda apenas o personagem offline.","A cópia local é apagada ao desinstalar o jogo."]
			opts=[["Salvar cópia local","export"],["Confirmar restauração" if confirm else "Restaurar cópia","restore"],["Copiar código","copy"],["Importar código","paste"]]
	h.txt(t,x,y+153,30,h.CREAM)
	if page in [1,2,3,4]:
		h.button(Rect2(x+550,y+105,74,60),"‹","j/n-1")
		h.button(Rect2(x+640,y+105,74,60),"›","j/n1")
	for i in lines.size():h.txt(lines[i],x,y+217+45*i,22,Color(COLORS[grade(pick)]) if page==2 and i==0 else h.JADE if i==0 else h.FAINT)
	for i in opts.size():h.button(Rect2(x+364*(i%2),y+444+66*(i/2),350,55),opts[i][0],"j/"+opts[i][1],i==0,21)

func transfer():
	var raw=Marshalls.variant_to_base64([g.wave,g.level,g.qi,g.choice,d])
	return "JADE600."+raw.sha256_text()+"."+raw
func valid_shape(x,model):
	if typeof(x)!=typeof(model):return false
	if model is Dictionary:
		for k in model:
			if not x.has(k) or not valid_shape(x[k],model[k]):return false
	if model is Array and model.size()>0:
		if model.size()!=x.size():return false
		for i in model.size():
			if not valid_shape(x[i],model[i]):return false
	return true
func bounds(a,limits):
	if not a is Array or a.size()!=limits.size():return false
	for i in a.size():
		if not a[i] is int or a[i]<0 or a[i]>=limits[i]:return false
	return true
func decode(code):
	if code.length()>120000 or not code.begins_with("JADE600."):return []
	var v=code.split(".")
	if v.size()!=3 or v[1]!=v[2].sha256_text():return []
	var z=Marshalls.base64_to_variant(v[2],false)
	if not z is Array or z.size()!=5 or not bounds(z.slice(0,4),[10,10,1001,6]) or z[0]<1:return []
	var a=z[4]
	if not a is Dictionary:return []
	if not a.has("journey"):a.journey={}
	if a.journey!={}:
		var j=a.journey
		if not j is Dictionary or not bounds(j.get("xp"),[151,151,151,151,151,151,151,151,151,151,151,151,151]) or not bounds([j.get("focus")],[13]):return []
		if not valid_shape(j,{"karma":0,"craft":0,"gear":[],"wins":[0,0,0,0,0,0]}) or j.gear.size()!=10:return []
		for part in j.gear:
			if part!=null and not bounds(part,[7,10,11,6]):return []
	if not valid_shape(a,preload("res://path.gd").new().data):return []
	if not valid_shape(a.jade,DEFAULT):return []
	var m=a.jade
	if not m.get("missions") is int or m.missions<0 or m.missions>100000:return []
	var soul=a.soul
	if not valid_shape(soul,{"kind":0,"elements":[],"gift":0,"body":0,"seen":false,"awake":false,"stats":[0,0,0,0],"fruit":0,"gathers":0,"refine":0,"fusion":0,"art":0,"xp":{},"book":0,"books":[0,0,0,0,0,0],"hurt":0,"history":[],"lineage":false,"legacy":false,"rebuilt":false,"schema":5}):return []
	if not bounds(a.look,[2,3,6,6,4,3]) or not bounds([a.map,a.sect,a.stage,a.style,a.quest,a.sun,a.method,m.rank,m.mentor+1,m.pet+1,m.book-30,m.step-45,m.ult-55],[6,4,9,3,10,4,6,6,7,13,15,10,5]):return []
	if not bounds(m.skills,[30,30,30,30]) or not bounds([soul.kind,soul.body,soul.art+1,soul.book,soul.gift+1,soul.fusion+1],[7,8,13,6,7,7]):return []
	for e in soul.elements:
		if not bounds([e],[6]):return []
	if m.pet>=0 and not m.pets.has(m.pet):return []
	for k in m.pets:
		if not bounds([k],[12]) or not valid_shape(m.pets[k],[0,0,false]) or not bounds(m.pets[k].slice(0,2),[6,31]):return []
	return z
