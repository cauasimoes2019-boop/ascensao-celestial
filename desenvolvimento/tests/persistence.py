import asyncio,json,os,tempfile,secrets,subprocess,websockets
home=tempfile.TemporaryDirectory()
def start():
 return subprocess.Popen(['godot','--headless','-s','servidor/server.gd'],env=dict(os.environ,XDG_DATA_HOME=home.name))
async def recv(w,t):
 while True:
  m=json.loads(await asyncio.wait_for(w.recv(),3))
  if m['t']==t:return m
async def send(w,**m):await w.send(json.dumps(m))
async def connect(ticket):
 w=await websockets.connect('ws://127.0.0.1:8855')
 await send(w,t='auth',ticket=ticket,v=700)
 h=await recv(w,'hero')
 await recv(w,'hi')
 return w,h['data']
async def test():
 token=secrets.token_hex(32)
 for n in range(2):
  p=start()
  try:
   await asyncio.sleep(.8)
   a,h=await connect(token)
   if n:
    assert h==saved and h['weapon']==1 and h['coin']==10 and len(h['friends'])==1
    print('RESTART PASS')
    await a.close()
    return
   b,_=await connect(secrets.token_hex(32))
   await send(a,t='action',action='weapon',coin=10000)
   assert (await recv(a,'hero'))['data']['coin']==10
   for w in [a,b]:await send(w,t='social',op='enter')
   i=(await recv(b,'plaza'))['id']
   await send(a,t='social',op='group',to=i)
   await send(a,t='social',op='friend',to=i)
   saved=(await recv(a,'hero'))['data']
   await send(a,t='social',op='chat',channel='Grupo',text='Teste')
   assert 'Teste' in (await recv(b,'chat'))['line']
   await send(a,t='social',op='walk',dir='right')
   assert len((await recv(a,'plaza'))['list'])==2
   print('GROUP CHAT PASS')
   await a.close();await b.close()
  finally:p.terminate();p.wait()
asyncio.run(test())
