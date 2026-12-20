extends RefCounted
const SHRINE=Vector2(9,1)
const SPRING=Vector2(2,6)
const CENTER=Vector2(5.5,3.5)
const STOPS=["Praça","Floresta","Montanhas","Cidade","Ruínas","Abismo","Planícies","Deserto","Oceano","Pico"]
static func init(p):
	if not p.has("trail"):
		p.trail={"step":0,"hidden":false,"blessing":false,"seals":0,"kills":0,"zone":0,"water":0}
static func destination(c,z):
	if z<0 or z>=10 or c.hero.rest:return false
	c.zone=z
	c.wild=false
	c.fly=false
	c.alt=0.
	c.until=0
	c.x=5.5
	c.y=5.2
	return true
static func hunt(p,z):
	var t=p.trail
	t.kills+=1
	if z==1 and t.step==2:t.step=3
static func act(c,p,op,now):
	var t=p.trail
	if op=="guide":
		t.hidden=not t.hidden
		return ""
	if p.rest:return "Encerre o retiro em Personagem"
	if c.get("health",100)<=0:return "Aguarde a recuperação"
	match op:
		"bless":
			if t.step!=3 or t.blessing:return "Vença a fera da Floresta primeiro"
			t.blessing=true
			t.step=4
			p.qi=maxi(p.qi,mini(p.cap,p.qi+25))
			return "Bênção ativa • +3 de ataque contra feras"
		"spring","shrine":
			if not c.zone:return "Viaje para uma região"
			var loc=SPRING if op=="spring" else SHRINE
			if Vector2(c.x,c.y).distance_to(loc)>1.35:return "Aproxime-se do local"
			if op=="spring":
				if t.water>now:return "Fonte recarregando • %d s"%(t.water-now)
				if c.get("health",100)>=100:return "Vida completa"
				t.water=now+45
				return "Vida restaurada"
			var mask=1<<(c.zone-1)
			if t.seals&mask:return "Santuário já visitado"
			t.seals|=mask
			p.asc.gems[c.zone-1]+=1
			p.ore+=1
			p.life.ore=p.ore
			if t.seals==511:
				p.coin+=90
				p.life.coin=p.coin
				return "Nove santuários • +90 pedras"
			return "Selo encontrado • +1 gema e +1 minério"
	return ""
