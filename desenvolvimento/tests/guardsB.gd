extends SceneTree
const X=preload("res://expedition.gd")
func _initialize():
	var count=0
	for z in 10:
		for i in 10:
			if not X.battle(z,i):continue
			var arena=preload("res://frontier.gd").new()
			var clients={}
			for n in 3:
				clients[n]={"id":n,"key":str(n),"inside":true,"play":false,"x":5.5,"y":3.5,"zone":z,"site":i if n<2 else -1,"hero":{"weapon":0,"level":90,"rest":0,"forge":10},"team":1,"fluid":true,"continent":true}
			var a=arena.area(arena.sector(clients[0]))
			assert(a.elite==(X.kind(z,i)=="Chefe"))
			var awards=[]
			for j in 30:
				awards.append_array(arena.act(clients[j%2],"strike",clients,1.+j*.55))
				if not awards.is_empty():break
			assert(a.hp==0 and awards.size()==2 and clients[2] not in awards)
			arena.tick(clients,100.)
			assert(a.hp==a.max and a.hp>0)
			count+=1
	assert(count==25)
	print("25 SHARED GUARDIANS, REWARDS, ISOLATION AND RESPAWN PASS")
	quit()
