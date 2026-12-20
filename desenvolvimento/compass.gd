extends RefCounted
const R=preload("res://rhythm.gd")
const Trail=preload("res://trail.gd")
const Asc=preload("res://ascension.gd")
const INK=Color("081c2bf2")
const LINE=Color("416663")
var sheet=""
var hold=-1
var repeat=0.
var pos=Vector2.ZERO
var pin="shrine"
var swing=0.
var arrow=0.
var damage=0
var flash=0.
var nodes=[]
func reset(o):
	sheet=""
	hold=-1
	o.g.stick=Vector2.ZERO
	o.g.hud.clear_inputs()
	if o.roam:o.motion()
func action(o,op):
	reset(o)
	if op in ["map","help","tools"]:
		sheet=op
	elif op.begins_with("go"):
		o.turn=0.
		o.send({"t":"social","op":"route","zone":int(op.substr(2))})
	elif op in ["pin_water","pin_seal","pin_boss"]:
		pin={"pin_water":"spring","pin_seal":"shrine","pin_boss":"boss"}[op]
	elif op=="quick":
		o.social("cultivate",o.g.hud.chat_field)
		o.g.gate.act(o.g,"tab0")
	elif op=="menu":
		o.social("cultivate",o.g.hud.chat_field)
		o.g.gate.open=true
	elif op=="chat":o.social("roam",o.g.hud.chat_field)
	elif op=="lobby":o.social("leave",o.g.hud.chat_field)
	elif op in ["fly","jump","heal","bless","guide","shrine","spring"]:
		o.social(op,o.g.hud.chat_field)
	elif op=="gather":o.send({"t":"life","op":"gather","i":0})
func tick(o,dt):
	repeat-=dt
	swing=maxf(0,swing-dt)
	arrow=maxf(0,arrow-dt)
	flash=maxf(0,flash-dt)
	if o.drive.charging>=0 and o.drive.buildup>=1.1:
		o.drive.charging=-1
		o.social("release",o.g.hud.chat_field)
	if hold>=0 and repeat<=0 and o.roam and sheet=="" and o.zone:
		o.social("strike",o.g.hud.chat_field)
		repeat=R.DELAY[int(o.hero.weapon)]+.045
func clear_nodes():
	for n in nodes:
		if is_instance_valid(n):n.queue_free()
	nodes.clear()
func landmarks(g):
	clear_nodes()
	for k in 2:
		var mesh=preload("res://shapes.gd").new()
		var tint=["f7c875","68e3ec"][k]
		mesh.ring(Vector3.UP*.06,.69,.05,tint,32)
		mesh.post(Vector3.ZERO,.18,.48,.39,"234457",8)
		if k==0:
			mesh.post(Vector3.UP*.18,.86,.19,.15,"b04d38",6)
			mesh.post(Vector3.UP, .25,.57,.1,"305a63",6)
			mesh.rock(Vector3.UP*1.48,Vector3(.16,.28,.16),tint)
		else:
			mesh.post(Vector3.UP*.17,.05,.38,.38,tint,24)
			for i in 4:mesh.rock(Vector3(0,.33,.31).rotated(Vector3.UP,TAU*i/4),Vector3(.08,.28,.08),tint)
		var point=[Trail.SHRINE,Trail.SPRING][k]-Trail.CENTER
		var obj=mesh.build(g)
		obj.position=Vector3(point.x*.78,0,point.y*.82)
		nodes.append(obj)
func modal(h,o,t):
	var x=h.w*.5-506
	var y=h.h*.5-308
	h.box(Rect2(0,0,h.w,h.h),Color("030e18c9"))
	h.box(Rect2(x,y,1012,616),INK,LINE,18)
	h.button(Rect2(x+811,y+22,171,54),"Voltar","trail/close",false,20)
	if sheet=="map":
		h.txt("Mapa do mundo",x+34,y+61,34,h.CREAM,false,h.TITLE)
		h.txt("Toque para viajar   •   O número indica jogadores na região",x+34,y+104,20,h.JADE)
		var counts=[0,0,0,0,0,0,0,0,0,0]
		for p in o.people:counts[int(p[10])]+=1
		for i in 10:
			var left=x+32+i%2*482
			var top=y+129+i/2*94
			var active=i==o.zone
			var sealed=i>0 and (int(t.seals)&(1<<(i-1)))!=0
			var r=Rect2(left,top,464,82)
			h.box(r,Color("174744") if active else Color("112e3b"),h.GOLD if i==1 and t.step<=2 else LINE)
			h.txt(o.REGIONS[i],left+18,top+32,22,h.CREAM)
			var sub="Zona segura" if not i else Asc.MOBS[i-1]+"  •  "+Asc.STONES[i-1]+("  •  Selo obtido" if sealed else "")
			h.txt(sub,left+18,top+62,17,h.JADE)
			h.txt(("Aqui  ·  " if active else "")+str(counts[i]),left+395,top+45,18,h.GOLD,true)
			h.zones.append([r,"trail/close" if active else "trail/go"+str(i)])
	elif sheet=="help":
		h.txt("Primeiros passos",x+34,y+61,34,h.CREAM,false,h.TITLE)
		var lines=["Arraste o controle esquerdo para andar. Gire a câmera à direita.","Abra o mapa e escolha Floresta Espiritual. O losango indica a fera.","Perto da fera, segure Golpear. Esquive quando o círculo fechar.","Toque em Receber bênção para ganhar +3 de ataque contra feras.","Cultive para ganhar Qi. Quando encher, use Avançar em Cultivo."]
		for i in 5:
			h.diamond(Vector2(x+56,y+139+67*i),10,h.JADE if i<t.step else h.GOLD,i<=t.step)
			h.txt(lines[i],x+85,y+146+67*i,22,h.GOLD if i==t.step else h.CREAM)
		h.txt("Segure Potência para romper a guarda. Defenda no impacto e revide.",x+34,y+479,20,h.JADE)
		h.button(Rect2(x+34,y+519,450,65),"Mostrar objetivos" if t.hidden else "Ocultar objetivos","trail/guide",false,21)
		h.button(Rect2(x+510,y+519,470,65),"Retomar","trail/close",true,21)
	else:
		h.txt("Ações do mundo",x+34,y+61,34,h.CREAM,false,h.TITLE)
		var labels=["Personagem","Grupo e chat","Arena e conta","Colher","Curar grupo","Pousar" if o.flying else "Voar • reino 2","Marcar fera","Marcar santuário","Marcar fonte","Pular","Guia","Mapa"]
		var ops=["menu","chat","lobby","gather","heal","fly","pin_boss","pin_seal","pin_water","jump","help","map"]
		for i in 12:h.button(Rect2(x+32+i%3*320,y+116+i/3*98,306,80),labels[i],"trail/"+ops[i],i==0,22)
		h.txt("%d ervas   •   %d minérios   •   %d pedras   •   %d vitórias na natureza"%[o.hero.life.herb,o.hero.ore,o.hero.coin,t.kills],x+34,y+557,21,h.JADE)
func draw(h,o):
	var t=o.hero.get("trail",{"step":0,"hidden":false,"kills":0,"seals":0})
	if sheet!="":
		modal(h,o,t)
		return
	var e=o.encounter
	var field=o.zone>0 and e.size()>=9
	h.button(Rect2(28,22,284,62),"Mapa  •  "+Trail.STOPS[o.zone],"trail/map",false,21)
	h.button(Rect2(h.w-452,22,122,62),"Guia","trail/help",false,20)
	h.button(Rect2(h.w-320,22,140,62),"Cultivo","trail/quick",false,20)
	h.button(Rect2(h.w-170,22,142,62),"Ações","trail/tools",false,20)
	h.draw_circle(Vector2(172,h.h-153),83,Color("0b2330bb"))
	h.draw_arc(Vector2(172,h.h-153),82,0,TAU,64,h.GOLD,2.)
	h.draw_circle(Vector2(172,h.h-153)+o.g.stick*64,30,h.JADE)
	var step=int(t.step)
	var sealed=field and (int(t.seals)&(1<<(o.zone-1)))!=0
	var task=["Arraste o controle à esquerda","Mapa  ›  Floresta Espiritual","Vença a fera da Floresta","Receba sua bênção","Encontre o santuário dourado"][step]
	if step==4:
		if not field or sealed:task="Mapa  ›  Busque um novo selo" if t.seals!=511 else "Nove selos • Explore livremente"
		if pin=="spring" and field:task="Siga a marca azul até a fonte"
		if pin=="boss" and field:task="Volte ao centro e enfrente a fera"
	if field and e[2]<30 and e[2]>0:task="Siga a seta azul até a fonte"
	elif step==2 and field and o.zone==1:task="Segure Golpear perto da fera" if e[0]>0 else "Aguarde a fera • explore a região"
	if o.hero.rest:task="Cultivo  ›  Sair do retiro para agir"
	if not t.hidden or o.hero.rest:
		var x=h.w*.5-302
		h.box(Rect2(x,22,452,69),INK,LINE)
		h.txt(("PASSO %d / 4"%(step+1)) if step<4 else "EXPLORAÇÃO",x+18,46,15,h.JADE)
		h.txt(task,x+18,74,20,h.CREAM)
	if step==3 and not o.hero.rest:h.button(Rect2(h.w*.5-165,108,330,62),"Receber bênção","trail/bless",true,22)
	if o.hero.rest:return
	if not field:
		h.button(Rect2(h.w-338,h.h-107,306,76),"Ir à Floresta" if step<3 else "Explorar regiões","trail/go1" if step<3 else "trail/map",true,23)
		return
	var d=o.drive
	var dist=pos.distance_to(d.aim)
	var weapon=int(o.hero.weapon)
	h.box(Rect2(28,98,284,151),INK,LINE)
	h.txt("Vida  %d / 100"%e[2],44,127,19,h.JADE)
	h.box(Rect2(44,138,250,7),LINE)
	if e[2]>0:h.box(Rect2(44,138,2.5*e[2],7),h.JADE)
	h.txt(("Chefe " if e[8] else "")+Asc.MOBS[o.zone-1]+"  %d/%d"%[e[0],e[1]],44,174,19,h.CREAM)
	h.txt(Asc.EVENTS[int(e[7])],44,203,18,h.GOLD)
	var hint="Distância  %.1f"%dist
	if e[6]>0:hint="Recuperando • %d s"%ceili(e[6])
	elif e[0]<=0:hint="Retorno • %d s"%ceili(e[4])
	elif o.flying:hint="Pouse para atacar"
	elif d.riposte>0:hint="Revide agora!"
	elif e[3]>0 and e[3]<.8:hint=["Mordida","Investida","Onda"][d.attack_id]+" • defenda!"
	elif e.size()>=20 and e[12]>0:hint="Guarda • use Potência"
	elif dist>5.2:hint="Aproxime-se da fera"
	elif dist>R.REACH[weapon]:hint="Use Projétil"
	elif e[3]>0:hint="Ataque em %.1f s"%e[3]
	h.txt(hint,44,232,19,h.CREAM)
	var origin=Vector2(50,273)
	h.box(Rect2(28,258,226,138),INK,LINE)
	h.diamond(origin+d.aim*16,7,h.GOLD,true)
	h.diamond(origin+Trail.SHRINE*16,7,h.GOLD,not sealed)
	h.draw_circle(origin+Trail.SPRING*16,6,Color("68e3ec"))
	for row in o.people:
		if row[10]==o.zone:h.draw_circle(origin+Vector2(row[2],row[3])*16,5,h.JADE if row[0]==o.local_id else h.CREAM)
	var goal=d.aim
	if pin=="spring" or e[2]<30:goal=Trail.SPRING
	elif step>=3 and pin=="shrine" and not sealed:goal=Trail.SHRINE
	var delta=(goal-pos).rotated(o.turn)
	if delta.length()>1.35:
		var tip=Vector2(h.w*.5,h.h*.52)+delta.normalized()*128
		var dir=delta.normalized()
		h.draw_colored_polygon(PackedVector2Array([tip+dir*17,tip-dir*10+dir.orthogonal()*11,tip-dir*5,tip-dir*10-dir.orthogonal()*11]),Color("68e3ec") if goal==Trail.SPRING else h.GOLD)
	if pos.distance_to(Trail.SHRINE)<=1.35 and not sealed:h.button(Rect2(h.w*.5-150,h.h-110,300,68),"Ativar santuário","trail/shrine",true,21)
	elif pos.distance_to(Trail.SPRING)<=1.35:h.button(Rect2(h.w*.5-150,h.h-110,300,68),"Beber da fonte","trail/spring",true,21)
	var target=R.world(d.aim)+Vector3.UP*.86
	if (e[0]>0 or flash>0) and not o.g.camera.is_position_behind(target):
		var aim=o.g.camera.unproject_position(target)
		if arrow>0 and o.avatars.has(o.local_id):
			var start=o.g.camera.unproject_position(o.avatars[o.local_id].position+Vector3.UP)
			h.draw_line(start.lerp(aim,maxf(0.,.76-arrow/.32)),start.lerp(aim,1.-arrow/.32),h.JADE,5,true)
			h.draw_circle(start.lerp(aim,1.-arrow/.32),8,h.CREAM)
		if e[3]>0 and e[3]<.85:
			var hot=Color("ff905d") if e[3]>.28 else h.GOLD
			h.draw_arc(aim,46+e[3]*66,0,TAU,48,hot,4,true)
			h.draw_arc(aim,46,0,TAU,48,hot,1,true)
		if d.effect>0:
			var f=1.-d.effect/.23
			for i in 10:
				var dir=Vector2.RIGHT.rotated(i*TAU/10+.17)
				var reach=38.+(i%3)*16.
				h.draw_line(aim+dir*(8+f*reach),aim+dir*(reach+f*14),h.GOLD if i%2 else h.JADE,3.*(1.-f)+.5,true)
		if flash>0:
			h.txt("−%d"%damage,aim.x+25,aim.y-95+flash*80,31,h.GOLD,true)
			if d.combo>1:h.txt(R.FINISH[weapon] if d.combo==5 else "%d golpes"%d.combo,aim.x,aim.y-35,20,h.CREAM,true)
	if d.hurt>0:h.box(Rect2(2,2,h.w-4,h.h-4),Color(1,.16,.04,d.hurt*.28),Color("ef8165"))
	if d.charging>=0:
		h.box(Rect2(h.w-385,h.h-347,342,11),LINE)
		h.box(Rect2(h.w-385,h.h-347,342*minf(1.,d.buildup),11),h.GOLD if d.buildup>=.5 else h.JADE)
	h.button(Rect2(h.w-204,h.h-133,174,100),"Pousar" if o.flying else "Golpear","trail/fly" if o.flying else "social/strike",true,24)
	h.button(Rect2(h.w-392,h.h-132,174,88),"Esquivar" if d.cooldown<=0 else "%.1f s"%d.cooldown,"social/roll",false,22)
	h.button(Rect2(h.w-204,h.h-232,174,86),"Projétil","social/bolt",false,22)
	h.button(Rect2(h.w-392,h.h-232,174,86),"Defesa" if d.last_guard<=0 else "%.1f s"%d.last_guard,"social/guard",d.guard>0,21)
	h.button(Rect2(h.w-204,h.h-329,174,82),"Potência","social/windup",d.charging>=0,21)
	h.button(Rect2(h.w-392,h.h-329,174,82),"Curar grupo" if e.size()<20 or e[18]<=0 else "Cura %.0f s"%ceil(e[18]),"trail/heal",false,20)
