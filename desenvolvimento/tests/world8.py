from migrate8 import login,send,wait
import asyncio,os,subprocess,tempfile,secrets
async def world():
    a,_=await login(secrets.token_hex(32))
    b,_=await login(secrets.token_hex(32))
    for w in [a,b]:
        await send(w,t='social',op='enter')
        await send(w,t='social',op='travel')
    for i in range(12):
        for w in [a,b]:
            await send(w,t='social',op='strike')
        await asyncio.sleep(.7)
        if i==6:break
    for w in [a,b]:
        h=(await wait(w,'hero'))['data']
        assert h['coin']==17 and h['ore']==1
        assert "Fera vencida" in (await wait(w,"notice"))["msg"]
    await send(a,t='life',op='gather')
    h=(await wait(a,'hero'))['data']
    assert h['ore']==2
    await send(b,t='life',op='gather')
    assert 'renovação' in (await wait(b,'notice'))['msg']
    for w in [a,b]:await w.close()
    print('TWO PLAYERS SHARED ENCOUNTER PASS')
with tempfile.TemporaryDirectory() as home:
    p=subprocess.Popen(['godot','--headless','-s','servidor/server.gd'],env=dict(os.environ,XDG_DATA_HOME=home))
    try:
        import time
        time.sleep(1)
        assert p.poll() is None
        asyncio.run(asyncio.wait_for(world(),25))
    finally:p.terminate();p.wait()
