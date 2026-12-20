extends RefCounted
const PATHS=["Espada","Corpo","Espírito"]
const TRIAL=["Orvalho","Rajada","Brasas","Rocha","Bosque","Metal","Gelo","Raio","Vazio","Eterno","Tempo","Firmamento"]
const GRADES=["Comum","Raro","Épico","Lendário","Divino"]
const STONES=["Pérola","Âmbar","Basalto","Quartzo","Rubi","Coral","Ônix","Opala","Jade"]
const EVENTS=["Calmaria","Chuva de pedras","Veio aberto","Lua de sangue"]
const MOBS=["Lobo","Serpente","Golem","Tigre","Escorpião","Leviatã","Espectro","Quimera","Dragão"]
static func init(p):
	if not p.has("asc"):
		p.asc={"path":-1,"arts":[0,0,0],"bag":[],"worn":"","gems":[0,0,0,0,0,0,0,0,0],"depth":[0,0,0],"skill":0,"clears":0}
static func item(p,id):
	for it in p.asc.bag:
		if it.id==id:return it
	return {}
static func stats(p):
	if not p.has("asc"):return [0,0,0]
	var a=p.asc
	var it=item(p,a.worn)
	var out=preload("res://spirit.gd").bonuses(p)
	if not it.is_empty():
		out[0]=it.atk
		out[1]=it.hp
		out[it.rune]+=it.plus*(3 if it.rune==1 else 1)
	if a.path>=0:out[a.path]+=a.arts[a.path]*[2,8,5][a.path]
	if a.path>=0 and a.path in p.elements:out[a.path]+=[1,4,3][a.path]
	if a.skill==1:out[0]+=4
	if a.skill==2:out[1]+=20
	return out
static func title(it):
	if it.is_empty():return "Sem relíquia"
	return "%s • %s +%d • %d ATQ %d PV"%[GRADES[int(it.grade)],["Sol","Lua","Qi"][int(it.rune)],it.plus,it.atk,it.hp]
static func craft(p,z):
	var a=p.asc
	if a.bag.size()+int(a.has("sale"))>=20 or p.ore<3:return "Requer 3 minérios e espaço na bolsa"
	var bonus=int(a.gems[z]>0)
	a.gems[z]-=bonus
	p.ore-=3
	var roll=randi_range(1,100)
	var grade=bonus+(3 if roll<=4 else 2 if roll<=18 else 1 if roll<=50 else 0)
	var it={"id":Crypto.new().generate_random_bytes(12).hex_encode(),"grade":grade,"atk":randi_range(1,3)+grade*2,"hp":randi_range(3,9)+grade*5,"rune":z%3,"plus":0}
	a.bag.append(it)
	return title(it)
static func change(p,op,i,id,price,to,house):
	var a=p.asc
	var it=item(p,id)
	if p.rest:return "Encerre o retiro"
	match op:
		"learn":
			if i>=3 or a.arts[i]>=5:return "Especialização no limite"
			var cost=5*(1+a.arts[i])
			if p.coin<cost:return "Requer %d pedras"%cost
			p.coin-=cost
			a.arts[i]+=1
			a.path=i
		"switch":
			if i>=3 or not a.arts[i]:return "Treine primeiro"
			a.path=i
		"skill":
			if i>=2 or not house.get("active",false) or house.build[5+i*5]<1:return "Requer seita ativa e Biblioteca ou Altar"
			a.skill=i+1
		"craft":
			if i>=9:return "Região inválida"
			return craft(p,i)
		"cancel":
			if not a.has("sale"):return "Sem anúncio"
			a.bag.append(a.sale.it)
			a.erase("sale")
		"wear","rune","sell":
			if it.is_empty():return "Selecione uma relíquia"
			if op=="wear":a.worn="" if id==a.worn else id
			elif op=="rune":
				if i>=3 or p.coin<10 or p.ore<1 or it.plus>=5:return "10 pedras e 1 minério • máximo +5"
				it.rune=i
				it.plus+=1
				p.coin-=10
				p.ore-=1
			else:
				if a.has("sale") or a.worn==id or price<1 or price>10000:return "Desequipe e cancele anúncios anteriores"
				a.bag.erase(it)
				a.sale={"it":it,"to":to,"price":price,"token":Crypto.new().generate_random_bytes(16).hex_encode()}
		_:return "Opção inválida"
	return "Caminho atualizado"
static func exchange(s,b,token,key):
	var ad=s.asc.get("sale",{})
	if ad.is_empty() or ad.token!=token or (ad.to!="" and ad.to!=key) or b.coin<ad.price or b.asc.bag.size()+int(b.asc.has("sale"))>=20:return false
	b.coin-=ad.price
	s.coin+=ad.price
	b.asc.bag.append(ad.it)
	s.asc.erase("sale")
	for p in [s,b]:
		p.life.coin=p.coin
		p.sales.push_front(("Venda" if p==s else "Compra")+" • "+GRADES[ad.it.grade]+" • %d pedras"%ad.price)
		p.sales.resize(mini(12,p.sales.size()))
	return true
