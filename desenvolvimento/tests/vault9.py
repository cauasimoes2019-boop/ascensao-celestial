import asyncio,json,math,secrets,os,subprocess,tempfile,websockets
async def run():
    async with websockets.connect('ws://127.0.0.1:8855') as w:
        async def send(**d):await w.send(json.dumps(d))
        await send(t='auth',v=800,ticket=secrets.token_hex(32))
        async for event in w:
            m=json.loads(event)
            if m['t']=='hi':await send(t='life',op='vault',i=0)
            if m['t']=='hero':hero=m['data']
            if m['t']=='state':
                a,b=m['f']
                x,y=[v-u for u,v in zip(a['p'],b['p'])]
                d=math.hypot(x,y)
                await send(t='move',x=x/d if d>1.4 else 0,y=y/d if d>1.4 else 0,b=5 if d<2.5 else 0)
                if d<3:await send(t='cast',i=2)
                if m['end']>=0:
                    assert m['end']==0 and hero['wins']==1 and hero['coin']==14 and hero['asc']['depth']==[1,0,0]
                    print('VAULT WIN PASS')
                    return
with tempfile.TemporaryDirectory() as home:
    p=subprocess.Popen(['godot','--headless','-s','servidor/server.gd'],env=dict(os.environ,XDG_DATA_HOME=home))
    try:
        import time
        time.sleep(1)
        assert p.poll() is None
        asyncio.run(asyncio.wait_for(run(),25))
    finally:p.terminate();p.wait()
