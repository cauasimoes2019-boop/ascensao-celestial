"""Start an earlier server, migrate two protocol versions and restart on disposable disk."""
import asyncio, os, secrets, subprocess, sys, tempfile, websockets
from migrate8 import wait, send

async def exercise(previous,build):
    token=secrets.token_hex(32)
    with tempfile.TemporaryDirectory() as folder:
        for step,project in enumerate((previous, ".", ".")):
            env=dict(os.environ, XDG_DATA_HOME=folder)
            env.pop("JADE_DEPLOY",None)
            proc=subprocess.Popen(["godot","--headless","--path",project,"-s","servidor/server.gd"],env=env)
            try:
                await asyncio.sleep(1.2)
                assert proc.poll() is None
                async with websockets.connect("ws://127.0.0.1:8855") as w:
                    await send(w,t="auth",ticket=token,v=800,build=1303 if step else build)
                    hero=(await wait(w,"hero"))["data"]
                    await wait(w,"hi")
                    if step:
                        for key,val in prior.items():
                            if key not in ("qi","carry","since"): assert hero[key]==val,key
                        assert hero["qi"]>=prior["qi"]
                        assert "spirit" in hero
                    async def action(op,i=0):
                        await asyncio.sleep(.31)
                        await send(w,t="life",op=op,i=i)
                        return (await wait(w,"hero"))["data"]
                    if step==0:
                        await send(w,t="name",name="Orvalho")
                        await wait(w,"hero")
                        await asyncio.sleep(.55)
                        await action("meditate")
                        prior=await action("rest")
                        assert prior["rest"]>0
                    elif step==1:
                        assert hero["rest"]==prior["rest"]
                        after=await action("channel")
                        assert after["spirit"]==hero["spirit"]
                        await action("rest")
                        first=await action("channel")
                        assert first["spirit"]["nodes"]==1
                        second=await action("channel")
                        assert second["spirit"]==first["spirit"]
                        await action("attune",2)
                        prior=await action("distill")
                        assert prior["spirit"]["strain"]==30 and prior["spirit"]["way"]==2
                        again=await action("distill")
                        assert again["spirit"]==prior["spirit"]
                    else:
                        assert hero["spirit"]["nodes"]==1 and hero["rest"]==0
                        print(build,"→ 1303, REST, ALL LEGACY FIELDS, COSTS, COOLDOWN AND RESTART PASS")
            finally:
                proc.terminate()
                proc.wait()
asyncio.run(exercise(sys.argv[1],1200))
asyncio.run(exercise(sys.argv[2],1302))
