"""Exercise directed offers on a disposable server with three independent accounts."""
import asyncio, os, secrets, subprocess, tempfile, websockets
from migrate8 import wait, send

async def login(token):
    w=await websockets.connect("ws://127.0.0.1:8855")
    await send(w,t="auth",ticket=token,v=800,build=1306)
    hero=(await wait(w,"hero"))["data"]
    await wait(w,"hi")
    return w,hero

async def market(w,op,token="",price=6):
    await send(w,t="market",op=op,i=0,token=token,price=price)

async def exercise():
    keys=[secrets.token_hex(32) for _ in range(3)]
    with tempfile.TemporaryDirectory() as folder:
        env=dict(os.environ,XDG_DATA_HOME=folder)
        env.pop("JADE_DEPLOY",None)
        for step in range(3):
            proc=subprocess.Popen(["godot","--headless","-s","servidor/server.gd"],env=env)
            try:
                await asyncio.sleep(1.4)
                assert proc.poll() is None
                a,seller=await login(keys[0])
                b,buyer=await login(keys[1])
                c,_=await login(keys[2])
                if step==0:
                    await market(a,"sell")
                    original=(await wait(a,"hero"))["data"]["listing"]["token"]
                    await market(b,"counter",original,4)
                    reserve=(await wait(b,"hero"))["data"]
                    assert reserve["coin"]==6 and reserve["listing"]["reply"]==original
                    reply=reserve["listing"]["token"]
                elif step==1:
                    await market(c,"view")
                    rows=(await wait(c,"market"))["rows"]
                    assert len(rows)==1 and rows[0][3]==original
                    await market(c,"accept",reply)
                    assert "oferta" in (await wait(c,"notice"))["msg"]
                    await market(a,"view")
                    assert (await wait(a,"market"))["rows"][0][3]==reply
                    await market(a,"accept",reply)
                    assert (await wait(a,"hero"))["data"]["coin"]==13
                    assert (await wait(b,"hero"))["data"]["life"]["herb"]==3
                    await asyncio.sleep(.5)
                    await market(a,"accept",reply)
                    assert "oferta" in (await wait(a,"notice"))["msg"]
                else:
                    assert "listing" not in buyer and "listing" not in seller
                    assert buyer["coin"]==6 and seller["coin"]==13
                    assert buyer["life"]["herb"]==3 and seller["life"]["herb"]==1
                    print("3 ACCOUNTS, PRIVATE COUNTER, ESCROW, TAX, REPLAY, TWO RESTARTS PASS")
                for w in (a,b,c):await w.close()
            finally:
                proc.terminate()
                proc.wait()
if __name__=="__main__":asyncio.run(exercise())
