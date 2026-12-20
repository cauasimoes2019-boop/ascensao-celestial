extends SceneTree
const X=preload("res://expedition.gd")
func trace_path(map,z,room,a,b):
	var route=X.path(map,a,b)
	assert(not route.is_empty())
	var p=a
	for v in route:
		var q=X.C+v
		p=X.slide(z,room,p,q)
		if p.distance_to(q)>.1:
			print("BLOCKED STEP ",z," ",room," ",p," ",q)
			return false
	return p.distance_to(b)<.8
func _initialize():
	var novice={"level":0}
	var river=X.C+Vector2(9.+1.32*sin(.24*5.),5.)/X.SCALE
	assert(X.rate(1,-1,river,novice,false,true)==2.45)
	assert(X.rate(1,-1,river,{"level":27},false,true)==5.65)
	assert(X.rate(1,-1,X.point(1,16),novice,false,true)==2.7)
	assert(X.rate(1,-1,X.C,{"level":27,"mount":true},true,false)==8.6)
	for zone in [2,5,7,9]:
		var from=X.C+Vector2(-38,-31)
		var to=from+Vector2(0,8)
		assert(X.slide(zone,-1,from,to)!=to and X.slide(zone,-1,from,to,true).is_equal_approx(to))
		var bridge=X.C+Vector2(-35.5,-31)
		assert(X.slide(zone,-1,bridge,bridge+Vector2(0,8)).is_equal_approx(bridge+Vector2(0,8)))
	var counts={}
	var rooms=0
	var errors=[]
	for z in 10:
		var map=X.grid(z,-1)
		for spawn in [X.C,Vector2(5.5,5.2),Vector2(1,1),Vector2(9,1),Vector2(2,6)]:
			if X.blocked(z,-1,spawn):errors.append(["spawn",z,spawn,X.obstacles(z,-1).filter(func(r):return r.grow(.24).has_point(spawn-X.C))])
		for j in 4:
			var gate=X.C+X.HALF*X.A.DIR[j]
			assert(X.step_gate(z,gate)==(j if X.A.neighbor(z,j)>=0 else -1))
			assert(not X.path(map,X.C,gate).is_empty())
		for i in 17:
			var kind=X.kind(z,i)
			counts[kind]=counts.get(kind,0)+1
			var q=X.point(z,i)
			if X.near(z,q)!=i or X.blocked(z,-1,q) or not trace_path(map,z,-1,X.C,q):errors.append([z,i,q])
			if kind in ["Cume","Veio de Qi","Segredo","Formação"]:continue
			rooms+=1
			var inside=X.grid(z,i)
			if X.battle(z,i):assert(not X.blocked(z,i,X.C))
			var at=X.gate_pos(z,i)
			for k in 3:
				var goal=X.goal(z,i,k)
				assert(not X.blocked(z,i,goal) and trace_path(inside,z,i,at,goal))
				at=goal
			assert(not X.path(inside,at,X.gate_pos(z,i)).is_empty())
			for b in X.obstacles(z,i):
				var v=b.get_center()+X.C
				assert(X.blocked(z,i,v))
				var from=Vector2(v.x,X.C.y+b.position.y-1.)
				assert(X.slide(z,i,from,v).distance_to(v)>.45)
	print(counts," ROOMS ",rooms," UNREACHABLE ",errors)
	assert(errors.is_empty() and rooms==88)
	assert(counts["Chefe"]==10 and counts["Vila"]==12 and counts["Cidade"]==3 and counts["Seita"]==8)
	assert(counts["Segredo"]==50 and counts["Masmorra"]==15 and counts["Caverna"]==20)
	print("ROUTES PASS")
	quit()
