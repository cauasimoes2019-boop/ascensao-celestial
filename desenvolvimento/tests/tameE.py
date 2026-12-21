import os, asyncio, tempfile, subprocess, secrets, websockets
from migrate8 import send,wait
async def test():
    with tempfile.TemporaryDirectory() as home:
        env=dict(os.environ,XDG_DATA_HOME=home)
        env.pop("JADE_DEPLOY",None)
        token=secrets.token_hex(32)
        for n in range(2):
            s=subprocess.Popen(["godot","--headless","-s","servidor/server.gd"],env=env)
            try:
                await asyncio.sleep(1.6)
                async with websockets.connect("ws://127.0.0.1:8855") as w:
                    await send(w,t="auth",v=800,ticket=token,build=1305)
                    h=(await wait(w,"hero"))["data"]
                    await wait(w,"hi")
                    if n:
                        assert h["life"]["jade"]["pets"]==pets and h["life"]["herb"]==count-1 and not h['living']['catch']
                        print('REAL HUNT, HERB, TAME AND RESTART PASS')
                        break
                    await send(w,t="life",op="gather",i=0)
                    h=(await wait(w,"hero"))["data"]
                    count=h["life"]["herb"]
                    assert count>0
                    await send(w,t="social",op="enter")
                    await send(w,t="social",op="route",zone=1)
                    await wait(w,"hero")
                    async with asyncio.timeout(14):
                        last=0.
                        while True:
                            m=await wait(w,"plaza")
                            if not m["encounter"]:continue
                            if m["encounter"][0]==0:break
                            now=asyncio.get_running_loop().time()
                            if now-last>.41:
                                await send(w,t="social",op="strike")
                                last=now
                    assert m["encounter"][0]==0
                    await send(w,t="social",op="pulse",zone=1,npc=-2,epoch=m["pulse"][0][0],choice=0)
                    h=(await wait(w,"hero"))["data"]
                    pets=h["life"]["jade"]["pets"]
                    assert "2" in pets and h["life"]["jade"]["pet"]==-1
            finally:
                s.terminate()
                s.wait()
asyncio.run(test())
