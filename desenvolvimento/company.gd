extends RefCounted
const N=preload("res://fellowship.gd")
const X=preload("res://expedition.gd")
const M=preload("res://martial.gd")
const O=preload("res://orders.gd")
const TABS=["Por perto","Vínculos","Grupo","Ranking","Terras","Histórico"]
const PANEL=Color("102c3c")
const EDGE=Color("375a62")
var state={"inv":[],"group":[],"land":0,"present":{},"tag":""}
var ledger={"top":[],"wanted":[],"wars":[]}
var tab=0
var page=0
var selected=-1
var info=[]
var wanted=false
var confirm=""
func send(o,cmd):
	o.send({"t":"social","op":"circle","cmd":cmd,"to":selected,"nonce":state.inv[0] if state.inv.size() else -1})
func action(o,cmd):
	var c=o.compass
	if cmd=="open":
		c.reset(o)
		c.sheet="social"
		tab=0
		page=0
		confirm=""
		info=[]
		selected=-1
		send(o,"ledger")
	elif cmd.begins_with("tab"):
		tab=int(cmd.substr(3))
		confirm=""
		page=0
		if tab in [3,4]:send(o,"ledger")
	elif cmd.begins_with("who"):
		selected=int(cmd.substr(3))
		tab=0
		info=[]
		confirm=""
		send(o,"inspect")
	elif cmd.begins_with("call"):
		selected=int(cmd.substr(4))
		send(o,"group")
	elif cmd.begins_with("remove"):
		if confirm!=cmd:
			confirm=cmd
			o.g.path.say("Toque outra vez para encerrar o vínculo")
			return
		confirm=""
		o.send({"t":"social","op":"circle","cmd":"disconnect_link","uid":cmd.substr(6)})
	elif cmd=="chat":
		c.reset(o)
		o.selected=maxi(0,selected)
		o.social("roam",o.g.hud.chat_field)
	elif cmd=="clan":
		c.action(o,"quick")
		o.g.gate.act(o.g,"tab16")
	elif cmd=="more":page+=1
	elif cmd=="wanted":
		wanted=not wanted
		page=0
	elif cmd=="refresh":send(o,"ledger")
	else:
		if cmd in ["attack","unlink","flag"]:
			var key=cmd+str(selected)
			if confirm!=key:
				confirm=key
				o.g.path.say("Toque outra vez para confirmar")
				return
		confirm=""
		if cmd in ["decline","accept"]:c.reset(o)
		send(o,cmd)
		if cmd=="exit":state.group=[]
func buttons(h,x,y,w,items):
	if items.is_empty():return
	var step=w/items.size()
	for j in items.size():
		h.button(Rect2(x+j*step,y,step-8,55),items[j][0],"socialg/"+items[j][1],j==0,18)
func panel(h,o,x,y):
	if not o.hero.has("circle"):return
	var s=o.hero.circle
	var now=int(o.field[0]) if o.field.size() else 0
	var coord=["Zona segura","Em disputa","Fronteira livre"][int(state.land)]
	h.txt("Social",x+28,y+54,31,h.GOLD)
	h.txt("%s    •    %s    •    Karma %+d"%[o.REGIONS[o.zone],coord,o.hero.karma],x+176,y+51,19,h.CREAM)
	for j in TABS.size():h.button(Rect2(x+26+j*161,y+91,153,52),TABS[j],"socialg/tab"+str(j),j==tab,18)
	x+=28
	y+=159
	h.box(Rect2(x,y,956,350),PANEL,EDGE,12)
	if state.inv.size():
		var v=state.inv
		h.txt("%s   •   %s   ·   %d s"%[N.NAMES[v[2]],v[1],maxi(0,v[3]-now)],x+10,y+404,21,h.GOLD)
		buttons(h,x+565,y+367,400,[["Aceitar","accept"],["Recusar","decline"]])
	else:
		var rule="Nível 9+   •   Abismo, Deserto, Pico ou guerra ativa"
		if s.jail>now:rule="Custódia   •   %d s até poder ativar PvP"%(s.jail-now)
		elif o.wild:rule="Atacar um inocente pode tornar você procurado."
		h.txt(rule,x+4,y+403,18,h.JADE)
		buttons(h,x+560,y+367,404,[["Chat","chat"],["Desligar PvP" if o.wild else "Ativar PvP","flag"]])
	x+=20
	y+=17
	match tab:
		0:
			var nearby=o.people.filter(func(row):return row[0]!=o.local_id)
			h.txt("CULTIVADORES   /   %d"%nearby.size(),x,y+23,17,h.JADE)
			var found=false
			for row in nearby:
				if row[0]==selected:found=true
			if not found:info=[]
			page=page%maxi(1,ceili(nearby.size()/4.))
			for i in mini(4,nearby.size()-page*4):
				var r=nearby[i+page*4]
				h.button(Rect2(x,y+40+i*55,310,48),str(r[1]).left(17)+"  ·  Nv. %d"%r[4],"socialg/who"+str(int(r[0])),selected==r[0],18)
			if nearby.size()>4:buttons(h,x,y+263,316,[["Próximos","more"]])
			x+=346
			if info.is_empty():
				h.txt("Encontre outros jogadores",x,y+45,26,h.GOLD)
				h.txt("Selecione um nome para inspecionar o personagem.",x,y+99,19,h.CREAM)
				h.txt("O grupo reúne até 4 jogadores e divide a caçada.",x,y+143,19,h.CREAM)
				h.txt("Uma mentoria exige 9 níveis de diferença.",x,y+187,19,h.CREAM)
				h.txt("Duelos amistosos não alteram o karma.",x,y+231,19,h.CREAM)
				return
			var uid=info[10]
			h.txt("%s    ·    %s    ·    Nv. %d"%[info[0],M.WEAPONS[int(info[2])],info[1]],x,y+25,23,h.GOLD)
			h.txt("%d vitórias    •    Karma %+d    •    %d defesas"%[info[3],info[4],info[9]],x,y+58,18,h.CREAM)
			var clan=info[5] if info[5]!="" else "Sem clã"
			if info[6]>=0:clan+="   /   "+X.SECTS[preload("res://guilds.gd").ZONES[int(info[6])]]
			h.txt(clan,x,y+91,18,h.JADE)
			var loadout=[]
			for id in info[8]:loadout.append(M.SIGNS[int(id)%10])
			h.txt("  ·  ".join(loadout),x,y+125,18,h.CREAM)
			var ties=s.students.has(uid) or s.master==uid
			var line=[["Convidar","group"],["Duelo","duel"]]
			if not s.friends.has(uid):line.append(["Amizade","friend"])
			buttons(h,x,y+157,577,line)
			var extra=[]
			if s.students.has(uid):extra.append(["Ensinar","teach"])
			elif not ties:extra.append(["Ser mestre","mentor"])
			if ties or s.friends.has(uid):extra.append(["Fim da tutoria" if ties else "Desfazer","unlink"])
			if o.wild and nearby.any(func(row):return row[0]==selected and row[11]):extra.append(["Atacar","attack"])
			buttons(h,x,y+222,577,extra)
			h.txt("PvP ativo   •   ataque a até 4 passos" if o.wild else "Inspeção   •   toque no nome para atualizar",x,y+309,16,h.JADE)
		1:
			var people=[]
			if s.master!="":people.append([s.master,s.teacher,"Mestre"])
			for k in s.students:people.append([k,s.students[k],"Discípulo"])
			for k in s.friends:people.append([k,s.friends[k],"Amigo"])
			h.txt("Vínculos   ·   %d amigos    /    %d discípulos"%[s.friends.size(),s.students.size()],x,y+28,22,h.GOLD)
			if people.is_empty():h.txt("Abra Por perto para iniciar uma amizade ou oferecer mentoria.",x,y+95,20,h.CREAM)
			page=page%maxi(1,ceili(people.size()/4.))
			for i in mini(4,people.size()-4*page):
				var r=people[page*4+i]
				var online=state.present.get(r[0],[])
				var top=y+47+i*54
				h.txt(r[2]+"   /   "+(online[1] if online.size() else r[1]),x,top+31,19,h.CREAM)
				h.txt(o.REGIONS[int(online[2])] if online.size() else "Ausente",x+330,top+31,18,h.JADE)
				if online.size():
					var friend=r[2]=="Amigo"
					h.button(Rect2(x+565,top,167,47),"Convidar" if friend else "Selecionar",("socialg/call" if friend else "socialg/who")+str(int(online[0])),false,18)
				h.button(Rect2(x+745,top,158,47),"Encerrar","socialg/remove"+r[0],false,18)
			h.txt("Aula a cada 15 min   •   Aproxime-se para ensinar",x,y+302,17,h.JADE)
			if people.size()>4:buttons(h,x+655,y+267,260,[["Próximos","more"]])
		2:
			h.txt("Grupo   %d / 4    •    %d vitórias em conjunto"%[state.group.size(),s.partners],x,y+29,23,h.GOLD)
			for i in state.group.size():
				var r=state.group[i]
				var top=y+74+i*48
				h.txt(r[1],x,top,19,h.CREAM)
				h.txt(o.REGIONS[int(r[2])]+(" · "+X.kind(int(r[2]),int(r[3])) if r[3]>=0 else ""),x+250,top,18,h.CREAM)
				h.box(Rect2(x+654,top-13,145,9),EDGE)
				if r[4]>0:h.box(Rect2(x+654,top-13,1.45*r[4],9),h.JADE)
				h.txt("%d PV"%r[4],x+826,top,17,h.JADE)
			var shield=maxi(0,state.get("protect",0)-now)
			h.txt("Ataquem juntos para receber +1 essência.",x,y+289,18,h.CREAM)
			if state.group.size():buttons(h,x+504,y+259,416,[["Proteger • 30 s" if not shield else "Parar • %d s"%shield,"protect"],["Sair do grupo","exit"]])
		3:
			var list=ledger.wanted if wanted else ledger.top
			h.txt("Procurados   •   karma negativo" if wanted else "Cultivo   /   nível e vitórias",x,y+29,22,h.GOLD)
			buttons(h,x+545,y,375,[["Cultivo" if wanted else "Procurados","wanted"],["Atualizar","refresh"]])
			for j in list.size():
				var r=list[j]
				h.txt("%d.   %s"%[j+1,r[0]],x,y+82+j*32,18,h.CREAM)
				h.txt("Nv. %d    ·    %d vitórias    ·    %+d karma    ·    %d defesas"%[r[1],r[2],r[3],r[4]],x+325,y+82+j*32,18,h.JADE)
		4:
			h.txt("Territórios   /   "+(state.tag if state.tag else "Sem organização"),x,y+29,22,h.GOLD)
			buttons(h,x+535,y,388,[["Atualizar","refresh"],["Guerra e clã","clan"]])
			for j in ledger.wars.size():
				var w=ledger.wars[j]
				var line="Livre" if not w.lord else w.lord
				if w.rival:
					line+="   ×   "+w.rival+"     %d a %d    "%[w.defend,w.attack]
					line+="em %d min"%ceili((w.start-now)/60.) if now<w.start else "Em guerra" if now<w.start+3600 else "Encerrar"
				h.txt(O.LANDS[j],x,y+83+32*j,18,h.JADE)
				h.txt(line,x+213,y+83+32*j,18,h.CREAM)
		5:
			h.txt("Histórico recente   /   horário UTC",x,y+29,22,h.GOLD)
			page=page%maxi(1,ceili(s.log.size()/7.))
			for j in mini(7,s.log.size()-page*7):
				var r=s.log[page*7+j]
				h.txt(Time.get_datetime_string_from_unix_time(int(r[0]),true),x,y+84+j*37,17,h.JADE)
				h.txt(r[1],x+245,y+84+j*37,18,h.CREAM)
			if s.log.size()>7:buttons(h,x+664,y,250,[["Próximos","more"]])
