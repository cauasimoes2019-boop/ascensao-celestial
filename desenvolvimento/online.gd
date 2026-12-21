extends Node
const M=preload("res://martial.gd")
const VERSION=800
const REGIONS=["Praça das Lanternas","Floresta Espiritual","Montanhas Celestiais","Cidade Imperial","Ruínas Ancestrais","Abismo Demoníaco","Planícies Carmesins","Deserto das Almas","Oceano Espiritual","Pico dos Imortais"]
var flying=false
var encounter=[]
var field=[]
var province
const X=preload("res://expedition.gd")
var site=-1
var stage=0
var running=false
var enemy
var burst
var api=""
var linked=false
var account=preload("res://account.gd").new()
const PUBLIC_URL="wss://servidor-jade-production.up.railway.app"
var hero={}
var pve=false
var skills=[0,0,0,0,0]
var price=0
var left=0
var wild=false
var target_wild=false
var recovery=false
var pending_backup=""
var approval=""
var muted=false
func safeguard():
	if endpoint!=PUBLIC_URL or not active:return
	if approval!="backup":
		approval="backup"
		status="Toque de novo • substitui a chave anterior."
		return
	approval=""
	pending_backup=Crypto.new().generate_random_bytes(32).hex_encode()
	send({"t":"backup","digest":pending_backup.sha256_text()})
func recover():
	var data=DisplayServer.clipboard_get().strip_edges()
	if data.length()!=72 or not data.begins_with("JADE-07-") or not data.substr(8).is_valid_hex_number():
		status="Copie a chave privada antes de recuperar."
		return
	if approval!=data.sha256_text():
		approval=data.sha256_text()
		status="Confirme para trocar o perfil neste aparelho."
		return
	connect_server(PUBLIC_URL,data.substr(8))
func remember():
	var cfg=ConfigFile.new()
	cfg.load("user://portal.cfg")
	cfg.set_value(endpoint.sha256_text(),"ticket",ticket)
	cfg.set_value(endpoint.sha256_text(),"recover",recovery)
	cfg.set_value("remote","url",endpoint)
	if cfg.save("user://portal.next")!=OK or DirAccess.open("user://").rename("portal.next","portal.cfg")!=OK:
		status="Falha ao salvar o acesso."
		return false
	return true
var ranks=[]
var zone=0
var team=[]
var waiting=false
var ws=WebSocketPeer.new()
var g
var endpoint=""
var name_tag=""
var score=1000
var top=""
var status=""
var active=false
var logged=false
var queue=false
var clock=0.0
var war=[]
var ally=180
var ticket=""
var league=""
func bind(owner):
	g=owner
	var cfg=ConfigFile.new()
	cfg.load("user://portal.cfg")
	endpoint=cfg.get_value("remote","url",PUBLIC_URL)
	if endpoint=="" or endpoint.begins_with("ws://"):endpoint=PUBLIC_URL
var company=preload("res://company.gd").new()
var retries=0
var retry_in=-1.
func reconnect():
	var n=retries+1
	var dest=endpoint
	stop()
	g.change("online")
	g.gate.destination="plaza"
	endpoint=dest
	if n>5:
		g.gate.destination=""
		status="Reconexão interrompida. Tente novamente."
		return
	retries=n
	retry_in=minf(8.,pow(2.,n-1))
	status="Reconectando ao mundo   •   %d / 5"%n
func connect_server(url,restore=""):
	if retries>0:g.gate.destination=""
	stop()
	if not url.begins_with("wss://") and not (OS.has_feature("editor") and url.begins_with("ws://127.0.0.1:")):
		status="Use o endereço wss:// do servidor."
		return
	endpoint=url
	var cfg=ConfigFile.new()
	if FileAccess.file_exists("user://portal.cfg") and cfg.load("user://portal.cfg")!=OK:
		status="Acesso ilegível • restaure pela conta"
		if restore=="":return
	ticket=cfg.get_value(url.sha256_text(),"ticket","")
	recovery=cfg.get_value(url.sha256_text(),"recover",false)
	if restore!="":
		ticket=restore
		recovery=true
	elif ticket.is_empty():
		recovery=false
		ticket=Crypto.new().generate_random_bytes(32).hex_encode()
		cfg.set_value(url.sha256_text(),"ticket",ticket)
	if restore=="" and not remember():return
	ws=WebSocketPeer.new()
	active=ws.connect_to_url(url)==OK
	status="Conectando… O servidor pode levar até 1 min." if active else "Endereço indisponível"
	clock=0
func stop():
	company=preload("res://company.gd").new()
	retries=0
	retry_in=-1.
	if active: ws.close()
	active=false
	api=""
	linked=false
	account.clear()
	g.gate.order={}
	compass.hall=preload("res://pavilion.gd").new()
	g.gate.offers=[]
	compass.sheet=""
	compass.hold=-1
	compass.pin="shrine"
	encounter=[]
	g.gate.ads=[]
	g.gate.cursor=0
	g.gate.approval=""
	g.gate.open=false
	g.gate.page=0
	g.gate.pick=0
	pve=false
	roam=false
	approval=""
	pending_backup=""
	wild=false
	name_tag=""
	hero={}
	people=[]
	messages=[]
	selected=0
	ranks=[]
	zone=0
	league=""
	logged=false
	queue=false
	status=""
func send(m):
	if active and ws.get_ready_state()==WebSocketPeer.STATE_OPEN:
		ws.send_text(JSON.stringify(m))
func enqueue(mode,code=""):
	league=mode
	team=[]
	waiting=false
	send({"t":"queue","mode":mode,"room":code})
	queue=true
	status="Procurando rival…" if code=="" else "Aguardando na sala "+code
	if mode=="raid": status="Aguardando aliado para enfrentar a fera…"
func _process(dt):
	if retry_in>=0.:
		if g.scene!="online":
			stop()
			return
		retry_in-=dt
		if retry_in<=0.:
			var n=retries
			connect_server(endpoint)
			g.gate.destination="plaza"
			retries=n
			if not active:reconnect()
		return
	if not active: return
	ws.poll()
	clock+=dt
	if ws.get_ready_state()==WebSocketPeer.STATE_CLOSED or clock>(15 if name_tag!="" else 60):
		if (g.scene=="plaza" or retries>0) and (ws.get_ready_state()!=WebSocketPeer.STATE_CLOSED or ws.get_close_code() not in [1008,1011]):
			reconnect()
			return
		stop()
		g.menu()
		g.change("online")
		status="Servidor indisponível ou conexão encerrada."
		return
	if ws.get_ready_state()!=WebSocketPeer.STATE_OPEN: return
	if not logged:
		send({"t":"auth","v":VERSION,"build":1308,"ticket":ticket,"recover":recovery})
		logged=true
	while ws.get_available_packet_count()>0:
		clock=0
		var m=JSON.parse_string(ws.get_packet().get_string_from_utf8())
		if not m is Dictionary: continue
		match m.get("t",""):
			"backup":
				if pending_backup!="" and endpoint==PUBLIC_URL:
					if recovery:
						ticket=pending_backup
						remember()
					DisplayServer.clipboard_set("JADE-07-"+pending_backup)
					pending_backup=""
					status="Chave copiada. Guarde em local privado."
			"ranks":
				ranks=m.tops
				top=m.top
			"plaza":
				var next=m.get("encounter",[])
				encounter=next
				field=m.get("field",[])
				pulse=m.get("pulse",[])
				if pulse.size():compass.news.sync(self)
				people=m.list
				price=int(m.get("bid",0))
				left=int(m.get("left",0))
				local_id=int(m.id)
				for a in people:
					if a[0]==local_id and a.size()>11:
						compass.pos=Vector2(a[2],a[3])
						wild=a[11]
						flying=a.size()>16 and a[16]
					if a[0]==local_id:stage=int(a[24]) if a.size()>24 else 0
					var next_site=int(a[23]) if a.size()>23 else -1
					if a[0]==local_id and a.size()>10 and (zone!=int(a[10]) or site!=next_site or not is_instance_valid(province)):
						site=next_site
						zone=int(a[10])
						if g.scene=="plaza":
							clear_world()
							g.terrace.hide()
							g.land.hide()
							drive.zone=zone
							drive.site=site
							if site>=0:
								province=preload("res://interior.gd").new()
								province.make(g,zone,site)
							else:
								province=preload("res://province.gd").new()
								province.make(g,zone)
								if zone:compass.landmarks(g)
					if a[0]==local_id:drive.receive(self,a,next)
			"chat":
				if muted:continue
				messages.append(m.line)
				if messages.size()>4:messages.pop_front()
			"relics":
				g.gate.ads=m.rows
				g.gate.cursor=0
			"circle":company.state=m
			"inspect":
				if m.id==company.selected:company.info=m.info
			"ledger":company.ledger=m
			"guild":
				compass.hall.school=int(m.school)
				compass.hall.board=m.board
				compass.hall.position=int(m.position)
			"market":
				if compass.sheet=="hall" and m.item==compass.hall.pick[3]:
					compass.hall.rows=m.rows
					compass.hall.cursor=0
				if g.gate.page==17 and m.item==g.gate.pick:
					g.gate.offers=m.rows
					g.gate.offer=0
			"order":g.gate.order=m.data
			"notice":
				g.path.say(m.msg)
				if m.msg.begins_with("Equipado"):g.path.ttl=1.1
			"hero":
				if hero.has("spirit") and m.data.has("spirit") and m.data.level>hero.level:
					g.gate.sanctum.ignite(g,m.data)
					g.audio.play("awaken")
				hero=m.data
				if hero.has("alias"):name_tag=hero.alias
				if hero.has("life"):
					var a=hero.life.look
					g.hero.customize(int(a[0]),int(a[1]),int(a[2]),int(a[3]),int(a[4]),int(a[5]))
					g.hero.equip(int(hero.weapon))
			"identity":
				if m.has("device"):
					connect_server(PUBLIC_URL,m.device)
					g.change("online")
					return
				account.note=m.get("msg","")
				linked=m.get("linked",linked)
			"hi":
				retries=0
				api=m.get("api","") if endpoint==PUBLIC_URL else ""
				linked=m.get("linked",false)
				name_tag=m.name
				score=int(m.score)
				top=str(m.top)
				war=m.war
				status="Conectado"
				remember()
				if g.gate.destination=="plaza":social("enter",g.hud.chat_field)
				elif g.gate.destination=="life":g.change("life")
				g.gate.destination=""
			"start":
				pve=m.get("pve",false)
				skills.fill(0)
				g.seat=int(m.seat)
				g.sim.start(int(m.a),int(m.b),false,1,0,0)
				g.sim.beast=m.raid
				g.rival.scale=Vector3.ONE*(1.35 if m.raid else 1.0)
				g.hero.equip(int(hero.weapon))
				g.begin()
				queue=false
			"state":
				if g.scene!="fight": continue
				skills=m.get("skills",skills)
				g.sim.countdown=m.wait
				team=m.get("team",[])
				waiting=m.get("waiting",false)
				ally=int(m.get("ally",0))
				for i in 2:
					var f=g.sim.fighters[i]
					var src=m.f[i]
					for k in f:
						if k in ["p","dir","drift"]: f[k]=Vector2(src[k][0],src[k][1])
						elif typeof(f[k])==TYPE_INT: f[k]=int(src[k])
						else: f[k]=src[k]
				g.sim.ended=int(m.end)
				score=int(m.score)
			"error":
				queue=false
				status=m.msg
			"ping": send({"t":"pong"})

var people=[]
var messages=[]
var pulse=[]
var local_id=0
var selected=0
var channel=0
const CHANNELS=["Global","Região","Seita","Grupo","Privado"]
func social(op,field):
	if op in ["strike","release","bolt"]:
		if encounter.size()>=20 and (encounter[0]<=0 or drive.hp<=0 or flying):return
		compass.swing=.45 if op=="release" else .22 if op=="bolt" else minf(.35,M.DELAY[M.weapon(hero)]-.03)
		if op=="release":drive.trace=.46
		g.audio.play("wind")
	if op=="guard":
		if drive.last_guard>0 or flying:return
		drive.charging=-1
		drive.guard=.75
		drive.last_guard=1.25
		compass.hold=-1
		compass.swing=0.
		g.audio.play("ring")
	if op=="bolt":compass.arrow=.32
	if op=="travel":
		roam=true
		compass.action(self,"map")
		return
	if op=="roam":
		roam=not roam
		g.stick=Vector2.ZERO
		g.hud.clear_inputs()
		motion()
		return
	if op in ["jump","roll"]:
		motion(op=="jump",op=="roll")
		return
	if op=="cultivate":
		social("leave",field)
		g.change("life")
		return
	if hero.has("circle") and op in ["group","friend","wild","challenge"]:
		roam=true
		company.action(self,"open")
		if selected>0:company.action(self,"who"+str(selected))
		return
	if op=="mute":
		muted=not muted
		messages.clear()
		return
	if op=="shop":
		shop=not shop
		return
	if op=="view":
		overview=not overview
		return
	if op=="channel":
		channel=(channel+1)%5
		return
	if op.begins_with("select"):
		selected=int(op.substr(6))
		return
	if op=="enter":
		company.state.group=[]
		company.state.inv=[]
		g.change("plaza")
		roam=true
		turn=0.
		compass.sheet=""
		encounter=[]
		zone=0
	if op=="leave":
		compass.hold=-1
		g.change("online")
	send({"t":"social","op":"walk" if op in ["up","down","left","right"] else op,"dir":op,"channel":CHANNELS[channel],"text":field.text if op=="chat" else "","to":selected,"offer":offer_id,"price":price})
	if op=="chat":field.clear()
func plaza(h,field):
	if roam:
		field.hide()
		roam_panel(h)
		return
	var x=h.w*.5-560
	var y=h.h*.5-327
	h.box(Rect2(x+576,y,560,657),Color("0b2330f9"),h.GOLD)
	h.box(Rect2(x,y,576,72),Color("0b2330ed"))
	h.button(Rect2(x+412,y+9,150,54),"Ver 3D" if overview else "Mapa","social/view",false,20)
	h.box(Rect2(x,y+445,576,212),Color("0b2330ed"))
	h.button(Rect2(x+14,y+9,386,54),REGIONS[zone]+"   ›","social/travel",false,20)
	h.button(Rect2(x+956,y+12,155,56),"Voltar","social/leave",false,20)
	for i in (96 if overview else 0):
		h.box(Rect2(x+18+(i%12)*46,y+88+(i/12)*44,44,42),Color("163936" if i%12<6 else "253a52"))
	offer_id=""
	target_wild=false
	var desc="Toque em outro cultivador"
	for a in people:
		if a.size()>10 and a[10]!=zone:continue
		var rect=Rect2(x+18+(a[2]+36.5)*6,y+88+(a[3]+28.5)*4.8,44,42)
		if not overview:
			if not avatars.has(int(a[0])):continue
			rect.position=g.camera.unproject_position(avatars[int(a[0])].position+Vector3.UP*1.28)-Vector2(21,21)
		h.button(rect,"Eu" if a[0]==local_id else ("!" if a.size()>11 and a[11] else "")+str(int(a[0])), "social/select"+str(int(a[0])),a[0]==selected or a[0]==local_id,16)
		if a[0]==selected:offer_id=a[9]
		if a[0]==selected:desc="%s • Camada %d • Grupo %d • %d pts"%[a[1],a[4]+1,a[6],a[7]]
		if a[0]==selected and a.size()>12:
			target_wild=a[11] and a[0]!=local_id
			if a[12]<0:desc="Procurado • recompensa de 3 pedras"
	h.txt(desc,x+20,y+481,20,h.JADE)
	for i in 4:h.button(Rect2(x+20+i*135,y+504,124,58),["←","↑","↓","→"][i],"social/"+["left","up","down","right"][i])
	h.button(Rect2(x+20,y+577,255,54),"Social e grupos","social/group",false,19)
	h.button(Rect2(x+285,y+577,270,54),"Ver perfil","social/friend",false,19)
	h.button(Rect2(x+592,y+12,227,56),"Conversas" if shop else "Mercado","social/shop",false,19)
	h.button(Rect2(x+828,y+12,119,56),"Explorar","social/roam",true,18)
	field.visible=not shop
	if shop:
		h.txt("Pedras %d   /   Minérios %d"%[hero.coin,hero.ore],x+600,y+124,23,h.GOLD)
		h.button(Rect2(x+600,y+152,490,56),"Extrair minério • intervalo de 90 s","social/mine",false,20)
		h.button(Rect2(x+600,y+222,490,56),"Cancelar venda" if hero.offer!="" else "Vender 1 minério • receber 3 pedras","social/offer",false,20)
		if offer_id!="" and selected!=local_id:h.button(Rect2(x+600,y+299,490,60),"Comprar do selecionado • 4 pedras","social/buy",true,20)
		else:h.txt("Selecione um vendedor na praça.",x+600,y+335,20,h.JADE)
		h.txt("Vendedores • "+", ".join(people.filter(func(a):return a[9]!="").map(func(a):return str(int(a[0])))).left(31),x+600,y+392,20,h.CREAM)
		h.button(Rect2(x+600,y+551,490,68),"Leilão • 5 minérios • Lance %d • %ds"%[price+2,left if left else 60],"social/bid",false,19)
		for i in mini(3,hero.sales.size()):h.txt(hero.sales[i],x+600,y+444+39*i,19,h.FAINT)
		return
	h.button(Rect2(x+600,y+401,145,59),"PvP ativo" if wild else "Ativar PvP","social/wild",wild,18)
	if wild and target_wild:h.button(Rect2(x+754,y+401,166,59),"Desafiar","social/challenge",true,18)
	h.button(Rect2(x+926,y+401,166,59),"Ouvir chat" if muted else "Silenciar","social/mute",false,18)
	h.txt("Amigos • "+", ".join(hero.friends).left(37),x+600,y+111,19,h.GOLD)
	for i in mini(3,messages.size()):
		var t=messages[maxi(0,messages.size()-3)+i]
		for j in 3:h.txt(t.substr(j*36,36),x+600,y+155+85*i+24*j,18,h.CREAM)
	field.position=Vector2(x+600,y+495)
	field.size=Vector2(492,61)
	h.button(Rect2(x+600,y+577,221,54),CHANNELS[channel],"social/channel",false,20)
	h.button(Rect2(x+840,y+577,252,54),"Enviar","social/chat",true,20)

var avatars={}
var roam=false
const R=preload("res://rhythm.gd")
var drive=preload("res://stride.gd").new()
var turn=0.
var step_timer=0.
var moving=false
var overview=false
func motion(jump=false,roll=false):
	var v=g.stick.rotated(-turn)
	if roll and drive.cooldown<=0:
		if v.length()<.1:v=Vector2.DOWN.rotated(-turn)
		drive.charging=-1
		compass.swing=0.
		compass.hold=-1
		drive.evade(v)
		g.audio.play("dash")
	if jump and not drive.was_air and not flying:drive.vertical=5.
	send({"t":"social","op":"move","run":running,"seq":drive.stamp(),"x":v.x,"y":v.y,"jump":jump,"roll":roll})
	moving=v.length()>.01
	step_timer=.05
var compass=preload("res://compass.gd").new()
func roam_panel(h):
	compass.draw(h,self)

var shop=false
var offer_id=""
func clear_world():
	compass.arsenal.release_preview()
	if is_instance_valid(province):province.queue_free()
	province=null
	compass.route=-1
	compass.map_grid=null
	drive.reset()
	compass.swing=0.
	compass.flash=0.
	compass.arrow=0.
	compass.hold=-1
	compass.clear_nodes()
	if is_instance_valid(burst):burst.queue_free()
	burst=null
	if is_instance_valid(enemy):enemy.queue_free()
	enemy=null
	for pawn in avatars.values():pawn.queue_free()
	avatars.clear()
func terrain(p):
	return province.height_at(p) if is_instance_valid(province) else 0.
func world(dt):
	compass.tick(self,dt)
	g.hero.hide()
	if not roam:
		g.camera.position=Vector3(3.2,9.5,11)
		g.camera.fov=43
		g.camera.look_at(Vector3(3.2,0,0))
		drive.framed=false
	if roam:
		step_timer-=dt
		if step_timer<=0 and (g.stick.length()>.01 or moving):motion()
	if zone and encounter.size()>=7:
		var beast=preload("res://living.gd").species(zone,int(pulse[1])) if pulse.size() else -1
		if is_instance_valid(enemy) and beast>=0 and enemy.kind!=beast:
			enemy.queue_free()
			enemy=null
		if not is_instance_valid(enemy):
			enemy=preload("res://spirits.gd").new()
			var species=[0,2,9,11,7,10,8,5,6,4][zone]
			if site>=0:species=([0,1,3,0,9,7,8,5,6,4][zone] if site==9 else 10 if site==6 and zone==9 else (zone+site)%12)
			enemy.make(g,beast if beast>=0 else species,2,true)
			enemy.scale=Vector3.ONE*1.38
		if encounter.size()>20 and not is_instance_valid(burst):
			burst=preload("res://impact.gd").new()
			burst.setup(g)
		enemy.visible=encounter[0]>0 or drive.effect>.025
		enemy.scale=Vector3.ONE*(1.78 if encounter.size()>=9 and encounter[8] else 1.38)
		if pulse.size():
			enemy.scale*=1.+pulse[2]*.09+.07*(pulse[3]-1)
		enemy.animate(g.time)
		var threat=R.world(drive.aim)
		threat.y=terrain(threat)
		if encounter.size()>20 and encounter[20][4]>0:
			var flight=encounter[20][4]/.72
			threat.y+=5.6*flight*(1.-flight)
		if enemy.position.distance_squared_to(threat)>25:enemy.position=threat
		var direction=(R.world(drive.point)-threat).normalized()
		var recoil=sin(PI*drive.effect/.23)*(.51 if drive.kind in ["counter","finish","break","shatter","clash","execute","sweep"] else .21)
		var lunge=sin(PI*drive.enemy_strike/.32)*.54
		enemy.position=enemy.position.lerp(threat+direction*(lunge-recoil),1.-exp(-dt*30.))
		enemy.rotation.x=clampf(recoil*1.6-lunge*.62,-.5,.5)
		if encounter[0]<=0:enemy.rotation.x+=1.45*(1.-drive.effect/.23)
		enemy.rotation.z=.12*sin(g.time*17.)*drive.effect*4.
		if encounter[3]>0 and encounter[3]<.6:enemy.body.position.y-=.09*sin(PI*encounter[3]/.6)
		if avatars.has(local_id):
			var focus=avatars[local_id].position
			enemy.rotation.y=atan2(focus.x-enemy.position.x,focus.z-enemy.position.z)
	var seen={}
	for row in people:
		if row.size()>10 and row[10]!=zone:continue
		var id=int(row[0])
		if seen.size()>=16 and id!=local_id:continue
		seen[id]=true
		var pos=Vector3((row[2]-5.5)*.78,row[14] if row.size()>14 else 0.,(row[3]-3.5)*.82)
		var alt=pos.y
		pos.y+=terrain(pos)
		if not avatars.has(id):
			var actor=preload("res://warrior.gd").new()
			actor.make(g,false)
			if id!=local_id:
				var nameplate=Label3D.new()
				nameplate.name="CompanionTag"
				nameplate.position.y=3.62
				nameplate.billboard=BaseMaterial3D.BILLBOARD_ENABLED
				nameplate.font_size=38
				nameplate.outline_size=10
				nameplate.pixel_size=.007
				actor.add_child(nameplate)
				var sigil=preload("res://shapes.gd").new()
				sigil.ring(Vector3.UP*.08,1.24,.09,"ffea92",32)
				sigil.ring(Vector3.UP*.1,1.62,.045,"68ffdf",24)
				sigil.build(actor).name="OtherCast"
			actor.customize(id%2,id%3,id%4,int(row[5]),id%4,0)
			if row.size()>13 and row[13].size()==6:
				var look=row[13]
				actor.customize(int(look[0]),int(look[1]),int(look[2]),int(look[3]),int(look[4]),int(look[5]))
			actor.equip(int(row[8]))
			if is_instance_valid(province) and province.mantle_mesh:
				actor.mantle_on(province.mantle_mesh,float(id))
				actor.contact.visible=not province.sun.shadow_enabled
			var blade=preload("res://shapes.gd").new()
			blade.beam(Vector3(0,.025,-.9),Vector3(0,.025,1.65),.19,.01,"abf6f1",6,.35)
			blade.beam(Vector3(-.32,.05,-.78),Vector3(.32,.05,-.78),.06,.06,"ffbf56")
			blade.beam(Vector3(0,.05,-.78),Vector3(0,.05,-1.32),.065,.05,"263b60")
			blade.build(actor).name="Flight"
			actor.position=pos
			actor.rotation.y=PI
			actor.scale=Vector3.ONE*.62
			avatars[id]=actor
		var a=avatars[id]
		if id!=local_id and a.has_node("CompanionTag") and row.size()>28:
			var tag=a.get_node("CompanionTag")
			var spell=row[20]=="art" and row[18]>0 and row[27]>=0
			tag.text=row[1]+"  ·  "+(M.title(int(row[27])) if spell else "Nv. %d"%row[4])
			tag.modulate=Color("ffac89") if row[11] else Color("7bfad4") if company.state.group.any(func(member):return member[0]==id) else Color("e2efff")
			var glyph=a.get_node("OtherCast")
			glyph.visible=spell
			if spell:glyph.scale=Vector3.ONE*(1.5-row[18]*2.)
		if row.size()>28:
			if row[28]>0 and not a.has_node("Wolf"):
				var wolf=preload("res://spirits.gd").new()
				wolf.name="Wolf"
				wolf.make(a,0,2,true)
			if a.has_node("Wolf"):
				var wolf=a.get_node("Wolf")
				wolf.visible=row[28]>0
				wolf.position=Vector3(-1.22,.08,.1+row[18]*3.)
				if wolf.visible:wolf.animate(g.time)
		if row.size()>26 and hero.has("martial"):
			if a.weapon!=int(row[26]):a.equip(int(row[26]))
			a.style=row[20] if row[18]>0 else ""
		a.get_node("Flight").visible=row.size()>16 and row[16]
		var pet=row[17] if row.size()>17 else []
		if a.get_meta("pet",[])!=pet:
			a.set_meta("pet",pet)
			if a.has_node("Spirit"):
				var old=a.get_node("Spirit")
				a.remove_child(old)
				old.queue_free()
			if pet.size()==4:
				var spirit=preload("res://spirits.gd").new()
				spirit.name="Spirit"
				spirit.make(a,int(pet[0]),int(pet[1]),pet[2])
				if pet[3]:spirit.scale=Vector3.ONE*1.5
				else:spirit.position=Vector3(.86,0,-.58)
		if a.has_node("Spirit"):a.get_node("Spirit").animate(g.time)
		a.rig.position.y=.76 if pet.size()==4 and pet[3] else 0.
		var self_player=id==local_id and roam
		var delta=pos-a.position
		var rate=minf(1.,delta.length()*5.)
		if self_player:
			var input=g.stick.rotated(-turn) if not hero.rest else Vector2.ZERO
			drive.fly=flying
			drive.step(dt,input,X.rate(zone,site,drive.point,hero,flying,running),alt)
			var predicted=R.world(drive.point)
			predicted.y=maxf(drive.jump,alt)+terrain(predicted)
			a.position.x=predicted.x
			a.position.z=predicted.z
			a.position.y=lerpf(a.position.y,predicted.y,1.-exp(-dt*30.))
			delta=Vector3(drive.velocity.x,0,drive.velocity.y)
			rate=drive.velocity.length()/R.SPEED
		else:a.position=a.position.lerp(pos,1.-exp(-dt*15.))
		var swimming=site<0 and not row[16] and row[4]<27 and X.water(zone,Vector2(row[2],row[3]))
		if swimming:a.rig.position.y=-.48+.035*sin(g.time*4.)
		if row[16] and a.has_node("Spirit") and pet.size()==4 and pet[3]:
			a.get_node("Spirit").position.y=.12*sin(g.time*4.)
			a.get_node("Flight").hide()
		var swing=maxf(compass.swing,row[18]) if self_player else row[18] if row.size()>18 else 0.
		var guard=drive.guard if self_player else row[19] if row.size()>19 else 0.
		var heavy=drive.trace>0 if self_player else row.size()>20 and row[20]=="release"
		var charging=self_player and drive.charging>=0
		if zone and (swing>0 or guard>0 or charging or (self_player and encounter.size()>20 and encounter[20][9])):delta=R.world(drive.aim)-a.position
		if Vector2(delta.x,delta.z).length()>.025:a.rotation.y=lerp_angle(a.rotation.y,atan2(delta.x,delta.z),1.-exp(-dt*(34. if swing>0 else 18.)))
		a.grade=clampi(int(row[4])/9,0,11)
		a.skin.set_shader_parameter("dusk",g.scape.dusk)
		a.eyes.set_shader_parameter("dusk",g.scape.dusk)
		var roll=drive.dash if self_player else row[15]
		var terrain_pose=""
		if site<0 and not row[16] and rate>.12:
			if swimming:terrain_pose="Field/Swim"
			elif X.climb(zone,Vector2(row[2],row[3]))>0:terrain_pose="Field/Climb"
		a.field_pose(g.time,rate,swing,roll,guard,drive.hurt if self_player else 0.,heavy,maxf(alt,drive.jump if self_player else 0.)>.06,drive.vertical>0,drive.landing if self_player else 0.,charging,row.size()>21 and row[21]<=0,drive.freeze if self_player else 0.,drive.combo,terrain_pose)
		if self_player:drive.camera(self,a,dt)
	for id in avatars.keys():
		if not seen.has(id):
			avatars[id].queue_free()
			avatars.erase(id)
	if is_instance_valid(burst):burst.tick(self,dt)
	if is_instance_valid(province):province.tick(self)
