extends SceneTree
const M=preload("res://martial.gd")
const Spirit=preload("res://spirit.gd")
const X=preload("res://expedition.gd")
const Atlas=preload("res://continent.gd")
const Rhythm=preload("res://rhythm.gd")
const Trail=preload("res://trail.gd")
const Dojo=preload("res://dojo.gd")
var listener=TCPServer.new()
var clients={}
var sessions={}
var games=[]
var lobby={}
var db=ConfigFile.new()
var war=ConfigFile.new()
var interval=0.0
var uid=0
var orders=preload("res://orders.gd").new()

func _initialize():
	if FileAccess.file_exists("user://heroes.cfg") and profiles.load("user://heroes.cfg")!=OK:
		push_error("Arquivo de personagens ilegível. Inicialização cancelada.")
		quit(1)
		return
	orders.load_from(profiles)
	load_lot()
	db.load("user://ranking.cfg")
	war.load("user://guerra.cfg")
	var cloud=OS.get_environment("JADE_DEPLOY")=="railway"
	var port=int(OS.get_environment("PORT")) if cloud else 8855
	if cloud and OS.get_environment("RAILWAY_VOLUME_MOUNT_PATH")!="/data":
		push_error("Volume persistente em /data obrigatório")
		quit(1)
		return
	var err=listener.listen(port,"0.0.0.0" if cloud else "127.0.0.1")
	if err!=OK: quit(1)
	print("ARENA READY")
func send(c,m):
	if c.ws.get_ready_state()==WebSocketPeer.STATE_OPEN: c.ws.send_text(JSON.stringify(m))
func table():
	var keys=Array(db.get_sections())
	keys.sort_custom(func(a,b): return db.get_value(a,"elo",1000)>db.get_value(b,"elo",1000))
	var out=[]
	for i in mini(keys.size(),3):
		out.append("%s %d"%[keys[i].left(5),db.get_value(keys[i],"elo",1000)])
	return "   •   ".join(out)
func pair(c,b):
	var sim=Dojo.new()
	sim.start(c.arm,b.arm,false,1,0,0)
	var match_data={"p":[c,b],"sim":sim,"tick":0.0,"rated":c.mode=="rank","time":0.0}
	match_data.raid=c.mode=="raid"
	match_data.wild=c.mode=="wild"
	if match_data.wild:
		for i in 2:
			var stats=match_data.p[i].hero
			sim.fighters[i].maxhp+=stats.level*2+stats.forge*3
			sim.fighters[i].hp=sim.fighters[i].maxhp
	if match_data.raid:
		match_data.pool=720
		match_data.lanes=[]
		for player in [c,b]:
			var lane=Dojo.new()
			lane.start(player.arm,3,true,9,0,0)
			lane.strength=player.hero.forge*2+player.hero.level/9
			lane.fighters[0].hp=180
			lane.fighters[0].maxhp=180
			lane.beast=true
			lane.countdown=2.3
			lane.fighters[1].maxhp=720
			lane.fighters[1].hp=720
			match_data.lanes.append(lane)
	games.append(match_data)
	for i in 2:
		var a=match_data.p[i]
		a.play=true
		a.room=""
		if match_data.raid: send(a,{"t":"start","a":a.arm,"b":3,"seat":0,"raid":true})
		else: send(a,{"t":"start","a":c.arm,"b":b.arm,"seat":i,"raid":false})
func display(key):
	return profiles.get_value(key,"hero",{}).get("alias","Jade "+key.left(5))
func handle(c,m):
	if not m is Dictionary: return
	if c.key=="":
		if m.get("t")=="status":
			send(c,{"t":"status","count":sessions.size(),"build":1308})
			return
		var token=m.get("ticket","")
		if m.get("t")!="auth" or m.get("v") not in [700.,800.] or not token is String or token.length()!=64:
			c.ws.close(1008)
			return
		var key=token.sha256_text()
		if m.get("recover",false)==true:
			var owner=""
			for id in profiles.get_sections():
				if profiles.get_value(id,"backup","")==key or profiles.get_value(id,"device","")==key:
					owner=id
					break
			if owner=="":
				c.ws.close(1008)
				return
			key=owner
		if sessions.has(key) and m.get("build") in [1307.,1308.]:
			c.ws.close(1013)
			return
		if sessions.has(key) or (not profiles.has_section(key) and profiles.get_sections().size()>=1500):
			c.ws.close(1008)
			return
		c.network=m.get("build") in [1307.,1308.] and m.v==800.
		c.guilds=c.network or (m.get("build")==1306. and m.v==800.)
		c.living=c.guilds or (m.get("build")==1305. and m.v==800.)
		c.duelist=c.living or (m.get("build")==1304. and m.v==800.)
		c.deep=c.duelist or (m.get("build")==1303. and m.v==800.)
		c.explore=c.deep or (m.get("build")==1302. and m.v==800.)
		if not c.deep and profiles.get_value(key,"hero",{}).get("level",0)>=90:
			send(c,{"t":"error","msg":"Atualize o jogo para acessar os reinos celestiais."})
			return
		c.site=-1
		c.stage=0
		c.continent=c.explore or (m.get("build")==1200. and m.v==800.)
		c.fluid=c.continent or (m.get("build")==1100. and m.v==800.)
		c.modern=m.get("build")==1000. or c.fluid
		c.protocol=int(m.v)
		c.key=key
		sessions[key]=1
		if not login(c):
			sessions.erase(key)
			c.key=""
			c.ws.close(1011)
			return
		if c.network:social_net.resume(c,clients,int(Time.get_unix_time_from_system()))
		else:social_net.grace.erase(c.key)
		c.score=db.get_value(key,"elo",1000)
		send(c,{"t":"hi","api":api if c.protocol==800 and identity_project!="" else "","linked":profiles.has_section_key(key,"uid"),"score":c.score,"name":display(key),"top":table(),"war":[war.get_value("score","1",0),war.get_value("score","2",0),war.get_value("score","3",0)]})
	elif m.get("t")=="identity" and c.protocol==800:identify(c,m)
	elif m.get("t")=="backup" and not c.play and c.room=="":
		if Time.get_ticks_msec()<c.next_write:return
		c.next_write=Time.get_ticks_msec()+2000
		var backup=m.get("digest","")
		if not backup is String or backup.length()!=64 or not backup.is_valid_hex_number():return
		var old=profiles.get_value(c.key,"backup","")
		profiles.set_value(c.key,"backup",backup)
		if persist(c,c.hero):send(c,{"t":"backup"})
		else:profiles.set_value(c.key,"backup",old)
	elif m.get("t")=="ranks":
		if Time.get_ticks_msec()<c.next_rank:return
		c.next_rank=Time.get_ticks_msec()+3000
		var tops=[]
		for field in ["level","wins","boss","forge","coin","karma"]:
			var best=-1
			var tag=""
			for account in profiles.get_sections():
				var value=profiles.get_value(account,"hero",{}).get(field,0)
				if value>best:
					best=value
					tag=display(account)
			tops.append([tag,best])
		send(c,{"t":"ranks","tops":tops,"top":table()})
	elif m.get("t")=="nine" and c.protocol==800 and not c.play and c.room=="":relics(c,m)
	elif m.get("t")=="social":social(c,m)
	elif m.get("t")=="market" and c.protocol==800 and not c.play and c.room=="":bazaar(c,m)
	elif m.get("t")=="order" and c.protocol==800 and not c.play and c.room=="":
		if Time.get_ticks_msec()<c.get("next_order",0):return
		c.next_order=Time.get_ticks_msec()+350
		var label=m.get("name","")
		var index=m.get("i",0.)
		var op=m.get("op","")
		if not label is String or not op is String or typeof(index)!=TYPE_FLOAT or not is_finite(index) or index<0 or index>=12:return
		if op!="view":
			var p=c.hero.duplicate(true)
			var msg=orders.apply(c.key,p,op,label.to_upper(),int(index),int(Time.get_unix_time_from_system()))
			if msg!="":send(c,{"t":"notice","msg":msg})
			else:
				var saved=profiles.encode_to_text()
				orders.write(profiles)
				if not persist(c,p):
					profiles.clear()
					profiles.parse(saved)
					orders.load_from(profiles)
		send(c,{"t":"order","data":orders.view(c.key)})
	elif m.get("t")=="name" and c.protocol==800 and not c.play and c.room=="":
		if Time.get_ticks_msec()<c.next_write:return
		c.next_write=Time.get_ticks_msec()+500
		var label=m.get("name","")
		if c.hero.has("alias") or not label is String or label.length()<3 or label.length()>12 or not label.is_valid_ascii_identifier() or "_" in label:
			send(c,{"t":"notice","msg":"Use de 3 a 12 letras e números, sem acentos. Comece por letra."})
			return
		for id in profiles.get_sections():
			if display(id).to_lower()==label.to_lower():
				send(c,{"t":"notice","msg":"Nome já usado."})
				return
		var p=c.hero.duplicate(true)
		p.alias=label
		persist(c,p)
	elif m.get("t")=="life" and c.protocol==800 and not c.play and c.room=="":
		if Time.get_ticks_msec()<c.next_write:return
		var ix=m.get("i",0.)
		var op=m.get("op","")
		if typeof(ix)!=TYPE_FLOAT or not is_finite(ix) or ix<0 or ix>59 or floor(ix)!=ix or not op is String:return
		c.next_write=Time.get_ticks_msec()+200
		if op in ["guardian","npc","boss","vault"]:
			challenge(c,op,int(ix))
			return
		var p=c.hero.duplicate(true)
		if not c.deep and (op in Spirit.ACTIONS or (op=="advance" and p.level>=89)):return
		if op=="gather" and c.get("site",-1)>=0:return
		if op=="gather" and c.inside and c.zone:
			var patch=frontier.area(frontier.sector(c))
			if patch.harvest>Time.get_ticks_msec()/1000.:
				send(c,{"t":"notice","msg":"Aguarde a renovação da área"})
				return
		var count=p.life.collected
		var notice=preload("res://pilgrim.gd").new().run(p,op,int(ix))
		if p.life.collected>count and c.inside and c.zone:frontier.area(frontier.sector(c)).harvest=Time.get_ticks_msec()/1000.+8
		if orders.member.has(c.key):
			var home=orders.houses[orders.member[c.key]]
			if home.active:
				if op=="rest" and p.rest:p.retreat_bonus=home.build[11]
				if op=="meditate" and p.cool>c.hero.cool:p.qi=mini(p.cap,p.qi+home.build[1])
				if op=="feed" and p.life.herb<c.hero.life.herb:p.life.herb+=mini(home.build[6],c.hero.life.herb-p.life.herb)
		if p.life.collected>count and orders.member.has(c.key):
			var house=orders.houses[orders.member[c.key]]
			if house.active:
				p.life.herb+=house.build[2]
				p.coin+=house.lands.size()+house.build[4]
				p.ore+=house.build[3]/3
		if persist(c,p) and notice!="":send(c,{"t":"notice","msg":notice})
	elif m.get("t")=="action" and not c.play and c.room=="":
		if Time.get_ticks_msec()>=c.next_write:
			c.next_write=Time.get_ticks_msec()+150
			act(c,m)
	elif m.get("t")=="queue" and not c.play and c.room=="":
		var kind=m.get("mode")
		var code=m.get("room","")
		if c.get("network",false) and c.inside:return
		if kind not in ["rank","friend","raid","duo","trio"] or not code is String: return
		if kind=="friend" and (code.length()!=5 or not code.is_valid_int()): return
		if c.hero.rest>0:
			send(c,{"t":"error","msg":"Encerre o retiro antes de lutar."})
			return
		c.sect=c.hero.sect
		c.mode=kind
		c.room=kind+code if kind=="friend" else kind
		c.arm=c.hero.weapon
		if kind in ["duo","trio"]:
			team_queue(c,2 if kind=="duo" else 3)
			return
		if kind=="rank":
			c.queued_at=Time.get_ticks_msec()
			ranked.append(c)
			return
		if lobby.has(c.room):
			var b=lobby[c.room]
			if teams.has(c.room):teams[c.room].erase(c)
			lobby.erase(c.room)
			pair(b,c)
		else: lobby[c.room]=c
	elif m.get("t")=="cast" and c.has("duel"):
		if m.get("i") in [0.,1.,2.,3.,4.]:c.duel.jade.cast(int(m.i))
	elif m.get("t")=="move" and c.play:
		for k in ["x","y","b"]:
			if typeof(m.get(k))!=TYPE_FLOAT or not is_finite(m[k]): return
		c.motion=Vector2(m.x,m.y).limit_length()
		c.mask=(c.mask&6)|(int(m.b)&15)
		c.silence=0
func _process(dt):
	if listener.is_connection_available() and clients.size()<32:
		var socket=listener.take_connection()
		var ws=WebSocketPeer.new()
		ws.inbound_buffer_size=8192
		ws.max_queued_packets=48
		if ws.accept_stream(socket)==OK:
			uid+=1
			clients[uid]={"next_rank":0,"next_write":0,"zone":0,"wild":false,"id":uid,"inside":false,"team":0,"x":uid%12,"y":uid%8,"next_chat":0,"next_step":0,"ws":ws,"key":"","score":1000,"room":"","mode":"","sect":0,"play":false,"arm":0,"motion":Vector2.ZERO,"mask":0,"silence":0.0,"idle":0.0,"ping":0.0,"socket":socket,"rate":0.0}
	for id in clients.keys():
		var c=clients[id]
		c.ws.poll()
		c.idle+=dt
		c.silence+=dt
		c.ping+=dt
		c.rate=maxf(0,c.rate-dt*65)
		if c.ping>5:
			send(c,{"t":"ping"})
			c.ping=0
		if c.idle>18 or (c.key=="" and c.idle>6) or c.ws.get_ready_state()==WebSocketPeer.STATE_CLOSED:
			if teams.has(c.room):teams[c.room].erase(c)
			ranked.erase(c)
			lobby.erase(c.room)
			social_net.pause(c,int(Time.get_unix_time_from_system()))
			sessions.erase(c.key)
			c.ws.close()
			clients.erase(id)
			continue
		while c.ws.get_available_packet_count()>0:
			var packet=c.ws.get_packet()
			c.rate+=1
			if packet.size()>5500 or c.rate>80:
				c.ws.close(1008)
				break
			c.idle=0
			var request=JSON.parse_string(packet.get_string_from_utf8())
			if packet.size()<=512 or (request is Dictionary and request.get("t")=="identity"):handle(c,request)
	match_ranked()
	plaza(dt)
	interval=minf(.25,interval+dt)
	while interval>=1.0/60:
		interval-=1.0/60
		for game in games.duplicate(): advance(game)
	return false
func advance(game):
	if game.has("pve"):
		adventure(game)
		return
	if game.has("members"):
		team_step(game)
		return
	if game.raid:
		raid_step(game)
		return
	var s=game.sim
	for i in 2:
		var c=game.p[i]
		if c.ws.get_ready_state()!=WebSocketPeer.STATE_OPEN: s.ended=1-i
		s.intent[i]=c.motion if c.silence<.35 else Vector2.ZERO
		s.pressed[i]=c.mask
		c.mask=(c.mask&9) if c.silence<.16 else 0
	s.step(1.0/60)
	if s.clock>=120: s.ended=2
	game.tick+=1
	if int(game.tick)%3!=0 and s.ended<0: return
	if s.ended in [0,1] and game.wild and game.p[0].get("network",false):
		var a=game.p[0]
		var b=game.p[1]
		var attacker=a.hero.duplicate(true)
		var defender=b.hero.duplicate(true)
		Net.verdict(attacker,defender,s.ended,int(Time.get_unix_time_from_system()))
		pair_save(a,b,attacker,defender)
	var frames=[]
	for f in s.fighters:
		var v=f.duplicate()
		for key in ["dir","drift","p"]: v[key]=[v[key].x,v[key].y]
		frames.append(v)
	for i in 2:
		var c=game.p[i]
		if s.ended>=0:
			c.play=false
			if game.rated and s.ended==i:award(c,false)
			if game.wild and s.ended==i and not c.get("network",false):
				var prize=c.hero.duplicate(true)
				if game.p[1-i].hero.karma<0:
					prize.karma+=1
					prize.coin+=3
				else:prize.karma-=1
				prize.wins+=1
				persist(c,prize)
			if game.rated and s.ended!=2:
				c.score=maxi(0,c.score+(16 if s.ended==i else -16))
				db.set_value(c.key,"elo",c.score)
				if s.ended==i and c.sect>0 and c.sect!=game.p[1-i].sect:
					var faction=str(c.sect)
					war.set_value("score",faction,war.get_value("score",faction,0)+1)
					war.save("user://guerra.cfg")
		send(c,{"t":"state","f":frames,"wait":s.countdown,"end":s.ended,"score":c.score})
	if s.ended>=0:
		if game.rated: db.save("user://ranking.cfg")
		games.erase(game)

func raid_step(game):
	var connected=true
	for i in 2:
		var c=game.p[i]
		var lane=game.lanes[i]
		if c.ws.get_ready_state()!=WebSocketPeer.STATE_OPEN: connected=false
		if lane.fighters[0].hp<=0: continue
		lane.intent[0]=c.motion if c.silence<.35 else Vector2.ZERO
		lane.pressed[0]=c.mask
		c.mask=(c.mask&9) if c.silence<.16 else 0
		lane.fighters[1].hp=game.pool
		lane.step(1.0/60)
		game.pool=lane.fighters[1].hp
	game.time+=1.0/60
	game.tick+=1
	var outcome=-1
	if game.pool<=0: outcome=0
	elif not connected or game.time>=122 or (game.lanes[0].fighters[0].hp<=0 and game.lanes[1].fighters[0].hp<=0): outcome=1
	if int(game.tick)%3!=0 and outcome<0: return
	for i in 2:
		var c=game.p[i]
		var lane=game.lanes[i]
		lane.fighters[1].hp=game.pool
		var frames=[]
		for f in lane.fighters:
			var frame=f.duplicate()
			for key in ["dir","drift","p"]: frame[key]=[frame[key].x,frame[key].y]
			frames.append(frame)
		if outcome==0:award(c,true)
		if outcome>=0: c.play=false
		send(c,{"t":"state","f":frames,"wait":lane.countdown,"end":outcome,"score":c.score,"ally":game.lanes[1-i].fighters[0].hp})
	if outcome>=0: games.erase(game)

var profiles=ConfigFile.new()
func persist(c,p):
	var old=profiles.get_value(c.key,"hero",{})
	Net.journal(old,p)
	profiles.set_value(c.key,"hero",p)
	if profiles.save("user://heroes.next")!=OK or DirAccess.open("user://").rename("heroes.next","heroes.cfg")!=OK:
		profiles.set_value(c.key,"hero",old)
		send(c,{"t":"error","msg":"Não foi possível salvar no servidor."})
		return false
	vault.dirty=true
	c.hero=p
	send(c,{"t":"hero","data":p})
	return true
func login(c):
	var p=profiles.get_value(c.key,"hero",{}).duplicate(true)
	if p.is_empty():
		var root=preload("res://cultivation.gd").new().birth()
		p={"root":root.kind,"elements":root.elements,"level":0,"qi":0,"coin":10,"sect":0,"weapon":0,"rest":0,"karma":0,"wins":0,"forge":0,"ore":0,"boss":0,"dao":[0,0,0,0,0,0,0,0,0,0,0,0,0]}
	if c.protocol==800:
		Asc.init(p)
		Trail.init(p)
		if not p.has("atlas"):p.atlas={"flags":0,"epoch":-1}
		if c.explore:
			X.init(p)
			for zone in 10:p.journeys.known[zone]|=(p.atlas.flags>>(4*zone))&15
		preload("res://pilgrim.gd").new().run(p)
		if c.deep:Spirit.init(p)
		if c.duelist:M.init(p)
		if c.living:L.init(p)
		if c.guilds:G.init(p)
		if c.network:Net.init(p)
	if not p.has("sales"):p.sales=[]
	if not p.has("offer"):p.offer=""
	if not p.has("mining"):p.mining=0
	if not p.has("friends"):p.friends=[]
	return persist(c,p)
func award(c,raid_win):
	var p=c.hero.duplicate(true)
	p.coin+=25 if raid_win else 5
	p.ore+=3 if raid_win else 1
	p.wins+=1
	p.dao[mini(1,p.weapon)]+=1
	if raid_win:
		p.boss+=1
		p.karma+=1
	persist(c,p)
func act(c,m):
	var p=c.hero.duplicate(true)
	var now=int(Time.get_unix_time_from_system())
	match m.get("action",""):
		"rest":
			if p.has("life"):preload("res://pilgrim.gd").new().run(p,"rest")
			elif p.rest==0:p.rest=now
			else:
				p.qi+=clampi(now-p.rest,0,28800)/10
				p.rest=0
				while p.level<89 and p.qi>=100+p.level*12:
					p.qi-=100+p.level*12
					p.level+=1
		"weapon":p.weapon=(p.weapon+1)%6
		"forge":
			if p.coin<5 or p.ore<2 or p.forge>=10:return
			p.coin-=5
			p.ore-=2
			p.forge+=1
		"join":
			if p.sect!=0 or m.get("id") not in [1.,2.,3.]:return
			p.sect=int(m.id)
		_:return
	persist(c,p)

var frontier=preload("res://frontier.gd").new()
var last_legacy=0.
var sync=0.
func companion(p):
	if not p.has("life") or p.life.jade.pet<0:return []
	var k=p.life.jade.pet
	var a=p.life.jade.pets[k]
	return [k,a[1]/10,a[2],p.get("mount",false)]
const L=preload("res://living.gd")
var village=L.new()
const G=preload("res://guilds.gd")
func guild_action(c,m):
	if not c.get("guilds",false) or c.hero.rest or c.get("health",100)<=0 or c.get("fly",false):return
	var tick=Time.get_ticks_msec()
	var op=m.get("action")
	var timer="board_due" if op=="board" else "guild_due"
	if tick<c.get(timer,0):return
	c[timer]=tick+100 if op=="board" else tick+180
	var index=m.get("i")
	if not op is String or typeof(index)!=TYPE_FLOAT or not is_finite(index) or index<0 or index>=9 or floor(index)!=index:return
	var i=int(index)
	var now=int(Time.get_unix_time_from_system())
	var epoch=now/G.CYCLE
	if op=="board":
		if i>=8:return
		var rows=[]
		for id in profiles.get_sections():
			var s=profiles.get_value(id,"hero",{}).get("guild",{})
			if s.get("school",-1)==i:rows.append([display(id),s.rank,s.merit,id==c.key])
		rows.sort_custom(func(a,b):return a[1]>b[1] if a[1]!=b[1] else a[2]>b[2] if a[2]!=b[2] else a[0]<b[0])
		var pos=-1
		for j in rows.size():
			if rows[j][3]:pos=j+1
		if rows.size() and rows[0][1]==8:rows[0][1]=9
		send(c,{"t":"guild","school":i,"board":rows.slice(0,3),"position":pos})
		return
	if m.get("seq")!=c.hero.guild.seq or m.get("zone")!=c.zone or m.get("epoch")!=epoch:
		send(c,{"t":"notice","msg":"Dados alterados • confira e tente de novo"})
		return
	var p=c.hero.duplicate(true)
	var msg=G.act(c,p,op,i,now,epoch)
	if msg!="":
		send(c,{"t":"notice","msg":msg})
		return
	if persist(c,p):
		var note={"enter":"Juramento aceito","learn":"Técnica disponível no Arsenal","rise":"Promoção conquistada","trial":"Prova iniciada","betray":"Arquivos roubados • −8 de fama","leave":"Vínculo encerrado","charm":"Talismã ativo por 60 s","receive":"Carga entregue","collect":"Contrato pago"}.get(op,"Registro atualizado")
		if op=="work":note=["Elixir preparado",Asc.title(p.asc.bag.back()) if i==1 else "","Formação pronta","Talismãs criados","Vínculo fortalecido","Colheita feita","Mineração concluída","Caravana enviada","Contrato registrado"][i]
		send(c,{"t":"notice","msg":note})
func pulse_action(c,m):
	if not c.living or c.hero.rest or c.get("health",100)<=0 or c.get("fly",false):return
	var now=Time.get_ticks_msec()
	if now<c.next_write:return
	c.next_write=now+300
	var time=Time.get_unix_time_from_system()
	var epoch=int(time)/L.CYCLE
	var z=c.zone
	var choice=m.get("choice")
	var id=m.get("npc")
	if m.get("zone")!=z or m.get("epoch")!=epoch or typeof(choice)!=TYPE_FLOAT or choice not in [0.,1.,2.]:return
	if typeof(id)!=TYPE_FLOAT or not is_finite(id) or id< -2 or id>6 or floor(id)!=id:return
	var at=Vector2(c.x,c.y)
	var p=c.hero.duplicate(true)
	var note=""
	var portal=false
	if id==-2 and c.site<0:note=L.tame(p,z,epoch)
	elif id==-1:
		if L.kind(z,epoch)==4 and choice==0:
			if c.site<0 and at.distance_to(L.spot(z,epoch))<=3. and L.entry(p.living,z,epoch)[1]<0:
				place_bid(c,m,epoch)
			return
		note=L.resolve(p,z,c.site,epoch,at,int(choice))
		portal=L.kind(z,epoch)==3 and c.site<0 and choice==0
	elif id>=0 and c.site<0:note=village.talk(p,z,int(id),int(choice),time,at)
	if note=="":
		send(c,{"t":"notice","msg":"Confira a distância e os requisitos no Mundo"})
		return
	if id==-1 and int(choice)==0 and L.entry(p.living,z,epoch)[1]==1:
		var count=village.crowd(z,epoch)
		if count[1]>count[3]:
			X.pay(p,2)
			note+=" • +2 pedras de apoio"
	if not persist(c,p):return
	if portal:land_at(c,3,X.gate_pos(z,3))
	if id==-1 and L.entry(p.living,z,epoch)[1]>0:village.crowd(z,epoch)[int(choice)+1]+=1
	send(c,{"t":"notice","msg":note})
func plaza(dt):
	for c in clients.values():
		if not c.inside or c.play or c.protocol!=800:continue
		c.dash=maxf(0,c.get("dash",0.)-dt)
		c.cooldown=maxf(0,c.get("cooldown",0.)-dt)
		c.velocity=c.get("velocity",0.)-dt*12.
		c.alt=maxf(0.,c.get("alt",0.)+c.velocity*dt)
		if c.alt==0:c.velocity=0.
		if c.get("fly",false):
			c.alt=c.get("ceiling",1.7)
			c.velocity=0.
		if c.get("fluid",false):
			var active=Time.get_ticks_msec()<c.get("until",0)
			if not c.hero.rest and c.get("health",100)>0 and (active or c.dash>0):
				var velocity=c.evade*9. if c.dash>0 else c.walk*Rhythm.rate(c.hero.get("mount",false),c.get("fly",false))
				if c.explore and c.dash<=0:velocity=c.walk*X.rate(c.zone,c.site,Vector2(c.x,c.y),c.hero,c.get("fly",false),c.get("run",false))
				var dest=Vector2(c.x,c.y)+velocity*minf(dt,.1)
				var point=Atlas.bounds(dest) if c.continent else Rhythm.clamp_point(dest)
				if c.explore:point=X.slide(c.zone,c.site,Vector2(c.x,c.y),dest,c.get("fly",false))
				if c.continent and c.site<0:
					var i=X.step_gate(c.zone,point) if c.explore else Atlas.gate(c.zone,point)
					if i>=0 and Time.get_ticks_msec()>=c.get("route_at",0):
						c.route_at=Time.get_ticks_msec()+500
						var z=Atlas.neighbor(c.zone,i)
						var save=c.hero.duplicate(true)
						save.trail.zone=z
						if z==1 and save.trail.step<=1:save.trail.step=2
						if persist(c,save):
							Rhythm.clear(c)
							c.zone=z
							c.wild=false
							point-=Atlas.DIR[i]*((X.HALF if c.explore else Atlas.HALF)*2.-Vector2.ONE*2.)
							send(c,{"t":"notice","msg":"Chegada • "+Trail.STOPS[z]})
				c.x=point.x
				c.y=point.y
		elif not c.hero.rest and Time.get_ticks_msec()<c.get("until",0):
			var delta=c.walk*minf(.1,dt)*(9. if c.dash>0 else (5. if c.get("fly",false) else (4. if c.hero.get("mount",false) else 3.)))
			c.x=clampf(c.x+delta.x,0.,11.)
			c.y=clampf(c.y+delta.y,0.,7.)
	sync+=dt
	if sync<.062:return
	sync=0.
	var now=Time.get_ticks_msec()/1000.
	frontier.tick(clients,now)
	settle()
	var epoch=int(Time.get_unix_time_from_system())
	if epoch>=next_sync:
		next_sync=epoch+1
		network_sync(epoch)
		vault.tick(epoch)
	var slow=now-last_legacy>=.195
	if slow:last_legacy=now
	var rows=[]
	for c in clients.values():
		if not c.get("inside",false) or c.play:continue
		rows.append([c.id,display(c.key),c.x,c.y,c.hero.level,c.hero.sect,c.team,c.score,c.hero.weapon,c.hero.offer,c.zone,c.wild,c.hero.karma,c.hero.get("life",{}).get("look",[]),c.get("alt",0.),c.get("dash",0.),c.get("fly",false),companion(c.hero),maxf(0.,c.get("anim_until",0.)-now),maxf(0.,c.get("guard_until",0.)-now),c.get("style",""),c.get("health",100),c.get("ack",0),c.get("site",-1),c.get("stage",0),c.get("run",false),M.weapon(c.hero),c.get("art_id",-1),c.get("pack",0)])
	for c in clients.values():
		if c.get("inside",false) and not c.play and (slow or c.get("fluid",false)):
			var visible=Net.nearby(c,rows) if c.get("network",false) else rows.filter(func(r):return r[23]==c.get("site",-1) and (r[23]<0 or r[10]==c.zone) and (not clients[r[0]].get("network",false) or (r[10]==c.zone and Vector2(c.x,c.y).distance_to(Vector2(r[2],r[3]))<=Net.RANGE)))
			send(c,{"t":"plaza","pulse":village.frame(c,frontier) if c.get("living",false) else [],"field":frontier.field(c),"encounter":frontier.snap(c,now),"list":visible,"id":c.id,"bid":lot(),"left":seconds_left()})
func social(c,m):
	if c.play or c.room!="":return
	var op=m.get("op","")
	if op=="enter":
		c.until=0
		c.inside=true
		if c.get("modern",false) and c.protocol==800 and not c.has("spawned"):
			c.spawned=true
			Trail.destination(c,c.hero.trail.zone)
		return
	if not c.inside:return
	if op=="circle":
		circle_act(c,m)
		return
	if op=="guild":
		guild_action(c,m)
		return
	if op=="pulse":
		pulse_action(c,m)
		return
	if op in ["arm","bind","lock","art"]:
		if not c.duelist or c.hero.rest or c.get("health",100)<=0:return
		if op=="lock":
			if c.zone and X.battle(c.zone,c.site):
				c.target=-1 if c.get("target",-1)>=0 else frontier.sector(c)
			return
		var slot=m.get("slot",0.)
		if typeof(slot)!=TYPE_FLOAT or not is_finite(slot) or floor(slot)!=slot or slot<0 or slot>3:return
		if op=="art":
			if not c.zone or not X.battle(c.zone,c.site):return
			c.cast_slot=int(slot)
		else:
			var id=m.get("index")
			if typeof(id)!=TYPE_FLOAT or not is_finite(id) or floor(id)!=id or id<0 or id>99:return
			var now=Time.get_ticks_msec()
			if now<c.next_write:return
			if c.get("strike",0.)>now/1000. or c.get("charge",-1.)>=0:
				send(c,{"t":"notice","msg":"Termine o ataque antes de equipar"})
				return
			c.next_write=now+220
			var updated=c.hero.duplicate(true)
			if M.equip(updated,op,int(id),int(slot)):
				if persist(c,updated):send(c,{"t":"notice","msg":"Equipado • "+(M.WEAPONS[int(id)] if op=="arm" else M.title(int(id)))})
			else:send(c,{"t":"notice","msg":"Técnica ainda bloqueada"})
			return
	if c.explore:
		if op in ["explore","return","tunnel","warp","height"]:
			explore_action(c,op,m)
			return
		if op in ["walk","travel"]:return
		if c.site>=0 and op not in ["art","leave","move","chat","strike","bolt","release","guard","windup","cancel","heal","group","guide","bless"]:return
		if c.site>=0 and not X.battle(c.zone,c.site) and op in ["strike","bolt","release","guard","windup"]:return
	var target=clients.get(int(m.to)) if typeof(m.get("to"))==TYPE_FLOAT else null
	if target!=null and (not target.inside or target.play):target=null
	if op in ["group","friend","challenge","wild"] and (c.get("network",false) or (target!=null and target.get("network",false))):
		note(c,"Use o painel Social")
		return
	if op in ["buy","offer","friend","mine","bid"]:
		if Time.get_ticks_msec()<c.next_write:return
		c.next_write=Time.get_ticks_msec()+150
	if op=="discover" and c.get("continent",false):
		if Time.get_ticks_msec()<c.next_write:return
		c.next_write=Time.get_ticks_msec()+400
		var saved=c.hero.duplicate(true)
		var note=Atlas.visit(c,saved,int(Time.get_unix_time_from_system()))
		if c.explore and note!="":
			var idx=X.near(c.zone,Vector2(c.x,c.y))
			if idx>=0:
				if not X.known(saved,c.zone,idx):Spirit.discover(saved,c.zone,idx)
				saved.journeys.known[c.zone]|=1<<idx
		if note!="" and (saved==c.hero or persist(c,saved)):send(c,{"t":"notice","msg":note})
		return
	if op in ["route","guide","bless","spring","shrine"]:
		if c.protocol!=800 or not c.get("modern",false) or Time.get_ticks_msec()<c.get("route_at",0):return
		c.route_at=Time.get_ticks_msec()+300
		var p=c.hero.duplicate(true)
		if op=="route":
			var z=m.get("zone")
			if typeof(z)!=TYPE_FLOAT or not is_finite(z) or z<0 or z>=10 or floor(z)!=z:return
			if p.rest or c.get("health",100)<=0:
				send(c,{"t":"notice","msg":"Encerre o retiro ou aguarde a recuperação"})
				return
			p.trail.zone=int(z)
			if z==1 and p.trail.step<=1:p.trail.step=2
			if persist(c,p):
				Rhythm.clear(c)
				Trail.destination(c,int(z))
			return
		var msg=Trail.act(c,p,op,int(Time.get_unix_time_from_system()))
		if p!=c.hero:
			if not persist(c,p):return
			if op=="spring":c.health=100
		if msg!="":send(c,{"t":"notice","msg":msg})
		return
	match op:
		"bid":place_bid(c,m)
		"mine","offer","buy":market(c,target,op,m)
		"wild":
			if not c.hero.rest:c.wild=not c.wild
		"challenge":
			if target==null or target.id==c.id or not target.wild or not c.wild or c.zone!=target.zone or c.site!=target.site or target.room!="" or c.hero.rest or target.hero.rest:return
			for peer in [c,target]:
				peer.mode="wild"
				peer.arm=peer.hero.weapon
				peer.inside=false
				peer.wild=false
				peer.team=0
			pair(c,target)
		"travel":
			c.wild=false
			c.zone=(c.zone+1)%(10 if c.protocol==800 else 6)
			c.x=5
			c.y=4
		"leave":
			Rhythm.clear(c)
			c.wild=false
			c.inside=false
			c.team=0
		"windup","guard","cancel":
			if op=="guard" and c.get("block_cd",0.)>Time.get_ticks_msec()/1000.:return
			if c.get("fluid",false):Rhythm.prep(c,op,Time.get_ticks_msec()/1000.)
		"strike","bolt","heal","release","art":
			if op=="release" and not c.get("fluid",false):return
			if c.protocol!=800:return
			var winners=frontier.act(c,op,clients,Time.get_ticks_msec()/1000.)
			for player in winners:
				var spoils=player.hero.duplicate(true)
				spoils.coin+=5+c.zone*2
				spoils.ore+=1
				spoils.dao[spoils.life.journey.focus]+=2
				spoils.wins+=1
				if player.get("network",false) and player.team and winners.any(func(ally):return ally.id!=player.id and ally.team==player.team):
					spoils.circle.partners+=1
					spoils.spirit.essence+=1
				if player.get("duelist",false):
					var weapon=M.weapon(spoils)
					spoils.martial.mastery[weapon]=mini(50,spoils.martial.mastery[weapon]+1)
				if spoils.has("spirit"):
					spoils.spirit.essence+=1
					spoils.spirit.wisdom+=1
					spoils.qi=mini(spoils.cap,spoils.qi+4+c.zone)
				if player.get("site",-1)>=0:spoils.journeys.won[c.zone]|=1<<player.site
				elif spoils.has("trail"):Trail.hunt(spoils,c.zone)
				if orders.member.has(player.key):spoils.dao[spoils.life.journey.focus]+=orders.houses[orders.member[player.key]].build[7]
				if not spoils.has("asc"):continue
				var area=frontier.area(frontier.sector(c))
				if player.get("guilds",false):G.victory(spoils,c.zone,player.site)
				if player.get("living",false):L.victory(spoils,c.zone,frontier.sector(c),area,int(Time.get_unix_time_from_system())/L.CYCLE)
				spoils.asc.gems[c.zone-1]+=1+int(area.elite)
				if area.event==1:spoils.coin+=10
				if area.event==2:spoils.ore+=3
				if area.event==3:spoils.asc.gems[c.zone-1]+=2
				spoils.life.coin=spoils.coin
				spoils.life.ore=spoils.ore
				spoils.life.journey.xp=spoils.dao.duplicate()
				var war_hit=orders.hunt(player.key,c.zone-1,int(Time.get_unix_time_from_system()))
				var saved=profiles.encode_to_text() if war_hit else ""
				if war_hit:orders.write(profiles)
				if persist(player,spoils):
					send(player,{"t":"notice","msg":"Fera vencida • "+Asc.STONES[c.zone-1]+(" • guerra" if war_hit else "")})
				elif war_hit:
					profiles.clear()
					profiles.parse(saved)
					orders.load_from(profiles)
		"fly":
			if c.protocol!=800 or c.hero.rest:return
			if c.hero.level<9:
				send(c,{"t":"notice","msg":"Voo de espada • alcance o Fluxo de Qi"})
				return
			if c.explore and c.get("fly",false) and X.blocked(c.zone,-1,Vector2(c.x,c.y)):
				send(c,{"t":"notice","msg":"Pouse em terreno livre"})
				return
			c.ceiling=1.7
			c.fly=not c.get("fly",false)
		"move":
			if c.protocol!=800 or c.hero.rest:return
			if typeof(m.get("x"))!=TYPE_FLOAT or typeof(m.get("y"))!=TYPE_FLOAT:return
			var vec=Vector2(m.x,m.y)
			if not vec.is_finite() or vec.length()>1.01:return
			if c.get("modern",false) and c.hero.trail.step==0 and vec.length()>.25 and Time.get_ticks_msec()>=c.get("guide_at",0):
				c.guide_at=Time.get_ticks_msec()+1500
				var moved=c.hero.duplicate(true)
				moved.trail.step=2 if c.zone==1 else 1
				persist(c,moved)
			c.walk=vec.limit_length()
			c.run=c.explore and m.get("run")==true
			if c.fluid and typeof(m.get("seq"))==TYPE_FLOAT and m.seq>=0 and m.seq<100000000:c.ack=int(m.seq)
			c.until=Time.get_ticks_msec()+320
			if m.get("jump")==true and c.get("alt",0.)==0:c.velocity=5.
			if m.get("roll")==true and c.get("cooldown",0.)==0:
				if c.fluid:
					c.evade=vec.normalized() if vec.length()>.1 else Vector2.DOWN
					c.dash=Rhythm.DASH
					c.charge=-1.
					c.anim_until=0.
					c.cooldown=Rhythm.DASH_CD
					c.guard_until=0.
				else:
					c.dash=.35
					c.cooldown=1.8
		"walk":
			if c.hero.rest or Time.get_ticks_msec()<c.next_step:return
			c.next_step=Time.get_ticks_msec()+140
			match m.get("dir",""):
				"up":c.y=maxi(0,c.y-1)
				"down":c.y=mini(7,c.y+1)
				"left":c.x=maxi(0,c.x-1)
				"right":c.x=mini(11,c.x+1)
		"group":
			if c.team:
				c.team=0
				return
			if target==null or target==c:return
			var group=target.team if target.team else target.id
			var size=0
			for peer in clients.values():
				if peer.team==group:size+=1
			if size>=4:return
			c.team=group
			target.team=group
		"friend":
			if target==null or target==c:return
			var p=c.hero.duplicate(true)
			var tag=target.key.left(5)
			if tag in p.friends:p.friends.erase(tag)
			elif p.friends.size()<32:p.friends.append(tag)
			persist(c,p)
		"chat":
			var msg=m.get("text","")
			if not msg is String or msg.is_empty() or msg.length()>72 or Time.get_ticks_msec()<c.next_chat:return
			c.next_chat=Time.get_ticks_msec()+1200
			var mode=m.get("channel","")
			for peer in clients.values():
				if not peer.inside or peer.play:continue
				match mode:
					"Global":pass
					"Região":
						if c.zone!=peer.zone:continue
					"Seita":
						if orders.member.has(c.key) or orders.member.has(peer.key):
							if orders.member.get(c.key,"")!=orders.member.get(peer.key,""):continue
						elif not c.hero.sect or peer.hero.sect!=c.hero.sect:continue
					"Grupo":
						if not c.team or c.team!=peer.team:continue
					"Privado":
						if target==null or peer.id not in [target.id,c.id]:continue
					_:continue
				send(peer,{"t":"chat","line":"["+mode+"] "+display(c.key)+" • "+msg.strip_escapes()})

func market(c,target,op,m):
	var p=c.hero.duplicate(true)
	if op=="mine":
		var now=int(Time.get_unix_time_from_system())
		if now<p.mining or p.rest:return
		p.mining=now+90
		p.ore+=1+int(c.zone>=4 and p.level>=9)
		persist(c,p)
	elif op=="offer":
		if p.offer!="":
			p.ore+=1
			p.offer=""
		elif p.ore>0:
			p.ore-=1
			p.offer=Crypto.new().generate_random_bytes(12).hex_encode()
		else:return
		persist(c,p)
	elif op=="buy" and target!=null and target.id!=c.id:
		var seller=target.hero.duplicate(true)
		if p.coin<4 or seller.offer=="" or seller.offer!=m.get("offer"):return
		p.coin-=4
		p.ore+=1
		seller.coin+=3
		seller.offer=""
		p.sales.push_front("Compra • 1 minério por 4 pedras")
		seller.sales.push_front("Venda • +3 pedras após taxa")
		if p.sales.size()>12:p.sales.pop_back()
		if seller.sales.size()>12:seller.sales.pop_back()
		Net.journal(target.hero,seller)
		profiles.set_value(target.key,"hero",seller)
		if persist(c,p):
			target.hero=seller
			send(target,{"t":"hero","data":seller})
		else:profiles.set_value(target.key,"hero",target.hero)

var teams={}
func team_queue(c,size):
	var key="squad"+str(size)
	c.room=key
	if not teams.has(key):teams[key]=[]
	var line=teams[key]
	line.append(c)
	if line.size()<size*2:return
	var match_data={"members":line,"lanes":[],"tick":0,"size_each":size}
	for i in size:
		var sim=Dojo.new()
		var a=line[i]
		var b=line[i+size]
		sim.start(a.arm,b.arm,false,1,0,0)
		match_data.lanes.append(sim)
		for peer in [a,b]:
			peer.play=true
			peer.room=""
			send(peer,{"t":"start","a":a.arm,"b":b.arm,"seat":0 if peer.id==a.id else 1,"raid":false})
	teams.erase(key)
	games.append(match_data)
func team_step(game):
	var n=game.size_each
	var score=[0,0]
	var done=true
	game.tick+=1
	for i in n:
		var s=game.lanes[i]
		if s.ended<0:
			for k in 2:
				var c=game.members[i+k*n]
				if c.ws.get_ready_state()!=WebSocketPeer.STATE_OPEN:s.ended=1-k
				s.intent[k]=c.motion if c.silence<.35 else Vector2.ZERO
				s.pressed[k]=c.mask
				c.mask=(c.mask&9) if c.silence<.16 else 0
			s.step(1./60)
			if s.clock>=100:s.ended=2
		if s.ended<0:done=false
		elif s.ended<2:score[s.ended]+=1
	if game.tick%4!=0 and not done:return
	var result=-1
	if done:result=2 if score[0]==score[1] else int(score[1]>score[0])
	for i in n:
		var s=game.lanes[i]
		var frames=[]
		for fighter in s.fighters:
			var frame=fighter.duplicate()
			for k in ["p","drift","dir"]:frame[k]=[frame[k].x,frame[k].y]
			frames.append(frame)
		for k in 2:
			var c=game.members[i+k*n]
			if done:c.play=false
			send(c,{"t":"state","f":frames,"wait":s.countdown,"end":result,"score":c.score,"team":score,"waiting":s.ended>=0})
	if done:games.erase(game)

var high=""
var price=0
var deadline=0
func lot():return price
func seconds_left():return maxi(0,deadline-int(Time.get_unix_time_from_system()))
func load_lot():
	for id in profiles.get_sections():
		if profiles.get_value(id,"bid",0)>0:
			high=id
			price=profiles.get_value(id,"bid")
			deadline=profiles.get_value(id,"deadline")
			return
func notify_balance(id):
	for peer in clients.values():
		if peer.key==id:
			peer.hero=profiles.get_value(id,"hero").duplicate(true)
			send(peer,{"t":"hero","data":peer.hero})
func place_bid(c,m,epoch=-1):
	if m.get("price")!=price or c.key==high or c.hero.coin<price+2 or (price and seconds_left()==0):return
	var buyer=c.hero.duplicate(true)
	var previous={}
	if high!="":
		previous=profiles.get_value(high,"hero")
		var refund=previous.duplicate(true)
		refund.coin+=price
		if refund.has("life"):refund.life.coin=refund.coin
		Net.journal(previous,refund)
		profiles.set_value(high,"hero",refund)
		profiles.set_value(high,"bid",0)
	var until=deadline if price else int(Time.get_unix_time_from_system())+60
	buyer.coin-=price+2
	if buyer.has("life"):buyer.life.coin=buyer.coin
	if epoch>=0:buyer.living.book[str(c.zone)]=[epoch,1,0]
	profiles.set_value(c.key,"bid",price+2)
	profiles.set_value(c.key,"deadline",until)
	if not persist(c,buyer):
		profiles.set_value(c.key,"bid",0)
		if high!="":
			profiles.set_value(high,"hero",previous)
			profiles.set_value(high,"bid",price)
		return
	if high!="":notify_balance(high)
	if epoch>=0:village.crowd(c.zone,epoch)[1]+=1
	high=c.key
	price+=2
	deadline=until
func settle():
	if high=="" or seconds_left()>0:return
	var prev=profiles.get_value(high,"hero")
	var winner=prev.duplicate(true)
	winner.ore+=5
	if winner.has("life"):winner.life.ore=winner.ore
	winner.sales.push_front("Leilão • 5 minérios por %d pedras"%price)
	if winner.sales.size()>12:winner.sales.pop_back()
	Net.journal(prev,winner)
	profiles.set_value(high,"hero",winner)
	vault.dirty=true
	profiles.set_value(high,"bid",0)
	if profiles.save("user://heroes.next")!=OK or DirAccess.open("user://").rename("heroes.next","heroes.cfg")!=OK:
		profiles.set_value(high,"hero",prev)
		profiles.set_value(high,"bid",price)
		return
	notify_balance(high)
	high=""
	price=0
	deadline=0

func challenge(c,kind,i):
	if c.hero.rest or c.inside or i>5:return
	if kind=="vault" and (i>2 or c.hero.level/9<i):
		send(c,{"t":"notice","msg":"Reino insuficiente"})
		return
	if kind=="boss" and c.hero.level/9<i:
		send(c,{"t":"notice","msg":"Avance de reino para entrar."})
		return
	if kind=="npc" and i==5 and c.hero.life.jade.cup>Time.get_unix_time_from_system():
		send(c,{"t":"notice","msg":"Aguarde o próximo torneio."})
		return
	var p=c.hero.duplicate(true)
	var model=preload("res://pilgrim.gd").new()
	model.run(p)
	model.battle(p,kind,i)
	if not persist(c,p.duplicate(true)):
		model.finish_battle(p,false)
		return
	c.play=true
	c.duel=model
	c.mask=0
	c.motion=Vector2.ZERO
	games.append({"pve":true,"player":c,"tick":0})
	send(c,{"t":"start","a":p.weapon,"b":model.sim.fighters[1].kind,"seat":0,"raid":model.beast,"pve":true})

func adventure(game):
	var c=game.player
	var model=c.duel
	var s=model.sim
	var online=c.ws.get_ready_state()==WebSocketPeer.STATE_OPEN
	if not online:s.ended=1
	else:
		s.intent[0]=c.motion if c.silence<.35 else Vector2.ZERO
		s.pressed[0]=c.mask
		c.mask=(c.mask&9) if c.silence<.16 else 0
		model.jade.tick(1./60)
		s.step(1./60)
		if s.clock>=180:s.ended=2
	game.tick+=1
	if game.tick%3!=0 and s.ended<0:return
	var frames=[]
	for f in s.fighters:
		var v=f.duplicate()
		for key in ["dir","drift","p"]:v[key]=[v[key].x,v[key].y]
		frames.append(v)
	if s.ended>=0:
		var p=c.hero.duplicate(true)
		model.finish_battle(p,s.ended==0)
		if model.opponent=="vault":
			var i=model.vault
			p.asc.depth[i]=p.asc.depth[i]+1 if s.ended==0 else 0
			if p.asc.depth[i]>=3:
				p.asc.depth[i]=0
				p.asc.clears+=1
				p.asc.gems[i*3+2]+=3
				p.coin+=30*(i+1)
				p.ore+=5
		if s.ended==0 or model.opponent=="vault":persist(c,p)
		c.play=false
		c.erase("duel")
		games.erase(game)
	if online:send(c,{"t":"state","f":frames,"wait":s.countdown,"end":s.ended,"score":c.score,"skills":model.jade.cd})

const Bazaar=preload("res://bazaar.gd")
func bazaar(c,m):
	var op=m.get("op","")
	var timer="view_market" if op=="view" else "next_market"
	if Time.get_ticks_msec()<c.get(timer,0):return
	c[timer]=Time.get_ticks_msec()+(100 if op=="view" else 400)
	var item=m.get("i",0.)
	var cost=m.get("price",2.)
	if typeof(item)!=TYPE_FLOAT or typeof(cost)!=TYPE_FLOAT or not is_finite(item) or not is_finite(cost) or item!=floor(item) or cost!=floor(cost) or item<0 or item>=9 or cost<2 or cost>10000:return
	var p=c.hero.duplicate(true)
	var ok=false
	var other=""
	var old={}
	match op:
		"sell","buy":ok=Bazaar.post(p,int(item),int(cost),op=="buy")
		"cancel":ok=Bazaar.cancel(p)
		"counter":
			if not c.get("guilds",false):return
			for id in profiles.get_sections():
				if id==c.key:continue
				var ad=profiles.get_value(id,"hero",{}).get("listing",{})
				if ad.has("token") and ad.token==m.get("token") and ad.item==item:
					ok=Bazaar.counter(p,ad,int(cost))
					break
		"accept":
			for id in profiles.get_sections():
				if id==c.key:continue
				old=profiles.get_value(id,"hero",{})
				if not old.has("listing") or old.listing.token!=m.get("token") or old.listing.item!=item:continue
				if old.listing.has("reply") and not c.get("guilds",false):continue
				var pending=old.duplicate(true)
				ok=Bazaar.exchange(pending,p,m.get("token"))
				if ok:
					other=id
					Net.journal(old,pending)
					profiles.set_value(id,"hero",pending)
				break
		"view":pass
		_:return
	if ok:
		p.life.coin=p.coin
		if persist(c,p):
			if other!="":notify_balance(other)
		elif other!="":profiles.set_value(other,"hero",old)
	elif op!="view":send(c,{"t":"notice","msg":"Confira saldo, estoque e disponibilidade da oferta"})
	var rows=[]
	for id in profiles.get_sections():
		if id==c.key:continue
		var ad=profiles.get_value(id,"hero",{}).get("listing",{})
		if not ad.is_empty() and ad.item==int(item):
			if ad.has("reply"):
				if not c.get("guilds",false) or c.hero.get("listing",{}).get("token")!=ad.reply:continue
				rows.push_front([display(id),ad.price,ad.buy,ad.token,true])
			elif rows.size()<32:rows.append([display(id),ad.price,ad.buy,ad.token])
			if rows.size()>32:rows.resize(32)
	send(c,{"t":"market","rows":rows,"item":item})

const Identity=preload("res://identity.gd")
var api=OS.get_environment("JADE_FIREBASE_WEB_KEY")
var identity_project=OS.get_environment("JADE_FIREBASE_PROJECT")
func identify(c,m):
	if c.get("checking",false) or c.play or c.inside or c.room!="":return
	if api=="" or identity_project=="" or Time.get_ticks_msec()<c.get("next_id",0):
		send(c,{"t":"notice","msg":"Tente novamente em alguns segundos."})
		return
	var token=m.get("token","")
	if not token is String or token.length()>5000 or not m.get("link") is bool:return
	c.next_id=Time.get_ticks_msec()+4000
	if not Identity.belongs(token,identity_project):
		send(c,{"t":"identity","msg":"Credencial inválida para este projeto."})
		return
	c.checking=true
	var req=HTTPRequest.new()
	root.add_child(req)
	req.timeout=10
	req.max_redirects=0
	req.body_size_limit=32768
	var result={}
	if req.request(Identity.URL+"lookup?key="+api.uri_encode(),["Content-Type: application/json"],HTTPClient.METHOD_POST,JSON.stringify({"idToken":token}))==OK:
		var reply=await req.request_completed
		if reply[0]==HTTPRequest.RESULT_SUCCESS and reply[1]==200:result=JSON.parse_string(reply[3].get_string_from_utf8())
	req.queue_free()
	c.checking=false
	if not clients.has(c.id) or c.play or c.inside or c.room!="":return
	var external=Identity.verified(result)
	var owner=Identity.resolve(profiles,c.key,external,m.link)
	if owner=="" or (owner!=c.key and sessions.has(owner)):
		send(c,{"t":"identity","msg":"Confira a verificação, o vínculo e se há outra sessão aberta."})
		return
	if owner==c.key:
		var old=profiles.get_value(owner,"uid","")
		profiles.set_value(owner,"uid",external)
		if persist(c,c.hero):
			send(c,{"t":"identity","linked":true,"msg":"Personagem vinculado."})
		else:
			if old=="":profiles.erase_section_key(owner,"uid")
			else:profiles.set_value(owner,"uid",old)
		return
	var device=Crypto.new().generate_random_bytes(32).hex_encode()
	var prior=profiles.get_value(owner,"device","")
	profiles.set_value(owner,"device",device.sha256_text())
	if not persist(c,c.hero):
		profiles.set_value(owner,"device",prior)
		return
	send(c,{"t":"identity","device":device})

const Asc=preload("res://ascension.gd")
var ranked=[]
func match_ranked():
	var now=Time.get_ticks_msec()
	while ranked.size()>1:
		var first=ranked[0]
		var best=null
		var gap=10000000
		for b in ranked:
			var diff=absi(first.score-b.score)
			if b.id!=first.id and diff<gap:
				best=b
				gap=diff
		var elapsed=now-first.queued_at
		if elapsed<20000 and gap>100+elapsed/50:return
		ranked.pop_front()
		ranked.erase(best)
		pair(first,best)

func relics(c,m):
	if Time.get_ticks_msec()<c.get("next_relic",0):return
	c.next_relic=Time.get_ticks_msec()+300
	var op=m.get("op","")
	var ix=m.get("i",0.)
	var price=m.get("price",1.)
	var to=m.get("to","")
	var token=m.get("id","")
	for n in [ix,price]:
		if typeof(n)!=TYPE_FLOAT or not is_finite(n) or floor(n)!=n or n<0 or n>10000:return
	if ix>46 or (ix>8 and op!="view") or not op is String or not to is String or not token is String:return
	var p=c.hero.duplicate(true)
	if op=="buy":
		var msg="Oferta indisponível • confira saldo e espaço"
		for key in profiles.get_sections():
			if key==c.key:continue
			var old=profiles.get_value(key,"hero",{})
			var ad=old.get("asc",{}).get("sale",{})
			if ad.is_empty() or ad.token!=token:continue
			var seller=old.duplicate(true)
			if Asc.exchange(seller,p,token,c.hero.get("alias","")):
				Net.journal(old,seller)
				profiles.set_value(key,"hero",seller)
				if persist(c,p):
					notify_balance(key)
					msg="Relíquia recebida"
				else:profiles.set_value(key,"hero",old)
			break
		send(c,{"t":"notice","msg":msg})
	elif op!="view":
		if op=="sell" and to!="":
			var valid=false
			for key in profiles.get_sections():
				if key!=c.key and profiles.get_value(key,"hero",{}).get("alias","")==to:valid=true
			if not valid:
				send(c,{"t":"notice","msg":"Digite o nome exato de outro jogador"})
				return
		var msg=Asc.change(p,op,int(ix),token,int(price),to,orders.houses.get(orders.member.get(c.key,""),{}))
		p.life.coin=p.coin
		p.life.ore=p.ore
		if p!=c.hero and not persist(c,p):return
		send(c,{"t":"notice","msg":msg})
	if op in ["view","buy"]:
		var rows=[]
		for key in profiles.get_sections():
			if key==c.key:continue
			var ad=profiles.get_value(key,"hero",{}).get("asc",{}).get("sale",{})
			if ad.is_empty() or ad.to not in ["",c.hero.get("alias","")]:continue
			rows.append([display(key),ad.price,ad.it,ad.token,ad.to!=""])
		send(c,{"t":"relics","rows":rows.slice(int(ix)*32,int(ix)*32+32)})

func land_at(c,i,v):
	Rhythm.clear(c)
	c.site=i
	c.stage=0
	c.x=v.x
	c.y=v.y
	c.alt=0.
	c.fly=false
	c.velocity=0.
	c.wild=false
	c.run=false
	c.walk=Vector2.ZERO
func explore_action(c,op,m):
	var now=Time.get_ticks_msec()
	if now<c.get("trip",0) or c.hero.rest or c.get("health",100)<=0:return
	c.trip=now+320
	var z=c.zone
	var at=Vector2(c.x,c.y)
	var i=c.site
	if op=="height":
		if c.get("fly",false):c.ceiling=clampf(c.get("ceiling",1.7)+(1.25 if m.get("up")==true else -1.25),1.7,8.)
		return
	if op=="tunnel":
		if i in [3,4] and X.done(c.hero,z,i) and at.distance_to(X.goal(z,i,2))<=1.7:
			land_at(c,-1,X.point(z,7-i))
		return
	if op=="return":
		if i>=0:land_at(c,-1,X.point(z,i))
		return
	if c.get("fly",false) or c.get("alt",0.)>.05:return
	if op=="warp":
		var target=m.get("zone")
		if i!=-1 or typeof(target)!=TYPE_FLOAT or not is_finite(target) or target<0 or target>=10 or floor(target)!=target:return
		if not X.known(c.hero,int(target),10):return
		var next=c.hero.duplicate(true)
		next.trail.zone=int(target)
		if target==1 and next.trail.step<=1:next.trail.step=2
		if persist(c,next):
			c.zone=int(target)
			land_at(c,-1,X.point(c.zone,10))
		return
	var p=c.hero.duplicate(true)
	if i<0:
		i=X.near(z,at)
		if i<0:return
		var category=X.kind(z,i)
		if category=="Masmorra" and i==6 and not X.done(p,z,5):
			send(c,{"t":"notice","msg":"Área proibida • conclua "+X.title(z,5)})
			return
		var fresh=not X.known(p,z,i)
		var notice=X.title(z,i)
		if i<4:
			var info=Atlas.visit(c,p,int(Time.get_unix_time_from_system()))
			if info!="":notice=info
		elif fresh:
			var reward=24 if category=="Segredo" else 8
			X.pay(p,reward)
			notice+="  +%d pedras"%reward
			if category=="Veio de Qi":
				p.qi=mini(p.cap,p.qi+25)
				notice+=" • Qi absorvido"
		if fresh:Spirit.discover(p,z,i)
		p.journeys.known[z]|=1<<i
		if p!=c.hero and not persist(c,p):return
		if category not in ["Segredo","Formação","Veio de Qi","Cume"]:land_at(c,i,X.gate_pos(z,i))
		send(c,{"t":"notice","msg":notice})
		return
	if X.done(p,z,i) or at.distance_to(X.goal(z,i,c.stage))>1.7:return
	if c.stage<2:
		c.stage+=1
		var msg="Selo ativado • %d/3"%c.stage
		if X.kind(z,i) in ["Cidade","Vila","Seita","Mosteiro"]:
			var clues=["Procure o jardim ao norte, além da estrada.","Um poço brilha no extremo leste.","Há uma lápide a oeste, além do cume.","Ao sul, a lua toca um cristal.","O arquivo fica a noroeste do centro."]
			msg=clues[(z+i)%5] if c.stage==1 else "Mestre • O cofre ao norte é seu. Procure o brilho dourado."
		send(c,{"t":"notice","msg":msg})
		return
	if X.battle(z,i) and not (p.journeys.won[z]&(1<<i)):
		send(c,{"t":"notice","msg":"Derrote o guardião para abrir o cofre"})
		return
	if p.has("spirit"):
		p.spirit.essence+=5 if X.battle(z,i) else 2
		p.spirit.wisdom+=3
	p.journeys.cleared[z]|=1<<i
	var reward=75 if X.battle(z,i) else 20
	X.pay(p,reward)
	if X.kind(z,i)=="Caverna":
		p.ore+=3
		p.life.ore=p.ore
	if persist(c,p):send(c,{"t":"notice","msg":"Expedição completa • +%d pedras"%reward})

const Net=preload("res://fellowship.gd")
var social_net=Net.new()
var vault=preload("res://vault.gd").new()
var next_sync=0
func note(c,msg):
	send(c,{"t":"notice","msg":msg})
func pair_save(a,b,p,q):
	var old=profiles.get_value(b.key,"hero")
	Net.journal(old,q)
	profiles.set_value(b.key,"hero",q)
	if not persist(a,p):
		profiles.set_value(b.key,"hero",old)
		return false
	b.hero=q
	send(b,{"t":"hero","data":q})
	return true
func network_sync(now):
	for key in social_net.grace.keys():
		if social_net.grace[key].expires<=now:social_net.grace.erase(key)
	for c in clients.values():
		if not c.get("network",false) or not c.inside or c.play:continue
		var inv=c.get("inv",{})
		var incoming=[]
		if inv.size():
			var who=clients.get(inv.from)
			if inv.until<=now or who==null or not who.inside or who.play:c.inv={}
			else:incoming=[inv.id,display(who.key),inv.kind,inv.until]
		var group=[]
		var present={}
		var links=c.hero.circle
		for b in clients.values():
			if not b.get("network",false) or not b.inside or b.play:continue
			var uid2=b.hero.circle.uid
			if c.team and c.team==b.team:group.append([b.id,display(b.key),b.zone,b.site,b.get("health",100),b.x,b.y])
			if links.friends.has(uid2) or links.master==uid2 or links.students.has(uid2):present[uid2]=[b.id,display(b.key),b.zone]
		if c.wild and not Net.eligible(c,orders.zones,now):c.wild=false
		if not c.wild or not c.team:c.protect=0
		send(c,{"t":"circle","protect":c.get("protect",0),"inv":incoming,"group":group,"present":present,"land":Net.territory(c,orders.zones,now),"tag":orders.member.get(c.key,"")})
func circle_act(c,m):
	if not c.get("network",false):return
	var now=int(Time.get_unix_time_from_system())
	var cmd=m.get("cmd")
	var tick=Time.get_ticks_msec()
	if not cmd is String or tick<c.get("circle_due",0):return
	c.circle_due=tick+100
	if cmd=="disconnect_link":
		var link=m.get("uid","")
		var links=c.hero.circle
		if not link is String or (link!=links.master and not links.students.has(link) and not links.friends.has(link)) or link=="":return
		for owner in profiles.get_sections():
			var old=profiles.get_value(owner,"hero",{})
			if old.get("circle",{}).get("uid")!=link:continue
			var left=c.hero.duplicate(true)
			var right=old.duplicate(true)
			if not Net.unlink(left,right):return
			profiles.set_value(owner,"hero",right)
			if persist(c,left):
				notify_balance(owner)
				note(c,"Vínculo encerrado")
			else:profiles.set_value(owner,"hero",old)
			return
		return
	if cmd=="ledger":
		if tick<c.get("book_due",0):return
		c.book_due=tick+1000
		var top_rows=[]
		var wanted=[]
		for id in profiles.get_sections():
			var h=profiles.get_value(id,"hero",{})
			if h.is_empty():continue
			var row=[display(id),h.level,h.wins,h.karma,h.get("circle",{}).get("rescues",0)]
			top_rows.append(row)
			if h.karma<0:wanted.append(row)
		top_rows.sort_custom(func(a,b):return a[1]>b[1] if a[1]!=b[1] else a[2]>b[2])
		wanted.sort_custom(func(a,b):return a[3]<b[3])
		send(c,{"t":"ledger","top":top_rows.slice(0,8),"wanted":wanted.slice(0,8),"wars":orders.zones})
		return
	if cmd=="protect":
		if not c.wild or not c.team or c.hero.karma<0 or not Net.eligible(c,orders.zones,now):
			note(c,"Requer grupo, PvP ativo e karma não negativo")
			return
		c.protect=0 if c.get("protect",0)>now else now+30
		note(c,"Proteção por 30 s • fique a até 4 passos" if c.protect else "Proteção encerrada")
		return
	if cmd=="exit":
		c.protect=0
		c.team=0
		note(c,"Você saiu do grupo")
		return
	if cmd=="flag":
		if not c.wild and not Net.eligible(c,orders.zones,now):
			note(c,"Requer nível 9, área aberta e fim da custódia")
			return
		c.wild=not c.wild
		note(c,"PvP aberto" if c.wild else "PvP desativado")
		return
	var id=m.get("to",-1.)
	if typeof(id)!=TYPE_FLOAT or not is_finite(id) or id!=floor(id) or absf(id)>2147483647:return
	var b=clients.get(int(id))
	var accepting=cmd in ["accept","decline"]
	if accepting:
		var inv=c.get("inv",{})
		if not inv.size() or m.get("nonce")!=inv.id or inv.until<=now:return
		c.inv={}
		if cmd=="decline":return
		b=clients.get(inv.from)
		cmd=inv.kind
	if b==null or b.id==c.id or not b.get("network",false) or b.play or not b.inside or b.room!="":
		note(c,"Jogador indisponível")
		return
	var dist=Net.distance(c,b)
	if cmd=="inspect":
		if dist>Net.RANGE:
			if c.hero.circle.friends.has(b.hero.circle.uid):note(c,"Use Convidar em Vínculos para reunir amigos distantes")
			else:note(c,"Aproxime-se para inspecionar")
			return
		var h=b.hero
		send(c,{"t":"inspect","id":b.id,"info":[display(b.key),h.level,M.weapon(h),h.wins,h.karma,orders.member.get(b.key,""),h.guild.school,h.guild.rank,h.martial.slots,h.circle.rescues,h.circle.uid]})
		return
	if cmd=="unlink" or cmd=="teach":
		if cmd=="teach" and (dist>5. or c.hero.rest or b.hero.rest):
			note(c,"Ensine a até 5 passos, fora do retiro")
			return
		var p=c.hero.duplicate(true)
		var q=b.hero.duplicate(true)
		var ok=Net.unlink(p,q) if cmd=="unlink" else Net.connect_pair(p,q,cmd,display(c.key),display(b.key),now)
		if not ok:
			note(c,"Confira o vínculo e o intervalo de 15 min")
			return
		if not pair_save(c,b,p,q):return
	elif cmd in Net.NAMES or cmd=="attack":
		if dist>Net.RANGE and not (cmd=="group" and c.hero.circle.friends.has(b.hero.circle.uid)):
			note(c,"Aproxime-se do jogador")
			return
		if not accepting and cmd!="attack":
			if tick<c.get("offer_due",0):return
			c.offer_due=tick+1500
			if cmd=="mentor" and (c.hero.level<b.hero.level+9 or b.hero.circle.master!="" or c.hero.circle.students.size()>=3):
				note(c,"Requer 9 níveis a mais, vaga e discípulo sem mestre")
				return
			if not social_net.invite(c,b,cmd,now):
				note(c,"O jogador já recebeu um convite")
				return
			note(c,"Convite enviado • 30 s")
			note(b,Net.NAMES[cmd]+" • abra Social para responder")
			return
		if cmd=="group":
			if not social_net.join(b,c,clients):
				note(c,"Grupo cheio ou já vinculado")
				return
		elif cmd in ["friend","mentor"]:
			var p=b.hero.duplicate(true)
			var q=c.hero.duplicate(true)
			if not Net.connect_pair(p,q,cmd,display(b.key),display(c.key),now):
				note(c,"Confira vagas, vínculos e diferença de 9 níveis")
				return
			if not pair_save(b,c,p,q):return
		else:
			if c.hero.rest or b.hero.rest or c.get("health",100)<=0 or b.get("health",100)<=0:return
			if cmd=="attack" and not Net.lawful(c,b,orders.zones,now):
				note(c,"Ambos com PvP ativo, fora do grupo, a até 4 passos")
				return
			if cmd=="attack":
				var guardian=Net.guardian(c,b,clients,orders.zones,now)
				if guardian.id!=b.id:
					note(b,display(guardian.key)+" assumiu a sua defesa")
					b=guardian
			for member in [c,b]:
				member.protect=0
				member.mode="wild" if cmd=="attack" else "friend"
				member.arm=member.hero.weapon
				member.inside=false
				member.wild=false
				member.team=0
				member.inv={}
			pair(c,b)
			return
	else:return
	for member in [c,b]:note(member,{"group":"Grupo formado","teach":"Aula concluída","friend":"Amizade confirmada","mentor":"Mentoria iniciada","unlink":"Vínculo encerrado"}.get(cmd,"Atualizado"))
