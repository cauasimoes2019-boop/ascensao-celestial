extends RefCounted
const M=preload("res://martial.gd")
const INK=Color("071e2df5")
const EDGE=Color("467176")
var tab=0
var school=0
var selected=0
var pick=0
func action(o,op):
	var i=int(op.get_slice("_",1)) if "_" in op else 0
	var cmd=op.get_slice("_",0)
	if cmd=="skill":
		var e=o.encounter
		if e.size()<21:return
		var id=int(o.hero.martial.slots[i])
		var reason=""
		if e[20][1][i]>0:reason="Técnica em recarga"
		elif e[20][0]<M.COST[id%10]:reason="Energia insuficiente"
		elif id%10==5 and e[2]<=12:reason="Pacto exige mais de 12 de vida"
		elif e[17]>0:reason="Aguarde o fim do golpe"
		elif o.flying:reason="Pouse para usar técnicas"
		elif M.HIT[id%10] and o.drive.point.distance_to(o.drive.aim)>M.REACH[id%10]+(1.5 if id/10==1 else 0.):reason="Alvo fora de alcance"
		if reason!="":
			o.g.path.say(reason)
			return
		o.compass.hold=-1
		o.drive.charging=-1
		o.send({"t":"social","op":"art","slot":i})
		return
	if cmd=="lock":
		o.send({"t":"social","op":"lock"})
		return
	if cmd=="open":
		o.compass.reset(o)
		o.compass.sheet="arsenal"
		pick=M.weapon(o.hero)
		return
	if cmd=="page":
		tab=i
		if i!=0:release_preview()
	if cmd=="weapon":pick=i
	if cmd=="school":school=posmod(school+(1 if i else -1),10)
	if cmd=="tech":selected=i
	if cmd=="equip":o.send({"t":"social","op":"arm","index":pick})
	if cmd=="bind":o.send({"t":"social","op":"bind","slot":i,"index":school*10+selected})
func panel(h,o,x,y):
	var a=o.hero.martial
	for i in 3:h.button(Rect2(x+28+i*222,y+22,207,54),["Armas","Técnicas","Como lutar"][i],"blade/page_"+str(i),tab==i,21)
	if tab==0:
		h.txt("Equipamento do mundo aberto    •    "+M.WEAPONS[int(a.weapon)],x+30,y+115,23,h.JADE)
		preview(h,o,Rect2(x+708,y+103,267,310))
		for i in 12:
			var r=Rect2(x+30+i%3*222,y+136+i/3*68,211,59)
			h.button(r,M.WEAPONS[i],"blade/weapon_"+str(i),pick==i,19)
			if i==a.weapon:h.diamond(r.position+Vector2(12,30),6,h.JADE,true)
		h.txt(M.FORM[pick]+"    •    domínio %d / 50"%a.mastery[pick],x+32,y+435,29,h.GOLD)
		h.txt("Dano base %d    •    Alcance %.1f    •    Intervalo %.2f s"%[M.POWER[pick],M.RANGE[pick],M.DELAY[pick]],x+32,y+478,21,h.CREAM)
		h.txt("Cada 10 vitórias com a arma dão +1 de dano.",x+32,y+554,19,h.JADE)
		h.button(Rect2(x+626,y+513,351,66),"Equipar "+M.WEAPONS[pick],"blade/equip",true,21)
	elif tab==1:
		var id=school*10+selected
		var k=selected
		var unlocked=M.unlocked(o.hero,id)
		h.button(Rect2(x+30,y+101,70,56),"‹","blade/school_0")
		h.button(Rect2(x+456,y+101,70,56),"›","blade/school_1")
		h.txt("Escola "+M.SCHOOLS[school],x+276,y+139,24,Color(M.TINT[school]),true)
		var trunk=Vector2(x+278,y+158)
		var tint=Color(M.TINT[school]) if unlocked else h.FAINT
		h.draw_line(trunk,trunk+Vector2(0,299),tint,2.)
		for i in 10:
			var node=trunk+Vector2(0,44+i/2*64)
			h.draw_line(node,node+Vector2(-40 if i%2==0 else 40,0),tint,2.)
			h.diamond(node,6,tint,true)
			h.button(Rect2(x+30+i%2*280,y+175+i/2*64,216,54),M.SIGNS[i],"blade/tech_"+str(i),k==i,20)
		var left=x+556
		h.txt(M.title(id),left,y+131,26,h.GOLD)
		h.txt("%s   •   %d energia   •   %d s"%[M.TYPE[k],M.COST[k],M.CD[k]],left,y+175,18,h.JADE)
		var line=""
		var top=y+220
		for word in M.DESC[k].split(" "):
			if h.FACE.get_string_size(line+word,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x>402:
				h.txt(line,left,top,20,h.CREAM)
				line=""
				top+=28
			line+=word+" "
		h.txt(line,left,top,20,h.CREAM)
		var extra=M.EXTRA[school]
		if not M.HIT[k]:extra=["+8 energia","Evasão breve","Fúria por 5 s","Barreira por 4 s","+6 vida","Prepara revide","Evasão por 0,65 s","Recupera esquiva","Proteção por 2 s","+10 energia"][school]
		h.txt(extra,left,y+319,19,h.GOLD)
		h.txt("Toque no atalho para equipar" if unlocked else "Requer "+o.g.path.REALMS[school],left,y+365,20,h.CREAM)
		for i in 4:
			var cur=int(a.slots[i])
			var r=Rect2(left+i%2*215,y+388+i/2*63,205,53)
			if unlocked:h.button(r,str(i+1)+"   "+M.SIGNS[cur%10],"blade/bind_"+str(i),cur==id,18)
			else:h.box(r,INK,EDGE)
		if o.zone==0 and o.site<0 and o.hero.has("living") and o.compass.book.stage(o.hero)==2:
			h.button(Rect2(x+30,y+524,946,62),"Primeira caça    ›    Viajar para a Floresta Espiritual","trail/go1",true,21)
		else:h.txt("Escola %d/10     •     Técnica %d/100     •     Energia de combate separada do Qi de cultivo"%[school+1,id+1],x+30,y+568,19,h.FAINT)
	else:
		for i in 8:
			var line=["Segure Golpear para encadear cinco ataques. O quinto varia com a arma.","Mova-se de lado e ataque para varrer. Avance para ganhar dano.","Recue e golpeie para projetar. Pule e ataque no ar para continuar o combo.","Segure Potência e solte após a barra dourar. Abaixo de 20% de vida, execute.","Defenda pouco antes do impacto para aparar. Golpeie para contra-atacar.","Esquivar cancela a carga. Romper a postura aumenta o dano por 2,2 s.","Lança, Pacto, Juízo ou Martelo nos últimos 0,55 s desviam o ataque inimigo.","Fixar mantém o alvo até 11 m. Energia recupera 5 por segundo."][i]
			h.diamond(Vector2(x+51,y+126+i*60),6,h.GOLD,true)
			h.txt(line,x+77,y+133+i*60,20,h.CREAM)
func draw(h,o):
	var e=o.encounter
	if not o.hero.has("martial"):return
	var w=h.w
	h.button(Rect2(w-213,101,185,53),"Arsenal","blade/open",false,20)
	if e.size()<21 or o.flying:return
	var state=e[20]
	h.button(Rect2(w-411,101,183,53),"Soltar alvo" if state[9] else "Fixar alvo","blade/lock",state[9],19)
	h.button(Rect2(w-157,167,129,61),"Pular","trail/jump",false,20)
	h.box(Rect2(w-411,168,241,60),INK,EDGE)
	h.txt("Energia %d   •   Postura %d"%[state[0],state[2]],w-397,192,16,h.JADE)
	h.draw_rect(Rect2(w-397,201,state[0]*2.1,5),h.JADE)
	h.draw_rect(Rect2(w-397,214,210 if state[3]>0 else state[2]*2.1,5),h.GOLD)
	for i in 4:
		var id=int(o.hero.martial.slots[i])
		var k=id%10
		var cd=state[1][i]
		var label=M.SIGNS[k]+("  %.1f s"%cd if cd>0 else "  ·  %d"%M.COST[k])
		var r=Rect2(w-392+i%2*188,h.h-479+i/2*65,174,56)
		h.button(r,label,"blade/skill_"+str(i),false,17)
		h.diamond(r.position+Vector2(14,29),5,Color(M.TINT[id/10]),cd<=0 and state[0]>=M.COST[k])
		if cd>0:h.draw_rect(Rect2(r.position+Vector2(7,51),Vector2(160*cd/M.CD[k],3)),h.GOLD)
	if not o.avatars.has(o.local_id) or not is_instance_valid(o.enemy):return
	var g=o.g
	var actor=o.avatars[o.local_id]
	var hit=o.enemy.position+Vector3.UP*.84
	if g.camera.is_position_behind(hit):return
	var from=g.camera.unproject_position(actor.position+Vector3.UP*.94)
	var dest=g.camera.unproject_position(hit)
	var dir=(dest-from).normalized()
	var d=o.drive
	if state[9] and e[0]>0:
		for i in 4:h.draw_arc(dest,45,i*PI*.5+.18,i*PI*.5+.78,10,h.GOLD,3,true)
	if e[3]>.0 and e[3]<.55:h.txt("APARAR",dest.x,dest.y-62,18,h.GOLD,true)
	if state[3]>0:h.txt("POSTURA QUEBRADA",dest.x,dest.y+76,17,h.GOLD,true)
	var art=int(state[8])
	var tint=Color(M.TINT[art/10]) if art>=0 else h.JADE
	if state[5]>0 or state[7]>0:
		var r=135 if state[5]>0 else 69
		for j in 6:h.draw_arc(from,r,g.time+j*TAU/6,g.time+j*TAU/6+.86,18,Color(tint,.74),3,true)
	if actor.style=="art" and art>=0:
		for j in 3:h.draw_arc(from,72+j*11,g.time*7.+j*2.,g.time*7.+j*2.+2.9,32,tint,3,true)
	if d.effect<=0:return
	var f=1.-d.effect/.23
	var heavy=d.kind in ["finish","execute","shatter","clash","break","counter"]
	var hue=tint if d.kind in ["clash","art"] else h.GOLD if heavy else h.JADE
	if d.kind in ["art","clash","bolt"] or actor.weapon in [6,10,11]:
		var tip=from.lerp(dest,minf(1.,f*3.))
		h.line(from.lerp(tip,f),tip,Color(hue,1.-f),7)
		h.draw_circle(tip,7,h.CREAM)
	else:
		var span=2.85 if heavy else 1.99
		var angle=dir.angle()+(-1.35 if d.kind=="rise" else -.5*span)
		var center=from.lerp(dest,.43)
		for j in 16:
			var u=j/16.
			var r=clampf(from.distance_to(dest)*.54,48.,116.)
			var start=angle+span*u+f*.83
			h.draw_arc(center,r,start,start+span/16.+.02,5,Color(hue,(1.-f)*u),2.+u*8.,true)
	h.draw_arc(dest,14+f*(83 if heavy else 42),0,TAU,40,Color(hue,1.-f),4,true)
	if d.kind in M.LABEL:h.txt(M.LABEL[d.kind],dest.x,dest.y-108-f*20,21,hue,true)

var viewport
var model
func release_preview():
	if is_instance_valid(viewport):viewport.queue_free()
	viewport=null
	model=null
func preview(h,o,rect):
	if not is_instance_valid(viewport):
		viewport=SubViewport.new()
		viewport.own_world_3d=true
		viewport.size=Vector2i(336,392)
		viewport.transparent_bg=true
		h.add_child(viewport)
		var camera=Camera3D.new()
		viewport.add_child(camera)
		camera.position=Vector3(0,1.45,5.7)
		camera.look_at(Vector3(0,1.15,0))
		camera.fov=34
		var light=DirectionalLight3D.new()
		viewport.add_child(light)
		light.rotation_degrees=Vector3(-35,-25,0)
		light.light_energy=1.5
		model=preload("res://warrior.gd").new()
		model.make(viewport,false)
		var a=o.hero.life.look
		model.customize(int(a[0]),int(a[1]),int(a[2]),int(a[3]),int(a[4]),int(a[5]))
	if model.weapon!=pick:model.equip(pick)
	var time=Time.get_ticks_msec()*.001
	model.rotation.y=.45+.62*sin(time)
	model.pose(time,0.,0.,0.,0.)
	h.box(rect,Color("193d46"),EDGE)
	h.draw_texture_rect(viewport.get_texture(),rect,false)
