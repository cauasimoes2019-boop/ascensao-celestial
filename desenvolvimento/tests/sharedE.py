"""Run a fixed auction in a disposable copy. No deployment or real accounts."""
import asyncio, os, secrets, shutil, subprocess, tempfile
from pathlib import Path
import websockets
from migrate8 import send, wait

async def test():
    with tempfile.TemporaryDirectory() as home:
        root=Path(home)
        for path in [*Path(".").glob("*.gd"), Path("project.godot"),Path("servidor/server.gd")]:
            (root/path).parent.mkdir(parents=True,exist_ok=True)
            shutil.copy(path,root/path)
        # Fixed epoch 2 for the plaza. Put the temporary spawn beside the stall.
        for name in ("living.gd","servidor/server.gd"):
            path=root/name
            path.write_text(path.read_text().replace("Time.get_unix_time_from_system()","500.0").replace("else 8855","else 8876"))
        travel=root/"trail.gd"
        travel.write_text(travel.read_text().replace("c.x=5.5","c.x=-17.5").replace("c.y=5.2","c.y=-12.5"))
        env=dict(os.environ,XDG_DATA_HOME=home)
        env.pop("JADE_DEPLOY",None)
        server=subprocess.Popen(["godot","--headless","--path",home,"-s","servidor/server.gd"],env=env)
        players=[]
        try:
            await asyncio.sleep(1.6)
            assert server.poll() is None
            for _ in range(2):
                w=await websockets.connect("ws://127.0.0.1:8876")
                players.append(w)
                await send(w,t="auth",ticket=secrets.token_hex(32),v=800,build=1305)
                await wait(w,"hi")
                await send(w,t="social",op="enter")
                assert (await wait(w,"plaza"))["pulse"][0]==[2,0,0,0]
            a,b=players
            async def bid(w,epoch,price):
                await send(w,t="social",op="pulse",zone=0,epoch=epoch,npc=-1,choice=0,price=price)
            await bid(a,1,0)
            await asyncio.sleep(.38)
            assert (await wait(a,"plaza"))["bid"]==0
            await bid(a,2,0)
            first=(await wait(a,"hero"))["data"]
            assert first["coin"]==8 and first["living"]["book"]["0"]==[2,1,0]
            await bid(b,2,2)
            assert (await wait(b,"hero"))["data"]["coin"]==6
            refunded=(await wait(a,"hero"))["data"]
            assert refunded["coin"]==refunded["life"]["coin"]==10
            assert (await wait(a,"plaza"))["pulse"][0]==[2,2,0,0]
            await asyncio.sleep(.36)
            await bid(a,2,4)
            await asyncio.sleep(.42)
            await send(a,t="social",op="route",zone=1)
            refunded=(await wait(a,"hero"))["data"]
            assert refunded["coin"]==refunded["life"]["coin"]==10
            print("TWO CLIENTS, EXPIRED EVENT, SHARED TALLY, ESCROW, REFUND AND REPLAY PASS")
        finally:
            for w in players:await w.close()
            server.terminate()
            server.wait()
asyncio.run(test())
