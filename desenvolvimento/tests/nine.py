import asyncio, hashlib, os, pathlib, secrets, subprocess, sys, tempfile
from migrate8 import login, send, wait

async def nine(w,op,event='hero',**kw):
    await asyncio.sleep(.36)
    await send(w,t='nine',op=op,**kw)
    return await wait(w,event)

async def run():
    prev=pathlib.Path(sys.argv[1]).resolve()
    curr=pathlib.Path(__file__).resolve().parents[1]
    ta,tb,tc,backup=[secrets.token_hex(32) for _ in range(4)]
    with tempfile.TemporaryDirectory() as home:
        for step,folder in enumerate([prev,curr,curr]):
            p=subprocess.Popen(['godot','--headless','--path',str(folder),'-s','servidor/server.gd'],env=dict(os.environ,XDG_DATA_HOME=home))
            try:
                await asyncio.sleep(.85)
                assert p.poll() is None
                a,h=await login(backup if step else ta,recover=bool(step))
                if step==0:
                    assert 'asc' not in h
                    await send(a,t='name',name='Lua')
                    await wait(a,'hero')
                    await asyncio.sleep(.6)
                    await send(a,t='life',op='daily')
                    await wait(a,'hero')
                    await asyncio.sleep(.3)
                    await send(a,t='life',op='gather')
                    snapshot=(await wait(a,'hero'))['data']
                    await asyncio.sleep(.35)
                    await send(a,t='backup',digest=hashlib.sha256(backup.encode()).hexdigest())
                    await wait(a,'backup')
                    await a.close()
                    continue
                b,hb=await login(tb)
                if step==2:
                    assert hb['asc']['bag']==[item] and not h['asc']['bag']
                    assert h['coin']==balance+4 and hb['coin']==6
                    await a.close();await b.close()
                    print('0.8 → 0.9 RECOVERY, PRIVATE SALE, REPLAY AND RESTART PASS')
                    continue
                for k,v in snapshot.items():
                    if k not in ['qi','carry','since']:assert h[k]==v,k
                assert h['qi']>=snapshot['qi']
                await send(b,t='name',name='Sol')
                await wait(b,'hero')
                c,_=await login(tc)
                await send(a,t='social',op='enter')
                await send(a,t='social',op='travel')
                for _ in range(13):
                    await send(a,t='social',op='strike')
                    await asyncio.sleep(.63)
                prize=(await wait(a,'hero'))['data']
                balance=prize['coin']
                assert balance==snapshot['coin']+7 and prize['ore']==3
                await send(a,t='social',op='leave')
                item=(await nine(a,'craft'))['data']['asc']['bag'][0]
                await nine(a,'sell',id=item['id'],price=4,to='Sol')
                await a.close()
                assert not (await nine(c,'view','relics'))['rows']
                ad=(await nine(b,'view','relics'))['rows'][0]
                await nine(c,'buy','notice',id=ad[3])
                assert (await nine(b,'buy',id=ad[3]))['data']['asc']['bag']==[item]
                await nine(b,'buy','notice',id=ad[3])
                await b.close();await c.close()
            finally:
                p.terminate();p.wait()
asyncio.run(asyncio.wait_for(run(),50))
