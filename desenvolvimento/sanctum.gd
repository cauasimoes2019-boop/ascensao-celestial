extends RefCounted
const S=preload("res://spirit.gd")
const P=preload("res://pilgrim.gd")
const A=preload("res://ascension.gd")
const INK=Color("081e2bf5")
const EDGE=Color("417273")
var tab=0
var light
var burst=0.
var color=Color.WHITE
var last_update=0.
var preview=0
func ignite(g,p):
	burst=2.4
	color=Color(S.COLOR[int(p.spirit.echo)]) if int(p.level)%9 else Color("ffce72")
	if not is_instance_valid(light):
		light=OmniLight3D.new()
		light.omni_range=8.
		g.add_child(light)
	light.light_color=color
	g.audio.play("ring")
func tick(g,dt):
	burst=maxf(0.,burst-dt)
	if is_instance_valid(light):
		light.visible=burst>0 and g.scene=="life"
		light.position=g.hero.position+Vector3(-.5,1.9,1.2)
		light.light_energy=3.8*sin(PI*burst/2.4)
	var a=g.online.hero
	if g.scene!="life" or g.gate.page!=0 or not a.has("spirit"):return
	if a.qi<a.cap and g.time-last_update>8. and g.online.active:
		g.online.send({"t":"life","op":"sync","i":0})
		last_update=g.time
func act(g,id):
	if id=="back" or id=="forward":
		preview=posmod(preview+(1 if id=="forward" else -1),12)
		return
	if id.begins_with("tab"):
		if id=="tab5":preview=mini(11,int(g.online.hero.spirit.chapter))
		tab=int(id.right(1))
		return
	var op=id.get_slice("_",0)
	var i=int(id.get_slice("_",1)) if id.contains("_") else 0
	if op=="training":
		g.gate.act(g,"tab1")
		g.gate.pick=i
		return
	if op=="rest":i=g.gate.pick
	last_update=g.time
	g.online.send({"t":"life","op":op,"i":i})
func bar(h,x,y,w,f,tint):
	h.draw_rect(Rect2(x,y,w,7),Color("244454"))
	h.draw_rect(Rect2(x,y,w*clampf(f,0.,1.),7),tint)
func row(h,x,y,opts,active=-1):
	var n=opts.size()/2
	var w=578./n
	for j in n:
		var id=opts[j*2+1]
		h.button(Rect2(x+w*j,y,w-10,57),opts[j*2],id if "/" in id else "gate/cult_"+id,j==active,19)
func halo(h,g,p,tint):
	var c=g.camera.unproject_position(g.hero.position+Vector3.UP*.93)
	var t=g.time
	var f=burst/2.4
	var r=148.+sin(2.*t)*4.
	var s=p.spirit
	for j in 3:
		var start=t*.21+j*TAU/3.
		h.draw_arc(c,r,start,start+1.82,40,Color(tint,.65),2.,true)
	h.draw_arc(c,r+10,0,TAU,128,Color(h.GOLD,.45),1.5,true)
	for j in 8:
		var point=c+Vector2.from_angle(j*PI*.25-PI*.5)*(r+10)
		h.draw_circle(point,10,INK)
		h.diamond(point,7,h.GOLD,j<s.nodes)
	if s.shadow>=0 or (int(p.level)%9==8 and p.level<107 and p.qi>=p.cap):
		var lightning=Color("ff749b") if s.shadow>=0 else Color("c7faff")
		for j in 3:
			var theta=j*TAU/3.-t*.5
			var prev=c+Vector2.from_angle(theta)*172
			for k in range(1,14):
				var pt=c+Vector2.from_angle(theta+k*.069)*(174+9*sin(t*8.+k*1.9+j))
				h.line(prev,pt,lightning,2.)
				prev=pt
	if f>0:
		for j in 3:
			var radius=110+(1.-f)*180+j*14
			h.draw_arc(c,radius,0,TAU,96,Color(color,f*.8),2.5,true)
		for j in 44:
			var dir=Vector2.from_angle(j*2.4+t*.08)
			var a=c+dir*(70+(1.-f)*(190+j%7*12))
			h.line(a,a+dir*15,Color(color,f),2.)
		h.box(Rect2(c.x-194,c.y-224,388,48),INK,color)
		h.txt("ASCENSÃO    •    "+g.path.REALMS[int(p.level)/9],c.x,c.y-193,20,h.GOLD,true)
func draw(h,x,y,p):
	var g=h.game
	var s=p.spirit
	var d=p.life
	var tier=int(p.level)/9
	var stage=int(p.level)%9
	var tint=Color(S.COLOR[int(s.echo)])
	var bonus=S.bonuses(p)
	var miss=S.missing(p)
	var now=int(Time.get_unix_time_from_system())
	var trial=stage==8 and p.level<107 and miss==""
	halo(h,g,p,tint)
	h.txt(g.path.REALMS[tier],x,y+132,37,h.CREAM,false,h.TITLE)
	h.button(Rect2(x+390,y+90,178,55),"Todos os menus","gate/index",false,18)
	for j in 9:h.diamond(Vector2(x+10+j*26,y+170),7,h.GOLD,j<=stage)
	h.txt("Estágio %d / 9     •     %d pedras"%[stage+1,p.coin],x+253,y+177,19,h.GOLD)
	bar(h,x,y+197,568,float(p.qi)/p.cap,tint)
	h.txt("Qi  %d / %d"%[p.qi,p.cap],x,y+234,21,tint)
	h.txt("Pureza %d%%    •    Tensão %d%%"%[s.clarity,s.strain],x+242,y+234,19,h.CREAM)
	row(h,x,y+254,["Cultivar","tab0","Fluxo","tab1","Vias","tab2","Raiz","tab3","Retiro","tab4"],tab)
	h.box(Rect2(x-3,y+325,574,272),INK,EDGE,12)
	var left=x+15
	var top=y+360
	var title=""
	var desc=""
	var hint=""
	var one=[]
	var two=[]
	var active=0
	if tab==0:
		title=miss if miss!="" else "Dantian pleno • avance ao próximo estágio"
		desc="Essência %d    •    Compreensão do Dao %d"%[s.essence,s.wisdom]
		hint="Medite a cada 3–8 s para manter a sequência."
		var wait=maxi(0,int(p.cool)-now)
		var breathe="Meditar"
		if now-s.last<=8 and s.streak>0:breathe+=" ×%d"%s.streak
		if wait>0:breathe="Meditar  %d s"%wait
		one=[breathe,"meditate","Condensar Qi","distill","Harmonizar","cleanse"]
		two=["Colher","gather","Jardim diário","daily","Atualizar Qi","sync"]
		if p.rest:
			hint="O retiro acumula Qi por até 12 horas."
			one=["Sair do retiro","rest","Atualizar Qi","sync"]
			two=[]
		elif s.shadow>=0:
			title="Demônio interior • "+S.FEAR[int(s.shadow)]
			desc="Responda com "+S.REMEDY[int(s.shadow)]+". Um erro aumenta a tensão."
			hint="Seu Qi e seus estágios estão protegidos."
			one=[S.REMEDY[0],"confront_0",S.REMEDY[1],"confront_1",S.REMEDY[2],"confront_2"]
			active=-1
			two=["Harmonizar","cleanse"]
		elif trial:
			var sign=int(p.get("mark",0))
			title="Tribulação de "+A.TRIAL[tier]+"   •   %d / %d"%[p.ritual+1,P.trial_count(p)]
			desc="Impacto → resistir     Ilusão → dissipar     Vórtice → absorver"
			hint="Ameaça   •   "+S.THREAT[sign]
			if d.soul.hurt>now:hint="Recupere-se por %d s"%[d.soul.hurt-now]
			one=["Resistir","advance_0","Dissipar","advance_1","Absorver","advance_2"]
			active=-1
			two=["Harmonizar","cleanse","Ver fundação","tab1"]
		elif miss.begins_with("Treine") or miss.begins_with("Abra"):
			desc="Atributos %d / %d    •    Canais %d / %d"%[d.soul.stats.min(),tier+1,d.paths[0]+d.paths[1]+d.paths[2],p.need]
			hint="Complete 3 ciclos por atributo. Abra canais com pedras."
			one=["Treinar atributo","train_"+str(d.soul.stats.find(d.soul.stats.min())),"Abrir canal","path"+str(d.paths.find(d.paths.min()))]
			two=["Treino completo","training_0","Meditar","meditate"]
		elif s.strain>=80 or s.clarity<50:
			hint="Harmonizar reduz a tensão e restaura pureza."
		elif miss=="":
			hint="Próximo   •   "+g.path.REALMS[int(p.level+1)/9]+"   "+str((stage+1)%9+1)
			one=["Avançar","advance","Harmonizar","cleanse"]
			two=["Ver raiz","tab3","Ver fluxo","tab1"]
		elif p.level>=107:
			hint="Refine o núcleo ou domine outra via."
			two=["Ver fluxo","tab1","Ver vias","tab2"]
		elif s.way==2:hint="Condensar dá 42% de Qi. Tensão alta atrai demônios."
		else:hint="Condensar dá 27% de Qi e +19 de tensão. Limite 80."
	elif tab==1:
		title="Meridianos %d/8   •   Dantian %d/6"%[s.nodes,s.vessel]
		desc="Essência %d    •    Medite ou explore para obter mais."%s.essence
		hint="Fundação  "+quality(s.base)+"     •     Núcleo  "+quality(s.core)
		one=["Abrir • %d ess."%(3+s.nodes) if s.nodes<8 else "Fluxo pleno","channel","Dantian • %d ess."%(4+2*s.vessel) if s.vessel<6 else "Grau máximo","temper"]
		two=["Refinar fundação","polish_0","Refinar núcleo","polish_1"]
	elif tab==2:
		title="Via "+S.WAYS[int(s.way)]+"   •   %d práticas"%s.practice[int(s.way)]
		desc="Corpo dá vida. Alma acelera o Qi. Demoníaco dá ataque."
		hint="Linhagem   •   "+(S.BLOOD[int(s.blood)] if s.blood>=0 else "10 práticas e 8 essências")
		one=["Corpo","attune_0","Alma","attune_1","Demoníaco","attune_2"]
		active=int(s.way)
		two=["Despertar "+S.BLOOD[int(s.way)],"inheritance","Meditar","meditate"]
	elif tab==3:
		title="Raiz "+g.dao.ROOT[int(p.root)]+"   •   "+S.QUALITY[int(p.root)]
		desc="Afinidade "+S.NATURE[int(s.affinity)]+"    •    Eco "+S.NATURE[int(s.echo)]
		hint=g.dao.BODY[int(d.soul.body)]+"    •    "+g.gate.TALENT[int(p.talent)]
		one=["Constituição","gate/tab12","Técnicas","gate/tab4","Dao","gate/tab8"]
		two=["Biblioteca","gate/tab13","Treinar","training_0"]
	elif tab==4:
		var i=int(p.retreat_mode) if p.rest else g.gate.pick
		title=P.RETREAT_NAMES[i]+"    ×%.1f"%P.RETREAT_MULT[i]
		desc="Requer "+g.path.REALMS[P.RETREAT_REQ[i]/9]+"    •    %d pedras"%P.RETREAT_COST[i]
		hint="Até 12 horas por cálculo. Encerre para voltar a agir."
		one=["Sair do retiro" if p.rest else "Iniciar retiro","rest","Atualizar Qi","sync"]
		if not p.rest:two=["Anterior","gate/less","Próximo","gate/more"]
	elif tab==5:
		var reward=int(s.chapter)
		title="%02d   •   "%[preview+1]+S.CHAPTERS[preview]
		desc=g.path.REALMS[preview]+"   •   "+S.TASKS[preview]
		hint="+%d pedras   •   +%d essências   •   +2%% Qi"%[10+2*preview,5+preview]
		one=["Anterior","back","Próximo","forward"]
		active=-1
		if preview<reward:hint="Concluído   •   Bônus acumulado +%d%% de Qi"%(2*reward)
		elif preview==reward:
			var result=S.progress(p)
			two=["Receber  •  %d / %d"%[mini(result[0],result[1]),result[1]],"claim_"+str(preview)]
		else:hint="Complete primeiro o capítulo "+str(reward+1)
	h.txt(title,left,top,22,h.GOLD)
	h.txt(desc,left,top+34,18,h.CREAM)
	h.txt(hint,left,top+67,18,h.JADE)
	if one.size():row(h,x,y+454,one,active)
	if two.size():row(h,x,y+525,two)
	row(h,x,y+617,["Crônica","tab5","Treino","gate/tab1","Perfil","net/profile","Mundo","social/enter"])
	var right=h.w*.745
	h.box(Rect2(right-210,y+562,420,106),INK,EDGE,12)
	h.txt("ATQ +%d    •    PV +%d    •    Qi +%d%%"%bonus,right,y+600,20,tint,true)
	var note="Ressonância   •   "+g.online.REGIONS[S.ZONES[int(s.echo)]]
	if tab==0 and not trial:note="Medite a cada 3–8 s   •   ×3 treina o Dao"
	if tab==3:note="Eco de "+S.NATURE[int(s.echo)]+"   •   "+S.ECHO[int(s.echo)]
	if tab==1:note="Refino   •   80 de pureza e 6 essências"
	if tab==2:note="Dao da "+g.journey.DAO[int(d.journey.focus)]+"   •   %d XP   •   %d ess."%[p.dao[int(d.journey.focus)],s.essence]
	if trial and tab==0:note="Erros preservam o Qi e reiniciam os selos."
	h.txt(note,right,y+637,17,h.CREAM,true)
func quality(n):
	return S.QUALITY[int(n)] if n else "Pendente"
