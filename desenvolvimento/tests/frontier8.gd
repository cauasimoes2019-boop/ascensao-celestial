extends SceneTree
func _initialize():
	var arena=preload("res://frontier.gd").new()
	var players={}
	for i in 3:players[i]={"id":i,"team":1,"hero":{"level":0,"forge":0,"rest":0},"key":str(i),"zone":1,"x":5,"y":4,"inside":true,"play":false}
	arena.act(players[0],"strike",players,1.)
	arena.act(players[1],"strike",players,1.)
	players[1].dash=.1
	arena.tick(players,4.)
	assert(players[0].health==80 and players[1].get("health",100)==100)
	arena.act(players[1],"heal",players,4.)
	assert(players[0].health==100)
	var wins=[]
	for i in 8:
		for n in 2:wins.append_array(arena.act(players[n],"strike",players,5.+i))
	assert(wins.size()==2 and not players[2] in wins)
	assert(arena.area(1).hp==0)
	arena.tick(players,70.)
	assert(arena.area(1).hp==145)
	print("SHARED BOSS PASS")
	quit()
