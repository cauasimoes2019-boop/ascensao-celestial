import asyncio,json,os,tempfile,secrets,subprocess,websockets
home=tempfile.TemporaryDirectory()
def start():
 return subprocess.Popen(['godot','--headless','-s','servidor/server.gd'],env=dict(os.environ,XDG_DATA_HOME=home.name))
async def recv(w,t):
 while True:
  m=json.loads(await asyncio.wait_for(w.recv(),3))
  if m['t']=='ping':await send(w,t='pong')
  if m['t']==t:return m
async def send(w,**m):await w.send(json.dumps(m))
async def connect(ticket):
 w=await websockets.connect('ws://127.0.0.1:8855')
 await send(w,t='auth',ticket=ticket,v=700)
 h=await recv(w,'hero')
 await recv(w,'hi')
 return w,h['data']
async def main():
 token=secrets.token_hex(32)
 for n in range(2):
  p=start()
  try:
   await asyncio.sleep(1)
   a,h=await connect(token)
   if n:
    await send(a,t='social',op='enter')
    while (await recv(a,'plaza'))['left']>0:pass
    await a.close()
    await asyncio.sleep(.6)
    a,h=await connect(token)
    assert h['coin']==8 and h['ore']==5
    print('AUCTION SETTLED ONCE AFTER RESTART')
   else:
    await send(a,t='social',op='enter')
    await send(a,t='social',op='bid',price=0)
    assert (await recv(a,'hero'))['data']['coin']==8
   await a.close()
  finally:p.terminate();p.wait()
asyncio.run(main())
