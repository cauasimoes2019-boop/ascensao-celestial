extends Node
const VERSION=700
const PUBLIC_URL="wss://servidor-jade-production.up.railway.app"
var hero={}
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
func connect_server(url):
	stop()
	if not url.begins_with("wss://") and not (OS.has_feature("editor") and url.begins_with("ws://127.0.0.1:")):
		status="Use o endereço wss:// do servidor."
		return
	endpoint=url
	var cfg=ConfigFile.new()
	cfg.load("user://portal.cfg")
	ticket=cfg.get_value(url.sha256_text(),"ticket","")
	if ticket.is_empty():
		ticket=Crypto.new().generate_random_bytes(32).hex_encode()
		cfg.set_value(url.sha256_text(),"ticket",ticket)
	cfg.set_value("remote","url",url)
	cfg.save("user://portal.cfg")
	ws=WebSocketPeer.new()
	active=ws.connect_to_url(url)==OK
	status="Conectando… O servidor pode levar até 1 min." if active else "Endereço indisponível"
	clock=0
func stop():
	if active: ws.close()
	active=false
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
	if not active: return
	ws.poll()
	clock+=dt
	if ws.get_ready_state()==WebSocketPeer.STATE_CLOSED or clock>(15 if name_tag!="" else 60):
		stop()
		g.menu()
		g.change("online")
		status="Servidor indisponível ou conexão encerrada."
		return
	if ws.get_ready_state()!=WebSocketPeer.STATE_OPEN: return
	if not logged:
		send({"t":"auth","v":VERSION,"ticket":ticket})
		logged=true
	while ws.get_available_packet_count()>0:
		clock=0
		var m=JSON.parse_string(ws.get_packet().get_string_from_utf8())
		if not m is Dictionary: continue
		match m.get("t",""):
			"ranks":
				ranks=m.tops
				top=m.top
			"plaza":
				people=m.list
				local_id=int(m.id)
				for a in people:
					if a[0]==local_id and a.size()>10 and zone!=int(a[10]):
						zone=int(a[10])
						if g.scene=="plaza":
							clear_world()
							g.terrace.visible=zone==0
							g.land.visible=zone!=0
							if zone:
								g.land.enter(g,zone)
								g.land.pet.hide()
								g.land.guide.hide()
			"chat":
				messages.append(m.line)
				if messages.size()>4:messages.pop_front()
			"hero":hero=m.data
			"hi":
				name_tag=m.name
				score=int(m.score)
				top=str(m.top)
				war=m.war
				status="Conectado"
			"start":
				g.seat=int(m.seat)
				g.sim.start(int(m.a),int(m.b),false,1,0,0)
				g.sim.beast=m.raid
				g.rival.scale=Vector3.ONE*(1.35 if m.raid else 1.0)
				g.hero.equip(int(hero.weapon))
				g.begin()
				queue=false
			"state":
				if g.scene!="fight": continue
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
var local_id=0
var selected=0
var channel=0
const CHANNELS=["Global","Região","Seita","Grupo","Privado"]
func social(op,field):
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
		g.change("plaza")
		zone=0
	if op=="leave":g.change("online")
	send({"t":"social","op":"walk" if op in ["up","down","left","right"] else op,"dir":op,"channel":CHANNELS[channel],"text":field.text if op=="chat" else "","to":selected,"offer":offer_id})
	if op=="chat":field.clear()
func plaza(h,field):
	var x=h.w*.5-560
	var y=h.h*.5-327
	h.box(Rect2(x+576,y,560,657),Color("0b2330f9"),h.GOLD)
	h.box(Rect2(x,y,576,72),Color("0b2330ed"))
	h.button(Rect2(x+412,y+9,150,54),"Ver 3D" if overview else "Mapa","social/view",false,20)
	h.box(Rect2(x,y+445,576,212),Color("0b2330ed"))
	h.button(Rect2(x+14,y+9,386,54),("Praça" if not zone else g.path.MAPS[zone])+"   ›","social/travel",false,20)
	h.button(Rect2(x+943,y+12,155,56),"Voltar","social/leave",false,20)
	for i in (96 if overview else 0):
		h.box(Rect2(x+18+(i%12)*46,y+88+(i/12)*44,44,42),Color("163936" if i%12<6 else "253a52"))
	offer_id=""
	var desc="Toque em outro cultivador"
	for a in people:
		if a.size()>10 and a[10]!=zone:continue
		var rect=Rect2(x+18+a[2]*46,y+88+a[3]*44,44,42)
		if not overview:
			if not avatars.has(int(a[0])):continue
			rect.position=g.camera.unproject_position(avatars[int(a[0])].position+Vector3.UP*1.28)-Vector2(21,21)
		h.button(rect,"Eu" if a[0]==local_id else str(int(a[0])), "social/select"+str(int(a[0])),a[0]==selected or a[0]==local_id,16)
		if a[0]==selected:offer_id=a[9]
		if a[0]==selected:desc="%s • Camada %d • Grupo %d • %d pts"%[a[1],a[4]+1,a[6],a[7]]
	h.txt(desc,x+20,y+481,20,h.JADE)
	for i in 4:h.button(Rect2(x+20+i*135,y+504,124,58),["←","↑","↓","→"][i],"social/"+["left","up","down","right"][i])
	h.button(Rect2(x+20,y+577,255,54),"Entrar / sair do grupo","social/group",false,19)
	h.button(Rect2(x+285,y+577,270,54),"Alternar amizade","social/friend",false,19)
	h.button(Rect2(x+599,y+12,285,56),"Conversas" if shop else "Mercado de minério","social/shop",false,19)
	field.visible=not shop
	if shop:
		h.txt("Pedras %d   /   Minérios %d"%[hero.coin,hero.ore],x+600,y+124,23,h.GOLD)
		h.button(Rect2(x+600,y+152,490,56),"Extrair minério • intervalo de 90 s","social/mine",false,20)
		h.button(Rect2(x+600,y+222,490,56),"Cancelar venda" if hero.offer!="" else "Vender 1 minério • receber 3 pedras","social/offer",false,20)
		if offer_id!="" and selected!=local_id:h.button(Rect2(x+600,y+299,490,60),"Comprar do selecionado • 4 pedras","social/buy",true,20)
		else:h.txt("Selecione um vendedor na praça.",x+600,y+335,20,h.JADE)
		h.txt("Vendedores • "+", ".join(people.filter(func(a):return a[9]!="").map(func(a):return str(int(a[0])))).left(31),x+600,y+392,20,h.CREAM)
		for i in mini(5,hero.sales.size()):h.txt(hero.sales[i],x+600,y+444+39*i,19,h.FAINT)
		return
	h.txt("Amigos • "+", ".join(hero.friends).left(37),x+600,y+111,19,h.GOLD)
	for i in messages.size():
		var t=messages[i]
		for j in 3:h.txt(t.substr(j*36,36),x+600,y+155+85*i+24*j,18,h.CREAM)
	field.position=Vector2(x+600,y+495)
	field.size=Vector2(492,61)
	h.button(Rect2(x+600,y+577,221,54),CHANNELS[channel],"social/channel",false,20)
	h.button(Rect2(x+840,y+577,252,54),"Enviar","social/chat",true,20)

var avatars={}
var overview=false
var shop=false
var offer_id=""
func clear_world():
	for pawn in avatars.values():pawn.queue_free()
	avatars.clear()
func world(dt):
	g.hero.hide()
	g.camera.position=Vector3(3.2,9.5,11)
	g.camera.fov=43
	g.camera.look_at(Vector3(3.2,0,0))
	var seen={}
	for row in people:
		if row.size()>10 and row[10]!=zone:continue
		var id=int(row[0])
		if seen.size()>=12 and id!=local_id:continue
		seen[id]=true
		var pos=Vector3((row[2]-5.5)*.78,0,(row[3]-3.5)*.82)
		if not avatars.has(id):
			var actor=preload("res://warrior.gd").new()
			actor.make(g,false)
			actor.customize(id%2,id%3,id%4,int(row[5]),id%4,0)
			actor.equip(int(row[8]))
			actor.position=pos
			actor.scale=Vector3.ONE*.62
			avatars[id]=actor
		var a=avatars[id]
		var delta=pos-a.position
		if delta.length()>.02:a.rotation.y=atan2(delta.x,delta.z)
		a.position=a.position.move_toward(pos,dt*4.5)
		a.pose(g.time,1. if delta.length()>.03 else 0.,0,0,0)
	for id in avatars.keys():
		if not seen.has(id):
			avatars[id].queue_free()
			avatars.erase(id)
