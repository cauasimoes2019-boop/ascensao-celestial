extends RefCounted
const ROLES=["Discípulo externo","Discípulo interno","Discípulo central","Discípulo pessoal","Instrutor","Ancião","Grande ancião","Vice-patriarca","Patriarca"]
const BUILDINGS=["Portão","Pavilhão de Qi","Jardim","Forja","Tesouro","Biblioteca","Estábulo","Salão do Dao","Muralha","Torre","Altar","Residência"]
const LANDS=["Vale","Floresta","Montanhas","Planícies","Deserto","Oceano","Ruínas","Abismo"]
var houses={}
var owner={}
var member={}
var zones=[]
func load_from(profiles):
	houses.clear()
	owner.clear()
	member.clear()
	zones=[]
	for i in 8:zones.append({"lord":"","rival":"","start":0,"attack":0,"defend":0})
	for id in profiles.get_sections():
		if not profiles.has_section_key(id,"order"):continue
		var h=profiles.get_value(id,"order").duplicate(true)
		houses[h.tag]=h
		owner[h.tag]=id
		for key in h.roles:member[key]=h.tag
		for k in h.lands:zones[k]=h.lands[k]
func view(id):
	var tag=member.get(id,"")
	var h=houses.get(tag,{})
	return {"tag":tag,"names":houses.keys(),"lands":zones,"rank":h.get("roles",{}).get(id,-1),"size":h.get("roles",{}).size(),"build":h.get("build",[]),"fund":h.get("fund",0),"active":h.get("active",false),"peace":h.get("peace",[])}
func apply(id,p,op,label,i,now):
	var tag=member.get(id,"")
	if op=="found":
		if tag!="" or p.level<18 or p.coin<5000 or p.boss<1:return "Requer Núcleo de Jade, 5.000 pedras e uma vitória contra chefe"
		if label.length()<3 or label.length()>12 or not label.is_valid_ascii_identifier() or "_" in label or houses.has(label):return "Nome indisponível • use de 3 a 12 letras e números"
		if houses.size()>=64:return "Limite de seitas atingido"
		p.coin-=5000
		member[id]=label
		owner[label]=id
		houses[label]={"tag":label,"roles":{id:8},"active":false,"build":[0,0,0,0,0,0,0,0,0,0,0,0],"fund":0,"points":{},"lands":{},"peace":[],"last":{}}
		return ""
	if op=="join":
		if tag!="" or not houses.has(label):return "Confira o nome da seita"
		var target=houses[label]
		if target.roles.size()>=50:return "Seita lotada"
		target.roles[id]=0
		member[id]=label
		if target.roles.size()>=5:target.active=true
		return ""
	if tag=="":return "Entre em uma seita"
	var h=houses[tag]
	var rank=h.roles[id]
	match op:
		"give":
			if p.coin<10:return "Requer 10 pedras"
			p.coin-=10
			h.fund+=10
			h.points[id]=h.points.get(id,0)+10
			if rank<7:h.roles[id]=mini(7,h.points[id]/100)
		"build":
			if not h.active or rank<5 or i>=12:return "Requer seita ativa e cargo de ancião"
			var cost=(h.build[i]+1)*30
			if h.fund<cost or h.build[i]>=10:return "Tesouro insuficiente ou nível máximo"
			h.fund-=cost
			h.build[i]+=1
		"peace":
			if rank<7 or label==tag or not houses.has(label):return "Líderes podem propor aliança a outra seita"
			if label in h.peace:h.peace.erase(label)
			else:h.peace.append(label)
		"claim","fight","resolve":
			if i>=8 or not h.active:return "Requer cinco fundadores"
			var z=zones[i]
			if op=="claim":
				if rank<7 or z.rival!="" or z.lord==tag:return "Território indisponível ou cargo insuficiente"
				if z.lord=="":
					z.lord=tag
					h.lands[i]=z
				else:
					if z.lord in h.peace and tag in houses[z.lord].peace:return "Território aliado"
					z.rival=tag
					z.start=now+86400
			elif op=="fight":
				if tag not in [z.lord,z.rival] or z.rival=="" or now<z.start or now>=z.start+3600:return "Fora do horário da batalha"
				if h.last.get(id,0)+60>now or p.ore<1:return "Requer 1 minério e intervalo de 60 s"
				h.last[id]=now
				p.ore-=1
				if tag==z.lord:z.defend+=1+p.level/9+h.build[8]
				else:z.attack+=1+p.level/9+h.build[9]
			else:
				if z.rival=="" or now<z.start+3600:return "A guerra ainda não terminou"
				if z.attack>z.defend:
					houses[z.lord].lands.erase(i)
					z.lord=z.rival
					houses[z.lord].lands[i]=z
				z.rival=""
				z.start=0
				z.attack=0
				z.defend=0
		_:return "Ação inválida"
	return ""
func write(profiles):
	for tag in houses:profiles.set_value(owner[tag],"order",houses[tag].duplicate(true))
func hunt(id,z,now):
	if not member.has(id) or z<0 or z>=8:return false
	var tag=member[id]
	var land=zones[z]
	if land.rival=="" or tag not in [land.rival,land.lord] or now<land.start or now>=land.start+3600:return false
	if land.lord==tag:land.defend+=3+houses[tag].build[0]
	else:land.attack+=3+houses[tag].build[9]
	return true
