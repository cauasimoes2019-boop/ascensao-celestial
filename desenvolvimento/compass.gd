extends RefCounted
const M=preload("res://martial.gd")
const R=preload("res://rhythm.gd")
const Trail=preload("res://trail.gd")
const Asc=preload("res://ascension.gd")
const INK=Color("081c2bf2")
const LINE=Color("416663")
var hall=preload("res://pavilion.gd").new()
var news=preload("res://bulletin.gd").new()
var arsenal=preload('res://arsenal.gd').new()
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
const A=preload("res://continent.gd")
var route=-1
const X=preload("res://expedition.gd")
var map_grid
var cached_path=PackedVector2Array()
var cached_from=Vector2.INF
var cached_to=Vector2.INF
func next_step(o,goal):
	if o.flying or pos.distance_to(goal)<1.65:
		cached_path.clear()
		cached_to=Vector2.INF
		return goal
	if map_grid==null:
		map_grid=X.grid(o.zone,o.site)
		cached_to=Vector2.INF
	if cached_to.distance_to(goal)>.55 or cached_from.distance_to(pos)>.47:
		cached_path=X.path(map_grid,pos,goal)
		cached_from=pos
		cached_to=goal
	for j in range(mini(6,cached_path.size()-1),0,-1):
		var target=A.C+cached_path[j]
		if X.slide(o.zone,o.site,pos,target).distance_to(target)<.09:return target
	return goal
func reset(o):
	sheet=""
	hold=-1
	o.g.stick=Vector2.ZERO
	o.g.hud.clear_inputs()
	if o.roam:o.motion()
func action(o,op):
	reset(o)
	if op in ["map","help","tools","atlas","places","links"]:
		sheet=op
	elif op in ["return","explore","tunnel"]:
		o.send({"t":"social","op":op})
		route=-1
	elif op=="run":
		o.running=not o.running
		o.motion()
	elif op in ["rise","lower"]:o.send({"t":"social","op":"height","up":op=="rise"})
	elif op.begins_with("warp"):o.send({"t":"social","op":"warp","zone":int(op.substr(4))})
	elif op.begins_with("mark"):
		news.follow=-2
		route=int(op.substr(4))
	elif op=="discover":o.send({"t":"social","op":"discover"})
	elif op.begins_with("go"):
		o.turn=0.
		o.send({"t":"social","op":"route","zone":int(op.substr(2))})
	elif op in ["pin_water","pin_seal","pin_boss"]:
		route=-1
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
	news.tick(o,dt)
	repeat-=dt
	swing=maxf(0,swing-dt)
	arrow=maxf(0,arrow-dt)
	flash=maxf(0,flash-dt)
	if o.drive.charging>=0 and o.drive.buildup>=1.1:
		o.drive.charging=-1
		o.social("release",o.g.hud.chat_field)
	if hold>=0 and repeat<=0 and o.roam and sheet=="" and o.zone:
		o.social("strike",o.g.hud.chat_field)
		repeat=M.DELAY[M.weapon(o.hero)]+.045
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
	if sheet=="social":
		o.company.panel(h,o,x,y)
		return
	if sheet=="hall":
		hall.panel(h,o,x,y)
		return
	if sheet=="news":
		news.panel(h,o,x,y)
		return
	if sheet=="arsenal":
		arsenal.panel(h,o,x,y)
		return
	if sheet=="places":
		h.txt("Expedições  •  "+Trail.STOPS[o.zone],x+34,y+62,30,h.CREAM,false,h.TITLE)
		var total=0
		var rooms=0
		for z in 10:
			for k in 17:
				if X.known(o.hero,z,k):total+=1
				if X.done(o.hero,z,k):rooms+=1
		h.txt("Mundo   •   %d/170 locais descobertos    •    %d/88 expedições concluídas"%[total,rooms],x+34,y+102,19,h.JADE)
		for j in 8:
			var i=16 if j==7 else j+4
			var left=x+32+(j%2)*482
			var top=y+126+(j/2)*91
			var status=X.kind(o.zone,i)
			var known=X.known(o.hero,o.zone,i)
			if X.done(o.hero,o.zone,i):status+="   •   Concluído"
			elif known:status+="   •   Visitado"
			var r=Rect2(left,top,464,81)
			h.box(r,Color("173d41") if known else INK,LINE)
			h.txt(X.title(o.zone,i),left+20,top+33,22,h.CREAM)
			h.txt(status,left+20,top+62,17,h.JADE)
			h.diamond(Vector2(left+427,top+41),8,h.GOLD,known)
			h.zones.append([r,"trail/mark"+str(i+4)])
		var found=0
		for k in 5:
			if X.known(o.hero,o.zone,k+11):found+=1
		h.txt("Segredos  %d/5    •    Procure cristais fora das trilhas, perto das bordas."%found,x+34,y+517,19,h.GOLD)
		h.button(Rect2(x+32,y+534,460,60),"Diário","trail/atlas",false,20)
		h.button(Rect2(x+514,y+534,460,60),"Formações de viagem","trail/links",true,20)
	elif sheet=="links":
		h.txt("Formações de viagem",x+34,y+62,30,h.CREAM,false,h.TITLE)
		h.txt("Ative os anéis turquesa para voltar diretamente a eles.",x+34,y+104,20,h.JADE)
		for i in 10:
			var r=Rect2(x+32+i%2*482,y+132+i/2*79,464,65)
			if X.known(o.hero,i,10):h.button(r,o.REGIONS[i],"trail/warp"+str(i),true,21)
			else:
				h.box(r,INK,LINE)
				h.txt(Trail.STOPS[i]+"  •  Inativa",r.position.x+23,r.position.y+40,20,h.FAINT)
		h.button(Rect2(x+32,y+540,942,54),"Voltar às expedições","trail/places",false,20)
	elif sheet=="atlas":
		if o.hero.has("journeys"):h.button(Rect2(x+615,y+22,183,54),"Expedições","trail/places",true,19)
		var data=o.hero.get("atlas",{"flags":0,"epoch":-1})
		var epoch=int(o.field[0]/A.CYCLE)
		var event=A.event(o.zone,epoch)
		h.txt("Diário  •  "+o.REGIONS[o.zone],x+34,y+59,29,h.CREAM,false,h.TITLE)
		h.txt("Escolha um destino para seguir a seta. Explore a pé para ganhar 12 pedras.",x+34,y+107,20,h.JADE)
		for i in 4:
			var done=int(data.flags)&(1<<(o.zone*4+i))
			var label=X.title(o.zone,i)
			if o.hero.has("journeys") and X.done(o.hero,o.zone,i):label+="  •  Concluído"
			var top=y+137+85*i
			h.button(Rect2(x+34,top,460,70),label,"trail/mark"+str(i),route==i,21)
			var z=A.neighbor(o.zone,i)
			if z>=0:h.button(Rect2(x+524,top,455,70),["Norte","Leste","Sul","Oeste"][i]+"  ›  "+o.REGIONS[z],"trail/mark"+str(4+i),route==4+i,20)
			h.diamond(Vector2(x+63,top+35),8,h.GOLD if i==event else h.JADE,done!=0)
		var extra="Bônus recebido" if data.epoch>=epoch else "+18 pedras"
		h.txt("Caravana em "+A.TITLES[event]+" "+A.NAMES[o.zone]+"   •   "+extra+"   •   %d s"%(A.CYCLE-int(o.field[0])%A.CYCLE),x+34,y+506,21,h.GOLD)
		h.button(Rect2(x+34,y+529,460,60),"Limpar rota","trail/mark-1",false,20)
		h.button(Rect2(x+524,y+529,455,60),"Viagem rápida","trail/map",false,20)
	elif sheet=="map":
		h.txt("Mapa do mundo",x+34,y+61,34,h.CREAM,false,h.TITLE)
		h.txt("Viagem rápida   •   Toque no minimapa durante o jogo para traçar rotas",x+34,y+104,20,h.JADE)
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
		if o.site>=0 or not o.hero.has("journeys"):h.txt("Segure Potência para romper a guarda. Defenda no impacto e revide.",x+34,y+479,20,h.JADE)
		if o.site<0 and o.hero.has("journeys"):
			h.button(Rect2(x+34,y+446,920,55),"Expedições   •   Rotas, descobertas e formações de viagem","trail/places",false,20)
		h.button(Rect2(x+34,y+519,450,65),"Mostrar objetivos" if t.hidden else "Ocultar objetivos","trail/guide",false,21)
		h.button(Rect2(x+510,y+519,470,65),"Retomar","trail/close",true,21)
	else:
		if o.hero.has("guild"):h.button(Rect2(x+532,y+22,258,54),"Seitas e ofícios","hall/open",true,20)
		h.txt("Ações do mundo",x+34,y+61,34,h.CREAM,false,h.TITLE)
		var labels=["Personagem","Grupo e chat","Arena e conta","Colher","Curar grupo","Pousar" if o.flying else "Voar • reino 2","Marcar fera","Marcar santuário","Marcar fonte","Pular","Guia","Mapa"]
		var ops=["menu","chat","lobby","gather","heal","fly","pin_boss","pin_seal","pin_water","jump","help","map"]
		if o.site>=0:
			labels=["Personagem","Grupo e chat","Sair do local","Curar grupo","Pular","Guia"]
			ops=["menu","chat","return","heal","jump","help"]
			h.txt(objective(o),x+34,y+370,24,h.GOLD)
			h.txt("Siga o losango. O cofre só concede a recompensa uma vez.",x+34,y+423,20,h.JADE)
		for i in labels.size():h.button(Rect2(x+32+i%3*320,y+116+i/3*98,306,80),labels[i],"trail/"+ops[i],i==0,22)
		h.txt("%d ervas   •   %d minérios   •   %d pedras   •   %d vitórias na natureza"%[o.hero.life.herb,o.hero.ore,o.hero.coin,t.kills],x+34,y+557,21,h.JADE)
func draw(h,o):
	var t=o.hero.get("trail",{"step":0,"hidden":false,"kills":0,"seals":0})
	if sheet!="":
		modal(h,o,t)
		return
	var interior=o.site>=0
	var e=o.encounter
	var field=o.zone>0 and e.size()>=9
	if interior:h.button(Rect2(28,22,284,62),"Sair  •  "+X.kind(o.zone,o.site),"trail/return",false,20)
	else:h.button(Rect2(28,22,284,62),"Mapa  •  "+Trail.STOPS[o.zone],"trail/map",false,21)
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
	if interior:task=objective(o)
	elif route>=8:task="Rota  ›  "+X.title(o.zone,route-4)
	elif route>=0 and route<4:task="Rota  ›  "+X.title(o.zone,route)
	if o.hero.rest:task="Cultivo  ›  Sair do retiro para agir"
	var tracking=news.follow>=-1 and o.pulse.size()>0 and (not interior or (o.site==3 and news.follow==-1 and preload("res://living.gd").kind(o.zone,news.epoch)==3))
	if tracking:
		task=news.title(o,news.follow)+"  ·  "+("Abra Mundo" if pos.distance_to(news.goal(o,news.follow))<2.85 else "Siga a seta")
	if not t.hidden or o.hero.rest or interior or route>=0 or tracking:
		var x=h.w*.5-302
		h.box(Rect2(x,22,452,69),INK,LINE)
		h.txt(X.title(o.zone,o.site) if interior else ("PASSO %d / 4"%(step+1)) if step<4 and route<0 else "EXPLORAÇÃO",x+18,46,15,h.JADE)
		h.txt(task,x+18,74,20,h.CREAM)
	if step==3 and not o.hero.rest:h.button(Rect2(h.w*.5-165,108,330,62),"Receber bênção","trail/bless",true,22)
	if o.hero.rest:return
	var destination=inside_map(h,o) if interior else radar(h,o)
	if o.hero.has("journeys"):
		h.button(Rect2(278,h.h-94,136,62),"Andar" if o.running else "Correr","trail/run",o.running,18)
		if o.flying:
			h.button(Rect2(278,h.h-240,136,62),"Subir","trail/rise",false,18)
			h.button(Rect2(278,h.h-167,136,62),"Descer","trail/lower",false,18)
		elif not interior:
			var i=X.near(o.zone,pos)
			if i>=0:
				var k=X.kind(o.zone,i)
				var label="Entrar • "+k
				if k in ["Cume","Veio de Qi","Formação","Segredo"]:label="Registrar" if k=="Cume" else "Absorver Qi" if k=="Veio de Qi" else "Ativar" if k=="Formação" else "Examinar"
				var taken=X.known(o.hero,o.zone,i)
				if k=="Formação" and taken:h.button(Rect2(h.w*.5-150,h.h-110,300,68),"Viajar","trail/links",true,20)
				elif not taken or k not in ["Cume","Veio de Qi","Segredo"]:h.button(Rect2(h.w*.5-150,h.h-110,300,68),label,"trail/explore",true,20)
			if not o.zone:h.button(Rect2(h.w-338,h.h-194,306,70),"Expedições","trail/places",false,22)
		if o.flying and not field:h.button(Rect2(h.w-338,h.h-194,306,70),"Pousar","trail/fly",false,22)
	if tracking:destination=news.goal(o,news.follow)
	if o.pulse.size() and not o.flying and (not interior or (o.site==3 and preload("res://living.gd").kind(o.zone,news.epoch)==3)):
		h.button(Rect2(278,h.h-167,136,62),"Mundo","pulse/open",tracking,19)
	if o.hero.has("guild") and not o.flying:
		h.button(Rect2(278,h.h-240,136,62),"Pavilhão","hall/open",false,18)
	if o.hero.has("circle"):
		var pending=o.company.state.inv.size()>0
		h.button(Rect2(278,h.h-313,136,62),"Convite!" if pending else "Social","socialg/open",pending,18)
	arsenal.draw(h,o)
	if not field:
		if tracking or interior or route>=0:arrow_to(h,o,next_step(o,destination))
		if interior:return
		h.button(Rect2(h.w-338,h.h-107,306,76),"Ir à Floresta" if step<3 else "Explorar regiões","trail/go1" if step<3 else "trail/map",true,23)
		return
	var d=o.drive
	var dist=pos.distance_to(d.aim)
	var weapon=M.weapon(o.hero)
	h.box(Rect2(28,98,284,151),INK,LINE)
	h.txt("Vida  %d / 100"%e[2],44,127,19,h.JADE)
	h.box(Rect2(44,138,250,7),LINE)
	if e[2]>0:h.box(Rect2(44,138,2.5*e[2],7),h.JADE)
	h.txt(("Chefe " if e[8] and not interior else "")+(X.title(o.zone,o.site) if interior and X.kind(o.zone,o.site)=="Chefe" else preload("res://living.gd").BEAST[preload("res://living.gd").species(o.zone,int(o.pulse[1]))] if o.pulse.size() and not interior else Asc.MOBS[o.zone-1] if not interior else "Guardião")+"  %d/%d"%[e[0],e[1]],44,174,16 if interior else 19,h.CREAM)
	var intent=Asc.EVENTS[int(e[7])]
	if o.pulse.size():
		intent=o.pulse[4]+"  ·  "+(["Comum","Rara","Mutante"][int(o.pulse[2])] if o.pulse[3]==1 else "Fase %d"%o.pulse[3])
	h.txt(intent,44,203,18,h.GOLD)
	var hint="Distância  %.1f"%dist
	if e[6]>0:hint="Recuperando • %d s"%ceili(e[6])
	elif e[0]<=0:hint="Retorno • %d s"%ceili(e[4])
	elif o.flying:hint="Pouse para atacar"
	elif d.riposte>0:hint="Revide agora!"
	elif e[3]>0 and e[3]<.8:hint=["Mordida","Investida","Onda"][d.attack_id]+" • defenda!"
	elif e.size()>=20 and e[12]>0:hint="Guarda • use Potência"
	elif dist>5.2:hint="Aproxime-se da fera"
	elif dist>M.RANGE[weapon]:hint="Use Projétil"
	elif e[3]>0:hint="Ataque em %.1f s"%e[3]
	h.txt(hint,44,232,19,h.CREAM)
	var goal=d.aim
	if pin=="spring" or e[2]<30:goal=Trail.SPRING
	elif step>=3 and pin=="shrine" and not sealed:goal=Trail.SHRINE
	if tracking or route>=0 or interior:goal=destination
	arrow_to(h,o,next_step(o,goal))
	if not interior and pos.distance_to(Trail.SHRINE)<=1.35 and not sealed:h.button(Rect2(h.w*.5-150,h.h-110,300,68),"Ativar santuário","trail/shrine",true,21)
	elif not interior and pos.distance_to(Trail.SPRING)<=1.35:h.button(Rect2(h.w*.5-150,h.h-110,300,68),"Beber da fonte","trail/spring",true,21)
	var target=R.world(d.aim)+Vector3.UP*.86
	target.y+=o.terrain(target)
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
			if d.combo>1:h.txt(M.FORM[weapon] if d.combo==5 else "%d golpes"%d.combo,aim.x,aim.y-35,20,h.CREAM,true)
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
func arrow_to(h,o,goal):
	var delta=(goal-pos).rotated(o.turn)
	if delta.length()>1.35:
		var tip=Vector2(h.w*.5,h.h*.52)+delta.normalized()*128
		var dir=delta.normalized()
		h.draw_colored_polygon(PackedVector2Array([tip+dir*17,tip-dir*10+dir.orthogonal()*11,tip-dir*5,tip-dir*10-dir.orthogonal()*11]),Color("68e3ec") if goal==Trail.SPRING else h.GOLD)
func radar(h,o):
	var origin=Vector2(141,330 if o.zone else 176)
	var factor=1.57
	var rect=Rect2(origin-Vector2(113,72),Vector2(226,182))
	h.box(rect,INK,LINE)
	h.zones.append([rect,"trail/atlas"])
	var dest=A.C
	if o.field.size()<2:return dest
	var epoch=int(o.field[0]/A.CYCLE)
	var event=A.event(o.zone,epoch)
	var flags=int(o.hero.get("atlas",{}).get("flags",0))
	var count=0
	var title="Diário"
	for i in 4:
		var z=A.neighbor(o.zone,i)
		if z>=0:
			var end=A.DIR[i]*X.HALF
			h.draw_line(origin,origin+end*factor,LINE,3.)
			h.diamond(origin+end*factor,5,h.CREAM,true)
			if route==4+i:
				dest=A.C+end
				title=Trail.STOPS[z]
		var pt=origin+A.SITES[i]*factor
		var done=flags&(1<<(4*o.zone+i))
		if done:count+=1
		h.diamond(pt,7,h.GOLD if event==i else h.JADE,done!=0)
		if event==i:h.draw_arc(pt,11,0,TAU,24,h.GOLD,1.5)
		if route==i:
			dest=A.C+A.SITES[i]
			title=A.TITLES[i]
	if o.hero.has("journeys"):
		for i in range(4,17):
			var known=X.known(o.hero,o.zone,i)
			if known:count+=1
			if i in [11,12,13,14,15] and not known:continue
			var pt=X.point(o.zone,i)
			h.diamond(origin+(pt-A.C)*factor,3.7,h.GOLD if i==10 else h.JADE,known)
			if route==i+4:
				title=X.kind(o.zone,i)
				dest=pt
	if o.pulse.size():news.radar(h,o,origin,factor)
	for i in range(2,o.field.size()):
		var m=o.field[i]
		if m[2]>0:h.draw_circle(origin+(Vector2(m[0],m[1])-A.C)*factor,3.6,Color("fa8369"))
	for r in o.people:
		if r[10]!=o.zone:continue
		var pt=origin+(Vector2(r[2],r[3])-A.C)*factor
		h.draw_circle(pt,4.4,h.CREAM if r[0]==o.local_id else h.JADE)
		if r[0]==o.local_id:h.draw_line(pt,pt+Vector2.UP.rotated(-o.turn)*10,h.CREAM,2.)
	if route>=0:
		next_step(o,dest)
		if o.flying or cached_path.size()<2:h.draw_line(origin+(pos-A.C)*factor,origin+(dest-A.C)*factor,h.GOLD,1.5)
		else:
			for j in range(1,cached_path.size()):h.draw_line(origin+cached_path[j-1]*factor,origin+cached_path[j]*factor,h.GOLD,1.5)
		title+="  ·  %d m"%roundi(pos.distance_to(dest)*.8)
	else:title+="  ·  %d/%d  ›"%[count,17 if o.hero.has("journeys") else 4]
	h.txt(title,origin.x,origin.y+97,19,h.GOLD,true)
	return dest

func objective(o):
	if X.done(o.hero,o.zone,o.site):return "Atalho no cofre ou saída pelo menu" if o.site in [3,4] else "Concluído • volte pela saída"
	var key=X.kind(o.zone,o.site)
	if o.stage==2 and X.battle(o.zone,o.site) and not (int(o.hero.journeys.won[o.zone])&(1<<o.site)):return "Derrote o guardião antes de abrir o cofre"
	if o.stage==2:return "Abra o cofre dourado"
	if key in ["Cidade","Vila","Seita","Mosteiro"]:return ["Fale com o guia","Encontre o mestre"][o.stage]
	return ["Acenda o primeiro selo","Acenda o segundo selo"][o.stage]
func inside_map(h,o):
	var center=Vector2(140,330 if o.encounter.size()>0 else 192)
	var factor=5.3
	var done=X.done(o.hero,o.zone,o.site)
	var dest=X.gate_pos(o.zone,o.site) if done else X.goal(o.zone,o.site,o.stage)
	var fight=not done and o.stage==2 and X.battle(o.zone,o.site) and not (int(o.hero.journeys.won[o.zone])&(1<<o.site))
	if fight:dest=o.drive.aim
	h.box(Rect2(center-Vector2(91,83),Vector2(182,166)),INK,LINE)
	for b in X.obstacles(o.zone,o.site):h.draw_rect(Rect2(center+b.position*factor,b.size*factor),LINE)
	h.diamond(center+(dest-A.C)*factor,7,h.GOLD,true)
	h.draw_circle(center+(pos-A.C)*factor,4,h.CREAM)
	if done and o.site in [3,4] and pos.distance_to(X.goal(o.zone,o.site,2))<=1.7:
		h.button(Rect2(h.w*.5-150,h.h-110,300,68),"Cruzar túnel","trail/tunnel",true,20)
	if not done and not fight and pos.distance_to(dest)<=1.7:
		var label="Abrir cofre" if o.stage==2 else "Conversar" if X.kind(o.zone,o.site) in ["Cidade","Vila","Seita","Mosteiro"] else "Acender selo"
		h.button(Rect2(h.w*.5-150,h.h-110,300,68),label,"trail/explore",true,20)
	return dest
