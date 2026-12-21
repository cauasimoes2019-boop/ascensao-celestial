"""Three test identities. Seed levels only inside a temporary copy. No production access."""
import asyncio, os, secrets, shutil, subprocess, tempfile
from pathlib import Path
from networkG import Peer

SEED='''extends SceneTree
func _initialize():
	var cfg=ConfigFile.new()
	assert(cfg.load("user://heroes.cfg")==OK)
	for key in cfg.get_sections():
		var p=cfg.get_value(key,"hero")
		p.level=18 if p.alias=="Cedro" else 9
		cfg.set_value(key,"hero",p)
	assert(cfg.save("user://heroes.cfg")==OK)
	quit()
'''

async def run():
    base="/dev/shm" if Path("/dev/shm").is_dir() and os.access("/dev/shm",os.W_OK) else None
    with tempfile.TemporaryDirectory() as home,tempfile.TemporaryDirectory(dir=base) as other:
        keys=[secrets.token_hex(32) for _ in range(3)]
        env=dict(os.environ,XDG_DATA_HOME=home,JADE_BACKUP_DIR=other)
        env.pop("JADE_DEPLOY",None)
        for step in range(4):
            if step==1:
                file=Path(home)/"fixture.gd"
                file.write_text(SEED)
                subprocess.run(["godot","--headless","-s",str(file)],env=env,timeout=10,check=True)
            if step==3:
                cfg=next(Path(home).rglob("heroes.cfg"))
                out=Path(home)/"restored"
                dest=out/cfg.relative_to(home)
                dest.parent.mkdir(parents=True)
                shutil.copyfile(max(Path(other).glob("jade-*.cfg"),key=lambda p:p.stat().st_mtime_ns),dest)
                env["XDG_DATA_HOME"]=str(out)
                env.pop("JADE_BACKUP_DIR")
            proc=subprocess.Popen(["godot","--headless","-s","servidor/server.gd"],env=env)
            try:
                await asyncio.sleep(1.4)
                assert proc.poll() is None
                a,b,c=[await Peer(k).connect() for k in keys]
                if step==0:
                    for p,name in [(a,"Cedro"),(b,"Luar"),(c,"Lince")]:
                        await p.send(t="name",name=name)
                        await p.until(lambda:"alias" in p.hero)
                if step==1:
                    assert a.hero["level"]==18 and b.hero["level"]==9
                    await a.invite(b,"mentor")
                    await b.until(lambda:b.hero["circle"]["master"])
                    old=b.hero["spirit"]["essence"]
                    await a.circle("teach",b)
                    await b.until(lambda:b.hero["spirit"]["essence"]==old+2)
                    await a.circle("teach",b)
                    await asyncio.sleep(.3)
                    assert b.hero["spirit"]["essence"]==old+2
                    await b.invite(c,"group")
                    await c.until(lambda:c.row()[6]>0)
                    for p in (a,b,c):await p.social("route",zone=5)
                    await b.until(lambda:b.row()[10]==5 and a.row()[10]==5)
                    for _ in range(15):
                        for p in (a,b,c):await p.social("move",x=0,y=1,run=True)
                        await asyncio.sleep(.15)
                    for p in (a,b,c):await p.circle("flag")
                    await a.until(lambda:a.row()[11] and b.row()[11])
                    await b.circle("protect")
                    await b.until(lambda:b.events["circle"].get("protect",0)>0)
                    await a.circle("attack",c)
                    await a.until(lambda:"start" in a.events)
                    await b.until(lambda:"start" in b.events)
                    assert "start" not in c.events
                    await c.close()
                    await a.close()
                    await b.until(lambda:b.hero["circle"]["rescues"]==1)
                    await b.close()
                    continue
                if step>=2:
                    assert b.hero["circle"]["master"]==a.hero["circle"]["uid"]
                    assert b.hero["spirit"]["essence"]==old+2
                    assert b.hero["circle"]["rescues"]==1 and a.hero["karma"]==-1
                    assert b.hero["coin"]==13 and b.hero["circle"]["log"]
                    await asyncio.sleep(1.25)
                await a.close()
                await b.close()
                await c.close()
            finally:
                proc.terminate()
                proc.wait()
        print("MENTOR, COOLDOWN, PVP GUARDIAN INTERCEPTION, WANTED, RESTART, RESTORE PASS. DISTINCT DEVICE:",os.stat(home).st_dev!=os.stat(other).st_dev)
asyncio.run(run())
