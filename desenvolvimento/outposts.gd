extends RefCounted
const X=preload("res://expedition.gd")
const R=preload("res://rhythm.gd")
const Geo=preload("res://shapes.gd")
var hidden=[]
var glyph
func build(p):
	var geo=p.geo
	var z=p.z
	var stone=p.STONE[z]
	if z in [2,5,7,9]:
		for r in X.rifts():
			var width=r.size.x*.78
			for j in 36:
				var a=r.position.x+(j+.5)*r.size.x/36.
				for side in [-1,1]:
					var edge=R.world(X.C+Vector2(a,r.get_center().y+side*1.5))
					edge.y=p.height_at(edge)
					geo.rock(edge,Vector3(width/36.,.41+.17*sin(j),.37),stone)
				var mid=R.world(X.C+Vector2(a,r.get_center().y))
				mid.y=p.height_at(mid)+.15
				geo.tile(mid,width/35.,.09,2.5,"151021")
		for j in 14:
			var b=R.world(X.C+Vector2(-35.5,-29.4+j*.29))
			b.y=p.height_at(b)+.13
			geo.tile(b,2.32,.11,.21,"995334")
			for d in [-1,1]:
				if j%3==0:geo.post(b+Vector3.RIGHT*1.08*d,.67,.084,.078,"d98f50",6)
	for v in X.trees(z):
		var b=R.world(v+X.C)
		b.y=p.height_at(b)
		var tree=Geo.new()
		tree.post(Vector3.ZERO,2.6,.248,.11,"623c31",7)
		for j in 4:
			var v2=Vector3.RIGHT.rotated(Vector3.UP,j*2.4)
			var crown=v2*.68+Vector3.UP*(2.05+.42*j)
			tree.beam(Vector3.UP*1.47,crown,.12,.067,"623c31",6)
			tree.rock(crown,Vector3(.97,.76,.88),p.LEAVES[z])
		var model=tree.build(p)
		model.position=b
		model.material_override=p.sc.rocks
		model.set_meta("obstacle","Tree")
	for i in range(4,17):
		var spot=X.point(z,i)
		var pos=R.world(spot)
		pos.y=p.height_at(pos)
		var kind=X.kind(z,i)
		if kind=="Segredo":
			var secret=Geo.new()
			for j in 4:
				var u=Vector3.RIGHT.rotated(Vector3.UP,j*1.6)
				secret.rock(u*.42,Vector3(.28,.39,.26),stone)
			secret.rock(Vector3.UP*.63,Vector3(.17,.35,.17),"88ffe5")
			var ob=secret.build(p)
			ob.position=pos
			ob.visible=false
			hidden.append(ob)
			continue
		if not kind in ["Formação","Cume"]:
			var corner=Vector2(spot.x,X.C.y)
			if i%2==0:corner=Vector2(X.C.x,spot.y)
			var last=R.world(corner)
			for j in 60:
				var v=corner.lerp(spot,(j+1)/60.)
				var b=R.world(v)
				b.y=p.height_at(b)
				if not X.water(z,v) and not X.blocked(z,-1,v):
					var axis=(b-last).normalized()
					var side=axis.cross(Vector3.UP)*.46
					var top=Vector3.UP*.055
					geo.quad(last-side+top,last+side+top,b+side+top,b-side+top,"c5ac83" if j%4 else "ba9d7c")
					if j%13==7:p.lamp(b+side*1.9)
				last=b
		geo.ring(pos+Vector3.UP*.055,1.26,.055,"fcd27b",42)
		if kind in ["Caverna","Chefe","Masmorra"]:
			for d in [-1,1]:
				var b=pos+Vector3(1.32*d,0,-2.46)
				geo.rock(b,Vector3(.95,2.78,1.36),stone)
				geo.rock(b+Vector3(0,1.,1.27),Vector3(.23,.85,.3),"ff7044" if kind=="Chefe" else "58e6e5")
			geo.rock(pos+Vector3(0,2.67,-2.46),Vector3(2.11,.91,1.04),stone)
			geo.tile(pos+Vector3(0,0,-2.41),2.4,2.6,.41,"0e2028")
			geo.rock(pos+Vector3(0,2.38,-1.5),Vector3(.32,.44,.17),"ff8470" if kind=="Chefe" else "ffcd73")
		elif kind in ["Cidade","Vila","Seita"]:
			p.sc.part(p,"Pagoda" if kind!="Vila" else "Pavilion",pos+Vector3(0,0,-2.69),1.05)
			for d in [-1,1]:p.lamp(pos+Vector3(d*1.61,0,-.44))
		elif kind=="Cume":
			var foot=Vector3(pos.x,0,pos.z)
			geo.post(foot,4.25,4.78,.91,stone,16)
			for j in 18:
				var r=1.-j/18.
				geo.tile(foot+Vector3(0,4.25*(1.-r),.93+3.9*r),1.12,.12,.29,"aa7945")
			geo.post(foot+Vector3.UP*4.25,.07,.99,.99,"d9ceac",16)
			geo.post(foot+Vector3.UP*4.32,2.45,.066,.066,"9d6b40",6)
			geo.tile(foot+Vector3(.54,6.,0),1.08,.7,.054,"c63a33")
		elif kind=="Formação":
			var ring=Geo.new()
			for j in 8:
				var v=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/8.)
				ring.rock(v*1.08+Vector3.UP*.46,Vector3(.098,.24,.099),"a5ffde")
			ring.ring(Vector3.UP*.075,.84,.043,"7bfbf5",40)
			glyph=ring.build(p)
			glyph.position=pos
		else:
			for j in 5:
				var v=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/5.)
				geo.rock(pos+.57*v,Vector3(.22,.61,.24),"68dad3")
func tick(o,a):
	glyph.rotation.y=o.g.time*.53
	for k in hidden.size():
		var ob=hidden[k]
		ob.visible=ob.position.distance_to(a.position)<4.6 or X.known(o.hero,o.zone,11+k)
		if ob.visible:ob.rotation.y=o.g.time
