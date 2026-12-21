extends Node3D
const Warrior=preload("res://warrior.gd")
const Valley=preload("res://valley.gd")
var audio=preload("res://sound.gd").new()
var shrine=preload("res://refuge.gd").new()
var scape=preload("res://landscape.gd").new()
var yaw=0.
var preview_turn=0.
var zoom=false
var dao=preload("res://cultivation.gd").new()
var path=preload("res://path.gd").new()
var land=preload("res://land.gd").new()
var online=preload("res://online.gd").new()
var terrace=Node3D.new()
var sanctuary=Node3D.new()
var beast=false
var prize=""
var orbit=0.0
var old_hp=[0,0]
var old_attack=[0,0]
var old_dash=0.0
var camera=Camera3D.new()
var hero=Warrior.new()
var rival=Warrior.new()
var journey=preload("res://jornada.gd").new()
var jade=preload("res://jade.gd").new()
var gate=preload("res://gate.gd").new()
func _ready():
	print("Jade 0.13.0-F - cena de cultivo ativa")
	var setpiece=Valley.new()
	add_child(terrace)
	setpiece.courtyard(terrace)
	add_child(sanctuary)
	var grotto=Valley.new()
	grotto.refuge(sanctuary)
	add_child(land)
	land.hide()
	get_tree().quit_on_go_back=false
	path.bind(self)
	add_child(online)
	online.bind(self)
	setpiece.sky(self)
	hero.make(self,false)
	rival.make(self,true)
	add_child(scape)
	scape.bind(self)
	shrine.build(self)
	add_child(camera)
	add_child(audio)
	camera.current=true
	add_child(hud)
	hud.bind(self)
	menu()
	multiplayer.peer_connected.connect(peer_joined)
	multiplayer.peer_disconnected.connect(disconnected, CONNECT_DEFERRED)
	multiplayer.server_disconnected.connect(func(): disconnected(1), CONNECT_DEFERRED)
	multiplayer.connection_failed.connect(func(): disconnected(1), CONNECT_DEFERRED)
	read_progress()
	dao.bind(self)
	jade.bind(self)
	journey.bind(self)
	dress()
	apply_settings()
	
	if not OS.has_feature("editor"):gate.refresh(online.PUBLIC_URL)
	Updates.confirm_start.call_deferred()
	if OS.has_feature("editor") and OS.get_cmdline_user_args().size()>0: test_mode()

const Dojo=preload("res://dojo.gd")
const Hud=preload("res://hud.gd")
const PORT=29446
var hud=Hud.new()
var sim=Dojo.new()
var scene="choose"
var choice=0
var wave=1
var level=0
var qi=0
var time=0.0
var age=0.0
var seat=0
var info=""
var address=""
var buttons=0
var stick=Vector2.ZERO
var peer_id=0
var ready_again=false
var other_ready=false
var net_timer=0.0
var last_state=0
var sequence=0
var automated=false
var saved=false

const PREFS=["low","close","mute","sun","quality"]
func read_progress():
	var cfg=ConfigFile.new()
	var modern=cfg.load("user://preferencias.cfg")==OK
	if not modern and cfg.load("user://mirante.cfg")!=OK:return
	var saved_prefs=cfg.get_value("jade","progress",{})
	if saved_prefs is Dictionary:
		for key in PREFS:
			if typeof(saved_prefs.get(key))==typeof(path.data[key]):path.data[key]=saved_prefs[key]

		if not saved_prefs.has("quality"):path.data.quality=0 if path.data.low else 2
		path.data.quality=clampi(path.data.quality,0,3)
		path.data.low=path.data.quality==0
func save_progress():
	var cfg=ConfigFile.new()
	var prefs={}
	for key in PREFS:prefs[key]=path.data[key]
	cfg.set_value("jade","progress",prefs)
	if cfg.save("user://preferencias.tmp")!=OK or DirAccess.open("user://").rename("preferencias.tmp","preferencias.cfg")!=OK:
		path.say("Erro ao gravar preferências")

func change(next):
	if scene=="account" and next!=scene:online.account.clear()
	if scene=="plaza" and next!=scene:
		online.clear_world()
		land.idx=-1
		hero.show()
	land.visible=next=="world"
	sanctuary.visible=next in ["breath","retreat","rite","ascended","practice","forms","sanctuary"]
	terrace.visible=not land.visible and not sanctuary.visible
	for n in terrace.get_children(): n.show()
	hero.stand()
	if next not in ["fight","result"]: rival.hide()
	if next=="world":
		hero.rotation.y=PI
		yaw=0.
	preview_turn=0.
	zoom=false
	if next not in ["breath","rite","retreat","ascended","practice","forms","world","fight","result"]:
		hero.position=Vector3(1.29,0,0)
		camera.fov=31.1
		camera.position=Vector3(0,1.84,5.35)
		camera.look_at(Vector3(0,1.13,0))
	scene=next
	age=0
	hud.clear_inputs()
	stick=Vector2.ZERO
	buttons=0

func menu():
	online.stop()
	rival.scale=Vector3.ONE
	hero.scale=Vector3.ONE
	change("title")
	gate.destination=""
	dress()
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
	peer_id=0
	info=""
	seat=0
	rival.hide()
	hero.position=Vector3(1.29,0,0)
	hero.rotation.y=-.38
	hero.equip(choice)
	hero.trail.hide()
	hero.aura.show()
	camera.fov=31.1
	camera.position=Vector3(0,1.84,5.35)
	camera.look_at(Vector3(0,1.13,0))

func start_solo(monster=false):
	if path.data.retreat>0:
		change("retreat")
		return
	seat=0
	beast=monster
	sim.start(choice,2 if monster else wave%6,true,wave,level,0)
	sim.beast=monster
	sim.strength=path.force()
	sim.art=dao.s.art
	sim.art_level=dao.lv(sim.art)
	sim.thunder=dao.has(1)
	sim.affinity=sim.art in dao.s.elements
	sim.style=path.data.style
	var a=sim.fighters[0]
	a.maxhp+=path.heal()
	a.hp=a.maxhp
	if monster:
		var b=sim.fighters[1]
		b.maxhp=245+path.data.map*130
		b.hp=b.maxhp
	jade.prepare()
	journey.prepare()
	rival.scale=Vector3.ONE*(1.35 if monster else 1.0)
	begin()
	save_progress()

func begin():
	prize=""
	orbit=0.0 if seat==0 else PI
	ready_again=false
	other_ready=false
	net_timer=0
	saved=false
	last_state=-1
	sequence=0
	change("fight")
	rival.customize(wave%2,(wave+1)%3,wave%4,[1,4,5][wave%3],wave%3,wave%3)
	rival.show()
	rival.crown.visible=sim.beast
	journey.insignia()
	if sim.solo and journey.boss>=0:
		var kind=journey.boss
		rival.customize(kind%2,kind%3,kind,[2,1,0,3,4,5][kind],kind%4,kind%3)
	old_hp=[sim.fighters[0].maxhp,sim.fighters[1].maxhp]
	old_attack=[0,0]
	old_dash=0.0
	camera.fov=50
	hero.equip(sim.fighters[seat].kind)
	rival.equip(sim.fighters[1-seat].kind)
	place()

func place():
	journey.animate(time)
	for i in 2:
		var f=sim.fighters[i]
		if f.hp<old_hp[i]: audio.play("impact")
		elif f.attack>old_attack[i]: audio.play("wind")
		old_attack[i]=f.attack
		old_hp[i]=f.hp
		if i==seat:
			if f.evade>old_dash: audio.play("dash")
			old_dash=f.evade
		var model=hero if i==seat else rival
		model.position=Vector3(f.p.x,0,f.p.y)
		model.rotation.y=atan2(f.dir.x,f.dir.y)
		model.pose(time,float(f.moving),f.attack/.24,f.evade,float(f.focus),f.flash,(1 if sim.ended==i else -1) if sim.ended in [0,1] else 0,f.special)
		model.trail.scale=Vector3.ONE*(Dojo.REACH[f.kind]+(Dojo.BONUS[f.kind] if f.special else 0.0))
		model.aura.visible=f.focus or (sim.solo and i==0 and sim.burst>0)
	var mid=(hero.position+rival.position)*.5
	var span=hero.position-rival.position
	var dist=maxf(8.95,maxf(abs(span.x)*1.12+4,abs(span.z)*1.4+4))
	if path.data.close:
		var aim=rival.position-hero.position
		if aim.length()>.5:
			orbit=lerp_angle(orbit,atan2(-aim.x,-aim.z),.095)
		var back=Vector3(sin(orbit),0,cos(orbit))
		camera.position=hero.position+back*4.9+Vector3.UP*3.25+back.cross(Vector3.UP)*.64
		camera.look_at(hero.position-back*2.3+Vector3.UP*1.06)
	else:
		camera.position=mid+Vector3(0,dist*.84,dist*.76)
		camera.look_at(mid+Vector3.UP*.76)

func _process(dt):
	gate.poll()
	audio.score(dt,scene=="title" and not path.data.mute)
	time+=dt
	age+=dt
	hud.queue_redraw()
	path.tick(dt)
	scape.tick(dt)
	hero.grade=level
	gate.sanctum.tick(self,dt)
	if scene=="life" and online.hero.has("spirit") and gate.page==0 and not gate.open:
		hero.grade=int(online.hero.level)/9
		hero.rotation.y=-.25
		hero.position=Vector3(1.23*maxf(1.,get_viewport().get_visible_rect().size.aspect()/1.778),.22+.033*sin(time*2.),0)
		hero.lotus(time)
		return
	elif hero.in_lotus and scene=="life":hero.stand()
	shrine.tick(self)
	if scene=="plaza":
		online.world(dt)
		return
	if scene=="world":
		land.tick(self,dt)
		scape.avoid(land,hero.position,camera.position)
		return
	if scene in ["breath","rite","retreat","ascended","practice","forms"]:
		var rhythm=scene=="forms" or (scene=="practice" and dao.practice==0)
		hero.rotation.y=-.15
		hero.position=Vector3(.89*maxf(1,get_viewport().get_visible_rect().size.aspect()/1.778),0,0)
		camera.fov=34
		camera.position=Vector3(0,1.57,5.1)
		camera.look_at(Vector3(0,.94,0))
		if rhythm: hero.pose(time,0,minf(1,path.flash*2.1),0,0)
		else: hero.lotus(time)
		return
	if scene not in ["fight","result"]:
		hero.pose(time,0,0,0,0)
		hero.aura.show()
		hero.rotation.y=-.32+sin(time*.63)*.09+preview_turn
		hero.position.x=1.20*maxf(1,get_viewport().get_visible_rect().size.aspect()/1.778)
		if scene=="title":
			hero.position.y=.16+sin(time*1.15)*.06
			camera.position=Vector3(.08*sin(time*.26),1.97,5.42)
			camera.look_at(Vector3(0,1.2,0))
		if scene=="looks" and zoom:
			camera.fov=26
			camera.position=Vector3(hero.position.x-.72*maxf(1.,get_viewport().get_visible_rect().size.aspect()/1.778),1.78,2.81)
			camera.look_at(Vector3(hero.position.x-.72*maxf(1.,get_viewport().get_visible_rect().size.aspect()/1.778),1.614,0))
		if scene=="waiting" and age>12 and (seat==1 or peer_id!=0): disconnected(1)
		return
	if scene=="fight" or scene=="result":
		place()
		scape.avoid(terrace,hero.position,camera.position)
		if sim.ended>=0 and not saved:
			saved=true
			if sim.solo:
				if sim.ended==0:
					var d=path.data
					var reward=12 if beast else 3+wave
					d.coin+=reward
					d.mastery[choice]+=2
					d.wins+=1
					jade.reward()
					journey.win()
					if beast:
						d.ore+=3
						d.raid+=1
					else: wave=1 if wave==9 else wave+1
					if d.sect>0:
						d.merit+=5
						d.territory[d.sect-1]+=1
					prize="+%d pedras   •   +2 proficiência"%reward+("   •   +3 minérios" if beast else "")
				save_progress()

			change("result")

func _physics_process(dt):
	if scene!="fight" or sim.ended>=0: return
	if sim.countdown>0:
		buttons=0
	var move=stick
	if not automated:
		var keys=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
		if keys.length()>0: move=keys.normalized()
		if Input.is_key_pressed(KEY_SPACE): buttons|=Dojo.HIT
		if Input.is_key_pressed(KEY_M): buttons|=Dojo.GUARD
		buttons|=hud.held
	if path.data.close and not automated: move=move.rotated(-orbit)
	if online.active:
		net_timer+=dt
		if net_timer>=.033:
			net_timer=0
			online.send({"t":"move","x":move.x,"y":move.y,"b":buttons})
			buttons=0
		return
	if seat==1:
		net_timer+=dt
		if net_timer>=.033 or buttons!=0:
			net_timer=0
			send_input.rpc_id(1,move,buttons)
			buttons=0
		return
	sim.intent[0]=move
	sim.pressed[0]|=buttons
	buttons=0
	if sim.solo:jade.tick(dt)
	sim.step(dt)
	if not sim.solo:
		net_timer+=dt
		if net_timer>=.033 or sim.ended>=0:
			net_timer=0
			sequence+=1
			if sim.ended>=0: finish.rpc_id(peer_id,sim.fighters,sim.ended)
			else: snapshot.rpc_id(peer_id,sequence,sim.fighters,sim.countdown)

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE: _notification(NOTIFICATION_WM_GO_BACK_REQUEST)
			KEY_Q: buttons|=Dojo.DODGE
			KEY_E: buttons|=Dojo.POWER
			KEY_R:
				if scene=="sanctuary": path.go("rite")
			KEY_ENTER:
				if scene=="choose": start_solo()
			KEY_1,KEY_2,KEY_3:
				if scene=="choose":
					choice=event.keycode-KEY_1
					hero.equip(choice)

func open_room(host):
	var net=ENetMultiplayerPeer.new()
	if not host and (not address.is_valid_ip_address() or address.count(".")!=3):
		info="Confira o IPv4 de quem criou a sala."
		return
	var err=net.create_server(PORT,1) if host else net.create_client(address,PORT)
	if err!=OK:
		info="Não foi possível abrir a conexão."
		return
	multiplayer.multiplayer_peer=net
	seat=0 if host else 1
	info="Conectando a "+address
	if host:
		info="Consulte o IPv4 nos ajustes do Wi-Fi."
		for ip in IP.get_local_addresses():
			if ip.begins_with("192.168.") or ip.begins_with("10.") or (ip.begins_with("172.") and int(ip.get_slice(".",1)) in range(16,32)):
				info="IP da sala   "+ip
				break
	change("waiting")

func peer_joined(id):
	peer_id=id
	if seat==1: handshake.rpc_id(1,3100+choice)

func disconnected(_id):
	if scene not in ["waiting","fight","result"] or (scene!="waiting" and sim.solo): return
	menu()
	change("lan")
	info="Conexão encerrada. Confira a rede e o IP."

@rpc("any_peer","reliable")
func handshake(other:int):
	if seat==0 and scene=="waiting" and multiplayer.get_remote_sender_id()==peer_id:
		if other not in range(3100,3106):
			multiplayer.multiplayer_peer.disconnect_peer(peer_id)
			return
		start_duel.rpc(choice,other-3100)

@rpc("authority","call_local","reliable")
func start_duel(a:int,b:int):
	sim.start(a,b,false,1,0,0)
	begin()

@rpc("any_peer","call_remote","unreliable_ordered",1)
func send_input(motion:Vector2,mask:int):
	if seat==0 and multiplayer.get_remote_sender_id()==peer_id and scene=="fight" and motion.is_finite():
		sim.intent[1]=motion.limit_length()
		sim.pressed[1]|=mask&15

@rpc("authority","call_remote","unreliable_ordered",2)
func snapshot(seq:int,frames:Array,remaining:float):
	if scene=="fight" and seq>last_state and sim.ended<0:
		last_state=seq
		sim.fighters=frames
		sim.countdown=remaining

@rpc("authority","reliable")
func finish(frames:Array,winner:int):
	sim.fighters=frames
	sim.ended=winner

func replay():
	if sim.solo: start_solo(beast)
	elif online.active:
		menu()
		change("online")
	else:
		ready_again=true
		if seat==1: request_replay.rpc_id(1)
		elif other_ready: start_duel.rpc(choice,rival.weapon)

@rpc("any_peer","reliable")
func request_replay():
	if seat==0 and multiplayer.get_remote_sender_id()==peer_id:
		other_ready=true
		if ready_again: start_duel.rpc(choice,rival.weapon)

func test_mode():
	var harness=load("res://tests/check.gd")
	if harness:
		var probe=harness.new()
		add_child(probe)
		probe.run(self,OS.get_cmdline_user_args()[0])


func apply_settings():
	Engine.max_fps=30 if path.data.low else 60
	get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][path.data.quality]
	get_viewport().scaling_3d_scale=[.72,.87,1.,1.][path.data.quality]
	AudioServer.set_bus_mute(0,path.data.mute)
func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED: save_progress()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if scene=="plaza":
			if online.compass.sheet!="":online.compass.reset(online)
			elif not online.roam:online.social("roam",hud.chat_field)
			else:online.compass.action(online,"tools")
		elif scene=="life" and online.active:
			if gate.open:gate.open=false
			else:online.social("enter",hud.chat_field)
		elif scene=="choose":
			menu()
		elif scene=="title":
			save_progress()
			get_tree().quit()
		elif scene in ["forms","breath","rite","ascended","stats","arts","roots","books","bag","log","training","threshold","practice"]: path.go("sanctuary")
		else: menu()

func _exit_tree():
	online.stop()
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()

func dress():
	var a=path.data.look
	hero.customize(a[0],a[1],a[2],a[3],a[4],a[5])
	if path.data.sect:
		hero.skin.set_shader_parameter("trim",Color(["84cfd9","77eabd","d5a1fb","ffa66a","ffe184","fff6ce"][path.rank_index()]))
		hero.crown.visible=path.rank_index()>=3
func view_zoom():
	zoom=not zoom
	if not zoom:
		camera.fov=31.1
		camera.position=Vector3(0,1.84,5.35)
		camera.look_at(Vector3(0,1.13,0))
