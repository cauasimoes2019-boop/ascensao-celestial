extends SceneTree
const N=preload("res://fellowship.gd")
func peer(id):
	var p={"level":9,"karma":0,"life":{"coin":10},"wins":0,"coin":10,"spirit":{"wisdom":0,"essence":0}}
	N.init(p)
	return {"id":id,"network":true,"hero":p,"team":0,"wild":true,"zone":5,"site":-1,"x":14.,"y":3.5,"key":str(id),"inside":true,"play":false}
func _initialize():
	var wars=[]
	for i in 8:wars.append({"rival":"","start":0})
	var a=peer(1)
	var b=peer(2)
	a.hero.rest=0
	b.hero.rest=0
	assert(N.lawful(a,b,wars,1000))
	a.hero.level=8
	assert(not N.lawful(a,b,wars,1000))
	a.hero.level=18
	a.site=5
	assert(not N.eligible(a,wars,1000))
	a.site=-1
	a.zone=1
	assert(not N.eligible(a,wars,1000))
	wars[0]={"rival":"Jade","start":900}
	assert(N.territory(a,wars,1000)==1 and N.territory(a,wars,4500)==0)
	a.x=5.5
	assert(N.territory(a,wars,1000)==0)
	a.x=14.
	a.zone=5
	a.wild=false
	assert(not N.lawful(a,b,wars,1000))
	a.wild=true
	b.x=19.
	assert(not N.lawful(a,b,wars,1000))
	b.x=14.
	N.verdict(a.hero,b.hero,0,1000)
	assert(a.hero.karma==-1 and a.hero.coin==10 and a.hero.wins==1)
	N.verdict(b.hero,a.hero,0,1001)
	assert(a.hero.karma==0 and a.hero.circle.jail==1301)
	assert(b.hero.circle.rescues==1 and b.hero.coin==13)
	assert(not N.eligible(a,wars,1300) and N.eligible(a,wars,1301))
	N.verdict(a.hero,b.hero,1,1302)
	assert(b.hero.coin==13 and a.hero.karma==-1)
	assert(N.connect_pair(a.hero,b.hero,"mentor","A","B",1000))
	assert(not N.connect_pair(a.hero,b.hero,"mentor","A","B",1000))
	assert(N.connect_pair(a.hero,b.hero,"teach","A","B",1000))
	assert(not N.connect_pair(a.hero,b.hero,"teach","A","B",1899))
	assert(N.connect_pair(a.hero,b.hero,"teach","A","B",1900))
	assert(b.hero.spirit.essence==4 and a.hero.spirit.wisdom==2)
	assert(N.unlink(a.hero,b.hero) and b.hero.circle.master=="")
	var f=N.new()
	var peers={1:a,2:b}
	assert(f.join(a,b,peers))
	for j in [3,4,5]:
		peers[j]=peer(j)
		assert(f.join(a,peers[j],peers)==(j<5))
	assert(not N.lawful(a,b,wars,2000))
	var sentinel=peers[3]
	sentinel.hero.rest=0
	sentinel.protect=2030
	peers[5].hero.rest=0
	assert(N.guardian(peers[5],b,peers,wars,2000).id==sentinel.id)
	assert(N.guardian(peers[5],b,peers,wars,2030).id==b.id)
	sentinel.wild=false
	assert(N.guardian(peers[5],b,peers,wars,2000).id==b.id)
	f.pause(b,2000)
	var fresh=peer(2)
	fresh.hero.rest=0
	f.resume(fresh,peers,2051)
	assert(fresh.team==0)
	for i in 30:N.record(a.hero,str(i))
	assert(a.hero.circle.log.size()==16)
	print("SAFE ZONES, WAR WINDOW, BOUNTY, CUSTODY, MENTORSHIP, PARTY LIMIT, GRACE AND LOG PASS")
	quit()
