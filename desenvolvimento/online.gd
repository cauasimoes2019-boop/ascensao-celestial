extends Node
const VERSION=700
var hero={}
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
	endpoint=cfg.get_value("remote","url","")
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
	status="Conectando…" if active else "Endereço indisponível"
	clock=0
func stop():
	if active: ws.close()
	active=false
	name_tag=""
	hero={}
	people=[]
	messages=[]
	selected=0
	league=""
	logged=false
	queue=false
	status=""
func send(m):
	if active and ws.get_ready_state()==WebSocketPeer.STATE_OPEN:
		ws.send_text(JSON.stringify(m))
func enqueue(mode,code=""):
	league=mode
	send({"t":"queue","mode":mode,"room":code})
	queue=true
	status="Procurando rival…" if code=="" else "Aguardando na sala "+code
	if mode=="raid": status="Aguardando aliado para enfrentar a fera…"
func _process(dt):
	if not active: return
	ws.poll()
	clock+=dt
	if ws.get_ready_state()==WebSocketPeer.STATE_CLOSED or clock>15:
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
			"plaza":
				people=m.list
				local_id=int(m.id)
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
	if op=="channel":
		channel=(channel+1)%5
		return
	if op.begins_with("select"):
		selected=int(op.substr(6))
		return
	if op=="enter":g.change("plaza")
	if op=="leave":g.change("online")
	send({"t":"social","op":"walk" if op in ["up","down","left","right"] else op,"dir":op,"channel":CHANNELS[channel],"text":field.text if op=="chat" else "","to":selected})
	if op=="chat":field.clear()
func plaza(h,field):
	var x=h.w*.5-560
	var y=h.h*.5-327
	h.box(Rect2(x-16,y,1152,657),Color("0b2330f9"),h.GOLD)
	h.txt("Praça dos cultivadores",x+20,y+56,31,h.GOLD)
	h.button(Rect2(x+943,y+12,155,56),"Voltar","social/leave",false,20)
	for i in 96:
		h.box(Rect2(x+18+(i%12)*46,y+88+(i/12)*44,44,42),Color("163936" if i%12<6 else "253a52"))
	var desc="Toque em outro cultivador"
	for a in people:
		var rect=Rect2(x+18+a[2]*46,y+88+a[3]*44,44,42)
		h.button(rect,"Eu" if a[0]==local_id else str(int(a[0])), "social/select"+str(int(a[0])),a[0]==selected or a[0]==local_id,16)
		if a[0]==selected:desc="%s • Camada %d • Grupo %d • %d pts"%[a[1],a[4]+1,a[6],a[7]]
	h.txt(desc,x+20,y+481,20,h.JADE)
	for i in 4:h.button(Rect2(x+20+i*135,y+504,124,58),["←","↑","↓","→"][i],"social/"+["left","up","down","right"][i])
	h.button(Rect2(x+20,y+577,255,54),"Entrar / sair do grupo","social/group",false,19)
	h.button(Rect2(x+285,y+577,270,54),"Alternar amizade","social/friend",false,19)
	h.txt("Amigos • "+", ".join(hero.friends).left(37),x+600,y+111,19,h.GOLD)
	for i in messages.size():
		var t=messages[i]
		for j in 3:h.txt(t.substr(j*36,36),x+600,y+155+85*i+24*j,18,h.CREAM)
	field.position=Vector2(x+600,y+495)
	field.size=Vector2(492,61)
	h.button(Rect2(x+600,y+577,221,54),CHANNELS[channel],"social/channel",false,20)
	h.button(Rect2(x+840,y+577,252,54),"Enviar","social/chat",true,20)
