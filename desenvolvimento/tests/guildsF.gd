extends SceneTree
const G=preload("res://guilds.gd")
const X=preload("res://expedition.gd")
const M=preload("res://martial.gd")
func hero():
	var p={"level":30,"coin":300,"ore":40,"qi":40,"cap":80,"weapon":1,"life":{"jade":{"pet":2,"pets":{2:[1,0,false]},"rare":0,"jade":0,"doses":[0,0,0]},"herb":30,"pills":0,"soul":{"fruit":0}},"living":{"rep":10},"spirit":{"essence":1}}
	G.init(p)
	M.init(p)
	G.Asc.init(p)
	return p
func _initialize():
	var c={"zone":0,"x":5.5,"y":5.2,"site":-1}
	for i in 8:
		var p=hero()
		var s=p.guild
		var z=G.ZONES[i]
		assert(X.kind(z,G.hall(i))=="Seita")
		c.zone=z
		assert(G.school(c,p,"trial",i,10)=="")
		G.victory(p,0,-1)
		assert(s.proof==0)
		if i in [4,6,7]:
			G.victory(p,z,-1)
			assert(s.proof==0)
		for n in G.threshold(i):G.victory(p,z,9 if i in [4,6,7] else -1)
		assert(G.school(c,p,"enter",i,10)!="")
		c.site=G.hall(i)
		assert(G.school(c,p,"enter",i,10)=="")
		assert(G.school(c,p,"rise",i,10)!="")
		for j in 80:G.victory(p,z,-1)
		for j in 8:assert(G.school(c,p,"rise",i,10)=="")
		assert(s.rank==8 and G.school(c,p,"learn",i,10)=="")
		assert(G.school(c,p,"learn",i,10)!="")
		p.level=0
		assert(M.equip(p,"bind",G.ART[i],1))
		assert(not M.equip(p,"bind",G.ART[i]+1,1))
		assert(G.school(c,p,"betray" if i%2 else "leave",i,10)=="")
		assert(s.school==-1 and s.ban>10 and p.living.rep==(2 if i%2 else 10))
		assert(G.school(c,p,"trial",i,11)!="")
		c.site=-1
	c.zone=0
	var p=hero()
	var s=p.guild
	for i in 9:
		assert(G.act(c,p,"work",i,310,1)=="",str(i))
		assert(G.act(c,p,"work",i,310,1)!="")
	assert(p.asc.bag.size()==1 and p.asc.bag[0].grade in range(5))
	assert(G.act(c,p,"seal",2,321,1)=="" and G.act(c,p,"charm",3,321,1)=="")
	assert(G.act(c,p,"charm",3,322,1)!="")
	assert(G.act(c,p,"receive",7,380,1)!="")
	c.zone=s.cargo[0]
	assert(G.act(c,p,"receive",7,314,1)!="")
	assert(G.act(c,p,"receive",7,380,1)=="")
	assert(G.act(c,p,"receive",7,380,1)!="")
	assert(G.act(c,p,"collect",8,380,1)!="")
	G.victory(p,s.hunt,-1)
	assert(G.act(c,p,"collect",8,380,1)=="")
	assert(G.act(c,p,"collect",8,380,1)!="")
	assert(s.xp==[1,1,1,1,1,1,1,1,1])
	assert(G.act(c,p,"buy",0,380,0)!="")
	for z in 10:
		c.zone=z
		for i in 9:
			var buyer=hero()
			var n=G.B.amount(buyer,i)
			assert(G.act(c,buyer,"buy",i,380,1)=="")
			assert(G.B.amount(buyer,i)==n+1)
			assert(G.act(c,buyer,"sell",i,380,1)=="")
			assert(G.B.amount(buyer,i)==n and buyer.coin<300)
	c.x=32.
	assert(G.act(c,p,"sell",0,381,1)!="")
	s.income=90
	assert(not G.income(p,1))
	G.refresh(s,86400)
	assert(s.income==0 and s.work==0 and G.income(p,1))
	var supplier=hero()
	var customer=hero()
	supplier.sales=[]
	customer.sales=[]
	assert(G.B.post(customer,0,4,true))
	assert(G.B.counter(supplier,customer.listing,6))
	assert(G.B.exchange(supplier,customer,supplier.listing.token))
	assert(supplier.life.herb==29 and customer.life.herb==31 and supplier.coin==305 and customer.coin==294)
	assert(G.B.post(customer,0,5,true))
	assert(G.B.counter(supplier,customer.listing,7))
	assert(G.B.cancel(customer))
	assert(not G.B.exchange(supplier,customer,supplier.listing.token))
	assert(G.B.cancel(supplier) and supplier.life.herb==29 and customer.coin==294)
	print("8 HALLS, 64 PROMOTIONS, 8 ARTS, LEAVE, BETRAYAL, 9 JOBS, 90 QUOTES, CAPS PASS")
	quit()
