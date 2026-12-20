"""Protocol regression on a disposable profile. Supply the prior server directory."""
import asyncio, os, secrets, subprocess, sys, tempfile, math, websockets
from migrate8 import wait,send

async def act(w,op,**kw):
    await send(w,t="social",op=op,**kw)

async def travel(w,x,y,site=-1,stage=None):
    async with asyncio.timeout(16):
        while True:
            s=await wait(w,"plaza")
            row=next(r for r in s["list"] if r[0]==s["id"])
            if len(row)>23 and (row[23]!=site or (stage is not None and row[24]!=stage)):continue
            dx,dy=x-row[2],y-row[3]
            d=math.hypot(dx,dy)
            if d<.55:
                await act(w,"move",x=0,y=0)
                return row
            await act(w,"move",x=dx/d,y=dy/d,run=True)

async def test():
    token=secrets.token_hex(32)
    with tempfile.TemporaryDirectory() as home:
        for i,path in enumerate((sys.argv[1],".",".")):
            p=subprocess.Popen(["godot","--headless","--path",path,"-s","servidor/server.gd"],env=dict(os.environ,XDG_DATA_HOME=home))
            try:
                await asyncio.sleep(2)
                assert p.poll() is None
                async with websockets.connect("ws://127.0.0.1:8855") as w:
                    await send(w,t="auth",ticket=token,v=800,build=1302 if i else 1200)
                    h=(await wait(w,"hero"))["data"]
                    await wait(w,"hi")
                    if i:
                        for key,val in old.items():
                            if key not in ["qi","carry","since"]:assert h[key]==val,key
                        assert h["qi"]>=old["qi"]
                        assert h["journeys"]["known"][0]&1
                    if i==2:
                        assert h["journeys"]["cleared"][0]==1 and h["journeys"]["known"][0]==1025
                        print("MIGRATION, ISOLATION, WARP, NON-REPEATABLE CHEST, RESTART PASS")
                        return
                    if not i:
                        await send(w,t="name",name="Cerejeira")
                        await wait(w,"hero")
                        await act(w,"enter")
                        await travel(w,-17.5,-12.5)
                        await act(w,"discover")
                        old=(await wait(w,"hero"))["data"]
                        assert old["atlas"]["flags"]==1
                        continue
                    await act(w,"enter")
                    await act(w,"warp",zone=1)
                    assert (await travel(w,5.5,12.5))[10]==0
                    await act(w,"explore")
                    a=(await wait(w,"hero"))["data"]
                    assert a["journeys"]["known"][0]==1025
                    await travel(w,5.5,3.5)
                    await travel(w,-17.5,3.5)
                    await travel(w,-17.5,-12.5)
                    await act(w,"explore")
                    await travel(w,5.5,13.5,0)
                    async with websockets.connect("ws://127.0.0.1:8855") as other:
                        await send(other,t="auth",ticket=secrets.token_hex(32),v=800,build=1200)
                        await wait(other,"hi")
                        await act(other,"enter")
                        assert len((await wait(other,"plaza"))["list"])==1
                    for k,(x,y) in enumerate([(-.5,7.5),(11.5,-.5),(5.5,-6.5)]):
                        await travel(w,x,y,0,k)
                        await act(w,"explore")
                    old=(await wait(w,"hero"))["data"]
                    assert old["coin"]==a["coin"]+20
                    for op in ["explore","return","warp"]:
                        await asyncio.sleep(.45)
                        await act(w,op,zone=0)
                    assert (await wait(w,"hero"))["data"]["coin"]==old["coin"]
                    await travel(w,5.5,12.5)
            finally:
                p.terminate()
                p.wait()
asyncio.run(test())
