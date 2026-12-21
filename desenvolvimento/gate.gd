extends RefCounted
const TALENT=["Coração da Espada","Olhos Celestiais","Alma da Alquimia","Corpo de Ferro","Elo das Feras","Memória Ancestral","Boa Fortuna","Espírito Sereno","Filho do Trovão","Compreensão"]
const TABS=["Cultivo","Treino","Oficina","Jornada","Técnicas","Alquimia","Feras","Equipamento","Dao","Seita","Pessoas","Aparência","Linhagem","Biblioteca","Grandes seitas","Construções","Territórios","Mercado","Extrato","Imortais"]
const Retreat=preload("res://pilgrim.gd")
const COUNT=[5,4,1,6,12,3,12,10,13,1,6,6,1,60,1,12,8,9,12,7]
const Asc=preload("res://ascension.gd")
var sanctum=preload("res://sanctum.gd").new()
var cursor=0
var rune=0
var ads=[]
var offset=0
var selected=""
var open=false
var order={}
const Bazaar=preload("res://bazaar.gd")
var offers=[]
var offer=0
var price=4
var approval=""
const Guild=preload("res://orders.gd")
var page=0
var pick=0
var destination=""
var summary="Servidor Jade"
var probe
var start=0
var sent=false
func refresh(url):
	probe=WebSocketPeer.new()
	start=Time.get_ticks_msec()
	sent=false
	summary="Consultando servidor…"
	if probe.connect_to_url(url)!=OK:
		probe=null
		summary="Servidor indisponível"
func poll():
	if not probe:return
	probe.poll()
	if probe.get_ready_state()==WebSocketPeer.STATE_OPEN:
		if not sent:
			probe.send_text('{"t":"status"}')
			start=Time.get_ticks_msec()
			sent=true
		if probe.get_available_packet_count():
			var m=JSON.parse_string(probe.get_packet().get_string_from_utf8())
			if m is Dictionary and m.get("t")=="status":
				summary="Jade   •   %d online   •   %d ms"%[m.count,Time.get_ticks_msec()-start]
				probe.close()
				probe=null
				return
	if probe.get_ready_state()==WebSocketPeer.STATE_CLOSED or Time.get_ticks_msec()-start>12000:
		summary="Sem resposta   •   toque para tentar"
		probe=null
func title(h,x,y):
	h.txt("Ascensão Celestial",x,y+160,52,h.CREAM,false,h.TITLE)
	h.txt("E R A   D A   A S C E N S Ã O    •    0.13.0-F",x+3,y+206,17,h.GOLD)
	h.button(Rect2(x,y+258,502,84),"Jogar online","gate/plaza",true,30)
	h.pair(x,y+357,"Cultivo","gate/life","Conta","gate/account")
	h.pair(x,y+435,"Configurações","go/settings","Atualizações","updates",false)
	h.txt("Conecte-se para continuar sua jornada",x+251,y+561,20,h.FAINT,true)
	h.txt(summary,x+251,y+645,20,h.JADE,true)
	h.zones.append([Rect2(x,y+599,502,70),"gate/status"])
	if Updates.state in ["available","restart","native"]:h.txt("Atualização disponível",x+251,y+693,20,h.GOLD,true)
func act(g,op):
	var o=g.online
	if op.begins_with("cult_"):
		sanctum.act(g,op.trim_prefix("cult_"))
		return
	if op.begins_with("tab") or op in ["prev","next"]:sanctum.tab=0
	if op=="next_ads":
		offset=(offset+1)%47 if ads.size()>=32 else 0
		op="nine_view"
	if op=="cycle":
		cursor+=1
		approval=""
		return
	if op=="element":
		rune=(rune+1)%3
		return
	if op.begins_with("nine_"):
		var cmd=op.substr(5)
		var to=g.hud.order_field.text.strip_edges() if cmd=="direct" else ""
		if cmd=="direct" and to=="":
			g.path.say("Digite o nome do comprador")
			return
		var id=selected
		if cmd in ["direct","sell","buy","rune","craft","learn"]:
			var check=cmd+id+str(price)+to+str(cursor)+str(rune)
			if approval!=check:
				approval=check
				g.path.say("Toque novamente para confirmar")
				return
		approval=""
		var index=offset if cmd=="view" else rune if cmd=="rune" else cursor%9 if cmd=="craft" else cursor%2 if cmd=="skill" else cursor%3 if cmd in ["switch","learn"] else 0
		o.send({"t":"nine","op":"sell" if cmd=="direct" else cmd,"i":index,"id":id,"price":price,"to":to})
		return
	if op=="vault":
		o.send({"t":"life","op":"vault","i":cursor%3})
		return
	if op.begins_with("tab"):
		page=int(op.substr(3))
		pick=0
		open=false
		if page==17:market(o,"view")
		if page in [14,15,16]:o.send({"t":"order","op":"view"})
		return
	match op:
		"index":open=not open
		"status":refresh(o.PUBLIC_URL)
		"title":
			g.menu()
		"plaza","life","account":
			g.change("online")
			destination=op
			if op!="account":o.connect_server("ws://127.0.0.1:8855" if OS.has_feature("editor") and "eight" in OS.get_cmdline_user_args() else o.PUBLIC_URL)
		"prev","next":
			page=posmod(page+(1 if op=="next" else -1),TABS.size())
			pick=0
			if page==17:market(o,"view")
			if page in [14,15,16]:o.send({"t":"order","op":"view"})
		"less","more":
			cursor=0
			approval=""
			pick=posmod(pick+(1 if op=="more" else -1),COUNT[page])
			if page==17:market(o,"view")
		"price":price=2 if price>=8192 else price*2
		"offer":
			if offers.size():offer=(offer+1)%offers.size()
			approval=""
		_:
			if op.begins_with("market_"):
				market(o,op.substr(7))
				return
			if op.begins_with("order_"):
				o.send({"t":"order","op":op.substr(6),"name":g.hud.order_field.text.strip_edges(),"i":pick})
				return
			var mark=op.begins_with("seal")
			o.send({"t":"life","op":"advance" if mark else ("legacy" if op=="inherit" else op),"i":int(op.right(1)) if mark else pick})
func market(o,op):
	var token=offers[offer][3] if offers.size()>offer else ""
	if op=="accept" and token=="":return
	if op not in ["view","cancel"]:
		var key=op+str(pick)+"/"+str(price)+"/"+token
		if approval!=key:
			approval=key
			o.g.path.say("Confirme a oferta com outro toque • taxa de 5% arredondada para cima")
			return
	approval=""
	offers=[]
	offer=0
	o.send({"t":"market","op":op,"i":pick,"price":price,"token":token})
func panel(h,x,y):
	var g=h.game
	var a=g.online.hero
	if not a.has("life"):return
	if open:
		h.box(Rect2(x-20,y+90,1080,607),Color("091c2af9"),h.GOLD)
		h.txt("Caminhos do cultivador",x+20,y+155,37,h.CREAM,false,h.TITLE)
		var groups=[[0,1,4,8],[3,6,10,19],[2,5,7,13],[9,14,15,16],[11,12,17,18]]
		for row in 5:
			h.txt(["Evolução","Aventura","Criação","Seitas","Perfil e feira"][row],x+9,y+245+row*89,19,h.JADE)
			for col in 4:
				var k=groups[row][col]
				h.button(Rect2(x+150+col*221,y+196+row*89,210,75),TABS[k],"gate/tab"+str(k),page==k,19)
		h.button(Rect2(x+792,y+106,245,64),"Voltar","gate/index",false,21)
		return
	if page==0 and a.has("spirit"):
		sanctum.draw(h,x,y,a)
		return
	var d=a.life
	var s=d.soul
	var j=d.jade
	var r=d.journey
	h.txt(g.path.REALMS[int(a.level)/9]+"   •   "+str(int(a.level)%9+1),x,y+133,34,h.GOLD)
	h.txt("Qi %d / %d    •    %d pedras    •    %d minérios"%[a.qi,a.cap,a.coin,a.ore],x,y+180,20,h.CREAM)
	h.button(Rect2(x,y+207,70,58),"‹","gate/prev")
	h.button(Rect2(x+78,y+207,346,58),TABS[page]+"   •   Ver todos","gate/index",false,22)
	h.button(Rect2(x+432,y+207,70,58),"›","gate/next")
	var label=""
	var hint=""
	var actions=[]
	match page:
		0:
			label="Raiz "+g.dao.ROOT[int(a.root)]+"   •   "+g.dao.BODY[int(s.body)]
			hint=Retreat.RETREAT_NAMES[int(a.get("retreat_mode",0))]+" • Em retiro" if a.rest else "%s • ×%.1f • %d pedras"%[Retreat.RETREAT_NAMES[pick],Retreat.RETREAT_MULT[pick],Retreat.RETREAT_COST[pick]]
			actions=["Meditar","meditate","Sair do retiro" if a.rest else "Iniciar retiro","rest","Colher","gather","Jardim diário","daily","Avançar","advance","Atualizar Qi","sync"]
			if int(a.level)%9==8 and a.level<89 and a.qi>=a.cap and not a.rest:
				hint=Asc.TRIAL[int(a.level)/9]+" • Selo %d • %d/%d • Canais %d/%d"%[a.get("mark",0)+1,a.ritual,Retreat.trial_count(a),d.paths[0]+d.paths[1]+d.paths[2],a.need]
				actions=["Selo 1","seal0","Selo 2","seal1","Selo 3","seal2","Atualizar Qi","sync"]
		1:
			label=g.dao.TRAIT[pick]+"   •   %d / 18"%s.stats[pick]
			hint="Ciclo %d/3    •    Canais %d / %d"%[a.cycle[pick],d.paths[0]+d.paths[1]+d.paths[2],a.need]
			actions=["Treinar","train","Compreensão","insight","Fluxo","path0","Vitalidade","path1","Força","path2","Manual","book"]
		2:
			label="%d ervas   •   %d elixires"%[d.herb,d.pills]
			hint="Talismã +%d   •   Método %d"%[d.gear,d.method]
			actions=["Preparar","brew","Beber","elixir","Comprar ervas","buy","Vender erva","sell","Colher","gather","Jardim diário","daily"]
		3:
			label=g.path.MAPS[pick]
			hint=g.path.TASKS[int(d.quest)] if d.quest<9 else "Jornada concluída"
			actions=["Viajar","travel","Receber prêmio","quest","Colher","gather","Ajudar","help","Guardião","guardian","Masmorra","boss"]
			hint=g.journey.BOSSES[pick] if d.quest>=9 else hint
		4:
			label=g.dao.TECH[pick]
			hint=g.dao.EFFECT[pick]
			actions=["Aprender / usar","art"]
		5:
			label=["Qi","Vigor","Purificação"][pick]+"   ×%d"%j.doses[pick]
			hint="Calor %d   •   Toxinas %d   •   Ervas %d"%[a.heat,j.tox,d.herb]
			actions=["Aquecer","hot","Esfriar","cold","Preparar","jbrew","Usar","use","Caldeirão","pot","Colher","gather"]
		6:
			label=g.jade.PET[pick]
			hint=g.path.MAPS[pick/2]+"   •   %d ervas"%d.herb
			if j.pets.has(str(pick)):
				var pet=j.pets[str(pick)]
				hint="Grau %d   •   Vínculo %d   •   Ovos %d"%[pet[0],pet[1],a.eggs.size()]
			actions=["Capturar / usar","catch","Alimentar","feed","Cruzar","breed","Chocar","hatch","Desmontar" if a.mount else "Montar","mount","Colher","gather"]
		7:
			label=g.journey.PARTS[pick]
			var item=r.gear[pick]
			hint="Vazio" if item==null else g.jade.CLASS[int(item[0])]+" +%d"%item[2]
			actions=["Forjar","forge","Refinar","up"]
		8:
			label=g.journey.DAO[pick]+"   •   %d XP"%a.dao[pick]
			hint="Karma %d   •   Foco em "%a.karma+g.journey.DAO[int(r.focus)]
			actions=["Focar","focus","Ajudar","help"]
		9:
			label=g.path.SECTS[int(a.sect)]
			hint="Mérito %d   •   Missões %d"%[d.merit,j.missions]
			actions=["Doar","donate","Missão","mission","Promover","promote","Trocar","trade","Herança","inherit"]
		10:
			label=g.jade.PEOPLE[pick]
			hint="Vínculo %d   •   %d ervas"%[j.bond[pick],d.herb]
			actions=["Presentear","gift","Pedir mentoria","mentor","Desafiar","npc"]
		11:
			label=["Rosto","Cabelo","Cor","Traje","Pele","Corpo"][pick]
			hint=["Jade","Carmim","Safira","Marfim","Orquídea","Obsidiana"][int(d.look[3])] if pick==3 else "Variação %d"%(d.look[pick]+1)
			actions=["Alterar","look"]
		12:
			label=g.dao.BODY[int(s.body)]
			hint="Frutos %d   •   Refino %d"%[s.fruit,s.refine]
			actions=["Linhagem","blood","Purificar","purify","Reconstruir","rebuild"]
		13:
			label=g.jade.title(pick)
			hint="Espaço %d de 4"%(a.slot+1)
			actions=["Equipar","equip","Mudar espaço","slot"]
		14,15,16:
			if order.is_empty():
				label="Consultando seitas…"
				actions=["Consultar","order_view"]
			elif page==14:
				h.order_field.placeholder_text="Nome da seita"
				h.order_field.position=Vector2(x+545,y+110)
				h.order_field.size=Vector2(348,63)
				h.order_field.show()
				label="Sem seita" if order.tag=="" else order.tag+"   •   "+Guild.ROLES[int(order.rank)]
				hint="Membros %d / 50   •   Tesouro %d"%[order.size,order.fund]
				if order.tag=="":hint="Núcleo de Jade   •   5.000 pedras   •   1 chefe"
				actions=["Fundar","order_found","Entrar","order_join"] if order.tag=="" else ["Doar 10","order_give","Aliança","order_peace"]
				actions.append_array(["Atualizar","order_view"])
				h.txt(", ".join(order.names).left(40),x,y+585,20,h.JADE)
			elif page==15:
				label=Guild.BUILDINGS[pick]+" • "+["Defesa","Meditação","Ervas","Minério","Pedras","Corte solar","Montaria","XP Dao","Muralha","Ataque","Véu lunar","Retiro"][pick]
				var lv=int(order.build[pick]) if order.build.size()==12 else 0
				hint="Nível %d   •   Custo %d   •   Tesouro %d"%[lv,30*(lv+1),order.fund]
				actions=["Construir","order_build","Atualizar","order_view"]
			else:
				var z=order.lands[pick]
				label=Guild.LANDS[pick]+"   •   "+("Livre" if z.lord=="" else z.lord)
				hint="Guerra com aviso de 24 horas"
				if z.rival!="":hint="%s   •   %d × %d   •   %d min"%[z.rival,z.attack,z.defend,(z.start-Time.get_unix_time_from_system())/60]
				actions=["Reivindicar","order_claim","Contribuir","order_fight","Encerrar","order_resolve","Atualizar","order_view"]
		17:
			label=Bazaar.ITEMS[pick]+"   ×%d"%Bazaar.amount(a,pick)
			hint="Consulte as ofertas de outros jogadores"
			if offers.size()>offer:
				var ad=offers[offer]
				hint="%s %s por %d pedras"%[ad[0],"compra" if ad[2] else "vende",ad[1]]
			actions=["Preço %d"%price,"price","Consultar","market_view","Vender 1","market_sell","Encomendar 1","market_buy","Outra oferta","offer","Aceitar","market_accept"]
			if a.has("listing"):
				var item=a.listing
				actions[0]="Cancelar ordem"
				actions[1]="market_cancel"
				actions[4]=Bazaar.ITEMS[int(item.item)]
				actions[5]="market_view"
				actions[6]=("Compra " if item.buy else "Venda ")+str(int(item.price))
				actions[7]="market_view"
		18:
			label=Bazaar.currency(int(a.coin))
			hint=a.sales[pick] if pick<a.sales.size() else "Sem registro"
			actions=["Mercado paralelo","black"]
		19:
			if not a.has("asc"):
				label="Reconecte ao servidor"
			else:
				var n=a.asc
				var i=cursor%3
				var z=cursor%9
				var it={} if n.bag.is_empty() else n.bag[cursor%n.bag.size()]
				selected=it.get("id","")
				var bonus=Asc.stats(a)
				h.txt("+%d ataque   •   +%d vida   •   +%d%% Qi"%bonus,x+251,y+589,19,h.JADE,true)
				match pick:
					0:
						label="Via • "+Asc.PATHS[i]+" • %d/5"%n.arts[i]
						hint=["+2 ataque","+8 vida","+5% Qi"][i]+" / nível"+(" • afinidade" if i in a.elements else "")+(" • ativa" if n.path==i else "")
						actions=["Treinar • %d"%((n.arts[i]+1)*5),"nine_learn","Outra via","cycle","Ativar","nine_switch"]
					1:
						label="Forja • "+Asc.STONES[z]+" ×%d"%n.gems[z]
						hint="3 minérios • gema extra eleva a raridade"
						actions=["Forjar","nine_craft","Outra gema","cycle"]
					2:
						label=Asc.title(it)
						hint="Runa "+["Sol • ataque","Lua • vida","Qi • cultivo"][rune]+" • 10 pedras + 1 minério"
						actions=["Desequipar" if selected!="" and selected==n.worn else "Equipar","nine_wear","Outra relíquia","cycle","Encantar","nine_rune","Trocar runa","element"]
					3:
						label=Asc.title(it)
						h.order_field.placeholder_text="Nome do comprador"
						h.order_field.position=Vector2(x+545,y+110)
						h.order_field.size=Vector2(348,63)
						h.order_field.show()
						hint="Venda direta pelo nome ou pública na feira"
						actions=["Preço %d"%price,"price","Outra relíquia","cycle","Feira pública","nine_sell","Venda direta","nine_direct"]
						if n.has("sale"):
							label=Asc.title(n.sale.it)
							hint="%d pedras • "%n.sale.price+("Feira" if n.sale.to=="" else n.sale.to)
							actions=["Retirar anúncio","nine_cancel"]
					4:
						label="Feira de relíquias"
						hint="Consulte vendas públicas e pessoais"
						actions=["Consultar","nine_view"]
						if ads.size():
							var ad=ads[cursor%ads.size()]
							selected=ad[3]
							label=Asc.title(ad[2])
							hint=ad[0]+" • %d pedras"%ad[1]+(" • direta" if ad[4] else "")
							actions.append_array(["Próxima","cycle","Comprar","nine_buy"])
						if ads.size()>=32 or offset:actions.append_array(["Outra página","next_ads"])
					5:
						label=["Cripta lunar","Torre do fogo","Abismo de jade"][i]+" • %d/3"%(n.depth[i]+1)
						hint="Derrota reinicia • 5 minérios + 3 gemas ao vencer"
						actions=["Entrar","vault","Outra masmorra","cycle"]
					6:
						label=["Biblioteca • Corte solar","Altar • Véu lunar"][cursor%2]
						hint=["+4 ataque","+20 vida"][cursor%2]+(" • ativo" if n.skill==cursor%2+1 else " • seita ativa")
						actions=["Invocar","nine_skill","Outra técnica","cycle"]
	if page==0 and not a.rest:
		var tip="Medite para encher o Qi e avançar de camada"
		if a.qi>=a.cap:tip="Qi completo • toque em Avançar" if int(a.level)%9!=8 else "Siga o selo indicado para mudar de reino"
		if a.level>=89:tip="Imortalidade plena"
		h.txt(tip,x+251,y+606,18,h.JADE,true)
	if COUNT[page]>1:
		h.button(Rect2(x,y+275,58,54),"−","gate/less")
		h.button(Rect2(x+444,y+275,58,54),"+","gate/more")
	h.txt(label,x+251,y+311,20,h.CREAM,true)
	h.txt(hint,x+251,y+365,19,h.GOLD,true)
	for k in actions.size()/2:
		h.button(Rect2(x+(k%2)*257,y+389+(k/2)*74,245,63),actions[k*2],"gate/"+actions[k*2+1],k==0,20)
	h.pair(x,y+619,"Perfil e seita","net/profile","Voltar ao mundo","social/enter")
