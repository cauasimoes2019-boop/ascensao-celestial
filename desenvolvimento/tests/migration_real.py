"""Use actual 0.7 server checkout, then the 0.8 server over the same isolated save."""
import asyncio, hashlib, json, os, pathlib, secrets, subprocess, sys, tempfile
import websockets

async def event(ws, name):
    async with asyncio.timeout(8):
        while True:
            msg=json.loads(await ws.recv())
            if msg['t']==name:
                return msg

async def auth(ticket, version, recover=False):
    ws=await websockets.connect('ws://127.0.0.1:8855')
    await ws.send(json.dumps(dict(t='auth',ticket=ticket,v=version,recover=recover)))
    hero=(await event(ws,'hero'))['data']
    await event(ws,'hi')
    return ws,hero

async def main():
    old_path=pathlib.Path(sys.argv[1]).resolve()
    new_path=pathlib.Path(__file__).resolve().parents[1]
    ticket=secrets.token_hex(32)
    backup=secrets.token_hex(32)
    with tempfile.TemporaryDirectory() as home:
        snapshot=None
        for version,path in ((700,old_path),(800,new_path),(800,new_path)):
            p=subprocess.Popen(['godot','--headless','--path',str(path),'-s','servidor/server.gd'],env=dict(os.environ,XDG_DATA_HOME=home))
            try:
                await asyncio.sleep(1)
                assert p.poll() is None
                ws,hero=await auth(ticket if version==700 else backup,version,version==800)
                if version==700:
                    await ws.send(json.dumps(dict(t='action',action='weapon')))
                    hero=(await event(ws,'hero'))['data']
                    await asyncio.sleep(2.1)
                    await ws.send(json.dumps(dict(t='backup',digest=hashlib.sha256(backup.encode()).hexdigest())))
                    await event(ws,'backup')
                    snapshot=hero
                else:
                    assert all(hero[k]==v for k,v in snapshot.items()), [(k,v,hero.get(k)) for k,v in snapshot.items() if hero.get(k)!=v]
                    assert 'life' in hero and 'talent' in hero
                await ws.close()
            finally:
                p.terminate()
                p.wait()
        print('REAL 0.7 → 0.8 → RESTART: ALL ORIGINAL HERO FIELDS PRESERVED')
if __name__=='__main__': asyncio.run(main())
