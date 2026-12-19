import asyncio, hashlib, json, os, secrets, subprocess, tempfile, websockets

async def send(ws, **data):
    await ws.send(json.dumps(data))

async def wait(ws, event):
    async with asyncio.timeout(5):
        while True:
            msg=json.loads(await ws.recv())
            if msg['t']==event:
                return msg

async def login(token, version=800, recover=False):
    ws=await websockets.connect('ws://127.0.0.1:8855')
    await send(ws,t='auth',ticket=token,v=version,recover=recover)
    hero=(await wait(ws,'hero'))['data']
    await wait(ws,'hi')
    return ws,hero

async def check():
    token=secrets.token_hex(32)
    backup=secrets.token_hex(32)
    with tempfile.TemporaryDirectory() as home:
        for run in range(3):
            p=subprocess.Popen(['godot','--headless','-s','servidor/server.gd'],env=dict(os.environ,XDG_DATA_HOME=home))
            try:
                await asyncio.sleep(.8)
                assert p.poll() is None
                if run==0:
                    w,old=await login(token,700)
                    await send(w,t='backup',digest=hashlib.sha256(backup.encode()).hexdigest())
                    await wait(w,'backup')
                    await w.close()
                    continue
                w,h=await login(backup if run==2 else token,recover=run==2)
                assert all(h[k]==old[k] for k in ['root','elements','coin','level','weapon'])
                if run==2:
                    assert h['alias']=='Caua' and h['talent']==birth and h['ore']==1
                    await w.close()
                    print('RECOVERY AFTER RESTART PASS')
                    continue
                birth=h['talent']
                try:
                    await login(backup,recover=True)
                    raise AssertionError('duplicate account')
                except websockets.exceptions.ConnectionClosed: pass
                await send(w,t='name',name='Caua')
                assert (await wait(w,'hero'))['data']['alias']=='Caua'
                b,_=await login(secrets.token_hex(32))
                await send(b,t='name',name='cauA')
                assert 'usado' in (await wait(b,'notice'))['msg']
                await asyncio.sleep(.6)
                await send(w,t='life',op='daily',coin=99999,level=89)
                h=(await wait(w,'hero'))['data']
                assert h['ore']==1 and h['coin']==10 and h['level']==0
                await send(w,t='social',op='enter')
                row=(await wait(w,'plaza'))['list'][0]
                await send(w,t='social',op='move',x=1,y=0,jump=True,roll=True)
                after=(await wait(w,'plaza'))['list'][0]
                assert after[2]>row[2] and after[14]>0
                await w.close()
                await b.close()
                print('MIGRATION, SINGLE SESSION, NAME, MOVEMENT PASS')
            finally:
                p.terminate()
                p.wait()
if __name__=="__main__":asyncio.run(check())
