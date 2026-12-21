extends Node
# Generate a small bank of original effects on startup.
var streams={}
var voices=[]
var next=0
func _ready():
	add_child(theme)
	theme.volume_db=-17
	for i in 10:
		var player=AudioStreamPlayer.new()
		add_child(player)
		voices.append(player)
	for key in ["tap","wind","impact","ring","dash","crack","steel","zither","reed","drum","bird","grass","grit","splash","rain","river","breeze","awaken"]:
		var sample=AudioStreamWAV.new()
		sample.mix_rate=22050
		sample.format=AudioStreamWAV.FORMAT_16_BITS
		var data=PackedByteArray()
		var duration=1.6 if key in ["rain","river","breeze","awaken"] else .85 if key in ["ring","reed","zither"] else .25
		var samples=int(sample.mix_rate*duration)
		data.resize(samples*2)
		var noise=0.0
		var low=0.
		var rng=RandomNumberGenerator.new()
		rng.seed=key.hash()
		for j in samples:
			var t=float(j)/sample.mix_rate
			var v=0.0
			noise=.7*noise+.3*rng.randf_range(-1,1)
			low=low*.965+.035*noise
			match key:
				"zither":v=(sin(TAU*294*t)+.42*sin(TAU*589*t)+.22*sin(TAU*884*t)*exp(-10*t))*.43*exp(-4*t)
				"reed":v=(sin(TAU*294*t+.17*sin(32*t))+.2*sin(TAU*588*t)+.08*noise)*sin(PI*t/duration)*.36
				"drum":v=(sin(TAU*(115.-134*t)*t)+noise*.45)*exp(-15*t)*.7
				"bird":v=sin(TAU*(1500+1800*t)*t+5*sin(62*t))*pow(sin(t*PI/duration),2)*.25
				"grass":v=(low*2.2+noise*.5)*exp(-21*t)
				"grit":v=(noise+sin(TAU*160*t)*.34)*exp(-32*t)
				"splash":v=(noise+.23*sin(TAU*(260+700*t)*t))*exp(-14*t)
				"rain":v=noise*.52+rng.randf_range(-.17,.17)
				"river":v=(noise*.42+low*1.8)*(.8+.2*sin(27*t))
				"breeze":v=low*2.5*(.6-.4*cos(TAU*t/duration))
				"awaken":
					for i in 5:
						var u=t-i*.14
						if u>=0:v+=.29*sin(TAU*[294,440,588,740,880][i]*u)*exp(-3*u)
				"crack": v=(sin(TAU*(98.-184.*t)*t)*.72+noise*exp(-18*t)*2.)*exp(-13*t)
				"steel": v=(sin(TAU*1380*t)+.45*sin(TAU*2041*t)+noise*1.2)*.23*exp(-16*t)
				"tap": v=sin(TAU*714*t)*exp(-33*t)*.21
				"impact": v=(sin(TAU*(126-240*t)*t)*.77+noise)*exp(-24*t)
				"wind": v=noise*sin(t*PI/duration)*.46
				"dash": v=(noise+sin(TAU*(320-460*t)*t)*.16)*sin(t*PI/duration)*.38
				"ring": v=(sin(TAU*688*t)+.35*sin(TAU*1032*t))*.25*exp(-4*t)
			data.encode_s16(j*2,int(clampf(v,-1,1)*28500*minf(1,t*200)*minf(1,(duration-t)*50)))
		sample.data=data
		streams[key]=sample
		if key in ["rain","river","breeze"]:
			sample.loop_end=samples
			sample.loop_mode=AudioStreamWAV.LOOP_FORWARD
	add_child(bed)

const X=preload("res://expedition.gd")
const CALM=[0,7,9,12,14,12,9,7,4,7,2,4,0,2,7,9,12,16,14,12,7,9,4,2,7,4,2,0,4,2,0,7]
const HUNT=[0,0,7,9,0,12,9,7,2,2,9,12,14,9,7,4,0,7,12,14,16,14,12,9,7,4,7,2,0,2,4,7]
var bed=AudioStreamPlayer.new()
var theme=AudioStreamPlayer.new()
var muted=false
var beat=0.
var phrase=0
var steps=0.
var wildlife=3.
var danger=0.
var fighting=false
var place=-1
var ambience=""
func play(key,pitch=1.,volume=0.):
	if muted or AudioServer.get_driver_name()=="Dummy":return
	var voice=voices[next]
	voice.stream=streams[key]
	voice.pitch_scale=pitch
	voice.volume_db=volume
	voice.play()
	next=(next+1)%voices.size()
func score(dt,g):
	muted=g.path.data.mute
	var o=g.online
	var field=g.scene=="plaza" and o.roam and o.field.size()>0
	if muted or (not field and g.scene not in ["title","life","fight"]):
		if theme.playing:theme.stop()
		if bed.playing:bed.stop()
		if muted:
			for v in voices:
				if v.playing:v.stop()
		ambience=""
		danger=0.
		beat=0.
		return
	var zone=o.zone if field else -1
	danger=maxf(0.,danger-dt) if zone>0 else 0.
	var combat=danger>0 or g.scene=="fight"
	if place!=zone or fighting!=combat:
		phrase=0
		beat=0.
		place=zone
		fighting=combat
	var noise=""
	if field:
		var river=o.site<0 and X.water(zone,o.compass.pos)
		var rain=int(o.field[0])%480
		noise="river" if river else "rain" if rain>=366 and rain<444 and o.site<0 else "breeze"
		steps-=dt
		wildlife-=dt
		if not o.flying and o.drive.velocity.length()>.45 and steps<=0:
			play("splash" if river else "grit" if o.site>=0 or zone in [0,2,3,4,7,9] else "grass",randf_range(.87,1.12),-10.)
			steps=.28 if o.running else .46
		if wildlife<=0 and o.site<0 and not fighting and zone!=5 and noise=="breeze":
			play("bird",.7+.06*zone,-21.)
			wildlife=randf_range(7.,16.)
	if ambience!=noise:
		ambience=noise
		bed.stop()
		if noise!="" and AudioServer.get_driver_name()!="Dummy":
			bed.stream=streams[noise]
			bed.pitch_scale=.78+zone*.04
			bed.volume_db=-19.
			bed.play()
	beat-=dt
	if beat>0:return
	var note=(HUNT if fighting else CALM)[phrase]
	var tonic=[0,2,-3,5,-5,-7,4,-2,7,2][maxi(0,zone)]
	var pitch=pow(2.,(tonic+note)/12.)
	if fighting and phrase%2==0:play("drum",1. if phrase%4==0 else 1.35,-13.)
	if phrase%4==0:play("zither",pow(2.,(tonic-12)/12.),-14.)
	if AudioServer.get_driver_name()!="Dummy":
		theme.stream=streams.zither if fighting or zone%2==0 or phrase%4!=0 else streams.reed
		theme.pitch_scale=pitch
		theme.play()
	beat=.245 if fighting else [.55,.45,.6,.92,.47,.45,.65,1.15][phrase%8]
	phrase=(phrase+1)%32
func _exit_tree():
	for player in voices+[bed,theme]:
		player.stop()
		player.stream=null
