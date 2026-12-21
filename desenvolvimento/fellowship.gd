extends RefCounted
const X=preload("res://expedition.gd")
const RANGE=24.
const NAMES={"group":"Grupo","friend":"Amizade","mentor":"Mentoria","duel":"Duelo"}
const WILD=[5,7,9]
const JOURNAL=16
var grace={}
var invite_number=0
var squad_number=1000000
static func init(p):
	if p.has("circle"):return
	p.circle={"uid":Crypto.new().generate_random_bytes(12).hex_encode(),"friends":{},"master":"","students":{},"taught":0,"lesson":0,"partners":0,"rescues":0,"jail":0,"reward":0,"log":[]}
static func record(p,msg):
	var log=p.circle.log
	log.push_front([int(Time.get_unix_time_from_system()),msg])
	if log.size()>JOURNAL:log.pop_back()
static func journal(old,p):
	if not p.has("circle") or old.is_empty():return
	var change=[]
	for key in ["coin","ore","wins","karma"]:
		var delta=p.get(key,0)-old.get(key,0)
		if delta:change.append("%+d %s"%[delta,{"coin":"pedras","ore":"minério","wins":"vitórias","karma":"karma"}[key]])
	if p.has("listing")!=old.has("listing"):change.append("Reserva aberta" if p.has("listing") else "Reserva encerrada")
	if change.size():record(p," · ".join(change))
static func distance(a,b):
	if a.zone!=b.zone or a.site!=b.site:return INF
	return Vector2(a.x,a.y).distance_to(Vector2(b.x,b.y))
static func territory(c,wars,now):
	if not c.zone or c.site>=0:return 0
	var pos=Vector2(c.x,c.y)
	if pos.distance_to(X.C)<6. or pos.distance_to(X.point(c.zone,0))<5.:return 0
	if c.zone<=wars.size():
		var w=wars[c.zone-1]
		if w.rival!="" and now>=w.start and now<w.start+3600:return 1
	return 2 if c.zone in WILD else 0
static func eligible(c,wars,now):
	return c.get("network",false) and c.hero.level>=9 and not c.hero.rest and c.hero.circle.jail<=now and territory(c,wars,now)>0 and not c.get("fly",false) and c.get("health",100)>0
static func lawful(a,b,wars,now):
	return eligible(a,wars,now) and eligible(b,wars,now) and a.wild and b.wild and distance(a,b)<=4. and not (a.team and a.team==b.team)
static func guardian(attacker,target,clients,wars,now):
	if not target.team or target.hero.karma<0:return target
	var nearest=4.01
	var choice=target
	for peer in clients.values():
		if peer.team!=target.team or peer.id==target.id or peer.play or not peer.inside or peer.get("protect",0)<=now:continue
		if peer.hero.karma<0 or not lawful(attacker,peer,wars,now):continue
		var d=distance(target,peer)
		if d<nearest:
			nearest=d
			choice=peer
	return choice
static func connect_pair(a,b,what,an,bn,now):
	var x=a.circle
	var y=b.circle
	if what=="friend":
		if x.friends.has(y.uid) or x.friends.size()>=32 or y.friends.size()>=32:return false
		x.friends[y.uid]=bn
		y.friends[x.uid]=an
	elif what=="mentor":
		if a.level<b.level+9 or y.master!="" or x.students.size()>=3:return false
		x.students[y.uid]=bn
		y.master=x.uid
		y.teacher=an
	elif what=="teach":
		if y.master!=x.uid or not x.students.has(y.uid) or x.taught>now or y.lesson>now:return false
		x.taught=now+900
		y.lesson=now+900
		a.spirit.wisdom+=1
		b.spirit.essence+=2
	else:return false
	var label="Aula" if what=="teach" else NAMES[what]
	record(a,label+" · "+bn)
	record(b,label+" · "+an)
	return true
static func unlink(p,q):
	var a=p.circle
	var b=q.circle
	if a.master==b.uid:
		a.master=""
		a.teacher=""
		b.students.erase(a.uid)
	elif b.master==a.uid:
		b.master=""
		b.teacher=""
		a.students.erase(b.uid)
	elif a.friends.has(b.uid):
		a.friends.erase(b.uid)
		b.friends.erase(a.uid)
	else:return false
	record(p,"Vínculo encerrado")
	record(q,"Vínculo encerrado")
	return true
func invite(a,b,what,now):
	if b.get("inv",{}).get("until",0)>now:return false
	invite_number+=1
	b.inv={"from":a.id,"kind":what,"until":now+30,"id":invite_number}
	return true
func join(a,b,clients):
	if b.team:return false
	if not a.team:
		squad_number+=1
		a.team=squad_number
	var count=0
	for peer in clients.values():
		if peer.team==a.team:count+=1
	if count>=4:return false
	b.team=a.team
	return true
func pause(c,now):
	if not c.get("network",false) or not c.inside or c.play:return
	var saved={"expires":now+50}
	for k in ["zone","site","stage","x","y","health","revive","recover","force_left","spent","healing","team","strike","block_cd","cooldown","trip","immune","route_at","last_cast"]:
		if c.has(k):saved[k]=c[k]
	grace[c.key]=saved
func resume(c,clients,now):
	var save=grace.get(c.key,{})
	grace.erase(c.key)
	if not save.size() or save.expires<=now or c.hero.rest:return
	if save.team:
		var count=0
		for peer in clients.values():
			if peer.team==save.team:count+=1
		if not count or count>=4:save.team=0
	for k in save:
		if k!="expires":c[k]=save[k]
	c.spawned=true
static func verdict(attacker,defender,win,now):
	if win not in [0,1]:return
	var champion=attacker if win==0 else defender
	var defeated=defender if win==0 else attacker
	if win==0 and defender.karma>=0:
		attacker.karma=mini(-1,attacker.karma-1)
		record(attacker,"Agressão · procurado")
	else:
		if defeated.karma<0:
			defeated.circle.jail=now+300
			defeated.karma=0
			record(defeated,"Custódia · PvP suspenso por 5 min")
		elif win==1:
			attacker.karma=-1
			record(attacker,"Agressão repelida · procurado")
		if champion.circle.reward<=now and champion.karma>=0:
			champion.circle.reward=now+900
			champion.coin+=3
			champion.life.coin=champion.coin
			champion.circle.rescues+=1
			champion.karma+=1
			record(champion,"Proteção · recompensa")
	champion.wins+=1
static func nearby(c,rows):
	var out=[]
	var origin=Vector2(c.x,c.y)
	for r in rows:
		if r[10]==c.zone and r[23]==c.site and origin.distance_squared_to(Vector2(r[2],r[3]))<=RANGE*RANGE:out.append(r)
	if out.size()>16:
		out.sort_custom(func(a,b):return priority(a,c,origin)<priority(b,c,origin))
		out.resize(16)
	return out
static func priority(row,c,origin):
	if row[0]==c.id:return -2.
	if c.team and row[6]==c.team:return -1.
	return origin.distance_squared_to(Vector2(row[2],row[3]))
