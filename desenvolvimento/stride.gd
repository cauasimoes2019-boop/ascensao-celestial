extends RefCounted
const Atlas=preload("res://continent.gd")
const R=preload("res://rhythm.gd")
const X=preload("res://expedition.gd")
var zone=-1
var site=-1
var fly=false
func project(v):
	return X.slide(zone,site,point,v,fly) if zone>=0 else Atlas.bounds(v)
var point=Vector2.ZERO
var target=Vector2.ZERO
var velocity=Vector2.ZERO
var dodge=Vector2.DOWN
var dash=0.
var cooldown=0.
var elapsed=0.
var sequence=0
var pending={}
var ready=false
var recent=0.
var history=[]
var aim=R.CENTER
var serial=0
var combo=0
var kind=""
var effect=0.
var hurt=0.
var freeze=0.
var hp=100
var guard=0.
var riposte=0.
var charging=-1
var buildup=0.
var camera_anchor=Vector3.ZERO
var orbit=0.
var pitch=0.
var framed=false
var fall=0.
var jump=0.
var vertical=0.
var was_air=false
var landing=0.
var enemy_strike=0.
var counter=0.
var attack_id=0
var trace=0.
var last_guard=0.
func reset():
	ready=false
	framed=false
	velocity=Vector2.ZERO
	pending.clear()
	history.clear()
	aim=R.CENTER
	charging=-1
	for k in ["dash","cooldown","freeze","hurt","guard","effect","riposte","buildup","fall","jump","vertical","landing","enemy_strike","counter","trace","last_guard"]:set(k,0.)
	was_air=false
	hp=100
	combo=0
	kind=""
func stamp():
	sequence+=1
	pending[sequence]=Time.get_ticks_msec()
	if pending.size()>32:pending.erase(pending.keys()[0])
	return sequence
func receive(o,row,e):
	var server=Vector2(row[2],row[3])
	var seq=int(row[22]) if row.size()>22 else -1
	if pending.has(seq):
		var lag=clampf((Time.get_ticks_msec()-pending[seq])*.001-.03,0.,.22)
		recent=lerpf(recent,lag,.18)
		pending.erase(seq)
	target=server
	elapsed=0.
	if not ready or point.distance_to(server)>3.6:
		point=server
		ready=true
		framed=false
	if e.size()<20:return
	aim=Vector2(e[9],e[10])
	if e[2]<hp:
		hurt=.36
		o.g.audio.play("impact")
		o.g.audio.danger=5.
	hp=int(e[2])
	if counter>0 and counter<.35 and (e[3]>1 or e[3]==0) and e[0]>0:enemy_strike=.32
	counter=e[3]
	attack_id=int(e[11])
	guard=e[13]
	last_guard=e[16]
	if e[14]>riposte+.4:o.g.audio.play("ring")
	riposte=e[14]
	var event=e[15]
	if event.size()==4 and serial!=int(event[0]):
		serial=int(event[0])
		o.compass.damage=int(event[1])
		o.compass.flash=.55
		combo=int(event[2])
		kind=event[3]
		o.g.audio.danger=5.
		if kind=="art":o.g.audio.play("zither",1.6,-4.)
		else:o.g.audio.play("steel",.72+.06*preload("res://martial.gd").weapon(o.hero),-9.)
		effect=.23
		freeze=.092 if kind in ["shatter","clash","execute"] else .065 if kind in ["finish","counter","break"] else .032
		if kind in ["shatter","execute","break","clash"]:o.g.audio.play("crack")
		elif kind in ["sweep","rise","aerial","art","finish"]:o.g.audio.play("steel")
		o.g.audio.play("ring" if kind in ["block","counter"] else "impact")
		if kind in ["finish","break"]:o.g.audio.play("dash")
func evade(v):
	if cooldown>0 or hp<=0:return
	dodge=v.normalized() if v.length()>.1 else Vector2.DOWN
	dash=R.DASH
	cooldown=R.DASH_CD
func step(dt,v,speed,air):
	dt=minf(dt,.08)
	for k in ["cooldown","guard","riposte","hurt","effect","freeze","landing","enemy_strike","trace","last_guard"]:set(k,maxf(0.,get(k)-dt))
	if charging>=0:buildup+=dt
	elapsed+=dt
	if not ready:return
	if jump>0 or vertical>0:
		vertical-=12.*dt
		jump=maxf(0,jump+vertical*dt)
	var airborne=maxf(jump,air)>.06
	if was_air and not airborne:landing=.24
	was_air=airborne
	if hp<=0 or elapsed>.38:
		velocity=Vector2.ZERO
		dash=0.
		point=point.lerp(target,1.-exp(-12.*dt))
		return
	var run=v*speed
	if v.length()<.07:run=Vector2.ZERO
	velocity=Vector2.ZERO if run==Vector2.ZERO else velocity.move_toward(run,dt*38.)
	var slice=minf(dt,dash)
	point=project(point+dodge*9.*slice+velocity*(dt-slice))
	dash-=slice
	if slice>0:
		history.push_front([slice,dodge*9.])
		if history.size()>48:history.pop_back()
	if slice==0:
		var estimate=target
		var remaining=recent+minf(.12,elapsed)
		history.push_front([dt,run])
		if history.size()>48:history.pop_back()
		for entry in history:
			estimate+=entry[1]*minf(entry[0],remaining)
			remaining-=entry[0]
			if remaining<=0:break
		estimate=project(estimate)
		var error=estimate-point
		if error.length()>.035 or run==Vector2.ZERO:
			point=project(point+(error*(1.-exp(-dt*(12. if error.length()>.65 else 5.)))).limit_length(dt*2.2))
func camera(o,a,dt):
	var g=o.g
	if not framed:
		camera_anchor=a.position
		orbit=o.turn
		framed=true
	var pivot=a.position
	pivot.y=lerpf(o.terrain(a.position),pivot.y,.94 if fly else .42)
	camera_anchor=camera_anchor.lerp(pivot,1.-exp(-dt*17.))
	orbit=lerp_angle(orbit,o.turn,1.-exp(-dt*21.))
	var boom=Vector3(0,3.45,4.45) if g.path.data.close else Vector3(0,4.65,6.65)
	boom=boom.rotated(Vector3.RIGHT,-pitch).rotated(Vector3.UP,orbit)
	var focus=camera_anchor
	if o.encounter.size()>20 and o.encounter[20][9]:
		var toward=R.world(aim)-camera_anchor
		toward.y=0.
		focus+=toward.limit_length(4.)*.36
		if toward.length()>.1:
			boom+=toward.normalized().cross(Vector3.UP)*1.52
	var shake=0. if g.path.data.low else (.13*hurt+(.36 if kind in ["shatter","execute","break","clash"] else .15)*effect)*sin(g.time*103.)
	g.camera.position=camera_anchor+boom+Vector3(shake,absf(shake)*.45,0)
	g.camera.look_at(focus+Vector3.UP*.64)
	g.camera.fov=56+dash*19.
