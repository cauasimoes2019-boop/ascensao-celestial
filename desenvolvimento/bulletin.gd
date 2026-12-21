extends RefCounted
const L=preload("res://living.gd")
const X=preload("res://expedition.gd")
const A=preload("res://continent.gd")
const INK=Color("102c39")
const EDGE=Color("426467")
const RED=Color("ffad87")
var town=L.new()
var stamp=-1
var clock=0.
var selected=-1
var follow=-2
var region=-1
var epoch=-1
func sync(o):
	if stamp!=int(o.field[0]):
		stamp=int(o.field[0])
		clock=float(stamp)
	if epoch!=int(o.pulse[0][0]):
		if o.compass.sheet=="news":o.compass.sheet=""
		epoch=int(o.pulse[0][0])
		follow=-2
		selected=-1
func tick(o,dt):
	if o.pulse.is_empty():return
	if region!=o.zone:
		region=o.zone
		follow=-2
		selected=-1
	if o.site>=0:selected=-1
	clock=minf(stamp+1.,clock+dt)
	o.g.scape.clock=fposmod(clock,360.)
func night():return fposmod(clock,360.)>90 and fposmod(clock,360.)<270
func goal(o,i):
	if o.site==3 and L.kind(o.zone,epoch)==3:return X.goal(o.zone,3,2)
	if i>=0:return town.at(o.zone,i,clock)
	return L.spot(o.zone,epoch)
func title(o,i):return L.NAME[i] if i>=0 else L.EVENTS[L.kind(o.zone,epoch)]
func action(o,cmd):
	var c=o.compass
	c.reset(o)
	if cmd=="open":
		c.sheet="news"
		if follow>=-1 and o.site<0:selected=follow
	elif cmd.begins_with("pick"):
		selected=int(cmd.substr(4))
		c.sheet="news"
	elif cmd=="route":
		follow=selected if follow!=selected else -2
		c.route=-1
	elif cmd=="stop":follow=-2
	else:
		var i=-2 if cmd=="tame" else selected
		o.send({"t":"social","op":"pulse","epoch":epoch,"zone":o.zone,"choice":0 if i==-2 else int(cmd),"npc":i,"price":o.price})
func radar(h,o,origin,factor):
	for i in range(-1,7):
		var pt=origin+(goal(o,i)-A.C)*factor
		h.draw_circle(pt,5 if i==-1 else 2.6,RED if i==-1 else h.JADE)
		if i==follow:h.draw_arc(pt,8,0,TAU,24,h.GOLD,2.)
func panel(h,o,x,y):
	if o.pulse.is_empty() or not o.hero.has("living"):return
	var s=o.hero.living
	var z=o.zone
	var i=selected
	var k=L.kind(z,epoch)
	var remaining=maxi(0,(epoch+1)*L.CYCLE-stamp)
	var row=L.entry(s,z,epoch)
	h.txt("Mundo",x+30,y+56,32,h.GOLD)
	h.txt("%s   /   %s    •    Fama %+d    •    Feitos %d"%["Noite" if night() else "Dia",o.REGIONS[z],s.rep,s.total],x+195,y+53,20,h.CREAM)
	for j in range(-1,7):
		if o.site>=0 and j>=0:continue
		var top=y+91+59*(j+1)
		var label="Ocorrência" if j<0 else L.NAME[j]+"  ·  "+L.ROLE[j]
		var r=Rect2(x+26,top,308,53)
		h.box(r,Color("19534f") if i==j else INK,h.GOLD if i==j else EDGE,9)
		h.txt(label,x+40,top+34,19,h.GOLD if j<0 else h.CREAM)
		h.txt("%d m"%ceili(goal(o,j).distance_to(o.compass.pos)*.8),x+292,top+34,17,h.JADE,true)
		h.zones.append([r,"pulse/pick"+str(j)])
	x+=354
	h.box(Rect2(x,y+91,627,469),INK,EDGE,14)
	x+=21
	h.txt(title(o,i),x,y+137,28,h.GOLD)
	h.txt("%02d:%02d"%[remaining/60,remaining%60],x+534,y+136,22,h.JADE,true)
	var near=goal(o,i).distance_to(o.compass.pos)<=2.85
	var done=false
	var options=[]
	if i<0:
		var tally=o.pulse[0]
		h.txt("Região    •    %d ações     %d observações     %d desvios"%[tally[1],tally[2],tally[3]],x,y+181,18,h.JADE)
		var reward=["8 + região em pedras","8 + região em pedras","4 minérios","5 essências","Lance %d pedras • %d s"%[o.price+2,o.left if o.left else 60],"8 + região em pedras","8 + região em pedras","5 Qi por 3 essências","3 de sabedoria","2 de sabedoria","8 + região em pedras"][k]
		h.txt(L.TASK[k]+"   ·   "+reward,x,y+225,19,h.CREAM)
		var tip="Observar rende sabedoria. Escolha uma via por ciclo."
		if k in L.HUNT:tip="Inscreva-se antes de lutar. Vença junto ao sinal."
		if k==3:tip="Entre na gruta e toque em Mundo junto ao cofre."
		if row[1]==0 and k in L.HUNT:tip="Vitórias no local   %d / %d"%[row[2],2 if k==5 else 1]
		done=row[1]>0
		if done:tip=["Participou","Observou","Aproveitou o desvio"][int(row[1])-1]+"   •   Volte no próximo ciclo."
		h.txt(tip,x,y+266,19,h.CREAM)
		options=["Concluir" if row[1]==0 and (k!=3 or o.site==3) else "Dar lance" if k==4 else "Participar","Observar",L.SIDE[k]]
		if row[1]==0:options.resize(1)
		if k in [1,6,8]:h.txt("Desvio   −2 fama",x,y+302,17,RED)
	else:
		var r=L.record(s,z,i)
		h.txt("%s   •   Nv. %d   •   %s  %+d"%[(L.NIGHT if night() else L.DAILY)[i],L.level(r),"Rival" if r[0]<0 else "Aliado" if r[0]>0 else "Neutro",r[0]],x,y+180,21,h.JADE)
		h.txt(L.STORY[i],x,y+224,19,h.CREAM)
		h.txt("Última decisão   /   "+("Primeiro encontro" if r[3]<0 else (L.HELP if r[3]==0 else L.OTHER)[i]),x,y+265,18,h.CREAM)
		h.txt(["+1 sabedoria  •  +2 com mentoria local","Preço   %d pedras"%L.price(s.rep,r[0]),"Pagamento conforme o nível","Requer fama 2   •   +2 essências","Essência conforme o nível","Dar cobertura custa 2 de fama","Requer ter dado cobertura a Mo"][i],x,y+304,18,h.GOLD)
		options=[L.HELP[i],L.OTHER[i]]
		done=r[2]>=epoch
	if done:h.txt("Encontro concluído neste ciclo",x,y+361,21,h.JADE)
	elif not near:h.txt("Marque a rota e aproxime-se para agir.",x,y+361,20,h.CREAM)
	else:
		for j in options.size():
			var w=584./options.size()
			h.button(Rect2(x+j*w,y+328,w-6,63),options[j],"pulse/"+str(j),j==0,17)
	h.button(Rect2(x,y+408,582,57),"Parar de seguir" if follow==i else "Seguir no mapa","pulse/route",false,20)
	var v=s.catch
	if v.size()==4 and v[0]==z and v[1]==epoch and o.site<0:
		h.button(Rect2(x,y+478,582,58),"Domar "+L.BEAST[int(v[2])]+"   •   1 erva","pulse/tame",true,20)
	else:h.txt("O relógio indica a próxima mudança na região.",x,y+513,18,h.JADE)
