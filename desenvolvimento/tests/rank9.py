import sys
from migrate8 import *
async def rank():
    a,_=await login(secrets.token_hex(32))
    b,_=await login(secrets.token_hex(32))
    for w in (a,b):await send(w,t='queue',mode='rank')
    for w in (a,b):await wait(w,'start')
    print('RANK MATCH PASS')
    for w in (a,b):await w.close()
with tempfile.TemporaryDirectory() as home:
    p=subprocess.Popen(['godot','--headless','-s','servidor/server.gd'],env=dict(os.environ,XDG_DATA_HOME=home))
    try:
        import time
        time.sleep(.85)
        assert p.poll() is None
        asyncio.run(rank())
    finally:p.terminate();p.wait()
