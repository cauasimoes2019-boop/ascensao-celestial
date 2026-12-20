extends RefCounted
# The original six element IDs still drive legacy techniques and equipment.
const NATURE=["Água","Vento","Fogo","Terra","Madeira","Metal","Gelo","Relâmpago","Luz","Escuridão","Espaço","Tempo"]
const COLOR=["66d8ff","80f1bc","ff8955","f4ba67","a0e97a","e5e7ec","a9edff","b999ff","fff6be","c99ade","869cff","f6c47c"]
const QUALITY=["Inferior","Comum","Superior","Rara","Celestial","Divina","Primordial"]
const WAYS=["Corpo","Alma","Demoníaco"]
const BLOOD=["Tartaruga Negra","Garça Lunar","Dragão Rubro"]
const FOCUS=["Resistir","Dissipar","Absorver"]
const THREAT=["Impacto","Ilusão","Vórtice"]
const FEAR=["Medo","Orgulho","Ganância"]
const REMEDY=["Coragem","Humildade","Desapego"]
const NODES=["Mar de Qi","Porta da Vida","Palácio do Vento","Fonte de Jade","Campo de Cinábrio","Ponte Celeste","Coração de Lótus","Coroa Estelar"]
const ECHO=["+12% Qi","+6% Qi e +6 PV","+3 ATQ","+18 PV","+12 PV e +4% Qi","+2 ATQ e +6 PV","+8% Qi e +4 PV","+2 ATQ e +4% Qi","+10% Qi e +2 PV","+2 ATQ e +3% Qi","+1 ATQ e +8% Qi","+1 ATQ, +6 PV e +4% Qi"]
const GIFTS=[[0,0,12],[0,6,6],[3,0,0],[0,18,0],[0,12,4],[2,6,0],[0,4,8],[2,0,4],[0,2,10],[2,0,3],[1,0,8],[1,6,4]]
const CHAPTERS=["Primeiro sopro","Passos nas nuvens","Jade sem mácula","Além do rio","Veios da montanha","Olho da tempestade","Ecos do vazio","Oito portões","Voz dos ancestrais","A forja eterna","Acima das eras","Herdeiro do céu"]
const TASKS=["Faça 3 práticas em qualquer via","Descubra 1 cume","Abra 3 meridianos","Encontre 3 segredos","Eleve o dantian ao grau 3","Conclua 2 masmorras","Alcance 100 de compreensão","Abra os 8 meridianos","Desperte uma linhagem ancestral","Refine o núcleo ao grau Divino","Vença 3 chefes diferentes","Eleve a fundação e o núcleo a Primordial"]
const ACTIONS=["claim","attune","temper","channel","cleanse","confront","inheritance","polish","distill"]
const ZONES=[8,4,1,5,6,3,9,2,0,5,4,7]
static func init(p):
	if p.has("spirit"):return
	var tier=int(p.level)/9
	var soul=p.life.soul
	var affinity=int(p.elements[0])
	if soul.gift==0:affinity=6
	if soul.gift==2:affinity=7
	# Secondary resonance is rolled only once, including for migrated heroes.
	var echo=randi_range(0,11)
	var state={"chapter":0,"affinity":affinity,"echo":echo,"way":0,"practice":[0,0,0],"clarity":60,"strain":0,"shadow":-1,"wisdom":tier*4,"essence":3+tier*2,"nodes":0,"vessel":0,"blood":-1,"base":0,"core":0,"streak":0,"last":0,"scars":0,"breaks":0,"next":0}
	if tier>=1:state.base=2
	if tier>=2:state.core=2
	p.spirit=state
	# Past atlas discoveries also count, once. No rewards are replayed.
	for z in 10:
		for i in 17:
			if int(p.journeys.known[z])&(1<<i):discover(p,z,i)
static func discover(p,z,i):
	if not p.has("spirit"):return
	var s=p.spirit
	s.wisdom+=2 if i in [11,12,13,14,15,16] else 1
	s.essence+=3 if i in [10,16] else 1
	if i==16:s.strain=maxi(0,s.strain-10)
static func progress(p):
	var s=p.spirit
	var summits=0
	var secrets=0
	var halls=0
	var bosses=0
	for z in 10:
		var known=int(p.journeys.known[z])
		var done=int(p.journeys.cleared[z])
		if known&(1<<16):summits+=1
		for k in range(11,16):
			if known&(1<<k):secrets+=1
		for k in [5,6,9]:
			if not (done&(1<<k)):continue
			var kind=preload("res://expedition.gd").kind(z,k)
			if kind=="Masmorra":halls+=1
			if kind=="Chefe":bosses+=1
	return [[s.practice.max(),3],[summits,1],[s.nodes,3],[secrets,3],[s.vessel,3],[halls,2],[s.wisdom,100],[s.nodes,8],[int(s.blood>=0),1],[s.core,5],[bosses,3],[minf(s.base,s.core),6]][int(s.chapter)]
static func resonance(p):
	var s=p.spirit
	var z=int(p.trail.zone)
	return 10 if ZONES[int(s.affinity)]==z or ZONES[int(s.echo)]==z else 0
static func bonuses(p):
	if not p.has("spirit"):return [0,0,0]
	var s=p.spirit
	var level=int(p.level)/9
	var rank=mini(10,int(s.practice[int(s.way)])/5)
	var atk=level*2+int(s.core)+mini(15,int(s.wisdom)/40)
	var hp=level*5+int(s.base)*3
	var qi=int(s.vessel)*6+int(s.nodes)*2+int(s.clarity)/10+resonance(p)
	match int(s.way):
		0:hp+=8+4*rank
		1:qi+=12+3*rank
		2:atk+=3+rank
	if s.blood==0:hp+=24
	if s.blood==1:qi+=20
	if s.blood==2:atk+=6
	var gift=GIFTS[int(s.echo)]
	var focus=int(p.life.journey.focus)
	var dao=mini(5,int(p.dao[focus])/30)
	return [atk+gift[0]+dao,hp+gift[1],qi+gift[2]+int(s.chapter)*2]
static func defense(p):
	if not p.has("spirit"):return 0
	return mini(10,bonuses(p)[1]/12)
static func grade(p):
	var s=p.spirit
	return clampi(1+int(s.clarity)/25+int(p.life.soul.stats[3])/5-int(s.strain)/30,1,6)
static func missing(p):
	var s=p.spirit
	if p.level>=107:return "Imortal Celestial • auge alcançado"
	if p.rest:return "Encerre o retiro para continuar"
	if s.shadow>=0:return "Enfrente o demônio interior"
	if s.strain>=80:return "Desvio de Qi • harmonize o fluxo"
	if p.qi<p.cap:return "Reúna %d Qi para avançar"%[p.cap-p.qi]
	if int(p.level)%9!=8:return ""
	var n=int(p.level)/9+1
	for j in 4:
		if p.life.soul.stats[j]<n:return "Treine %s até %d"%[["Corpo","Alma","Pureza","Fundação"][j],n]
	if p.life.paths[0]+p.life.paths[1]+p.life.paths[2]<p.need:return "Abra %d canais no Treino"%p.need
	if s.clarity<50:return "Harmonize até 50 de pureza"
	if s.wisdom<n*4:return "Medite até %d de compreensão"%[n*4]
	return ""
static func meditate(p,now):
	var s=p.spirit
	s.streak=mini(5,s.streak+1) if now-s.last<=8 else 1
	s.last=now
	s.essence+=1+int(s.streak==5)
	s.wisdom+=1
	s.practice[s.way]+=1
	if s.streak>=3:
		var focus=p.life.journey.focus
		p.dao[focus]+=1
	s.clarity=mini(100,s.clarity+2)
	s.strain=maxi(0,s.strain-2)
	return s.streak*2+s.vessel
static func action(p,op,i,now):
	var s=p.spirit
	if now<s.next:return "Aguarde %d s"%(s.next-now)
	match op:
		"claim":
			if i!=s.chapter or i>=12:return "Capítulo já recebido"
			if int(p.level)/9<i:return "Alcance o próximo reino"
			var goal=progress(p)
			if goal[0]<goal[1]:return TASKS[i]
			s.chapter+=1
			s.essence+=5+i
			p.life.coin+=10+i*2
			return CHAPTERS[i]+" • +2% de Qi permanente"
		"attune":
			if i<0 or i>2:return "Caminho desconhecido"
			s.way=i
			return "Caminho • "+WAYS[i]
		"cleanse":
			s.strain=maxi(0,s.strain-35)
			s.clarity=mini(100,s.clarity+15)
			s.next=now+3
			return "Fluxo harmonizado • +15 pureza"
		"confront":
			if s.shadow<0 or i<0 or i>2:return "Mente serena"
			s.next=now+2
			if i!=s.shadow:
				s.strain=mini(100,s.strain+10)
				return "Responda com "+REMEDY[s.shadow]
			s.shadow=-1
			s.strain=maxi(0,s.strain-45)
			s.wisdom+=3
			return "Demônio superado • +3 compreensão"
		"distill":
			if s.shadow>=0 or s.strain>=80:return "Acalme a mente primeiro"
			if p.qi>=p.cap:return "Dantian cheio"
			s.strain=mini(100,s.strain+(30 if s.way==2 else 19))
			s.clarity=maxi(0,s.clarity-8)
			s.essence+=2
			s.practice[s.way]+=1
			p.qi=mini(p.cap,p.qi+ceili(p.cap*(.42 if s.way==2 else .27)))
			s.next=now+4
			if s.strain>=80:
				s.shadow=randi_range(0,2)
				return "Desvio de Qi • um demônio despertou"
			return "Qi condensado • tensão %d/100"%s.strain
		"channel":
			if s.nodes>=8:return "Oito meridianos abertos"
			var cost=3+s.nodes
			if s.essence<cost:return "Requer %d essências"%cost
			s.essence-=cost
			s.nodes+=1
			return NODES[s.nodes-1]+" • +2% Qi"
		"temper":
			if s.vessel>=6:return "Dantian completo"
			var cost=4+s.vessel*2
			if s.nodes<=s.vessel:return "Abra outro meridiano"
			if s.essence<cost:return "Requer %d essências"%cost
			s.essence-=cost
			s.vessel+=1
			return "Dantian fortalecido • +6% Qi"
		"inheritance":
			if s.blood==s.way:return "Linhagem já ativa"
			if s.practice[s.way]<10 or s.essence<8:return "Requer 10 práticas no caminho e 8 essências"
			s.essence-=8
			s.blood=s.way
			return "Linhagem • "+BLOOD[s.way]
		"polish":
			if i not in [0,1]:return ""
			var key="base" if i==0 else "core"
			if s[key]==0:return "Rompa o reino para formar esta estrutura"
			if s[key]>=6:return "Qualidade primordial"
			if s.clarity<80 or s.essence<6:return "Requer 80 de pureza e 6 essências"
			s.essence-=6
			s[key]+=1
			return "Novo grau • "+QUALITY[s[key]]
	return ""
static func crossing(p,old):
	var s=p.spirit
	s.breaks+=1
	s.essence+=6 if old%9==8 else 2
	s.wisdom+=2
	if old==8:s.base=grade(p)
	if old==17:s.core=grade(p)
	s.clarity=maxi(0,s.clarity-5)
	s.strain=maxi(0,s.strain-10)
