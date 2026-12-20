"""Real 0.10 account on disk -> 0.11 -> restart, mixed clients and shared kill."""
from migrate8 import wait,send
import sys,asyncio,tempfile,os,secrets,subprocess,websockets
async def connect(token,build):
    w=await websockets.connect("ws://127.0.0.1:8855",max_queue=256)
    await send(w,t="auth",ticket=token,v=800,build=build)
    h=(await wait(w,"hero"))["data"]
    await wait(w,"hi")
    return w,h
async def run():
    token=secrets.token_hex(32)
    with tempfile.TemporaryDirectory() as home:
        for step,path in enumerate((sys.argv[1],".",".")):
            p=subprocess.Popen(["godot","--headless","--path",path,"-s","servidor/server.gd"],env=dict(os.environ,XDG_DATA_HOME=home))
            try:
                await asyncio.sleep(.9)
                assert p.poll() is None
                w,h=await connect(token,1100 if step else 1000)
                if step:
                    for k,v in old.items():
                        if k not in ("qi","since","carry"): assert h[k]==v,k
                    assert h["qi"]>=old["qi"]
                if step==2:
                    assert h["trail"]["step"]==3 and h["wins"]==1
                    await w.close()
                    print("0.10 TO 0.11 ALL STABLE FIELDS, RESTART, MIXED CLIENTS, SHARED VICTORY PASS")
                    return
                if step==0:
                    await send(w,t="name",name="Lotus")
                    await wait(w,"hero")
                    await asyncio.sleep(.55)
                    await send(w,t="life",op="daily")
                    await wait(w,"hero")
                    await send(w,t="nine",op="learn",i=2)
                    await wait(w,"hero")
                    await send(w,t="social",op="enter")
                    await send(w,t="social",op="route",zone=1)
                    old=(await wait(w,"hero"))["data"]
                    assert old["trail"]["step"]==2 and old["asc"]["arts"][2]==1
                else:
                    b,_=await connect(secrets.token_hex(32),1000)
                    await send(w,t="social",op="enter")
                    await send(b,t="social",op="enter")
                    await send(b,t="social",op="route",zone=1)
                    await wait(b,"hero")
                    assert len((await wait(b,"plaza"))["encounter"])==9
                    assert len((await wait(w,"plaza"))["encounter"])==20
                    for i in range(6):
                        for client in [b,w]:await send(client,t="social",op="strike")
                        await asyncio.sleep(.63)
                    old=(await wait(w,"hero"))["data"]
                    partner=(await wait(b,"hero"))["data"]
                    assert old["wins"]==partner["wins"]==1
                    for data in (old,partner):
                        assert data["life"]["coin"]==data["coin"] and data["life"]["ore"]==data["ore"]
                        assert data["life"]["journey"]["xp"]==data["dao"]
                    await b.close()
                await w.close()
            finally:
                p.terminate()
                p.wait()
asyncio.run(asyncio.wait_for(run(),40))
