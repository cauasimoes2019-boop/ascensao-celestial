extends Node3D
const Geo=preload("res://shapes.gd")
const M=preload("res://martial.gd")
var streak
var dust
var flash=OmniLight3D.new()
var serial=-1
var duration=.3
var timer=0.
var axis=Vector3.ZERO
var origin=Vector3.ZERO
var target=Vector3.ZERO
var heavy=false
var projectile=false
var tint=Color.WHITE
var age=0.
var last=-1.
func setup(host):
	host.add_child(self)
	var arc=Geo.new()
	var shards=Geo.new()
	for j in 26:
		var t=j/26.
		var a=Vector3.FORWARD.rotated(Vector3.UP,(t-.5)*2.5)
		var b=a.rotated(Vector3.UP,2.5/26.)
		var w=.23*sin(t*PI)
		arc.quad(a,a*(1.-w),b*(1.-w),b,"f5fff9",false)
		arc.quad(a,a*1.035,b*1.035,b,"ffffff",false)
	for j in 19:
		var a=Vector3.RIGHT.rotated(Vector3.FORWARD,j*2.4)
		a.z=.39*sin(j*1.2)
		var b=a.cross(Vector3.BACK)*.035
		var r=.46+.2*(j%4)
		shards.tri(a*r-b,a*r+b,a*(r+.41),"ffffff",false)
	streak=arc.build(self)
	dust=shards.build(self)
	for m in [streak,dust]:
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
		m.material_override=mat
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(flash)
	flash.omni_range=3.
	hide()
func tick(o,dt):
	var d=o.drive
	var e=o.encounter
	if e.size()<21 or not is_instance_valid(o.enemy) or not o.avatars.has(o.local_id):
		hide()
		return
	if serial!=d.serial and d.effect>0:
		serial=d.serial
		origin=o.avatars[o.local_id].position+Vector3.UP*.79
		target=o.enemy.position+Vector3.UP*.72
		axis=origin.direction_to(target)
		heavy=d.kind in ["clash","execute","break","finish","shatter","counter"]
		projectile=d.kind in ["bolt","art","clash"] or M.weapon(o.hero) in [6,10,11]
		duration=.39 if heavy else .25
		timer=duration
		tint=Color("ffb444") if heavy else Color("76edff")
		if d.kind in ["clash","art"] and e[20][8]>=0:tint=Color(M.TINT[int(e[20][8])/10])
		flash.light_color=tint
		flash.visible=not o.g.path.data.low
		flash.position=target+Vector3.UP*.41
		show()
	timer=maxf(0.,timer-dt)
	if timer<=0:
		hide()
		return
	var t=1.-timer/duration
	flash.light_energy=(2.8 if heavy else 1.45)*(1.-t)*(1.-t)
	dust.position=target-Vector3.UP*.58*t*t
	dust.rotation.y=o.turn
	dust.scale=Vector3.ONE*(.17+sin(1.46*t)*(.96 if heavy else .59))
	dust.material_override.albedo_color=Color(tint,1.-t)
	streak.material_override.albedo_color=Color(tint,(1.-t)*.78)
	streak.position=origin.lerp(target,.4+.6*t if projectile else .18)
	streak.rotation=Vector3(.13,atan2(-axis.x,-axis.z)+(t-.5)*2.8,1.18 if d.kind in ["rise","aerial","break"] else (-.42 if d.combo%2 else .38))
	streak.scale=Vector3.ONE*(.34+.57*t if projectile else clampf(origin.distance_to(target)*.79,.76,1.83))
