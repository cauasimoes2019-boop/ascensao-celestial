extends RefCounted
const REALMS=["Mortal","Fluxo de Qi","Núcleo de Jade","Alma Celeste","Mestre do Céu","Domínio Astral","Transcendência","Ascensão","Sábio Celeste","Imortalidade","Imortal Verdadeiro","Imortal Celestial"]
const INSIGHTS=["A respiração encontra o pulso do corpo.","O Qi corre pelas mãos e pelos pés.","A energia se condensa no centro do peito.","A alma percebe o que os olhos não veem.","As montanhas respondem à sua presença.","Os pés deixam o chão. O vento guia o passo.","O trovão já não interrompe sua meditação.","As nuvens cedem sob sua espada.","O vazio responde ao som do seu coração.","A barreira se desfaz no silêncio.","Os anos passam como gotas na água.","Céu e terra respiram juntos."]
const STORIES=["A boticária perdeu as mudas na tempestade.","O lótus revela seu perfume no fogo.","O velho mestre desenha três canais na areia.","Uma pequena guardiã segue seus passos.","A raposa se aninha junto ao portão fechado.","O pavilhão prepara remédios para o vale.","O portal de jade desperta com o fluxo de Qi.","As ilhas guardam uma dança sem adversários.","A aurora abre o caminho da alma."]
const STAGES=["I","II","III","IV","V","VI","VII","VIII","IX"]
const SECTS=["Sem seita","Palácio da Espada Celestial","Vale dos Mil Elixires","Templo do Corpo Imortal"]
const RANK=["Externo","Interno","Central","Pessoal","Ancião","Mestre"]
const MAPS=["Floresta Espiritual","Vale das Lanternas","Montanhas Celestiais","Cidade Imperial","Ruínas Ancestrais","Abismo Demoníaco"]
const TASKS=["Colha três ervas","Prepare um elixir","Abra um meridiano","Encontre a raposa","Cultive em retiro","Doe ervas à seita","Viaje às Montanhas Celestiais","Conclua seis formas","Alcance a Cidade Imperial"]
const GIFTS=[6,8,10,12,14,16,18,20,25]
const STYLES=["Maré de jade","Brasa viva","Céu imóvel"]
var data={"journey":{},"jade":{},"soul":{},"look":[0,0,0,0,0,0],"sun":0,"stage":0,"herb":2,"ore":0,"coin":10,"pills":0,"paths":[0,0,0],"sect":0,"merit":0,"pet":0,"gear":0,"mastery":[0,0,0,0,0,0],"quest":0,"forms":0,"collected":0,"brewed":0,"retreat":0,"retired":0,"map":0,"visited":0,"method":0,"wins":0,"claimed":{},"last_day":-1,"day_count":0,"style":0,"body":0,"close":true,"low":false,"quality":2,"mute":false,"territory":[0,0,0],"raid":0,"exp":0}
var g
var flow=0.0
var pulse=0.0
var chain=0
var elapsed=0.0
var flash=0.0
var toast=""
var ttl=0.0
var rite=0
var carry=0.0
var clock=0.0
var discipline=0
var previous_page=""
func bind(game):
	g=game
func now():
	return int(Time.get_unix_time_from_system())
func say(msg):
	toast=msg
	ttl=3.0
func load_from(cfg):
	var raw=cfg.get_value("jade","progress",{})
	if raw is Dictionary:
		for k in data:
			if raw.has(k) and typeof(raw[k])==typeof(data[k]): data[k]=raw[k]
func cap():
	return 100+g.level*52+data.stage*12
var celestial=false
func peak():
	return g.level>=(11 if celestial else 9) and data.stage==8
func rank_index():
	return data.jade.get("rank",0)
func rank():
	return RANK[rank_index()]
func speed():
	return [1.25,1.,1.5,2.,3.,5.][data.map]*(1.+(.1 if data.jade.get("mentor",-1)>=0 else 0.)+(.01*g.jade.power(data.jade.book) if data.jade.has("book") else 0.))*g.dao.rate()*(1.2 if g.dao.has(5) else 1.)*(2.25+(.55 if data.map==2 else 0.0)+data.paths[0]*.55+data.method*.6+(.65 if data.sect==1 else 0.0)+data.pet*.18)
func retreat_rate():
	return [1.25,1.,1.5,2.,3.,5.][data.map]*(1.+(.1 if data.jade.get("mentor",-1)>=0 else 0.)+(.01*g.jade.power(data.jade.book) if data.jade.has("book") else 0.))*g.dao.rate()*(1.3 if g.dao.has(4) else 1.)*(.65+(.25 if data.map==3 else 0.0)+data.paths[0]*.12+data.method*.1+(.45 if data.sect==3 else 0.0))
func amount():
	if data.retreat==0: return 0
	return int(clampi(now()-data.retreat,0,28800)*retreat_rate())
func rest_total():
	return mini(amount(),maxi(0,cap()-g.qi))
func heal():
	return g.dao.s.stats[0]*4+g.dao.s.stats[3]*2+45*int(g.dao.has(2))+25*int(g.dao.has(6))+20*int(g.dao.s.rebuilt)+data.paths[1]*9+data.body*5+(12 if data.sect==2 else 0)+data.pet*3
func force():
	return floori(g.dao.s.stats[1]/3.)+6*int(g.dao.has(3))+4*int(g.dao.has(6))+data.paths[2]*2+data.gear*2+mini(10,int(data.mastery[g.choice]/4.0))+int(data.stage*1.5)
func add_qi(n):
	g.qi=mini(cap(),g.qi+n)
func reset_motion():
	pulse=0
	chain=0
	elapsed=0
	flow=0
	rite=0
func tick(dt):
	ttl=maxf(0,ttl-dt)
	flash=maxf(0,flash-dt)
	if g.scene not in ["breath","rite","forms","practice"]: return
	var period=2.9 if g.scene=="breath" else 2.0
	if g.scene=="rite": period=maxf(1.6,2.7-.11*g.level)
	elapsed+=dt
	flow=elapsed/period
	if flow>=1.0:
		elapsed=fmod(elapsed,period)
		flow=elapsed/period
		if g.scene=="breath" and g.qi<cap():
			discipline+=1
			if discipline>=4:
				discipline=0
				data.exp=mini(45,data.exp+1)
		if pulse==0: chain=0
		pulse=0.0
	if g.scene=="breath" and g.qi<cap():
		carry+=speed()*dt
		if carry>=1:
			add_qi(int(carry))
			carry-=int(carry)
		clock+=dt
		if clock>=4 or g.qi==cap():
			g.save_progress()
			clock=0
func tap():
	if g.scene=="practice" and g.dao.practice!=0:return
	if pulse>0: return
	if absf(flow-.65)>.145:
		say("Espere a luz alcançar o arco dourado")
		g.dao.miss()
		return
	pulse=1.0
	chain+=1
	flash=.45
	g.audio.play("ring")
	if g.scene=="practice": g.dao.train()
	elif g.scene in ["forms","breath"]:g.dao.experience(1)
	if g.scene=="breath":
		var gain=mini(cap()-g.qi,roundi((9+mini(8,chain*2)+data.method)*g.dao.rate()))
		add_qi(gain)
		say("Circulação perfeita   +%d Qi"%gain if gain>0 else "Dantian cheio")
	elif g.scene=="forms":
		data.forms+=1
		data.mastery[g.choice]+=1
		if data.forms%3==0:
			data.body=mini(12,data.body+1)
			data.coin+=2
			say("Sequência completa   +2 pedras")
		else: say("Forma dominada   +1 proficiência")
	elif g.scene=="rite":
		rite+=1
		if rite>=need():
			g.dao.finish()
			flash=1.6
			ttl=0
	g.save_progress()
func need():
	return 2 if data.stage<8 else 3+int(g.level/2.0)-int(g.dao.has(7))
func go(mode):
	if mode=="sanctuary" and data.retreat>0:
		g.change("retreat")
		return
	if g.scene=="breath": g.save_progress()
	if data.retreat>0 and mode not in ["retreat","updates","choose","settings"]:
		g.change("retreat")
		say("Encerre seu retiro para voltar ao mundo")
		return
	if not g.dao.s.seen and mode in ["sanctuary","breath","rite","retreat","practice","forms","roots"]:
		g.change("ceremony")
		return
	if mode=="rite" and (peak() or g.qi<cap()):
		say("Você já alcançou o ápice" if peak() else "Encha o dantian primeiro")
		return
	if mode=="rite":
		g.dao.misses=0
		if data.stage==8 and (not g.dao.ready() or g.dao.remaining()>0):
			g.change("threshold")
			return
	if mode in ["breath","rite","forms","practice"]: reset_motion()
	if mode=="retreat" and data.retreat==0:
		if g.qi>=cap():
			say("Dantian cheio. Avance antes de iniciar um retiro.")
			return
		data.retreat=now()
		g.save_progress()
	if mode=="world": g.land.enter(g,data.map)
	g.change(mode)
func quest_ready():
	return [data.collected>=3,data.brewed>0,data.paths.max()>0,data.pet>0,data.retired>0,data.merit>0,data.visited>=2,data.forms>=6,data.visited>=3,true][data.quest]
func spend(herbs,ore,coins):
	if data.herb<herbs or data.ore<ore or data.coin<coins:
		say("Faltam materiais. Explore o bosque ou visite o mercado.")
		return false
	data.herb-=herbs
	data.ore-=ore
	data.coin-=coins
	return true
func activity(id):
	match id:
		"release":
			if data.retreat<=0: return
			var gain=rest_total()
			if gain>0:
				data.retired+=1
				g.dao.experience(mini(4,int(gain/50.)))
				data.exp=mini(45,data.exp+mini(3,int(gain/60.0)))
			data.retreat=0
			add_qi(gain)
			go("sanctuary")
			say("Retiro encerrado   +%d Qi"%gain)
		"tap": tap()
		"brew":
			if spend(3,0,0):
				data.pills+=1
				data.brewed+=1
				say("Elixir de lótus preparado")
		"elixir":
			if data.pills==0: say("Prepare um elixir na oficina")
			elif g.qi>=cap(): say("Seu dantian já está cheio")
			else:
				data.pills-=1
				add_qi(45)
				say("Elixir absorvido")
		"forge":
			if data.gear>=8: say("Talismã no grau máximo")
			elif spend(0,2,4+data.gear*2):
				data.gear+=1
				say("Talismã equipado   +2 de ataque")
		"buy":
			if spend(0,0,3): data.herb+=3 if data.map==1 else 2
		"sell":
			if spend(1,0,0): data.coin+=1
		"book":
			if data.method>=5: say("Manual dominado")
			elif spend(0,0,8+data.method*4):
				data.method+=1
				say("A circulação de Qi ficou mais rápida")
		"donate":
			if data.sect==0: say("Escolha uma seita")
			elif spend(2,0,0):
				data.merit+=10
				data.coin+=3
				say("Contribuição   +10 mérito e +3 pedras")
		"pet":
			if data.pet==0: say("Visite a raposa no bosque")
			elif data.pet>=5: say("Vínculo máximo")
			elif spend(3,0,0): data.pet+=1
		"quest":
			if data.quest<TASKS.size() and quest_ready():
				var gift=GIFTS[data.quest]
				data.coin+=gift
				data.quest+=1
				say("Missão concluída   +%d pedras"%gift)
			else: say("Conclua o objetivo primeiro")
		"style": data.style=(data.style+1)%3
		"camera": data.close=not data.close
		"sound": data.mute=not data.mute
		"graphics":
			data.quality=(data.quality+1)%4
			data.low=data.quality==0
		"insight":
			if data.exp<3: say("Medite por 12 ciclos para reunir 3 pontos")
			elif data.paths.min()>=5: say("Todos os canais estão abertos")
			else:
				var index=data.paths.find(data.paths.min())
				data.exp-=3
				data.paths[index]+=1
				say("Compreensão   •   Um canal se abriu")
		"daily":
			var day=int(now()/86400.0)
			if data.last_day==day: say("O jardim florescerá amanhã")
			else:
				data.last_day=day
				data.herb+=4
				data.ore+=1
				say("Jardim colhido   +4 ervas e +1 minério")
		_:
			var i=int(id.right(1))
			if id.begins_with("path"):
				if data.paths[i]>=5: say("Meridiano completo")
				elif spend(0,0,5+data.paths[i]*4): data.paths[i]+=1
			if id.begins_with("sect"):
				if data.sect==0:
					data.sect=i
					g.dress()
					say("Você entrou para a seita "+SECTS[i])
				else: say("Você já pertence a uma seita")
			if id.begins_with("travel"):
				if g.level<[0,0,1,3,4,5][i]:
					say("Requer "+REALMS[[0,0,1,3,4,5][i]])
					return
				data.map=i
				data.visited=maxi(data.visited,i)
				go("world")
	g.apply_settings()
	g.save_progress()
