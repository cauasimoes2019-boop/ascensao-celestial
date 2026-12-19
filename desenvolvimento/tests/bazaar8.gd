extends SceneTree
const B=preload("res://bazaar.gd")
func _initialize():
	for i in 9:
		for request in [true,false]:
			var a={"coin":100,"ore":2,"sales":[],"life":{"herb":2,"pills":2,"soul":{"fruit":2},"jade":{"rare":2,"jade":2,"doses":[2,2,2]}}}
			var b=a.duplicate(true)
			assert(B.post(a,i,21,request))
			assert(not B.post(a,i,21,request))
			assert(B.cancel(a) and a.coin==100 and B.amount(a,i)==2)
			assert(B.post(a,i,21,request))
			var token=a.listing.token
			assert(not B.exchange(a,b,"bad"))
			assert(B.exchange(a,b,token))
			assert(not B.exchange(a,b,token))
			assert(a.coin+b.coin==198 and B.amount(a,i)+B.amount(b,i)==4)
			assert(B.amount(a,i)==(3 if request else 1))
	print("BAZAAR PASS")
	quit()
