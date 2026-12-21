extends RefCounted
const X=preload("res://expedition.gd")
const B=preload("res://bazaar.gd")
const Asc=preload("res://ascension.gd")
const L=preload("res://living.gd")
const ZONES=[1,2,3,4,5,6,7,9]
const CODE=["Cure antes de ferir.","Precisão antes da força.","O fogo revela falhas.","Desvie e responda.","Arrisque para avançar.","Aja antes do trovão.","Proteja os seus.","Aguarde a abertura."]
const ART=[13,20,38,42,55,66,74,91]
const RANK=["Discípulo de serviço","Discípulo externo","Discípulo interno","Discípulo central","Discípulo pessoal","Instrutor","Ancião","Grande ancião","Vice-patriarca","Patriarca"]
const JOB=["Alquimista","Ferreiro","Mestre de formações","Criador de talismãs","Domador de feras","Cultivador de ervas","Minerador","Comerciante","Caçador de recompensas"]
const RECIPE=["2 ervas + 1 pedra","3 minérios + 2 pedras","1 minério + 2 Qi","1 erva + 2 Qi","1 erva + companheiro ativo","2 pedras","2 pedras","2 ervas + 2 pedras","Vença uma fera na região indicada"]
const RESULT=["Elixir","Relíquia negociável","Selo de formação","Talismã de ataque","Vínculo da fera","Ervas e chance de erva rara","Minério e chance de gema","Carga para outra região","Recompensa por caçada"]
const BASE=[3,4,9,14,21,32,15,18,20]
const STALL=Vector2(3,4.5)
const CYCLE=300
const BUDGET=90
static func init(p):
	if p.has("guild"):return
	p.guild={"school":-1,"rank":0,"merit":0,"trial":-1,"proof":0,"arts":[],"ban":0,"betrayed":-1,"xp":[0,0,0,0,0,0,0,0,0],"due":[0,0,0,0,0,0,0,0,0],"seals":0,"charms":0,"buff":0,"cargo":[],"hunt":-1,"won":false,"day":-1,"income":0,"work":0,"seq":0}
static func hall(i):return 8 if i==3 else 7
static func seat(c,i):
	return c.zone==ZONES[i] and (c.site==hall(i) or (c.site<0 and Vector2(c.x,c.y).distance_to(X.point(c.zone,hall(i)))<=2.8))
static func shop(c):
	if c.site>=0:return X.kind(c.zone,c.site) in ["Cidade","Vila"]
	var pos=Vector2(c.x,c.y)
	return pos.distance_to(STALL)<=2.85 or pos.distance_to(X.point(c.zone,0))<=2.8
static func level(s,i):return mini(10,1+int(s.xp[i])/5)
static func price(z,i,epoch):
	var base=BASE[i]
	return maxi(2,roundi(base*(.8+((3*z+5*i+epoch)%9)*.06)))
static func offer(z,i,epoch):return maxi(1,int(price(z,i,epoch)*.6))
static func destination(z,epoch):return (z+1+epoch%9)%10
static func bounty(epoch):return 1+epoch%9
static func threshold(i):return 1+i/3
static func refresh(s,now):
	if s.day!=now/86400:
		s.day=now/86400
		s.income=0
		s.work=0
static func income(p,n):
	if p.guild.income+n>BUDGET:return false
	p.guild.income+=n
	p.coin+=n
	return true
static func exam(i):
	return ["Fera local","Fera local","Fera local","Ao ar livre","Masmorra ou chefe","Ao ar livre","Masmorra ou chefe","Chefe"][i]
static func victory(p,z,site):
	var s=p.guild
	if s.trial>=0 and ZONES[s.trial]==z:
		var valid=true
		if s.trial in [3,5]:valid=site<0
		if s.trial in [4,6]:valid=site>=0 and X.battle(z,site)
		if s.trial==7:valid=site>=0 and X.kind(z,site)=="Chefe"
		if valid:s.proof=mini(3,s.proof+1)
	if s.school>=0 and ZONES[s.school]==z:s.merit=mini(99999,s.merit+(3 if site>=0 else 1))
	if s.hunt==z:s.won=true
static func school(c,p,op,i,now):
	var s=p.guild
	if i<0 or i>=8:return "Escola inválida"
	if op=="trial":
		if s.school>=0 or s.trial>=0:return "Resolva a filiação atual"
		if now<s.ban:return "Aguarde %d s para outra prova"%(s.ban-now)
		if p.level<i*3 or p.living.rep<0:return "Confira nível e fama"
		s.trial=i
		s.proof=0
		return ""
	if op=="cancel":
		if s.trial!=i:return "Sem prova nesta escola"
		s.trial=-1
		s.proof=0
		return ""
	if not seat(c,i):return "Vá até a sede da escola"
	if op=="enter":
		if s.school>=0 or s.trial!=i or s.proof<threshold(i) or p.living.rep<0:return "Complete a prova e recupere sua fama"
		s.school=i
		s.trial=-1
		s.rank=0
		s.merit=0
		s.proof=0
		return ""
	if s.school!=i:return "Sede de outra escola"
	match op:
		"rise":
			var need=2*(s.rank+1)
			if s.rank>=8 or s.merit<need:return "Mérito insuficiente ou grau máximo"
			s.merit-=need
			s.rank+=1
		"learn":
			if s.rank<1 or s.merit<2 or ART[i] in s.arts:return "Requer grau externo, 2 méritos e técnica inédita"
			s.merit-=2
			s.arts.append(ART[i])
		"leave","betray":
			if op=="betray":
				if s.rank<2:return "Acesso aos arquivos exige grau interno"
				s.betrayed=i
				L.trust(p.living,-8)
				p.spirit.essence+=4
			s.ban=now+(1800 if op=="betray" else 120)
			s.school=-1
			s.rank=0
			s.merit=0
		_:return "Escolha inválida"
	return ""
static func work(c,p,i,now):
	var s=p.guild
	var epoch=now/CYCLE
	var lv=level(s,i)
	var d=p.life
	if s.due[i]>now:return "Aguarde %d s"%(s.due[i]-now)
	if s.work>=60:return "Limite diário de 60 trabalhos"
	var rare=randi_range(1,100)<=5+lv*2
	match i:
		0:
			if d.herb<2 or p.coin<1:return "Faltam ervas ou pedras"
			d.herb-=2
			p.coin-=1
			d.pills+=2 if rare else 1
		1:
			if p.ore<3 or p.coin<2 or p.asc.bag.size()+int(p.asc.has("sale"))>=20:return "Confira mochila, pedras e minérios"
			p.coin-=2
			Asc.craft(p,maxi(0,c.zone-1))
			var it=p.asc.bag.back()
			it.atk+=lv/3
			it.hp+=lv
			it.maker=p.get("alias","Artesão")
		2,3:
			var mat=1 if i==2 else 0
			if B.amount(p,mat)<1 or p.qi<2:return "Falta material ou Qi"
			p.qi-=2
			B.change(p,mat,-1)
			if i==2:s.seals+=1+int(rare)
			else:s.charms+=2+lv/3
		4:
			var j=d.jade
			if j.pet<0 or d.herb<1 or j.pets[j.pet][1]>=30:return "Selecione uma fera com vínculo abaixo de 30"
			d.herb-=1
			j.pets[j.pet][1]=mini(30,j.pets[j.pet][1]+1+lv/4)
		5,6:
			if c.site>=0 or p.coin<2:return "Trabalhe ao ar livre com 2 pedras"
			p.coin-=2
			B.change(p,i-5,(2 if i==5 else 1)+lv/5)
			if rare:
				if i==5:d.jade.rare+=1
				else:p.asc.gems[maxi(c.zone-1,0)]+=1
		7:
			if not shop(c) or s.cargo.size() or d.herb<2 or p.coin<2:return "Na loja, leve 2 ervas e 2 pedras sem outra carga"
			d.herb-=2
			p.coin-=2
			var to=destination(c.zone,epoch)
			s.cargo=[to,now+45,7+lv+offer(to,0,epoch),c.zone]
			return ""
		8:
			if s.hunt>=0:return "Conclua a caçada anterior"
			s.hunt=bounty(epoch)
			s.won=false
			return ""
	s.xp[i]+=1
	s.work+=1
	s.due[i]=now+maxi(4,15-lv) if i in [5,6] else now+3
	return ""
static func trade(c,p,op,i,now,epoch):
	var s=p.guild
	if not shop(c):return "Aproxime-se do balcão ou entre na vila"
	if op in ["collect","receive"] and s.work>=60:return "Limite diário de trabalhos"
	if op=="receive":
		if not s.cargo.size() or s.cargo[0]!=c.zone or now<s.cargo[1]:return "Confira destino e horário da carga"
		if not income(p,s.cargo[2]):return "Limite de pagamentos hoje"
		s.cargo=[]
		s.xp[7]+=1
		s.work+=1
		return ""
	if op=="collect":
		if not s.won or s.hunt<0:return "Cace na região contratada"
		if not income(p,6+level(s,8)):return "Limite de pagamentos hoje"
		s.won=false
		s.hunt=-1
		s.xp[8]+=1
		s.work+=1
		return ""
	if epoch!=now/CYCLE:return "A cotação mudou"
	if op=="buy":
		var cost=price(c.zone,i,epoch)
		if p.coin<cost:return "Pedras insuficientes"
		p.coin-=cost
		B.change(p,i,1)
	elif op=="sell":
		if B.amount(p,i)<1:return "Sem estoque"
		if not income(p,offer(c.zone,i,epoch)):return "Limite de pagamentos hoje"
		B.change(p,i,-1)
	else:return "Ação inválida"
	return ""
static func act(c,p,op,i,now,epoch):
	var s=p.guild
	if i<0 or i>=9:return "Índice inválido"
	refresh(s,now)
	var msg=""
	if op=="work":
		if i>=7 and epoch!=now/CYCLE:return "Contrato expirado"
		msg=work(c,p,i,now)
	elif op=="charm":
		if not s.charms or s.buff>now:return "Requer talismã e efeito anterior encerrado"
		s.charms-=1
		s.buff=now+60
	elif op=="seal":
		if s.seals<1 or p.qi>=p.cap:return "Requer selo e espaço para Qi"
		s.seals-=1
		p.qi=mini(p.cap,p.qi+4+level(s,2))
	elif op in ["buy","sell","receive","collect"]:msg=trade(c,p,op,i,now,epoch)
	else:msg=school(c,p,op,i,now)
	if msg=="":
		s.seq+=1
		p.life.coin=p.coin
		p.life.ore=p.ore
	return msg
