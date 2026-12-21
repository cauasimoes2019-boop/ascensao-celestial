"""Two disposable vice-patriarchs, one seat. Seed saved merit between test runs."""
import asyncio, os, secrets, subprocess, tempfile
from pathlib import Path
from bargainF import login
from migrate8 import send, wait

async def test():
    with tempfile.TemporaryDirectory() as home:
        env=dict(os.environ,XDG_DATA_HOME=home)
        env.pop("JADE_DEPLOY",None)
        keys=[secrets.token_hex(32) for _ in range(2)]
        for step in range(3):
            if step:
                fixture=Path(home)/"seed.gd"
                fixture.write_text('''extends SceneTree
func _initialize():
	var db=ConfigFile.new()
	assert(db.load("user://heroes.cfg")==OK)
	var keys=db.get_sections()
	assert(keys.size()==2)
	for i in 2:
		var p=db.get_value(keys[i],"hero")
		p.guild.school=0
		p.guild.rank=8
		p.guild.merit=20 if i==%d else 10
		db.set_value(keys[i],"hero",p)
	assert(db.save("user://heroes.cfg")==OK)
	quit()
'''%(step-1))
                subprocess.run(["godot","--headless","-s",str(fixture)],env=env,check=True,timeout=8)
            p=subprocess.Popen(["godot","--headless","-s","servidor/server.gd"],env=env)
            try:
                await asyncio.sleep(1.4)
                assert p.poll() is None
                for i,key in enumerate(keys):
                    w,hero=await login(key)
                    if step:
                        await send(w,t="social",op="enter")
                        await wait(w,"plaza")
                        await send(w,t="social",op="guild",action="board",i=0)
                        frame=await wait(w,"guild")
                        assert [row[1] for row in frame["board"]]==[9,8]
                        assert frame["position"]==(1 if i==step-1 else 2)
                    await w.close()
            finally:
                p.terminate()
                p.wait()
        print("SINGLE PATRIARCH, MERIT CHALLENGE AND SUCCESSION PASS")
asyncio.run(test())
