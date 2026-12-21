extends Control
const Dojo=preload("res://dojo.gd")
const FACE=preload("res://fonts/ui.ttf")
const TITLE=preload("res://fonts/title.ttf")
const CREAM=Color("fff4d6")
const GOLD=Color("efc888")
const JADE=Color("73ecd4")
const DARK=Color("101e29")
const FAINT=Color("c0ced1")
var game
const JADE_COMBO=true
var w=1280.0
var h=720.0
var zones=[]
var orbit_touch=-1
var orbit_x=0.
var joystick=-1
var fingers={}
var held=0
var origin=Vector2.ZERO
var fade=GradientTexture2D.new()

func bind(owner):
	game=owner
	game.online.account.bind(self)
	editor_field(order_field,"Nome da seita")
	order_field.max_length=12
	editor_field(alias_field,"Nome permanente")
	alias_field.max_length=12
	editor_field(chat_field,"Mensagem")
	chat_field.max_length=72
	editor_field(input_box,"wss://servidor")
	input_box.text=game.online.endpoint
	editor_field(code_box,"Código de 5 dígitos")
	code_box.max_length=5
	code_box.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_NUMBER
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	fade.gradient=Gradient.new()
	fade.gradient.colors=PackedColorArray([Color("071622fc"),Color("0d2331f2"),Color("112739c4"),Color("0e233300")])
	fade.gradient.offsets=PackedFloat32Array([0,.39,.66,1.0])
	fade.width=512

func clear_inputs():
	if game:
		game.online.compass.hold=-1
		game.online.drive.charging=-1
	fingers.clear()
	joystick=-1
	orbit_touch=-1
	held=0
	zones.clear()

func box(r,col,border=Color.TRANSPARENT,radius=10):
	var style=StyleBoxFlat.new()
	style.bg_color=col
	style.border_color=border
	style.set_border_width_all(1 if border.a>0 else 0)
	style.set_corner_radius_all(radius)
	draw_style_box(style,r)

func txt(s,x,y,sz,color=CREAM,center=false,font=FACE):
	var at=Vector2(x,y)
	if center: at.x-=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x/2
	draw_string(font,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,color)

func line(a,b,c,t=2.0):
	draw_line(a,b,c,t,true)

func diamond(p,r,c,fill=false):
	var q=PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r,p+Vector2.UP*r])
	if fill: draw_colored_polygon(q,c)
	else: draw_polyline(q,c,2,true)

func glyph(p,k,s,c):
	draw_set_transform(p,0,Vector2.ONE*s)
	if k==0 or k==1:
		draw_set_transform(p,.7,Vector2.ONE*s)
		line(Vector2(0,23),Vector2(0,-15),c,4)
		if k==0:
			line(Vector2(-10,7),Vector2(10,7),c,3)
			draw_colored_polygon(PackedVector2Array([Vector2(-4,4),Vector2(-4,-16),Vector2(0,-25),Vector2(4,-16),Vector2(4,4)]),c)
			line(Vector2(0,2),Vector2(0,-14),DARK,1)
		else:
			diamond(Vector2(0,-15),12,c)
			line(Vector2(0,-5),Vector2(9,7),c,3)
	elif k==2:
		for i in 4:
			box(Rect2(-17+i*9,-15-3*sin(i),7,17),c,Color.TRANSPARENT,3)
		box(Rect2(-17,3,33,11),c,Color.TRANSPARENT,4)
		line(Vector2(-10,18),Vector2(10,18),c,4)
	elif k==3:
		for i in [-1,1]:
			line(Vector2(i*12-8,-12),Vector2(i*12+5,0),c,4)
			line(Vector2(i*12+5,0),Vector2(i*12-8,12),c,4)
	elif k==4:
		diamond(Vector2.ZERO,22,c)
		diamond(Vector2.ZERO,10,c,true)
		line(Vector2(-24,0),Vector2(24,0),c)
	else:
		for i in 3:
			draw_arc(Vector2.ZERO,8+i*6,0,TAU,40,c,2,true)
	draw_set_transform(Vector2.ZERO)

func button(r,s,id,primary=false,sz=25):
	box(r,GOLD if primary else Color("0d2634ed"),Color("ffedbf") if primary else Color("759193"),7)
	txt(s,r.get_center().x,r.get_center().y+sz*.32,sz,DARK if primary else CREAM,true)
	zones.append([r,id])

func backdrop():
	draw_texture_rect(fade,Rect2(0,0,maxf(820,w*.631),h),false)
	var v=h*.5-360
	var l=clampf(w*.059,64,140)
	for i in 56:
		var x=fposmod(i*159+game.time*(14+i%13),w+90)-40
		var y=fposmod(i*341+game.time*(19+i%17),h+50)-20
		if x>w*.44 and not game.path.data.low and game.scape.dusk<.6:
			var d=Vector2(1,0).rotated(i+game.time*1.2)*(2+i%5)
			line(Vector2(x,y)-d,Vector2(x,y)+d,Color("ffbcc6bb"),2+i%3)
	var p=Vector2(l+17,v+67)
	diamond(p,18,GOLD)
	diamond(p,10,GOLD,true)
	line(p-Vector2(0,25),p+Vector2(0,25),GOLD,1)
	txt("C O N T I N E N T E   V I V O    •    0.13.0",l+54,v+74,18,GOLD)
	if game.scene=="title":game.gate.title(self,l,v)
	elif game.scene=="account":game.online.account.draw(self,l,v)
	elif game.scene=="life":game.gate.panel(self,l,v)
	elif game.scene=="updates":
		update_panel(l,v)
	elif game.scene=="choose": home(l,v)
	elif game.scene=="lan":
		txt("Duelo Wi-Fi",l,v+143,49,CREAM,false,TITLE)
		txt("Conectem os dois celulares à mesma rede.",l,v+183,21,FAINT)
		button(Rect2(l,v+207,440,64),"Criar sala","host",true)
		txt("Ou digite o IP da sala",l,v+310,23,CREAM)
		box(Rect2(l,v+324,440,61),DARK,Color("809597"))
		txt(game.address+"_",l+17,v+365,28,JADE)
		for i in 12:
			var key=["1","2","3","4","5","6","7","8","9",".","0","Apagar"][i]
			button(Rect2(l+(i%4)*112,v+397+60*floori(i/4.0),104,54),key,"pad"+key,false,22)
		button(Rect2(l,v+590,190,64),"Voltar","back")
		button(Rect2(l+206,v+590,234,64),"Entrar","join",true)
		txt(game.info,l,v+685,19,GOLD)
	elif game.scene=="waiting":
		txt("Duelo Wi-Fi",l,v+196,49,CREAM,false,TITLE)
		txt("Aguardando o rival…" if game.seat==0 else "Entrando na sala…",l,v+268,30,CREAM)
		txt(game.info,l,v+335,25,JADE)
		if game.seat==0: txt("No outro celular, digite o IP e toque em Entrar.",l,v+395,21,FAINT)
		button(Rect2(l,v+475,250,68),"Cancelar","back")

	else: panel(l,v)

func round_button(p,r,id,k,label,cd=0.0,primary=false):
	var c=GOLD if primary else CREAM
	draw_circle(p,r,Color("102531ed"))
	draw_circle(p,r-5,Color("27746dba") if primary else Color("13313aaa"))
	draw_arc(p,r,0,TAU,64,c,2,true)
	draw_arc(p,r-5,0,TAU,64,Color("e9d69d66"),1,true)
	if cd>.05: txt("%.1f"%cd,p.x,p.y+9,29,FAINT,true)
	else:
		glyph(p+Vector2(0,-10),k,r/58.0,c)
		txt(label,p.x,p.y+r*.56,19,c,true)
	zones.append([Rect2(p-Vector2.ONE*r,Vector2.ONE*2*r),id])

func battle():
	var sim=game.sim
	var me=sim.fighters[game.seat]
	var foe=sim.fighters[1-game.seat]
	for i in 2:
		var f=me if i==0 else foe
		var x=62 if i==0 else w-438
		box(Rect2(x,30,376,85),Color("0b1f2de8"),Color("f2dda344"))
		var names=["Lótus","Brasa","Nevoeiro","Cedro","Eco","Vento","Nuvem","Trovão","Dragão"]
		var label="Você" if i==0 else ("Fera" if sim.beast else (names[sim.wave-1] if sim.solo else "Rival"))
		txt(label+"   /   "+Dojo.ARMS[f.kind],x+18,62,23)
		txt(str(ceili(f.hp))+" / "+str(f.maxhp),x+305,62,17,FAINT,true)
		box(Rect2(x+18,78,340,15),Color("45515a"))
		if f.hp>0: box(Rect2(x+18,78,340*f.hp/f.maxhp,15),JADE if i==0 else Color("f07b63"))
		var model=game.hero if i==0 else game.rival
		var pos=game.camera.unproject_position(model.position+Vector3.UP*2.54)
		if f.flash>0:
			var hit=game.camera.unproject_position(model.position+Vector3.UP*1.2)
			for j in 10:
				var ray=Vector2.RIGHT.rotated(j*TAU/10.0)
				var length=(.31-f.flash)*243
				line(hit+ray*length,hit+ray*(length+16),Color(1,.84,.44,f.flash*3),3)
			var y=pos.y-48*(.31-f.flash)/.31
			draw_string_outline(FACE,Vector2(pos.x-18,y),"-"+str(f.last),HORIZONTAL_ALIGNMENT_LEFT,-1,34,7,DARK)
			txt("-"+str(f.last),pos.x-18,y,34,CREAM)
		if f.warning>0:
			diamond(pos,16,Color("e24d31"),true)
			txt("!",pos.x,pos.y+8,25,CREAM,true)
	button(Rect2(w*.5-104,30,208,62),"Sair da luta" if sim.solo else "Sair do duelo","back",false,22)
	box(Rect2(62,120,376,44),Color("0b1f2de8"))
	txt("Guarda",80,150,19,FAINT)
	if me.guard>0: box(Rect2(166,137,254*me.guard/100,10),GOLD)
	if sim.solo or sim.beast:
		box(Rect2(w*.5-129,100,258,42),Color("0d202fee"))
	if game.online.active and game.online.team.size()==2:
		txt(("Aguardando • " if game.online.waiting else "Equipe • ")+"%d × %d"%game.online.team,w*.5,128,19,GOLD,true)
	if game.online.league=="raid":
		txt("Aliado  %d / 180"%game.online.ally,w*.5,128,21,JADE,true)
	elif sim.solo:
		if sim.art>=0:
			var effect=game.dao
			var tone=Color(effect.TINT[sim.art%6])
			box(Rect2(62,169,376,42),Color("0b1f2de8"))
			txt("Especial   •   "+effect.TECH[sim.art]+"   Nv. "+str(sim.art_level),80,197,19,tone)
			if me.special and me.attack>0:
				var point=game.camera.unproject_position(game.hero.position+Vector3.UP)
				var extent=clampf(1.-me.attack/.24,0.,1.)
				for i in 3:
					draw_arc(point,42+extent*140+i*9,i*2.+extent*4,i*2.+extent*4+PI,46,Color(tone,1.-extent),4,true)
		txt(("Fera • Fase II" if game.jade.phase else "Fera espiritual") if sim.beast else game.jade.PEOPLE[game.jade.trial] if game.jade.trial>=0 else "Desafio %d / 9"%sim.wave,w*.5,125,20,CREAM,true)
		if sim.beast and game.journey.boss>=0:
			txt(game.journey.BOSSES[game.journey.boss],w*.5,171,20,GOLD,true)
	if me.stun>0 or me.revenge>0:
		box(Rect2(w*.5-148,202,296,54),DARK,GOLD)
		txt("Contra-ataque!" if me.revenge>0 else "Guarda quebrada",w*.5,238,25,GOLD,true)
	if game.scene=="result":
		zones.clear()
		draw_rect(Rect2(0,0,w,h),Color("09161c94"))
		var mid=Vector2(w,h)*.5
		box(Rect2(mid-Vector2(274,162),Vector2(548,324)),Color("102433f9"),GOLD,16)
		var won=sim.ended==game.seat
		var title="Empate" if sim.ended==2 else ("Vitória" if won else "Derrota")
		txt(title,mid.x,mid.y-67,53,GOLD,true,TITLE)
		var msg="Duelo encerrado"
		if sim.solo:
			msg=game.prize if won else "Seu Qi foi preservado."
		elif game.online.league=="raid": msg="O dragão caiu!   +25 pedras" if won else "Incursão encerrada"
		elif game.online.active: msg="Pontuação   "+str(game.online.score)
		elif game.ready_again: msg="Aguardando o rival…"
		elif game.other_ready: msg="Seu rival pediu revanche."
		txt(msg,mid.x,mid.y-5,23,FAINT,true)
		button(Rect2(mid.x-235,mid.y+49,196,70),"Menu","back")
		if not game.ready_again:
			button(Rect2(mid.x-21,mid.y+49,255,70),("Próximo" if won else "Tentar de novo") if sim.solo else ("Voltar" if game.online.active else "Revanche"),"retry",true)
		return
	if me.chain>0 and me.combo>=2 and me.attack>0:
		var title=["Lua crescente","Recuo","Fôlego","Fenda","Impacto","Passo veloz"][int(me.kind)] if me.combo==3 else "Segundo golpe"
		box(Rect2(w*.5-130,151,260,47),Color("0b1f2deb"),GOLD)
		txt(title,w*.5,182,22,JADE,true)
	var center=Vector2(172,h-153)
	draw_circle(center,99,Color("10253685"))
	draw_arc(center,99,0,TAU,64,Color("fff4cfa9"),3,true)
	draw_circle(center+game.stick*62,39,Color("fff4cfc5"))
	round_button(Vector2(w-152,h-141),80,"hit",me.kind,"Atacar",0,true)
	round_button(Vector2(w-305,h-99),58,"dash",3,"Esquiva",me.dash)
	round_button(Vector2(w-278,h-237),62,"power",4,Dojo.SKILL[me.kind],me.spin)
	round_button(Vector2(w-121,h-303),59,"focus",5,"Defesa")
	if game.age<4.0 and sim.solo and sim.wave==1:
		box(Rect2(w/2-239,h-83,478,55),Color("101e29ec"))
		txt("Defenda no instante do golpe para contra-atacar.",w/2,h-48,19,CREAM,true)
	if sim.countdown>0:
		txt(str(ceili(sim.countdown)),w*.5,h*.5,95,CREAM,true,TITLE)

func _draw():
	if not game: return
	if game.scene!="account":
		game.online.account.mail.hide()
		game.online.account.password.hide()
	alias_field.hide()
	order_field.hide()
	chat_field.visible=game.scene=="plaza"
	input_box.visible=game.scene=="online" and not game.online.active
	code_box.visible=game.scene=="online" and game.online.active and game.online.name_tag!="" and not game.online.queue
	w=size.x
	h=size.y
	zones.clear()
	if game.scene=="plaza":game.online.plaza(self,chat_field)
	elif game.scene=="journey":game.journey.draw(self)
	elif game.scene=="jade":game.jade.panel(self)
	elif game.scene in ["fight","result"]:
		battle()
		if game.scene=="fight" and game.online.pve:
			var online=game.online
			var book=online.hero.life.jade
			for i in 5:
				var label=("%.1f"%online.skills[i]) if online.skills[i]>0 else (game.dao.ELEMENT[int(book.skills[i])%6] if i<4 else "Suprema")
				button(Rect2(w*.5-255+i*103,h-82,98,65),label,"cast"+str(i),i==4,18)
		elif game.scene=="fight" and game.sim.solo:
			var j=game.jade
			for i in 5:
				var id=j.s.skills[i] if i<4 else j.s.ult
				var label=("%.1f"%j.cd[i]) if j.cd[i]>0 else (game.dao.ELEMENT[id%6] if i<4 else "Suprema")
				button(Rect2(w*.5-255+i*103,h-82,98,65),label,"cast"+str(i),i==4,18)
			if j.glow>0:
				draw_arc(game.camera.unproject_position(game.rival.position+Vector3.UP),(.51-j.glow)*280,0,TAU,44,Color(Color(game.dao.TINT[j.last%6]),j.glow*2),6)
	elif game.scene=="world": explore()
	else: backdrop()
	if game.path.ttl>0:
		var msg=game.path.toast
		var width=FACE.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+48
		var top=182 if game.scene=="plaza" and game.online.roam else 12
		if game.scene=="plaza" and game.online.compass.sheet!="":top=h-66
		box(Rect2((w-width)/2,top,width,51),Color("0d222dfc"),JADE)
		txt(msg,w/2,top+34,21,JADE,true)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and game:
		clear_inputs()
		game.stick=Vector2.ZERO

func _input(e):
	if not game: return
	if e is InputEventScreenTouch: touch(e.index,e.position,e.pressed)
	elif e is InputEventScreenDrag: drag(e.index,e.position)
	elif e is InputEventMouseButton and e.button_index==1 and e.device!=-1: touch(99,e.position,e.pressed)
	elif e is InputEventMouseMotion and e.device!=-1: drag(99,e.position)

var orbit_y=0.
func drag(index,p):
	if orbit_touch==index:
		var dx=clampf(p.x-orbit_x,-140,140)
		orbit_x=p.x
		if game.scene=="plaza":
			game.online.turn-=dx*.007
			game.online.drive.pitch=clampf(game.online.drive.pitch+(p.y-orbit_y)*.004,-.17,.41)
			orbit_y=p.y
		elif game.scene=="world":game.yaw-=dx*.008
		else:game.preview_turn+=dx*.009
	if joystick==index: game.stick=((p-origin)/(game.online.compass.book.travel() if game.scene=="plaza" else 64.)).limit_length()

func touch(index,p,down):
	if not down:
		if game.online.drive.charging==index and game.scene=="plaza":
			var drive=game.online.drive
			drive.charging=-1
			game.online.social("release" if drive.buildup>=.5 else "cancel",chat_field)
			if drive.buildup<.5:game.path.say("Segure Potência até a barra ficar dourada")
		if game.online.compass.hold==index:game.online.compass.hold=-1
		if orbit_touch==index: orbit_touch=-1
		if joystick==index:
			joystick=-1
			game.stick=Vector2.ZERO
			if game.scene=="plaza" and game.online.roam:game.online.motion()
		fingers.erase(index)
		held=0
		for key in fingers: held|=fingers[key]
		return
	for i in range(zones.size()-1,-1,-1):
		var z=zones[i]
		if not z[0].has_point(p): continue
		var id=z[1]
		if id=="social/windup":
			game.online.compass.hold=-1
			game.online.drive.charging=index
			game.online.drive.buildup=0.
		if id=="social/strike":
			game.online.drive.charging=-1
			game.online.compass.hold=index
			game.online.compass.repeat=game.online.M.DELAY[game.online.M.weapon(game.online.hero)]+.045
		if id in ["power","focus","hit","dash"] and p.distance_to(z[0].get_center())>z[0].size.x*.5+3: continue
		if game.scene=="result" and (id not in ["back","retry"] or game.age<.23): return
		if id.begins_with("r/"):
			game.journey.act(id.substr(2))
			return
		if id.begins_with("j/"):
			game.jade.act(id.substr(2))
			return
		if id.begins_with("cast"):
			if game.online.pve:game.online.send({"t":"cast","i":int(id.right(1))})
			else:game.jade.cast(int(id.right(1)))
			return
		if game.scene!="fight" and not id.begins_with("social/"): game.audio.play("tap")
		match id:
			"updates":
				game.change("updates")
				if Updates.state in ["idle","error"]: Updates.check()
			"check": Updates.check()
			"install": Updates.install()
			"close": get_tree().quit()
			"apk": OS.shell_open(Updates.RELEASE)
			"solo": game.start_solo()
			"back": game.menu()
			"lan": game.change("lan")
			"host": game.open_room(true)
			"join": game.open_room(false)
			"retry": game.replay()
			"hit","focus":
				fingers[index]=Dojo.HIT if id=="hit" else Dojo.GUARD
				held|=fingers[index]
				game.buttons|=held
			"power": game.buttons|=Dojo.POWER
			"dash": game.buttons|=Dojo.DODGE
			"use": game.land.use(game)
			_:
				if id.begins_with("weapon"):
					game.choice=int(id.right(1))
					game.hero.equip(game.choice)
					game.save_progress()
				elif not id.begins_with("pad"): navigate(id)
				if id.begins_with("pad"):
					if id=="padApagar": game.address=game.address.left(-1)
					elif game.address.length()<15: game.address+=id.substr(3)
		return
	if game.scene=="plaza" and game.online.compass.sheet!="":return
	if (game.scene in ["world","looks","arms","choose"] or (game.scene=="plaza" and game.online.roam)) and p.x>w*.47 and orbit_touch==-1:
		orbit_touch=index
		orbit_x=p.x
		orbit_y=p.y
	if (game.scene in ["fight","world"] or (game.scene=="plaza" and game.online.roam)) and p.x<w*.46 and p.y>h*.42 and joystick==-1:
		joystick=index
		origin=game.online.compass.book.center(h) if game.scene=="plaza" else Vector2(172,h-153)
		drag(index,p)

func update_panel(l,v):
	txt("Atualizações",l,v+160,46,CREAM,false,TITLE)
	txt("Versão instalada   "+Updates.current_name,l,v+210,24,FAINT)
	var label=Updates.message
	if Updates.state=="downloading":
		label="Baixando   "+str(int(100.0*Updates.req.get_downloaded_bytes()/Updates.offer.bytes))+"%"
	txt(label,l,v+300,23,JADE)
	match Updates.state:
		"available":
			txt(Updates.offer.notes.left(43),l,v+351,21,CREAM)
			button(Rect2(l,v+403,440,74),"Baixar  •  "+String.humanize_size(Updates.offer.bytes),"install",true)
		"restart": button(Rect2(l,v+403,440,74),"Fechar jogo","close",true)
		"native": button(Rect2(l,v+403,440,74),"Ver APK no GitHub","apk",true)
		"checking","downloading":
			var ratio=fposmod(game.time,1.6)/1.6
			if Updates.state=="downloading": ratio=clampf(float(Updates.req.get_downloaded_bytes())/Updates.offer.bytes,0,1)
			box(Rect2(l,v+354,440,8),DARK)
			box(Rect2(l,v+354,440*ratio,8),JADE)
		_: button(Rect2(l,v+403,440,74),"Verificar novamente","check",true)
	button(Rect2(l,v+527,440,70),"Voltar","back")

var selected_sect=0
var order_field=LineEdit.new()
var alias_field=LineEdit.new()
var chat_field=LineEdit.new()
var input_box=LineEdit.new()
var code_box=LineEdit.new()
func editor_field(field,placeholder):
	add_child(field)
	field.placeholder_text=placeholder
	field.add_theme_font_override("font",FACE)
	field.add_theme_font_size_override("font_size",24)
	field.max_length=160
	field.hide()
func navigate(id):
	if id.begins_with("ui/"):
		game.online.compass.book.act(game.online,id.substr(3))
		return
	if id.begins_with("socialg/"):
		game.online.company.action(game.online,id.substr(8))
		return
	if id.begins_with("hall/"):
		game.online.compass.hall.action(game.online,id.substr(5))
		return
	if id.begins_with("pulse/"):
		game.online.compass.news.action(game.online,id.substr(6))
		return
	if id.begins_with("blade/"):
		game.online.compass.arsenal.action(game.online,id.substr(6))
		return
	if id.begins_with("trail/"):
		game.online.compass.action(game.online,id.substr(6))
		return
	if id.begins_with("email/"):
		game.online.account.act(game.online,id.substr(6))
		return
	if id=="account":
		game.change("account")
		return
	if id.begins_with("gate/"):
		game.gate.act(game,id.substr(5))
		return
	if id=="alias":
		if game.online.approval!="name/"+alias_field.text:
			game.online.approval="name/"+alias_field.text
			game.path.say("Nome permanente • toque novamente para confirmar")
		else:game.online.send({"t":"name","name":alias_field.text})
		return
	if id=="backup_online":
		game.online.safeguard()
		return
	if id=="recover_online":
		game.online.recover()
		return
	if id.begins_with("social/"):
		game.online.social(id.substr(7),chat_field)
		return
	if id.begins_with("net/"):
		var op=id.substr(4)
		if op in ["duo","trio"]:
			game.change("online")
			game.online.enqueue(op)
			return
		if op=="ranks":
			game.online.send({"t":"ranks"})
			game.change("ranks")
		elif op=="life":game.change("life")
		elif op=="profile":game.change("profile")
		elif op=="lobby":game.change("online")
		elif op.begins_with("join"):game.online.send({"t":"action","action":"join","id":int(op.right(1))})
		else:game.online.send({"t":"action","action":op})
		return
	if id=="resume02" and not game.dao.s.seen and game.level==0:
		game.level=4
		game.dao.s.stats.fill(4)
		game.path.data.paths=[2,2,2]
		game.dao.note("Retomada • Mestre do Céu")
		game.save_progress()
		game.dao.receive("stone")
		return
	if id.begins_with("dao/"):
		game.dao.receive(id.substr(4))
		return
	if id.begins_with("go/"):
		game.path.go(id.substr(3))
		return
	if id.begins_with("sect"):
		selected_sect=int(id.right(1))
		game.change("confirm")
		return
	if id.begins_with("pick"):
		var i=int(id.right(1))
		var a=game.path.data.look
		a[i]=posmod(a[i]+(-1 if id.contains("-") else 1),[2,3,6,6,4,3][i])
		game.dress()
		game.save_progress()
		return
	match id:
		"zoom":game.view_zoom()
		"day":
			game.path.data.sun=(game.path.data.sun+1)%3
			game.save_progress()
		"official": input_box.text=game.online.PUBLIC_URL
		"connect": game.online.connect_server(input_box.text.strip_edges())
		"raid": game.online.enqueue("raid")
		"confirm_sect":
			game.path.activity("sect"+str(selected_sect))
			game.change("sect")
		"rank": game.online.enqueue("rank")
		"private":
			if code_box.text.length()==5 and code_box.text.is_valid_int():
				game.online.enqueue("friend",code_box.text)
			else: game.online.status="Use cinco algarismos."
		"monster": game.start_solo(true)
		_: game.path.activity(id)
func tier():
	if not game.dao.s.seen and game.level==0 and game.path.data.stage==0:return "Mortal   /   Raiz oculta"
	return Dojo.REALMS[game.level]+"   /   "+game.path.STAGES[game.path.data.stage]
func gauge(x,y,width):
	var p=game.path
	txt(tier(),x,y,22,CREAM)
	txt("%d / %d Qi"%[game.qi,p.cap()],x+width-69,y,20,JADE,true)
	box(Rect2(x,y+16,width,9),Color("486068"))
	if game.qi>0: box(Rect2(x,y+16,maxf(9,width*game.qi/p.cap()),9),JADE)
func home(x,y):
	var p=game.path
	var alert=Updates.state in ["available","native","restart"]
	button(Rect2(w-253,24,195,56),"Atualizar" if alert else "Atualizações","updates",alert,21)
	button(Rect2(w-399,24,134,56),"Ajustes","go/settings",false,21)
	button(Rect2(w-575,24,164,56),"Aparência","go/looks",false,21)
	button(Rect2(w-735,24,145,56),"Início","gate/title",false,21)
	txt("Ascensão",x-3,y+147,62,CREAM,false,TITLE)
	txt("Celestial",x-3,y+206,62,CREAM,false,TITLE)
	gauge(x,y+260,491)
	button(Rect2(x,y+318,491,78),"Cultivar" if not p.data.retreat else "Voltar ao retiro","go/sanctuary",true,29)
	for i in 6:
		var title=["Explorar","Armas","Oficina","Seita","Arena","Multiplayer"][i]
		var idx=["world","arms","workshop","sect","arena","multi"][i]
		button(Rect2(x+251*(i%2),y+410+82*floori(i/2.0),240,69),title,"go/"+idx,false,24)
	button(Rect2(w*.757-183,y+469,366,64),"Dao, forja e masmorras","r/tab0",false,22)
	button(Rect2(w*.757-183,y+549,366,66),"Despertar das Seitas","j/p0",true,23)
	var xx=w*.757
	box(Rect2(xx-183,y+632,366,66),Color("092433e5"),Color("ffd088a1"),32)
	glyph(Vector2(xx-133,y+665),[0,1,2,0,1,0][game.choice],.75,GOLD)
	txt(Dojo.ARMS[game.choice]+"   •   "+p.STYLES[p.data.style],xx+17,y+672,22,CREAM,true)
	zones.append([Rect2(xx-183,y+632,366,66),"go/arms"])
func pair(x,y,a,aid,b,bid,primary=false):
	button(Rect2(x,y,245,65),a,aid,primary,22)
	button(Rect2(x+257,y,245,65),b,bid,false,22)
func row(x,y,label,id,primary=false):
	button(Rect2(x,y,502,63),label,id,primary,22)
func panel(x,y):
	var p=game.path
	var d=p.data
	var scene=game.scene
	var names={"looks":"Aparência","confirm":"Juramento","sanctuary":"Santuário","breath":"Meditação","retreat":"Retiro isolado","rite":"Travessia","ascended":"Ascensão","forms":"Formas marciais","arms":"Arsenal","workshop":"Oficina","sect":"Seitas","map":"Viajar","arena":"Arena","multi":"Multiplayer","online":"Arena online","stats":"Meridianos","settings":"Ajustes","quest":"Diário","orders":"Territórios"}
	if scene=="ranks":
		txt("Pódio mundial",x,y+139,37,GOLD)
		txt("Arena   •   "+game.online.top,x,y+195,19,JADE)
		for i in game.online.ranks.size():
			var data=game.online.ranks[i]
			txt(["Camada","Vitórias","Chefes","Forja","Pedras","Karma"][i],x,y+260+i*51,21,CREAM)
			txt(str(data[0])+"   •   "+str(int(data[1])+int(i==0)),x+240,y+260+i*51,21,GOLD)
		row(x,y+610,"Voltar à arena","net/lobby")
		return
	if scene=="profile" and not game.online.hero.is_empty():
		var a=game.online.hero
		txt(game.online.name_tag,x,y+139,37,GOLD)
		if not a.has("alias"):
			alias_field.position=Vector2(x+550,y+100)
			alias_field.size=Vector2(318,64)
			alias_field.show()
			button(Rect2(x+884,y+100,168,64),"Definir nome","alias",false,19)
		txt(game.dao.ROOT[int(a.root)]+"  •  "+p.REALMS[int(a.level)/9]+"  "+str(int(a.level)%9+1),x,y+191,21,JADE)
		txt("%d Qi   /   %d pedras   /   %d minérios"%[a.qi,a.coin,a.ore],x,y+230,21)
		pair(x,y+257,"Encerrar retiro" if a.rest else "Iniciar retiro","net/rest",Dojo.ARMS[int(a.weapon)],"net/weapon")
		row(x,y+344,"Forjar +%d   •   5 pedras e 2 minérios"%a.forge,"net/forge")
		if a.sect:txt(p.SECTS[int(a.sect)],x,y+461,24,GOLD)
		else:
			for i in 3:button(Rect2(x+i*168,y+425,160,59),["Espada","Elixires","Corpo"][i],"net/join"+str(i+1),false,20)
		pair(x,y+516,"Equipe 2 × 2","net/duo","Equipe 3 × 3","net/trio")
		pair(x,y+610,"Pódio mundial","net/ranks","Voltar","net/lobby")
		return
	if scene in ["roots","ceremony","practice","training","threshold","arts","books","log","bag"]:
		cultivation(x,y)
		return
	txt(names.get(scene,""),x,y+146,44,CREAM,false,TITLE)
	var back="back"
	match scene:
		"sanctuary":
			gauge(x,y+198,502)
			row(x,y+250,"Meditar e circular Qi","go/breath",game.qi<p.cap())
			pair(x,y+326,"Retiro isolado","go/retreat","Treinar formas","go/forms")
			pair(x,y+402,"Meridianos","go/stats","Elixir   ×%d"%d.pills,"elixir")
			row(x,y+478,advance_label(),"go/rite",game.qi>=p.cap() and not p.peak())
			button(Rect2(x+232,y+626,270,66),"Preparar tribulação","go/threshold",false,21)
			txt("Meditação   +%.1f Qi/s    •    Faltam %d s"%[p.speed(),ceili((p.cap()-game.qi)/p.speed())],x,y+584,21,JADE)
			hub(y)
		"breath","rite","forms","retreat","ascended":
			ritual(x,y)
			if scene!="retreat": back="go/sanctuary"
		"arms":
			txt("Toque para equipar e ver sua arma.",x,y+193,22,FAINT)
			for i in 6:
				var r=Rect2(x+258*(i%2),y+222+104*floori(i/2.0),246,92)
				var active=i==game.choice
				box(r,Color("245451") if active else Color("132a38ee"),GOLD if active else Color("54717b"))
				glyph(r.position+Vector2(32,45),[0,1,2,0,1,0][i],.81,GOLD if active else FAINT)
				txt(Dojo.ARMS[i],r.position.x+66,r.position.y+38,25)
				txt(Dojo.TIP[i],r.position.x+66,r.position.y+67,18,FAINT)
				zones.append([r,"weapon"+str(i)])
			row(x,y+542,"Estilo   •   "+p.STYLES[d.style]+"    /    Trocar","style")
			box(Rect2(w*.76-168,y+562,336,62),Color("0d202fee"))
			txt(["Recarga rápida","Terceiro golpe +6","Defesa reforçada"][d.style],w*.76,y+605,22,CREAM,true)
		"stats":
			meridians(y)
			txt("Pedras espirituais   %d"%d.coin,x,y+195,23,GOLD)
			for i in 3:
				var v=d.paths[i]
				var label=["Pulmão   •   Qi","Coração   •   Vida","Punho   •   Ataque"][i]
				row(x,y+222+i*77,label+"   %d/5     "%v+("%d pedras"%(5+4*v) if v<5 else "Completo"),"path"+str(i))
			txt("Vida %d   •   Bônus de ataque +%d"%[125+game.level*25+p.heal(),game.level*3+p.force()],x,y+469,22,JADE)
			txt(Dojo.ARMS[game.choice]+"   •   Proficiência %d"%d.mastery[game.choice],x,y+504,21,FAINT)
			row(x,y+539,"Abrir canal   •   Compreensão %d / 3"%d.exp,"insight",d.exp>=3)
			back="go/sanctuary"
		"workshop":
			txt("%d ervas    •    %d minérios    •    %d pedras"%[d.herb,d.ore,d.coin],x,y+194,22,JADE)
			pair(x,y+219,"Elixir   •   3 ervas","brew","Usar   ×%d"%d.pills,"elixir")
			row(x,y+296,"Talismã %d/8   •   2 minérios + %d pedras"%[d.gear,4+d.gear*2],"forge")
			row(x,y+372,"Manual de Qi %d/5   •   %d pedras"%[d.method,8+d.method*4],"book")
			pair(x,y+449,("3 ervas por 3 pedras" if d.map==1 else "2 ervas por 3 pedras"),"buy","Vender 1 erva","sell")
			pair(x,y+526,"Jardim diário","daily","Diário","go/quest")
		"confirm":
			txt(p.SECTS[selected_sect],x,y+238,34,GOLD)
			txt(["","Meditação +0,65 Qi/s e bônus de espada.","+12 vida e +8 de pureza na alquimia.","Retiro +0,45 Qi/s e bônus de vida."][selected_sect],x,y+307,22,JADE)
			txt("O juramento é permanente neste personagem.",x,y+382,21,CREAM)
			row(x,y+456,"Fazer juramento","confirm_sect",true)
			back="go/sect"
		"sect":
			if d.sect==0:
				txt("Escolha permanente neste personagem.",x,y+198,22,GOLD)
				for i in 3:
					row(x,y+236+i*97,["Palácio da Espada Celestial","Vale dos Mil Elixires","Templo do Corpo Imortal"][i],"sect"+str(i+1))
			else:
				txt(p.SECTS[d.sect]+"   /   "+p.rank(),x,y+208,21,JADE)
				txt("Mérito %d   •   Promoção em Despertar das Seitas"%d.merit,x,y+254,21,FAINT)
				row(x,y+293,"Doar 2 ervas   •   +10 mérito","donate",true)
				row(x,y+371,"Raposa %d/5   •   Alimentar com 3 ervas"%d.pet,"pet")
				row(x,y+450,"Disputar territórios","go/orders")
				txt("Vitórias solo rendem 5 de mérito.",x,y+574,21,FAINT)
		"orders":
			txt("Campanha local   •   Vença na arena pela seita.",x,y+204,21,FAINT)
			for i in 3:
				var points=d.territory[d.sect-1]
				var target=[3,7,12][i]
				txt(p.MAPS[i],x,y+277+78*i,25,CREAM)
				txt("Dominado" if points>=target else "%d / %d"%( [points,target] ),x+400,y+277+78*i,22,JADE,true)
			row(x,y+501,"Desafiar guardião","solo",true)
			back="go/sect"
		"map":
			txt("Cada região tem um benefício próprio.",x,y+198,22,FAINT)
			for i in 6:
				var req=[0,0,1,3,4,5][i]
				button(Rect2(x,y+211+i*64,502,57),p.MAPS[i]+"   •   "+(p.REALMS[req] if game.level<req else ["Coleta","Mercado","Meditação","Retiro","Heranças","Feras"][i]),"travel"+str(i),i==d.map,20)
			back="go/world"
		"quest":
			if d.quest<p.TASKS.size():
				txt("Missão %d de %d"%[d.quest+1,p.TASKS.size()],x,y+218,23,JADE)
				txt(p.STORIES[d.quest],x,y+259,20,FAINT)
				txt(p.TASKS[d.quest],x,y+304,27)
				row(x,y+327,"Receber %d pedras"%p.GIFTS[d.quest],"quest",p.quest_ready())
			else: txt("Jornada do vale concluída",x,y+270,30,JADE)
			txt("Raposa do crepúsculo   •   Vínculo %d/5"%d.pet,x,y+456,22,GOLD)
			pair(x,y+504,"Explorar","go/world","Oficina","go/workshop")
		"arena":
			txt("Lutas opcionais   •   Sem custo de Qi",x,y+204,22,JADE)
			row(x,y+246,"Guardião   •   Desafio %d/9"%game.wave,"solo",true)
			row(x,y+332,"Caçar fera   •   "+p.MAPS[d.map],"monster")
			row(x,y+417,"Escolher arma","go/arms")
			pair(x,y+516,"Equipe 2 × 2","net/duo","Equipe 3 × 3","net/trio")
		"multi":
			txt("Atributos iguais para os dois jogadores.",x,y+210,22,FAINT)
			row(x,y+255,"Duelo na mesma rede Wi-Fi","lan",true)
			row(x,y+343,"Voltar à tela inicial","gate/title")
			txt("O modo online requer um servidor ativo.",x,y+467,21,GOLD)
		"online": online_panel(x,y)
		"looks":
			var names_list=[["Sereno","Flor de ameixa"],["Cauda alta","Coque","Duplo"],["Ônix","Castanho","Prata","Índigo","Jade","Cereja"],["Jade","Carmim","Safira","Marfim","Orquídea","Obsidiana"],["Pêssego","Mel","Cobre","Porcelana"],["Clássico","Esguio","Robusto"]]
			for i in 6:
				var yy=y+175+72*i
				box(Rect2(x+70,yy,362,63),Color("0c2535e8"),Color("39535b"),6)
				txt(["Rosto","Penteado","Cabelo","Traje","Pele","Porte"][i],x+88,yy+39,20,FAINT)
				txt(names_list[i][d.look[i]],x+313,yy+40,22,GOLD,true)
				for side in [-1,1]:
					var r=Rect2(x+(0 if side<0 else 440),yy,62,63)
					box(r,Color("153744"),Color("718787"),7)
					var c=r.get_center()
					for dir in [-1,1]:line(c+Vector2(5*side,0),c+Vector2(-5*side,dir*10),CREAM,3)
					zones.append([r,"pick"+("-" if side<0 else "+")+str(i)])
			button(Rect2(x+231,y+626,271,66),"Corpo inteiro" if game.zoom else "Aproximar","zoom",true,23)
			box(Rect2(w*.745-191,y+645,382,45),Color("081c2ccc"),Color.TRANSPARENT,20)
			txt("Arraste para girar",w*.745,y+676,21,CREAM,true)
		"settings":
			row(x,y+208,"Câmera   •   "+("Terceira pessoa" if d.close else "Elevada"),"camera")
			row(x,y+291,"Gráficos   •   "+["Baixa · 30 FPS","Média · 60 FPS","Alta · 60 FPS","Ultra · 60 FPS"][d.quality],"graphics")
			row(x,y+374,"Som   •   "+("Desligado" if d.mute else "Ligado"),"sound")
			row(x,y+457,"Luz   •   "+["Ciclo de dia e noite","Dia","Noite"][d.sun],"day")
			row(x,y+540,"Atualizações   •   "+Updates.current_name,"updates")
	button(Rect2(x,y+626,218,66),"Menu" if back=="back" else "Voltar",back,false,23)
func advance_label():
	if game.path.peak(): return "Imortalidade plena"
	return "Romper reino" if game.path.data.stage==8 else "Avançar camada"
func ritual(x,y):
	var p=game.path
	var mode=game.scene
	var d=p.data
	var pos=game.camera.unproject_position(game.hero.position+Vector3.UP*(1.05 if mode=="forms" else .86))
	var radius=clampf(h*.318,182,260)
	if mode!="forms": gauge(x,y+206,502)
	var timing=mode in ["breath","forms","rite"] or (mode=="practice" and game.dao.practice==0)
	var color=GOLD if mode=="rite" else JADE
	for i in 3:
		draw_arc(pos,radius+7*i,0,TAU,128,Color(color,.38 if i==0 else .22),1.6,true)
	for j in 48:
		var a=TAU*j/48+game.time*.03
		var u=Vector2.from_angle(a)
		line(pos+u*(radius+14),pos+u*(radius+(24 if j%4==0 else 18)),Color(GOLD,.74),1.5)
	for i in 30:
		var t=fposmod(i*.273+game.time*.24,1)
		var v=Vector2.from_angle(2.4*i+t*1.4)
		draw_circle(pos+v*(radius*(1-t)+12),1+i%3,Color(color,sin(PI*t)*.91))
	if timing:
		draw_arc(pos,radius,TAU*.505-PI/2,TAU*.795-PI/2,68,GOLD,8,true)
		var cursor=pos+Vector2.from_angle(TAU*p.flow-PI/2)*radius
		draw_circle(cursor,17,Color(color,.29))
		draw_circle(cursor,9,CREAM)
	if p.flash>0:
		draw_arc(pos,radius*(1.0-clampf(p.flash*.8,0,1)),0,TAU,128,Color(color,minf(1,p.flash*2)),4,true)
	if mode=="rite" and d.stage==8:
		var seed_val=floori(game.time*6)
		for side in [-1,1]:
			var prev=pos+Vector2(side*radius,-radius*1.5)
			for i in 12:
				var at=pos+Vector2(side*radius*(.94-.06*i)+sin(seed_val+i*11)*23,radius*(-1.45+.11*i))
				line(prev,at,Color("d5eaff"),2)
				prev=at
	if mode=="practice" and game.dao.practice==3:
		for k in 5:
			line(pos+Vector2.from_angle(-PI*.5+k*TAU/5)*radius,pos+Vector2.from_angle(-PI*.5+(k+2)*TAU/5)*radius,Color("efd09980"))
	if mode=="ascended":
		for j in 5:
			var t=fposmod(game.age*.42+j*.2,1)
			draw_arc(pos,32+t*radius*1.5,0,TAU,96,Color(GOLD,(1-t)*.88),3,true)
	match mode:
		"practice":
			var a=game.dao
			txt(a.TRAIT[a.practice]+"   •   "+str(a.s.stats[a.practice])+" / 18",x,y+306,30,GOLD)
			txt("Ciclos   %d / 3"%a.cycles,x,y+360,22,JADE)
			txt(["Fortalece o corpo e aumenta a vida.","+3 de compreensão para abrir canais.","Refina a energia e concede até 20 Qi.","Estabiliza a fundação e aumenta a vida."][a.practice],x,y+411,21,CREAM)
			if a.practice==0:
				row(x,y+475,"Temperar corpo","tap",absf(p.flow-.65)<.145)
				txt("Toque quando a luz cruzar o arco dourado.",x,y+579,20,FAINT)
				zones.append([Rect2(pos-Vector2.ONE*radius,Vector2.ONE*radius*2),"tap"])
			else:
				var hint=["","Toque na runa que corresponde à figura.","Toque na impureza vermelha.","Toque nos selos 1, 2 e 3 em ordem."][a.practice]
				txt(hint,x,y+492,22,GOLD)
				if a.practice==1:sigil(Vector2(x+240,y+560),a.target,GOLD)
				for i in 5:
					var u=pos+Vector2.from_angle(-PI*.5+i*TAU/5)*radius
					var hue=JADE
					if a.practice==2 and a.marks[i]==0:hue=Color("ff6660")
					if a.practice==3 and a.marks[i]<a.cycles:hue=GOLD
					draw_circle(u,40,DARK)
					draw_arc(u,40,0,TAU,48,hue,3,true)
					if a.practice==1:sigil(u,i,hue)
					elif a.practice==2:
						draw_circle(u,18,hue)
						diamond(u,10,DARK,true)
					else:txt(str(a.marks[i]+1),u.x,u.y+10,28,hue,true)
					zones.append([Rect2(u-Vector2.ONE*42,Vector2.ONE*84),"dao/mark/"+str(i)])
		"retreat":
			txt("Portas fechadas",x,y+309,33,GOLD)
			txt("+%d Qi acumulado"%p.rest_total(),x,y+371,31,JADE)
			txt("Dantian cheio em "+str(ceili(maxf(0,p.cap()-game.qi-p.rest_total())/p.retreat_rate()))+" s   •   Mesmo offline" if game.qi+p.rest_total()<p.cap() else "Dantian cheio. Encerre para absorver.",x,y+427,22)
			txt("Limite de 8 h ou até encher o dantian.",x,y+463,21,FAINT)
			row(x,y+514,"Encerrar e absorver","release",true)
		"ascended":
			txt("O selo se abriu",x,y+321,35,GOLD)
			txt(p.INSIGHTS[game.level],x,y+380,21,JADE)
			txt("+1 fruto e 10 pedras pela travessia" if d.stage==0 else "Sua nova camada foi salva.",x,y+420,20,FAINT)
			row(x,y+479,"Continuar cultivando","go/breath",true)
		"forms","breath","rite":
			if mode=="forms":
				txt(Dojo.ARMS[game.choice]+"   /   Proficiência %d"%d.mastery[game.choice],x,y+214,24,JADE)
				txt("Forma %d de 3"%(d.forms%3+1),x,y+298,32)
				txt("Complete três movimentos para fortalecer o corpo.",x,y+350,20,FAINT)
			elif mode=="rite":
				txt(("Tribulação" if d.stage==8 else "Passagem")+"   •   %d / %d selos"%[p.rite,p.need()],x,y+300,30,GOLD)
				txt("Erros   %d / 3   •   Risco de ferimento"%game.dao.misses if d.stage==8 else "Errou o tempo? Tente no próximo ciclo.",x,y+352,22,FAINT)
			else:
				txt("Meditação   +%.1f Qi/s"%p.speed(),x,y+303,28,JADE)
				txt("Compreensão %d   •   Ciclo %d/4"%[d.exp,p.discipline+1],x,y+355,22,FAINT)
			txt("Toque quando a luz passar pelo arco dourado.",x,y+410,21,CREAM)
			if mode=="breath" and game.qi>=p.cap(): row(x,y+475,advance_label(),"go/rite",true)
			else:
				row(x,y+475,{"breath":"Circular Qi","forms":"Executar forma","rite":"Firmar selo"}[mode],"tap",absf(p.flow-.65)<.145)
				zones.append([Rect2(pos-Vector2.ONE*radius,Vector2.ONE*radius*2),"tap"])
func online_panel(x,y):
	var o=game.online
	if not o.active:
		txt("Servidor Jade   •   Online",x,y+202,23,FAINT)
		input_box.position=Vector2(x,y+239)
		input_box.size=Vector2(502,64)
		pair(x,y+331,"Conectar","connect","Servidor Jade","official",true)
		row(x,y+420,"Recuperar com chave copiada","recover_online")
		txt("Guarde sua chave de recuperação em local seguro.",x,y+517,19,FAINT)
	elif o.name_tag!="" and not o.queue:
		txt(o.name_tag+"   •   %d pontos"%o.score,x,y+203,24,GOLD)
		pair(x,y+245,"Ranqueada","rank","Chefe em dupla","raid",true)
		code_box.position=Vector2(x,y+335)
		code_box.size=Vector2(248,63)
		button(Rect2(x+260,y+335,242,63),"Sala privada","private",false,22)
		button(Rect2(x,y+412,502,40),"Conta e recuperação","account",false,18)
		pair(x,y+456,"Cultivar","net/life","Mundo","social/enter",true)
	txt(o.status,x,y+568,19,JADE)
func explore():
	var weather=game.journey.weather()
	if weather==2:box(Rect2(0,0,w,h),Color("c5dfe542"))
	if weather in [1,3] and not game.path.data.low:
		for i in (80 if weather==1 else 165):
			var drop=Vector2(fposmod(i*138.1-game.time*135,w),fposmod(i*83+game.time*685,h))
			line(drop,drop+Vector2(-3,15),Color("cbecf588"),1)
	var a=game.land
	var d=game.path.data
	box(Rect2(54,28,369,93),Color("0b2131e9"))
	txt(game.path.MAPS[d.map],74,66,26,GOLD)
	txt("%d ervas    %d minérios    %d pedras"%[d.herb,d.ore,d.coin],74,99,19,CREAM)
	for i in 3: button(Rect2(w-492+i*148,30,138,62),["Mapa","Diário","Menu"][i],["go/map","go/quest","back"][i],false,22)
	for j in a.spots.size():
		if not a.spots[j].visible or game.camera.is_position_behind(a.vec(j)): continue
		var v=game.camera.unproject_position(a.vec(j)+Vector3.UP*(2.5 if j in [3,4,5,6,11,12] else 1.18))
		if v.x<72 or v.x>w-72 or v.y<146 or v.y>h-95: continue
		box(Rect2(v.x-66,v.y-25,132,34),Color("0c2536d0"))
		txt(game.jade.PEOPLE[d.map].split(" ")[0] if j==12 else a.NAMES[j],v.x,v.y,18,GOLD if j==a.who else CREAM,true)
	var radar=Vector2(w-146,203)
	draw_circle(radar,79,Color("0a1c29db"))
	draw_arc(radar,79,0,TAU,60,GOLD,1.5,true)
	for j in a.spots.size():
		if not a.spots[j].visible: continue
		var at=a.vec(j)
		var tone=JADE if j in [0,8,10,1,9] else (Color("ff8976") if j in [6,11] else GOLD)
		diamond(radar+Vector2(at.x,at.z).rotated(game.yaw)*4.9,4.8,tone,true)
	draw_circle(radar+a.pos.rotated(game.yaw)*4.9,5.5,Color.WHITE)
	var c=Vector2(172,h-153)
	draw_circle(c,99,Color("10253685"))
	draw_arc(c,99,0,TAU,64,Color("fff4cfa9"),3,true)
	draw_circle(c+game.stick*62,39,Color("fff4cfc5"))
	if a.who>=0:
		var verb=["Colher","Extrair","Aproximar","Negociar","Seita","Viajar","Desafiar","Cultivar","Colher","Extrair","Colher","Caçar","Conversar"][a.who]
		button(Rect2(w-305,h-146,243,85),verb,"use",true)
	else: button(Rect2(w-305,h-146,243,85),"Cultivar","go/sanctuary")

func sigil(pt,i,col):
	match i:
		0:diamond(pt,19,col)
		1:draw_arc(pt,19,0,TAU,36,col,3,true)
		2:
			for k in 3:line(pt+Vector2.UP.rotated(TAU*k/3)*21,pt+Vector2.UP.rotated(TAU*(k+1)/3)*21,col,3.)
		3:
			for k in 4:line(pt,pt+Vector2.UP.rotated(TAU*k/4)*20,col,4.)
		4:
			for k in 3:line(pt+Vector2(-18,12*k-12),pt+Vector2(18,12*k-12),col,3.)
func tablet(y,title):
	var cx=(w+550)*.5
	box(Rect2(cx-277,y+58,554,610),Color("081d2af5"),Color("a8895c"),18)
	box(Rect2(cx-268,y+67,536,592),Color.TRANSPARENT,Color("405257"),13)
	txt(title,cx,y+121,31,GOLD,true,TITLE)
	for side in [-1,1]:
		diamond(Vector2(cx+side*219,y+111),7,GOLD)
		line(Vector2(cx+side*32,y+144),Vector2(cx+side*218,y+144),Color("836e53"),1)
	diamond(Vector2(cx,y+144),5,JADE,true)
	return cx
func halo(o,r,c):
	var t=game.time
	for i in 4:
		var a=t*(.44 if i%2 else -.35)+i*PI*.5
		draw_arc(o,r+i*6,a,a+PI*.78,56,Color(c,.8),1.6,true)
		diamond(o+Vector2.from_angle(a)*(r+i*6),4,c,true)
	for i in 12:
		draw_circle(o,(1-i*.071)*r*(.82+sin(t*2.)*.07),Color(c,.055))
	draw_circle(o,r*.23,CREAM)
func hub(y):
	var a=game.dao
	var cx=tablet(y,"Caminho do Dao")
	halo(Vector2(cx-182,y+223),34,JADE)
	txt("Raiz "+a.ROOT[a.s.kind],cx-102,y+218,28,CREAM)
	txt("Absorção   ×%.2f"%a.rate(),cx-102,y+254,21,JADE)
	var labels=["Raiz e linhagem","Atributos e treino","Técnicas","Manuais","Inventário","Histórico"]
	for i in 6:
		button(Rect2(cx-237+242*(i%2),y+305+84*floori(i/2.),232,70),labels[i],"go/"+["roots","training","arts","books","bag","log"][i],false,21)
	txt("Técnica ativa   •   "+a.TECH[a.s.art],cx,y+595,21,GOLD,true)
	txt("Manual   •   "+a.MANUAL[a.s.book],cx,y+626,19,FAINT,true)
func meridians(y):
	var cx=tablet(y,"Rede de meridianos")
	var o=Vector2(cx,y+355)
	var shade=Color("234455")
	draw_circle(o+Vector2(0,-140),35,shade)
	line(o+Vector2(0,-115),o+Vector2(0,45),shade,42)
	for m in [1,-1]:
		var points=[Vector2(0,-105),Vector2(m*69,-85),Vector2(m*48,5),Vector2(m*55,50),Vector2(0,56)]
		for i in points.size():points[i]+=o
		draw_colored_polygon(PackedVector2Array(points),shade)
		line(o+Vector2(m*54,-83),o+Vector2(m*118,29),shade,32)
		line(o+Vector2(m*35,25),o+Vector2(m*52,185),shade,39)
		line(o+Vector2(0,18),o+Vector2(m*53,180),JADE,1.5)
		line(o+Vector2(0,-78),o+Vector2(m*120,30),JADE,1.5)
	line(o+Vector2(0,-143),o+Vector2(0,18),GOLD)
	halo(o+Vector2(0,18),22,GOLD)
	for i in 3:
		var pt=o+[Vector2(-35,-70),Vector2(16,-46),Vector2(115,26)][i]
		var dest=o+[Vector2(-176,-93),Vector2(176,-57),Vector2(176,85)][i]
		var col=Color(["6fded0","ffab89","f7d778"][i])
		line(pt,dest,col)
		draw_circle(pt,12+sin(game.time*3+i)*4,Color(col,.22))
		diamond(pt,8,col,true)
		var r=Rect2(dest-Vector2(68,32),Vector2(136,64))
		box(r,DARK,col)
		txt(["Pulmão","Coração","Punho"][i],dest.x,dest.y-4,19,col,true)
		txt("%d / 5"%game.path.data.paths[i],dest.x,dest.y+21,18,CREAM,true)
		zones.append([r,"path"+str(i)])
	txt("Toque no nome do canal para abri-lo com pedras.",cx,y+611,19,FAINT,true)
func constellation(y,stone):
	var a=game.dao
	var o=Vector2((w+550)*.5,y+357)
	var elements=a.s.elements
	draw_circle(o,281,Color("041522db"))
	for r in [152,218,266,271]:
		draw_arc(o,r,0,TAU,124,Color("dcb7718a"),1.5,true)
	for i in 60:
		var u=Vector2.from_angle(i*TAU/60+game.time*.04)
		line(o+u*244,o+u*(254+int(i%5==0)*10),GOLD,1.4)
	var count=6 if stone else elements.size()
	for i in count:
		var t=i*TAU/count-PI*.5
		var coord=o+Vector2.from_angle(t)*179
		var tone=GOLD if stone else Color(a.TINT[elements[i]])
		line(o,coord,Color(tone,.6))
		draw_circle(coord,40,DARK)
		draw_arc(coord,40,0,TAU,64,tone,2,true)
		if stone:diamond(coord,14,JADE)
		else:txt(a.ELEMENT[elements[i]],coord.x,coord.y+6,17,tone,true)
	halo(o,78,JADE if stone else GOLD)
	if stone:
		var p=o+Vector2(0,6*sin(game.time*2))
		for side in [-1,1]:
			var edge=p+Vector2(side*46,-17)
			var middle=p+Vector2(0,10)
			draw_colored_polygon(PackedVector2Array([p+Vector2.UP*82,edge,middle]),Color("abfff2" if side==1 else "56c9c4"))
			draw_colored_polygon(PackedVector2Array([p+Vector2.DOWN*79,edge,middle]),Color("3b96a5" if side==1 else "25677d"))
		zones.append([Rect2(o-Vector2.ONE*104,Vector2.ONE*208),"dao/stone"])
func cultivation(x,y):
	var a=game.dao
	var p=game.path
	var d=p.data
	var s=a.s
	var scene=game.scene
	var names={"ceremony":"Pedra espiritual","roots":"Raiz "+a.ROOT[s.kind],"training":"Três caminhos","threshold":"Tribulação","arts":"Técnicas","books":"Manuais de Qi","bag":"Inventário","log":"Crônica","practice":a.PRACTICE[a.practice]}
	txt(names[scene],x,y+146,43,CREAM,false,TITLE)
	var back="go/sanctuary"
	match scene:
		"ceremony":
			back="back"
			txt("C E R I M Ô N I A    D A    S E I T A",x,y+220,18,JADE)
			txt("O ancião lhe oferece uma pedra de jade.",x,y+297,22)
			txt("“Respire fundo. Deixe que ela revele",x,y+368,23,GOLD)
			txt("o que já nasceu com você.”",x,y+404,23,GOLD)
			txt("A descoberta é permanente neste personagem.",x,y+477,20,FAINT)
			row(x,y+516,"Tocar a pedra","dao/stone",true)
			if game.level==0:
				button(Rect2(x+230,y+626,300,66),"Retomar • Mestre do Céu","resume02",false,20)
			constellation(y,true)
		"roots":
			constellation(y,false)
			txt("Qi base   ×%.2f     •     Refino   %d / 5"%[a.RATE[s.kind],s.refine],x,y+197,23,JADE)
			txt(a.elements(),x,y+236,20)
			txt("Constituição   •   "+(a.BODY[s.body] if s.awake else "Adormecida"),x,y+306,23,GOLD)
			txt(a.GIFT[s.body] if s.awake else "Desperta no terceiro reino ou com um fruto.",x,y+340,20,FAINT)
			txt("Fusão   •   "+(a.FUSION[s.fusion] if s.fusion>=0 else "Consulte as técnicas"),x,y+392,21,JADE)
			pair(x,y+430,"Refinar   •   1 fruto","dao/purify","Despertar" if not s.awake else "Desperta","dao/blood")
			pair(x,y+508,"Reconstruir canais" if not s.rebuilt else "Canais renovados","dao/rebuild","Herança da seita" if not s.legacy else "Herança recebida","dao/legacy")
			back="back"
			button(Rect2(x+229,y+626,273,66),"Entrar no santuário","go/sanctuary",true,21)
		"practice":
			back="go/training"
			ritual(x,y)
		"training","threshold":
			var trial=scene=="threshold"
			var cx=tablet(y,"Próxima barreira" if trial else "Atributos")
			txt("Complete três ciclos para subir um ponto.",x,y+198,22,FAINT)
			for i in 4:
				row(x,y+229+i*77,a.PRACTICE[i]+"     •     "+a.TRAIT[i]+" "+str(s.stats[i]),"dao/practice/"+str(i),trial and s.stats[i]<game.level+1)
			row(x,y+540,"Abrir meridianos","go/stats",trial and a.channels()<a.demand())
			if trial:
				if p.peak():txt("Imortalidade plena",cx,y+200,26,JADE,true)
				else:txt("Reino %d   •   Camada %d / 9"%[game.level+1,d.stage+1],cx,y+200,24,CREAM,true)
				for i in 5:
					var n=s.stats[i] if i<4 else a.channels()
					var req=game.level+1 if i<4 else a.demand()
					var col=JADE if n>=req else GOLD
					txt((a.TRAIT+["Meridianos"])[i],cx-214,y+260+i*48,22)
					txt("%d / %d"%[n,req],cx+155,y+260+i*48,22,col,true)
					box(Rect2(cx-64,y+249+i*48,150,6),Color("314951"))
					if n:box(Rect2(cx-64,y+249+i*48,150*minf(1,float(n)/req),6),col)
				txt("Ferimento   •   %d s ou uma prática"%a.remaining() if a.remaining()>0 else "Requisitos válidos ao fim da camada IX.",cx,y+515,20,FAINT,true)
				button(Rect2(cx-214,y+552,428,65),advance_label() if game.qi>=p.cap() else "Meditar","go/rite" if game.qi>=p.cap() else "go/breath",a.ready() and not a.remaining(),22)
			else:
				for i in 3:
					txt(["Corpo físico","Energia espiritual","Alma"][i],cx-216,y+214+i*122,25,JADE)
					txt(["Vida %d   •   Têmpera %d / 18"%[125+game.level*25+p.heal(),s.stats[0]],"Qi %d / %d   •   Pureza %d / 18"%[game.qi,p.cap(),s.stats[2]],"Compreensão %d   •   Alma %d / 18"%[d.exp,s.stats[1]]][i],cx-216,y+252+i*122,20,CREAM)
				txt("Fundação %d / 18   •   Ataque +%d"%[s.stats[3],game.level*3+p.force()],cx,y+592,21,GOLD,true)
		"books":
			var cx=tablet(y,"Estudo ativo")
			txt("Os manuais se abrem ao alcançar cada reino.",x,y+195,20,FAINT)
			for i in 6:
				var req=[0,1,3,5,7,9][i]
				button(Rect2(x,y+218+i*65,502,57),a.MANUAL[i]+"   •   "+(a.GRADE[i] if game.level>=req else "Reino "+str(req+1)),"dao/manual/"+str(i),s.book==i,22)
			halo(Vector2(cx,y+289),72,GOLD)
			txt(a.MANUAL[s.book],cx,y+444,34,CREAM,true,TITLE)
			txt("Domínio %d / 9   •   %d / 54 ciclos"%[a.book_lv(s.book),s.books[s.book]],cx,y+498,22,JADE,true)
			txt("Bônus de absorção   +%.1f%%"%(3.5*s.book+a.book_lv(s.book)),cx,y+545,21,GOLD,true)
			txt("Evolui com práticas, circulação e retiro.",cx,y+603,20,FAINT,true)
		"arts":
			var cx=tablet(y,"Árvore elemental")
			var j=a.selected
			var learned=s.xp.has(j)
			txt("Equipada   •   "+a.TECH[s.art],x,y+201,22,JADE)
			txt(a.TECH[j],x,y+286,32,GOLD)
			txt(a.EFFECT[j]+" no golpe especial.",x,y+330,21)
			var desc="Nível %d / 10   •   %d de 36 pontos"%[a.lv(j),s.xp[j]] if learned else "Aprender por %d pedras"%[8 if j<6 else 15]
			txt(desc+"    •    Saldo %d"%d.coin if not learned else desc,x,y+384,21,FAINT)
			var req=[]
			if j>=6:
				for i in a.MIX[j-6]:req.append(a.ELEMENT[i])
				if j==11:req=["Água · Fogo · Terra · Madeira · Metal"]
			txt(" + ".join(req) if j>=6 else ("Afinidade natural   •   Bônus +2" if j in s.elements else "Sem afinidade   •   Uso permitido"),x,y+433,19,JADE)
			txt("Efeitos de combate apenas no modo solo.",x,y+482,19,FAINT)
			row(x,y+528,("Equipada" if s.art==j else "Equipar") if learned else "Aprender e equipar","dao/art",s.art!=j)
			var o=Vector2(cx,y+349)
			for k in 6:
				var idx=k+6*a.page
				var q=o+Vector2.from_angle(k*TAU/6-PI*.5)*152
				line(o,q,JADE if s.xp.has(idx) else Color("6a7e83"))
				var r=Rect2(q-Vector2(100,31),Vector2(200,62))
				box(r,Color("245451") if s.xp.has(idx) else DARK,GOLD if j==idx else Color("658087"))
				txt(a.ELEMENT[k] if a.page==0 else a.FUSION[k],q.x,q.y+6,19,GOLD if j==idx else CREAM,true)
				zones.append([r,"dao/chooseart/"+str(idx)])
			halo(o,23,JADE)
			button(Rect2(cx-180,y+564,360,60),"Ver fusões" if a.page==0 else "Ver elementos","dao/branch",false,22)
		"bag":
			var items=["Ervas","Minérios","Pedras espirituais","Elixires","Frutos espirituais","Grau do talismã"]
			for i in 6:
				txt(items[i],x,y+217+i*54,23)
				txt(str([d.herb,d.ore,d.coin,d.pills,s.fruit,d.gear][i]),x+455,y+217+i*54,24,JADE,true)
			pair(x,y+539,"Usar elixir","elixir","Oficina","go/workshop")
			var cx=tablet(y,"Colheita espiritual")
			halo(Vector2(cx,y+296),78,JADE)
			txt("Fruto espiritual",cx,y+455,32,CREAM,true,TITLE)
			txt("Coletas de ervas   %d / 5"%(s.gathers%5),cx,y+504,22,JADE,true)
			txt("Colha cinco vezes ou supere uma tribulação.",cx,y+552,20,FAINT,true)
			txt("Use na tela de raiz e linhagem.",cx,y+592,20,GOLD,true)
		"log":
			var first=a.log_page*8
			for i in mini(8,s.history.size()-first):
				diamond(Vector2(x+10,y+204+i*43),5,JADE,true)
				txt(s.history[first+i],x+35,y+211+i*43,21)
			pair(x,y+545,"Recentes","dao/journal/"+str(maxi(0,a.log_page-1)),"Antigas","dao/journal/"+str(mini(floori((s.history.size()-1)/8.),a.log_page+1)))
	button(Rect2(x,y+626,218,66),"Menu" if back=="back" else "Voltar",back,false,23)
