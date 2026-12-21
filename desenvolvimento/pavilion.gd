extends RefCounted
const G=preload("res://guilds.gd")
const X=preload("res://expedition.gd")
const B=preload("res://bazaar.gd")
const M=preload("res://martial.gd")
const PANEL=Color("102a38")
const LINE=Color("365a61")
const TABS=["Seitas","Ofícios","Loja local","Feira","Leilão"]
var tab=1
var pick=[0,0,0,0,0]
var board=[]
var school=-1
var position=-1
var price=4
var rows=[]
var cursor=0
var confirmation=""
func near(o):
	return G.shop({"site":o.site,"zone":o.zone,"x":o.compass.pos.x,"y":o.compass.pos.y})
func request(o,op):
	o.send({"t":"social","op":"guild","action":op,"i":pick[tab],"zone":o.zone,"seq":o.hero.guild.seq,"epoch":int(o.field[0])/G.CYCLE})
func refresh(o):
	confirmation=""
	if tab==0:request(o,"board")
	if tab==3:
		rows=[]
		cursor=0
		o.send({"t":"market","op":"view","i":pick[3]})
func action(o,cmd):
	var c=o.compass
	if cmd=="open":
		c.reset(o)
		c.sheet="hall"
		refresh(o)
		return
	if cmd.begins_with("tab"):
		tab=int(cmd.substr(3))
		refresh(o)
		return
	if cmd.begins_with("pick"):
		pick[tab]=int(cmd.substr(4))
		refresh(o)
		return
	if cmd=="update":
		refresh(o)
		return
	if cmd=="route":
		c.reset(o)
		c.news.follow=-2
		c.route=G.hall(pick[0])+4 if tab==0 else 0
		return
	if cmd=="map":
		c.action(o,"map")
		return
	if cmd.begins_with("gate"):
		c.action(o,"quick")
		o.g.gate.act(o.g,"tab"+cmd.substr(4))
		if cmd=="gate19":o.g.gate.pick=3
		return
	if cmd=="next":
		if rows.size():cursor=(cursor+1)%rows.size()
		confirmation=""
		return
	if cmd.begins_with("cost"):
		price=clampi(price+int(cmd.substr(4)),2,10000)
		confirmation=""
		return
	var token=rows[cursor][3] if rows.size()>cursor else ""
	if cmd in ["leave","betray","cancel","accept","post","order","bid","revoke","counter"]:
		var key=cmd+str(price)+str(o.price if cmd=="bid" else 0)+token+str(pick[tab])
		if key!=confirmation:
			confirmation=key
			o.g.path.say("Toque novamente para confirmar")
			return
	confirmation=""
	if o.g.path.toast=="Toque novamente para confirmar":o.g.path.ttl=0.
	if cmd=="bid":
		o.send({"t":"social","op":"bid","price":o.price})
	elif tab==3:
		var op={"post":"sell","order":"buy","revoke":"cancel","accept":"accept"}.get(cmd,"")
		if cmd=="counter" and token!="":op="counter"
		o.send({"t":"market","op":op,"price":price,"i":pick[3],"token":token})
	else:request(o,cmd)
func buttons(h,x,y,items):
	if items.is_empty():return
	var w=615./items.size()
	for j in items.size():
		h.button(Rect2(x+w*j,y,w-9,56),items[j][0],"hall/"+items[j][1],j==0,18)
func panel(h,o,x,y):
	if not o.hero.has("guild") or o.field.is_empty():return
	var p=o.hero
	var s=p.guild
	var i=pick[tab]
	var now=int(o.field[0])
	var epoch=now/G.CYCLE
	var income=s.income if s.day==now/86400 else 0
	h.txt("Pavilhão",x+30,y+58,32,h.GOLD)
	h.txt("%s    •    %d pedras    •    %d ervas    •    %d minérios"%[o.REGIONS[o.zone],p.coin,p.life.herb,p.ore],x+211,y+54,18,h.CREAM)
	for j in 5:h.button(Rect2(x+27+192*j,y+91,183,53),TABS[j],"hall/tab"+str(j),j==tab,20)
	var count=8 if tab==0 else 9 if tab<4 else 0
	for j in count:
		var r=Rect2(x+28,y+159+j*47,301,42)
		var label=X.SECTS[G.ZONES[j]] if tab==0 else G.JOB[j] if tab==1 else B.ITEMS[j]
		var amount="Nv. %d"%G.level(s,j) if tab==1 else "× %d"%B.amount(p,j) if tab>=2 else "Sua" if s.school==j else "Prova" if s.trial==j else ""
		h.box(r,Color("19534f") if i==j else PANEL,h.GOLD if i==j else LINE,8)
		h.txt(label,r.position.x+12,r.position.y+28,18,h.CREAM)
		h.txt(amount,r.end.x-35,r.position.y+28,16,h.JADE,true)
		h.zones.append([r,"hall/pick"+str(j)])
	if tab==4:
		h.box(Rect2(x+28,y+159,301,417),PANEL,LINE)
		h.txt("LOTE ATUAL",x+180,y+228,20,h.JADE,true)
		h.txt("5 minérios",x+180,y+302,32,h.GOLD,true)
		h.txt("%d pedras"%o.price,x+180,y+362,24,h.CREAM,true)
		h.txt("%d s"%o.left if o.left else "Sem lance",x+180,y+430,23,h.JADE,true)
	x+=348
	y+=159
	h.box(Rect2(x,y,637,417),PANEL,LINE,14)
	x+=16
	var title=""
	var lines=[]
	var first=[]
	var second=[]
	match tab:
		0:
			var z=G.ZONES[i]
			title=X.SECTS[z]+"   ·   "+o.REGIONS[z]
			lines=[G.CODE[i]+"   •   "+M.title(G.ART[i]),"Nível %d   •   Fama ≥ 0   •   %s ×%d"%[3*i,G.exam(i),G.threshold(i)]]
			if s.school==i:
				var rank=9 if school==i and position==1 and s.rank==8 else int(s.rank)
				lines[1]=G.RANK[rank]+"   •   Mérito %d   •   Próximo grau %s"%[s.merit,str(2*(s.rank+1)) if s.rank<8 else "por posição"]
				first=[["Promover","rise"],["Sair","leave"],["Trair","betray"]]
				if G.ART[i] not in s.arts:first.insert(1,["Aprender • 2","learn"])
				else:lines[0]=M.title(G.ART[i])+"    •    Aprendida    •    +4 energia ao usar"
			elif s.trial==i:
				lines[1]="%s   %d / %d   •   Depois, volte à sede"%[G.exam(i),s.proof,G.threshold(i)]
				first=[["Ingressar","enter"],["Desistir","cancel"]]
			elif s.school<0 and s.trial<0:first=[["Iniciar prova","trial"]]
			var lead="Consulte as posições"
			if school==i:
				lead="Primeira vaga em aberto" if board.is_empty() else "1º  "+board[0][0]+"   ·   "+G.RANK[int(board[0][1])]+"   ·   %d méritos"%board[0][2]
			lines.append(lead)
			lines.append("Sua posição   "+(str(position)+"º" if school==i and position>0 else "—")+"    •    Promoções e aulas na sede")
			lines.append("Saída perde cargo e mérito. Traição também tira 8 de fama." if s.school==i else "Fama atual   %+d    •    Seu nível   %d"%[p.living.rep,p.level])
			second=[["Rota à sede","route"] if z==o.zone and o.site<0 else ["Mapa","map"],["Posições","update"],["Criar seita","gate14"]]
		1:
			var lv=G.level(s,i)
			title=G.JOB[i]+"    ·    Nível %d"%lv
			lines=[G.RECIPE[i],G.RESULT[i],"Experiência   %d   •   %s"%[s.xp[i],"Máximo" if lv==10 else "%d para subir"%(5-int(s.xp[i])%5)],"Trabalhos hoje   %d / 60"%(s.work if s.day==now/86400 else 0)]
			first=[["Produzir" if i<7 else "Enviar caravana" if i==7 else "Aceitar contrato","work"]]
			if i==1:second=[["Negociar relíquia","gate19"]]
			if i==2:first.append(["Usar selo ×%d"%s.seals,"seal"])
			if i==3:first.append(["Ativar ×%d"%s.charms,"charm"])
			if i==7:
				if s.cargo.size():
					lines[1]="Destino   "+o.REGIONS[int(s.cargo[0])]+"    •    %d pedras"%s.cargo[2]
					lines[3]="Receba na loja de destino em %d s"%maxi(0,s.cargo[1]-now)
					first=[["Receber carga","receive"],["Mapa","map"]]
				else:
					var to=G.destination(o.zone,epoch)
					lines[1]="Na loja   →   %s   •   45 s   •   %d pedras"%[o.REGIONS[to],7+lv+G.offer(to,0,epoch)]
			if i==8:
				lines[1]=o.REGIONS[int(s.hunt) if s.hunt>=0 else G.bounty(epoch)]+"   •   %d pedras"%(6+lv)
				if s.hunt>=0:first=[["Receber na loja","collect"]] if s.won else [["Localizar região","map"]]
			lines.append("Recarga   %d s"%maxi(0,s.due[i]-now) if i!=3 else "Talismã   +%d dano   •   %d s restantes"%[3+lv,maxi(0,s.buff-now)])
		2:
			title=B.ITEMS[i]+"   ·   Cotação regional"
			var cost=G.price(o.zone,i,epoch)
			var value=G.offer(o.zone,i,epoch)
			var best=0
			for z in 10:
				if G.offer(z,i,epoch)>G.offer(best,i,epoch):best=z
			lines=["Preço de compra   %d    •    Preço de venda   %d"%[cost,value],"Melhor venda   %s   ·   %d"%[o.REGIONS[best],G.offer(best,i,epoch)],"Nova cotação em %d s"%(G.CYCLE-now%G.CYCLE),"Recebimentos de lojas e contratos   %d / 90 hoje"%income,"Balcão ao alcance" if near(o) else "Procure o toldo junto à chegada ou entre na vila."]
			if near(o):first=[["Comprar 1","buy"],["Vender 1","sell"]]
			second=[["Rota à vila","route"] if o.site<0 else ["Mapa","map"],["Histórico","gate18"]]
		3:
			title=B.ITEMS[i]+"   ·   Mercado entre jogadores"
			lines=["Seu preço   %d pedras   •   Taxa de venda 5%%"%price,"Consultar para buscar ofertas","Contraproposta reservada até aceite ou cancelamento."]
			if rows.size()>cursor:
				var ad=rows[cursor]
				lines[1]="%d / %d    %s %s por %d"%[cursor+1,rows.size(),ad[0],"compra" if ad[2] else "vende",ad[1]]
			if p.has("listing"):lines[2]=("Contraproposta" if p.listing.has("reply") else "Em reserva")+"   %s   •   %d pedras"%[B.ITEMS[int(p.listing.item)],p.listing.price]
			if rows.size()>cursor and rows[cursor].size()>4:lines[2]="Resposta à sua ordem • aceitar encerra ambas"
			buttons(h,x,y+192,[["− 1","cost-1"],["+ 1","cost1"],["+ 10","cost10"],["Consultar","update"]])
			first=[["Cancelar ordem","revoke"]] if p.has("listing") else [["Anunciar venda","post"],["Encomendar","order"]]
			if rows.size():
				second=[["Aceitar","accept"],["Outra","next"]]
				if not p.has("listing"):second.insert(1,["Contrapropor","counter"])
		4:
			title="Leilão aberto"
			lines=["O primeiro lance abre uma rodada de 60 segundos.","Cada lance sobe duas pedras.","Um lance superado é devolvido ao saldo.","O vencedor recebe o lote mesmo desconectado.","Saldo disponível    %d pedras"%p.coin]
			first=[["Oferecer %d pedras"%(o.price+2),"bid"]]
			second=[["Ver histórico","gate18"],["Feira de relíquias","gate19"]]
	h.txt(title,x,y+43,23,h.GOLD)
	for j in lines.size():h.txt(lines[j],x,y+87+j*38,18,h.JADE if j==0 else h.CREAM)
	buttons(h,x,y+269,first)
	buttons(h,x,y+339,second)
