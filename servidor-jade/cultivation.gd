extends RefCounted
const ROOT=["Quíntupla","Quádrupla","Tripla","Dupla","Pura","Mutante","Celestial"]
const RATE=[.80,.90,1.,1.15,1.35,1.45,1.60]
const ELEMENT=["Água","Vento","Fogo","Terra","Madeira","Metal"]
const TINT=["61c6ff","86f7d6","ff9868","ffd071","b1ec7b","d7ddff"]
const FUSION=["Gelo","Magma","Trovão","Vida","Chama metálica","Caos primordial"]
const MIX=[[0,1],[2,3],[2,1],[4,0],[5,2],[0,2,3,4,5]]
const BODY=["Corpo mortal","Trovão Divino","Jade Imortal","Yang Supremo","Yin Celestial","Devorador de Qi","Dragão Ancestral","Vazio"]
const GIFT=["+1 pedra por prática","Técnicas causam +9 de dano","+45 de vida","Ataques causam +6 de dano","+30% de Qi em retiro","+20% de Qi na meditação","+25 de vida e +4 de ataque","Um selo a menos na tribulação"]
const PRACTICE=["Têmpera","Compreensão","Purificação","Formação"]
const TRAIT=["Corpo","Alma","Pureza","Fundação"]
const MANUAL=["Orvalho","Bambu","Rio lunar","Nove sóis","Céu partido","Dao eterno"]
const GRADE=["Mortal","Espiritual","Terrestre","Celestial","Divino","Imortal"]
const TECH=["Maré reversa","Passo do vento","Sol ardente","Muralha","Seiva vital","Fio de aço","Selo glacial","Erupção","Raio celeste","Flor da vida","Lâmina solar","Vórtice"]
const EFFECT=["Restaura guarda","Reduz recarga","Dano adicional","Abala a guarda","Recupera vida","Perfura defesa","Congela o alvo","Dano e ruptura","Atordoa o alvo","Cura ampliada","Perfuração e dano","Cura, dano e guarda"]
var g
var s
var selected=0
var page=0
var log_page=0
var practice=0
var cycles=0
var misses=0
var target=0
var marks=[0,1,2,3,4]
var d
func band(roll):
	for i in 7:
		if roll<[3500,6300,8300,9500,9900,9990,10000][i]:return i
	return 6
func birth():
	var rng=RandomNumberGenerator.new()
	rng.randomize()
	var kind=band(rng.randi_range(0,9999))
	var pool=[0,1,2,3,4,5]
	var elements=[]
	for i in [5,4,3,2,1,2,5][kind]:
		elements.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))
	var gift=-1
	if kind==5:
		gift=rng.randi_range(0,4)
		elements=MIX[gift].duplicate()
	if kind==6:
		elements=MIX[5].duplicate()
		gift=5
	return {"kind":kind,"elements":elements,"gift":gift,"body":rng.randi_range(1,7) if rng.randf()<.22 else 0,"seen":false,"awake":false,"stats":[0,0,0,0],"fruit":0,"gathers":0,"refine":0,"fusion":-1,"art":-1,"xp":{},"book":0,"books":[0,0,0,0,0,0],"hurt":0,"history":[],"lineage":false,"legacy":false,"rebuilt":false,"schema":5}
func bind(game):
	g=game
	d=g.path.data
	if d.soul.is_empty():
		s=birth()
		d.soul=s
		var old_cap=100+45*g.level+20*d.stage
		var index=roundi((mini(7,g.level)*3+mini(2,d.stage))*89./23.)
		g.level=floori(index/9.)
		d.stage=index%9
		g.qi=mini(g.path.cap(),roundi(g.qi*float(g.path.cap())/old_cap))
		if index>0:
			s.stats.fill(g.level)
			note("Jornada retomada • "+g.path.REALMS[g.level])
		g.save_progress()
	else:
		s=d.soul
		d.stage=clampi(d.stage,0,8)
		g.qi=mini(g.path.cap(),g.qi)
	selected=maxi(0,s.art)
	page=floori(selected/6.)
func reveal():
	if s.seen:return
	s.seen=true
	if g.level>=2:
		s.awake=true
		note("Despertar • "+BODY[s.body])
	s.art=s.elements[0]
	selected=s.art
	s.xp[s.art]=0
	s.fusion=s.gift
	if s.gift>=0:s.xp[6+s.gift]=0
	note("Pedra espiritual • Raiz "+ROOT[s.kind])
	g.audio.play("ring")
	g.save_progress()
func note(message):
	s.history.push_front(message)
	if s.history.size()>150:s.history.pop_back()
	log_page=0
func elements():
	var words=[]
	for i in s.elements:words.append(ELEMENT[i])
	return " · ".join(words)
func has(n):
	return s.awake and s.body==n
func rate():
	if not s.seen:return 1.
	return RATE[s.kind]+.04*s.refine+.012*s.stats[2]+.02*s.stats[1]+.035*s.book+.01*book_lv(s.book)+(.08 if s.legacy else 0.)
func book_lv(i):
	return mini(9,floori(s.books[i]/6.))
func lv(i):
	return mini(10,1+floori(s.xp.get(i,0)/4.))
func experience(n):
	if not s.seen or n<=0:return
	s.books[s.book]=mini(54,s.books[s.book]+n)
	s.xp[s.art]=mini(36,s.xp[s.art]+n)
func mixable(i):
	for e in MIX[i]:
		if not s.elements.has(e):return false
	return true
func channels():
	return d.paths[0]+d.paths[1]+d.paths[2]
func demand():
	return mini(15,ceili((g.level+1)*1.5))
func ready():
	return s.stats.min()>=g.level+1 and channels()>=demand()
func remaining():
	return maxi(0,s.hurt-g.path.now())
func miss():
	if g.scene!="rite" or d.stage!=8:return
	misses+=1
	if misses>=3:
		s.hurt=g.path.now()+45
		note("Tribulação • Ferimento temporário")
		g.change("threshold")
		g.path.say("Descanse 45 s ou conclua uma prática. Seu Qi foi preservado.")
		g.save_progress()
func finish():
	var crossing=d.stage==8
	if crossing:
		d.stage=0
		g.level+=1
		s.fruit+=1
		d.coin+=10
		if g.level>=2 and not s.awake:
			s.awake=true
			note("Despertar • "+BODY[s.body])
	else:d.stage+=1
	note(g.path.REALMS[g.level]+" • Camada "+str(d.stage+1))
	experience(2)
	g.qi=0
	g.change("ascended")
func gather():
	s.gathers+=1
	if s.gathers%5==0:
		s.fruit+=1
		g.path.say("Você encontrou um fruto espiritual")
func shuffle_marks():
	marks.shuffle()
	target=randi_range(0,4)
func mark(i):
	if g.scene!="practice" or practice==0 or g.path.flash>.28:return
	var correct=i==target if practice==1 else (marks[i]==0 if practice==2 else marks[i]==cycles)
	if not correct:
		g.path.say(["","Procure o símbolo indicado","Separe a impureza vermelha","Siga a ordem dos números"][practice])
		return
	g.audio.play("ring")
	g.path.flash=.45
	train()
	if practice!=3 or cycles==0:shuffle_marks()
	g.save_progress()
func train():
	cycles+=1
	experience(1)
	if cycles<3:
		g.path.say("Fluxo estável   •   %d / 3"%cycles)
		return
	cycles=0
	s.stats[practice]=mini(18,s.stats[practice]+1)
	if practice==1:d.exp=mini(45,d.exp+3)
	if practice==2:g.path.add_qi(20)
	s.hurt=0
	d.coin+=3+int(has(0))
	g.path.say(TRAIT[practice]+"   •   %d/18     +%d pedras"%[s.stats[practice],3+int(has(0))])
func receive(id):
	var i=int(id.get_slice("/",1))
	var p=g.path
	match id.get_slice("/",0):
		"stone":
			reveal()
			g.change("roots")
		"mark":mark(i)
		"practice":
			shuffle_marks()
			practice=i
			cycles=0
			p.go("practice")
		"chooseart":selected=i
		"branch":
			page=1-page
			selected=page*6
		"art":
			if s.xp.has(selected):
				s.art=selected
				if selected>=6:s.fusion=selected-6
			elif selected>=6 and not mixable(selected-6):p.say("Afinidades incompatíveis")
			elif selected>=6 and (g.level<1 or s.stats[1]<2):p.say("Requer o segundo reino e Alma 2")
			elif p.spend(0,0,8 if selected<6 else 15):
				s.xp[selected]=0
				s.art=selected
				if selected>=6:s.fusion=selected-6
				note("Técnica • "+TECH[selected])
		"manual":
			if g.level<[0,1,3,5,7,9][i]:p.say("Avance de reino para decifrar o manual")
			else:s.book=i
		"purify":
			if s.refine>=5:p.say("Raiz totalmente refinada")
			elif s.fruit<1 or s.stats[2]<=s.refine:p.say("Requer 1 fruto e Pureza %d"%(1+s.refine))
			else:
				s.fruit-=1
				s.refine+=1
				note("Refino da raiz • Grau "+str(s.refine))
				p.say("Raiz refinada   +4% de absorção base")
		"blood":
			if s.awake:
				p.say(GIFT[s.body])
				return
			if s.fruit<1 or s.stats[0]<2:p.say("Requer 1 fruto e Corpo 2")
			else:
				s.fruit-=1
				s.awake=true
				s.lineage=true
				note("Linhagem • "+BODY[s.body])
		"legacy":
			if s.legacy:
				p.say("Herança ativa   •   Absorção +8%")
				return
			if g.level<3 or d.merit<30:p.say("Requer o quarto reino e 30 de mérito")
			else:
				s.legacy=true
				p.say("Herança recebida   •   Absorção +8%")
				note("Herança da seita • Absorção +8%")
		"rebuild":
			if s.rebuilt:
				p.say("Meridianos reconstruídos   •   Vida +20")
				return
			if channels()<9 or s.fruit<2:p.say("Requer 9 pontos nos canais e 2 frutos")
			else:
				s.rebuilt=true
				p.say("Canais reconstruídos   •   Vida +20")
				s.fruit-=2
				for j in 3:d.paths[j]=mini(5,d.paths[j]+1)
				note("Meridianos reconstruídos • Vida +20")
		"journal":log_page=i
	g.save_progress()
