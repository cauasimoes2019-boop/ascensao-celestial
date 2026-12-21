extends RefCounted
const A=preload("res://continent.gd")
const T=preload("res://trail.gd")
const S=preload("res://ascension.gd")
const M=preload("res://martial.gd")
const SAVE="user://controles.cfg"
const INK=Color("102e39")
const EDGE=Color("406569")
const TITLES=["A colheita","Uma discípula","A pedra de Lian","A fera do bosque","Uma bênção","Três caminhos","Horizonte aberto"]
const HINT=["Colha ervas na praça","Treine com Lian na praça","Descubra sua raiz e a primeira técnica","Vença a fera da Floresta","Receba a bênção da vila","Escolha uma via de cultivo","Encontre os nove santuários"]
var expanded=false
var size_id=1
var reach=1
var sensitivity=1
var selected=0
var confirm=-1
func _init():
	var cfg=ConfigFile.new()
	if cfg.load(SAVE)==OK:
		size_id=clampi(int(cfg.get_value("pad","size",1)),0,2)
		reach=clampi(int(cfg.get_value("pad","reach",1)),0,2)
		sensitivity=clampi(int(cfg.get_value("pad","gain",1)),0,2)
func center(h):return Vector2([122,172,185][reach],h-[120,153,184][reach])
func radius():return [61,82,89][size_id]
func travel():return radius()*.78/[.75,1.,1.4][sensitivity]
func stage(p):
	if p.trail.blessing:return 6 if p.asc.path>=0 else 5
	if p.trail.step==3:return 4
	if p.trail.step>=2:return 3
	if p.life.collected==0:return 0
	if not p.living.friends.has("0"):return 1
	return 2
func act(o,op):
	var c=o.compass
	var p=o.hero
	var i=int(op.right(1))
	if op=="more":
		expanded=not expanded
		return
	if op.begins_with("set"):
		if i==0:size_id=(size_id+1)%3
		if i==1:reach=(reach+1)%3
		if i==2:sensitivity=(sensitivity+1)%3
		if i==3:
			size_id=1
			reach=1
			sensitivity=1
		var cfg=ConfigFile.new()
		cfg.set_value("pad","size",size_id)
		cfg.set_value("pad","reach",reach)
		cfg.set_value("pad","gain",sensitivity)
		if cfg.save(SAVE)!=OK:o.g.path.say("Não foi possível salvar os controles")
		return
	if op=="lian":
		c.news.action(o,"pick0")
		return
	if op=="tree":
		c.arsenal.action(o,"open")
		c.arsenal.tab=1
		c.arsenal.school=int(p.martial.slots[0])/10
		c.arsenal.selected=int(p.martial.slots[0])%10
		return
	if op.begins_with("via") and stage(p)==5:
		if confirm!=i:
			confirm=i
			return
		confirm=-1
		o.send({"t":"nine","op":"learn","i":i})
		return
	if op.begins_with("item"):
		selected=int(op.substr(4))
		return
	if op=="wear" and selected<p.asc.bag.size():
		o.send({"t":"nine","op":"wear","id":p.asc.bag[selected].id})
		return
	c.reset(o)
	confirm=-1
	c.sheet=op
func panel(h,o,x,y):
	var p=o.hero
	var page=o.compass.sheet
	for j in 4:
		var key=["help","bag","channels","pad"][j]
		h.button(Rect2(x+28+j*193,y+22,181,54),["Diário","Bolsa","Meridianos","Controles"][j],"ui/"+key,page==key,20)
	if page=="help":story(h,o,x,y)
	if page=="bag":bag(h,p,x,y)
	if page=="channels":
		h.txt("Raiz "+o.g.dao.ROOT[int(p.root)],x+42,y+145,33,h.CREAM,false,h.TITLE)
		var center_pt=Vector2(x+270,y+342)
		for i in 3:
			var shade=[h.JADE,Color("ff917f"),h.GOLD][i]
			var v=Vector2.UP.rotated(i*TAU/3.)
			h.draw_line(center_pt,center_pt+v*145,shade,2.)
			for k in 5:h.diamond(center_pt+v*(37+k*27),10,shade,k<p.life.paths[i])
			h.txt(["Fluxo","Vitalidade","Força"][i]+"    %d / 5"%p.life.paths[i],x+520,y+213+i*75,24,shade)
		h.draw_circle(center_pt,18,h.GOLD)
		h.txt("Via ativa   •   "+("Nenhuma" if p.asc.path<0 else S.PATHS[int(p.asc.path)]),x+520,y+438,20,h.CREAM)
		h.button(Rect2(x+34,y+516,456,66),"Árvore de técnicas","ui/tree",false,21)
		h.button(Rect2(x+520,y+516,455,66),"Cultivar","trail/quick",true,21)
	if page=="pad":
		h.txt("Controle de movimento",x+46,y+155,35,h.GOLD,false,h.TITLE)
		var pt=Vector2(x+260,y+352)+center(720)-Vector2(172,567)
		h.draw_arc(pt,radius(),0,TAU,64,h.GOLD,2.)
		h.draw_circle(pt,30,h.JADE)
		for i in 4:
			var labels=["Tamanho   •   "+["Pequeno","Médio","Grande"][size_id],"Posição   •   "+["Canto","Padrão","Alta"][reach],"Resposta   •   "+["Suave","Normal","Rápida"][sensitivity],"Restaurar padrão"]
			h.button(Rect2(x+480,y+186+i*84,475,68),labels[i],"ui/set"+str(i),false,21)
		h.txt("Toque para alternar. As preferências ficam neste aparelho.",x+48,y+556,20,h.JADE)
func story(h,o,x,y):
	var p=o.hero
	var n=stage(p)
	for i in 7:
		var point=Vector2(x+54,y+132+52*i)
		if i<6:h.draw_line(point,point+Vector2.DOWN*52,EDGE,2)
		h.diamond(point,9,h.GOLD if i==n else h.JADE,i<=n)
		h.txt(TITLES[i],x+81,point.y+7,20,h.GOLD if i==n else h.FAINT)
	h.box(Rect2(x+336,y+104,645,370),INK,EDGE)
	var left=x+365
	h.txt(TITLES[n],left,y+161,32,h.GOLD,false,h.TITLE)
	var line=["Sua vida mortal começa na vila das Lanternas.|Faltam ervas para os feridos da última caçada.","Uma discípula pratica perto da praça.|Ajude Lian com o corte de retorno.","Lian encosta uma pedra na sua mão. Ela brilha!|Raiz "+o.g.dao.ROOT[int(p.root)]+"   •   "+M.title(int(p.martial.slots[0])),"O bosque se agita. Aproxime-se da fera.|Segure Golpear e use a técnica 1. Esquive no aviso.","A vila está a salvo. Lian oferece uma bênção.|Você recebe Qi e +3 de ataque contra feras.","Lian entrega o manual. Escolha uma via por 5 pedras.|Espada +2 ataque, Corpo +8 vida ou Espírito +5% Qi.","Seu caminho agora é livre. Visite os santuários.|Nove selos concedem 90 pedras."][n]
	var lines=line.split("|")
	h.txt(lines[0],left,y+215,20,h.CREAM)
	h.txt(lines[1],left,y+252,20,h.CREAM)
	h.txt(["Arraste à esquerda para andar. Gire à direita.","Se estiver longe, marque a rota até Lian.","Veja a técnica e depois viaje pelo Mapa.","Use a fonte azul para recuperar vida.","A bênção só pode ser recebida uma vez.","Saldo   •   %d pedras. Toque duas vezes."%p.coin,"%d vitórias   •   Via "%p.trail.kills+S.PATHS[maxi(0,int(p.asc.path))]][n],left,y+304,18,h.JADE)
	if n==5:
		for i in 3:h.button(Rect2(left+i*198,y+358,187,72),"Confirmar" if confirm==i else S.PATHS[i],"ui/via"+str(i),confirm==i,20)
	else:
		var labels=["Colher ervas","Encontrar Lian","Ver técnica 1","Ir à Floresta","Receber bênção","","Expedições"]
		var ops=["trail/gather","ui/lian","ui/tree","trail/go1","trail/bless","","trail/places"]
		if n<=1 and (o.zone or o.site>=0):
			labels[n]="Voltar à praça" if o.site<0 else "Sair do local"
			ops[n]="trail/go0" if o.site<0 else "trail/return"
		if n==3 and o.zone==1:
			labels[n]="Marcar fera"
			ops[n]="trail/pin_boss"
		h.button(Rect2(left,y+357,584,72),labels[n],ops[n],true,22)
	h.button(Rect2(x+32,y+513,300,68),"Mostrar objetivos" if p.trail.hidden else "Ocultar objetivos","trail/guide",false,19)
	h.button(Rect2(x+348,y+513,300,68),"Mapa","trail/map",false,20)
	h.button(Rect2(x+664,y+513,311,68),"Retomar","trail/close",false,20)
func bag(h,p,x,y):
	var a=p.asc
	h.txt("Relíquias   •   %d / 20"%a.bag.size(),x+35,y+135,26,h.GOLD)
	h.txt("%d ervas     %d minérios     %d pedras"%[p.life.herb,p.ore,p.coin],x+512,y+135,20,h.JADE)
	for i in 20:
		var r=Rect2(x+33+i%5*100,y+170+i/5*100,87,87)
		h.box(r,INK,h.GOLD if selected==i else EDGE)
		if i>=a.bag.size():continue
		var it=a.bag[i]
		var pt=r.get_center()
		var shade=[h.CREAM,h.JADE,Color("ab9afe"),h.GOLD,Color("ff8975")][int(it.grade)]
		h.draw_arc(pt,25,0,TAU,32,shade,2.)
		for k in int(it.rune)+1:h.diamond(pt+Vector2((k-it.rune*.5)*12,0),6,shade,true)
		if it.id==a.worn:h.txt("Em uso",pt.x,pt.y+40,14,h.JADE,true)
		h.zones.append([r,"ui/item"+str(i)])
	if selected<a.bag.size():
		var item=a.bag[selected]
		h.txt(S.GRADES[int(item.grade)]+"   +%d"%item.plus,x+560,y+240,26,h.GOLD)
		h.txt("Ataque %d    •    Vida %d"%[item.atk,item.hp],x+560,y+291,21,h.CREAM)
		h.button(Rect2(x+560,y+325,405,62),"Desequipar" if a.worn==item.id else "Equipar","ui/wear",true,20)
	else:h.txt("Forje uma relíquia com 3 minérios.",x+555,y+250,20,h.CREAM)
	h.button(Rect2(x+560,y+477,405,68),"Arsenal 3D","blade/open",false,21)
func world(h,o,x,y):
	h.txt("Terras celestiais",x+34,y+62,34,h.CREAM,false,h.TITLE)
	h.txt("Toque em uma região para viajar    •    Os traços indicam passagens terrestres",x+34,y+108,20,h.JADE)
	var start=Vector2(x+506,y+177)
	var gap=Vector2(327,119)
	for i in 10:
		var pt=start+(Vector2(A.GRID[i])+Vector2(-1,1))*gap
		for k in [1,2]:
			if A.neighbor(i,k)>=0:h.draw_dashed_line(pt,pt+A.DIR[k]*gap,h.GOLD,2.,6.)
	for i in 10:
		var pt=start+(Vector2(A.GRID[i])+Vector2(-1,1))*gap
		var rect=Rect2(pt-Vector2(146,45),Vector2(292,90))
		var shade=Color(["f4cf8a","61d49a","8ec4da","ef9971","bca4ff","ee7f91","d8c883","ecb875","60c8ff","c5dfff"][i])
		h.box(rect,INK,h.GOLD if i==o.zone else shade)
		var left=pt+Vector2(-114,16)
		for j in 3:
			var base=left+Vector2(12*j,0)
			var peak=base+Vector2(0,-[20,38,26][j]-i%3*3)
			h.draw_colored_polygon(PackedVector2Array([base+Vector2(-15,0),peak,base+Vector2(15,0)]),shade.darkened(.2*j))
		h.txt(o.REGIONS[i],pt.x+29,pt.y-4,19,h.CREAM,true)
		var done=i and int(o.hero.trail.seals)&(1<<(i-1))
		h.txt("Você está aqui" if i==o.zone else "Selo obtido" if done else S.STONES[i-1] if i else "Zona segura",pt.x+29,pt.y+23,16,shade,true)
		h.zones.append([rect,"trail/close" if i==o.zone else "trail/go"+str(i)])
