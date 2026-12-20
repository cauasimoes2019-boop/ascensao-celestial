extends RefCounted
const C=Vector2(5.5,3.5)
const HALF=Vector2(42,32)
const GRID=[Vector2i(1,2),Vector2i(1,1),Vector2i(1,0),Vector2i(0,2),Vector2i(0,1),Vector2i(0,0),Vector2i(2,1),Vector2i(2,0),Vector2i(2,2),Vector2i(1,-1)]
const DIR=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]
const SITES=[Vector2(-23,-16),Vector2(23,-16),Vector2(-23,16),Vector2(23,16)]
const TITLES=["Vila","Mosteiro","Ruínas","Gruta"]
const NAMES=["das Lanternas","do Bambu","das Nuvens","de Cinábrio","dos Ecos","das Sombras","do Sol Rubro","das Dunas","das Marés","da Neve"]
const CYCLE=180
static func neighbor(z,i):
	return GRID.find(GRID[z]+Vector2i(DIR[i]))
static func gate(z,p):
	for i in 4:
		var v=p-C
		if v.dot(DIR[i])>=HALF.dot(DIR[i].abs()) and absf(v.dot(DIR[i].orthogonal()))<=3.5 and neighbor(z,i)>=0:return i
	return -1
static func bounds(v):
	return v.clamp(C-HALF,C+HALF)
static func camp(i):
	return C if i==0 else C+SITES[i-1]*.57
static func event(z,epoch):
	return (z+epoch)%4
static func visit(c,p,now):
	if c.hero.rest or c.get("health",100)<=0 or c.get("fly",false):return ""
	var epoch=int(now/CYCLE)
	for i in 4:
		if Vector2(c.x,c.y).distance_to(C+SITES[i])>2.:continue
		var bit=1<<(4*c.zone+i)
		var fresh=not (p.atlas.flags&bit)
		var active=event(c.zone,epoch)==i and p.atlas.epoch<epoch
		if not (fresh or active):return "Este local já está no seu diário"
		if active:p.atlas.epoch=epoch
		p.atlas.flags|=bit
		var gain=(12 if fresh else 0)+(18 if active else 0)
		p.coin+=gain
		p.life.coin=p.coin
		return ("Caravana • " if active else "")+TITLES[i]+" "+NAMES[c.zone]+"  +%d pedras"%gain
	return ""
