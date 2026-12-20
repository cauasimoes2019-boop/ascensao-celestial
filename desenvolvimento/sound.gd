extends Node
# Generate a small bank of original effects on startup.
var streams={}
var voices=[]
var next=0
func _ready():
	add_child(theme)
	theme.volume_db=-17
	for i in 5:
		var player=AudioStreamPlayer.new()
		add_child(player)
		voices.append(player)
	for key in ["tap","wind","impact","ring","dash","crack","steel"]:
		var sample=AudioStreamWAV.new()
		sample.mix_rate=22050
		sample.format=AudioStreamWAV.FORMAT_16_BITS
		var data=PackedByteArray()
		var duration=.75 if key=="ring" else .25
		var samples=int(sample.mix_rate*duration)
		data.resize(samples*2)
		var noise=0.0
		for j in samples:
			var t=float(j)/sample.mix_rate
			var v=0.0
			noise=.7*noise+.3*randf_range(-1,1)
			match key:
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

func play(key):
	if AudioServer.get_driver_name()=="Dummy":return
	var voice=voices[next]
	voice.stream=streams[key]
	voice.play()
	next=(next+1)%voices.size()

var theme=AudioStreamPlayer.new()
var phrase=0
var beat=0.
func score(dt,enabled):
	if AudioServer.get_driver_name()=="Dummy":return
	if not enabled:
		if theme.playing:theme.stop()
		beat=0.
		return
	beat-=dt
	if beat>0:return
	var notes=[0,7,12,14,16,14,12,7,4,7,9,12,7,4,2,0,7,9,14,16,19,16,14,12,9,7,4,2,4,7,2,0]
	theme.stream=streams.ring
	theme.pitch_scale=.32*pow(2.,notes[phrase]/12.)
	theme.play()
	beat=[.65,.65,1.3,.65,.65,.65,.65,1.95][phrase%8]
	phrase=(phrase+1)%notes.size()
func _exit_tree():
	theme.stop()
	theme.stream=null
	for player in voices:
		player.stop()
		player.stream=null
