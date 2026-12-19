from migrate8 import login,send,wait
import asyncio, os, subprocess, tempfile, secrets

async def trade():
    owner=secrets.token_hex(32)
    buyer=secrets.token_hex(32)
    with tempfile.TemporaryDirectory() as home:
        for n in range(3):
            process=subprocess.Popen(['godot','--headless','-s','servidor/server.gd'],env=dict(os.environ,XDG_DATA_HOME=home))
            try:
                await asyncio.sleep(1)
                assert process.poll() is None
                if n==0:
                    a,_=await login(owner)
                    await send(a,t='market',op='sell',i=0,price=4)
                    tok=(await wait(a,'hero'))['data']['listing']['token']
                    await a.close()
                if n==1:
                    b,h=await login(buyer)
                    await send(b,t='market',op='view',i=0)
                    assert (await wait(b,'market'))['rows'][0][3]==tok
                    await asyncio.sleep(.5)
                    await send(b,t='market',op='accept',i=0,token=tok)
                    h=(await wait(b,'hero'))['data']
                    assert h['coin']==6 and h['life']['herb']==3
                    await asyncio.sleep(.5)
                    await send(b,t='market',op='accept',i=0,token=tok)
                    assert 'oferta' in (await wait(b,'notice'))['msg']
                    await b.close()
                if n==2:
                    a,h=await login(owner)
                    assert h['coin']==13 and h['life']['herb']==1 and 'listing' not in h
                    await a.close()
                    print('OFFLINE TRADE PASS')
            finally:
                process.terminate()
                process.wait()
asyncio.run(trade())
