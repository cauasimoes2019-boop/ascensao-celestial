"""0.9 to 0.10, restart, onboarding, no duplicate rewards and direct travel."""
from migrate8 import send,wait
import asyncio,secrets,tempfile,os,subprocess,websockets,sys,time
async def act(w,op,**kw):
    await asyncio.sleep(.35)
    await send(w,t='social',op=op,**kw)
async def hero(w):
    return (await wait(w,'hero'))['data']
async def main():
    token=secrets.token_hex(32)
    with tempfile.TemporaryDirectory() as home:
        for step,path in enumerate((sys.argv[1],'.','.')):
            p=subprocess.Popen(['godot','--headless','--path',path,'-s','servidor/server.gd'],env=dict(os.environ,XDG_DATA_HOME=home))
            try:
                await asyncio.sleep(.85)
                assert p.poll() is None
                async with websockets.connect('ws://127.0.0.1:8855',max_queue=128) as w:
                    await send(w,t='auth',v=800,build=1000,ticket=token)
                    h=await hero(w)
                    await wait(w,'hi')
                    if step==0:
                        assert 'trail' not in h
                        await send(w,t='life',op='daily')
                        await hero(w)
                        await asyncio.sleep(.3)
                        await send(w,t='nine',op='learn',i=2)
                        before=await hero(w)
                        assert before['asc']['arts'][2]==1
                        continue
                    if step==2:
                        assert h['trail']==saved and saved['hidden'] and saved['blessing']
                        await act(w,'enter')
                        assert (await wait(w,'plaza'))['list'][0][10]==9
                        print('0.9 SAVE, TUTORIAL, BLESSING, MAP, SHRINE AND RESTART PASS')
                        continue
                    for k,v in before.items():
                        if k not in ['qi','since','carry']:assert h[k]==v,k
                    assert h['qi']>=before['qi']
                    await act(w,'enter')
                    await act(w,'bless')
                    assert 'Vença' in (await wait(w,'notice'))['msg']
                    await act(w,'move',x=.75,y=0)
                    assert (await hero(w))['trail']['step']==1
                    await act(w,'route',zone=1)
                    assert (await hero(w))['trail']['step']==2
                    await act(w,'shrine')
                    assert 'Aproxime' in (await wait(w,'notice'))['msg']
                    for i in range(12):
                        await send(w,t='social',op='strike')
                        await asyncio.sleep(.63)
                    prize=await hero(w)
                    assert prize['trail']['step']==3 and prize['trail']['kills']==1
                    await wait(w,'notice')
                    await act(w,'bless')
                    boosted=await hero(w)
                    assert boosted['qi']==min(prize['cap'],prize['qi']+25) and boosted['trail']['step']==4
                    await wait(w,'notice')
                    await act(w,'bless')
                    assert 'Vença' in (await wait(w,'notice'))['msg']
                    for _ in range(9):
                        await send(w,t='social',op='move',x=.63,y=-.77)
                        await asyncio.sleep(.20)
                    await send(w,t='social',op='move',x=0,y=0)
                    await act(w,'shrine')
                    assert (await hero(w))['trail']['seals']==1
                    await wait(w,'notice')
                    await act(w,'shrine')
                    assert 'visitado' in (await wait(w,'notice'))['msg']
                    for z in [10,-1,2.5,0,8,2,7,3,6,4,5,9]:
                        await act(w,'route',zone=z)
                        if 0<=z<10 and isinstance(z,int):assert (await hero(w))['trail']['zone']==z
                    await act(w,'guide')
                    saved=(await hero(w))['trail']
            finally:
                p.terminate();p.wait()
asyncio.run(asyncio.wait_for(main(),55))
