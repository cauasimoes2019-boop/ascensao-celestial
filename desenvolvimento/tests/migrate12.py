"""Exercise the public protocol against isolated saves, including a road crossing."""
import asyncio, os, secrets, subprocess, sys, tempfile, math, websockets
from migrate8 import wait,send

async def travel(w,x,y):
    async with asyncio.timeout(20):
        while True:
            s=await wait(w,"plaza")
            row=next(r for r in s["list"] if r[0]==s["id"])
            dx,dy=x-row[2],y-row[3]
            d=math.hypot(dx,dy)
            if d<.48:
                await send(w,t="social",op="move",x=0,y=0)
                return s
            await send(w,t="social",op="move",x=dx/d,y=dy/d)

async def test():
    token=secrets.token_hex(32)
    with tempfile.TemporaryDirectory() as home:
        for i,path in enumerate((sys.argv[1],".",".")):
            p=subprocess.Popen(["godot","--headless","--path",path,"-s","servidor/server.gd"],env=dict(os.environ,XDG_DATA_HOME=home))
            try:
                await asyncio.sleep(2)
                assert p.poll() is None
                async with websockets.connect("ws://127.0.0.1:8855") as w:
                    await send(w,t="auth",ticket=token,v=800,build=1200 if i else 1100)
                    h=(await wait(w,"hero"))["data"]
                    await wait(w,"hi")
                    if i:
                        for key,val in old.items():
                            if key not in ["qi","carry","since"]:assert h[key]==val,key
                        assert h["qi"]>=old["qi"]
                    if i==2:
                        assert h["trail"]["zone"]==2 and h["atlas"]["flags"]==16
                        print("0.11 -> 0.12 STABLE FIELDS, EXPLORATION, CROSSING, RESTART PASS")
                        return
                    if not i:
                        await send(w,t="name",name="Cerejeira")
                        await wait(w,"hero")
                        await send(w,t="social",op="enter")
                        await send(w,t="social",op="route",zone=1)
                        old=(await wait(w,"hero"))["data"]
                        assert old["trail"]["step"]==2
                        continue
                    await send(w,t="social",op="enter")
                    await send(w,t="social",op="discover")
                    s=await travel(w,-7.6,-5.62)
                    assert len(s["field"])==7 and s["field"][1]==1
                    await send(w,t="social",op="bolt")
                    await asyncio.sleep(.3)
                    s=await travel(w,-17.5,-12.5)
                    assert s["field"][3][2]<145 and s["field"][2][2]==145
                    await send(w,t="social",op="discover")
                    new=(await wait(w,"hero"))["data"]
                    assert new["atlas"]["flags"]==16 and new["coin"]-h["coin"] in [12,30]
                    await asyncio.sleep(.55)
                    await send(w,t="social",op="discover")
                    await travel(w,5.5,-26)
                    for n in range(8):
                        await send(w,t="social",op="move",x=0,y=-1)
                        await asyncio.sleep(.16)
                    old=(await wait(w,"hero"))["data"]
                    assert old["trail"]["zone"]==2 and old["coin"]==new["coin"]
            finally:
                p.terminate()
                p.wait()
asyncio.run(test())
