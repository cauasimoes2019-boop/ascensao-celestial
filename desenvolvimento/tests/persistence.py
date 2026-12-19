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
    assert h==saved and h['weapon']==1 and h['coin']==6 and len(h['friends'])==1
    print('RESTART PASS')
    await a.close()
    return
   b,_=await connect(secrets.token_hex(32))
   await send(a,t='action',action='weapon',coin=10000)
   assert (await recv(a,'hero'))['data']['coin']==10
   for w in [a,b]:await send(w,t='social',op='enter')
   i=(await recv(b,'plaza'))['id']
   await send(a,t='social',op='group',to=i)
   await asyncio.sleep(.2)
   await send(a,t='social',op='friend',to=i)
   saved=(await recv(a,'hero'))['data']
   await send(a,t='social',op='chat',channel='Grupo',text='Teste')
   assert 'Teste' in (await recv(b,'chat'))['line']
   await send(a,t='social',op='walk',dir='right')
   assert len((await recv(a,'plaza'))['list'])==2
   print('GROUP CHAT PASS')
   await send(b,t='social',op='mine')
   assert (await recv(b,'hero'))['data']['ore']==1
   await asyncio.sleep(.2)
   await send(b,t='social',op='offer')
   offer=(await recv(b,'hero'))['data']['offer']
   assert offer
   await asyncio.sleep(.2)
   for _ in range(2):await send(a,t='social',op='buy',to=i,offer=offer)
   saved=(await recv(a,'hero'))['data']
   assert saved['coin']==6 and saved['ore']==1
   assert (await recv(b,'hero'))['data']['coin']==13
   print('TRADE PASS')
   await a.close();await b.close()
  finally:p.terminate();p.wait()
async def teams():
 p=start()
 try:
  await asyncio.sleep(.7)
  for n in (2,3):
   peers=[]
   for i in range(2*n):
    w,_=await connect(secrets.token_hex(32))
    peers.append(w)
    await send(w,t='queue',mode='duo' if n==2 else 'trio')
   for i,w in enumerate(peers):
    assert (await recv(w,'start'))['seat']==i//n
   for w in peers[n:]:await w.close()
   for w in peers[:n]:
    while True:
     z=await recv(w,'state')
     if z['end']>=0:break
    assert z['end']==0 and z['team']==[n,0]
    await w.close()
   print(n,'TEAM DISCONNECT PASS')
 finally:p.terminate();p.wait()
asyncio.run(test())
asyncio.run(teams())

async def extra():
 import hashlib
 p=start()
 try:
  await asyncio.sleep(.8)
  token=secrets.token_hex(32)
  backup=secrets.token_hex(32)
  a,h=await connect(token)
  await send(a,t='backup',digest=hashlib.sha256(backup.encode()).hexdigest())
  await recv(a,'backup')
  await a.close()
  await asyncio.sleep(.4)
  a=await websockets.connect('ws://127.0.0.1:8855')
  await send(a,t='auth',ticket=backup,v=700,recover=True)
  assert (await recv(a,'hero'))['data']==h
  await recv(a,'hi')
  print('RECOVERY PASS')
  b,_=await connect(secrets.token_hex(32))
  for w in (a,b):await send(w,t='social',op='enter')
  ident=(await recv(b,'plaza'))['id']
  await send(a,t='social',op='bid',price=0)
  assert (await recv(a,'hero'))['data']['coin']==8
  await send(b,t='social',op='bid',price=2)
  assert (await recv(b,'hero'))['data']['coin']==6
  assert (await recv(a,'hero'))['data']['coin']==10
  print('BID REFUND PASS')
  for w in (a,b):await send(w,t='social',op='wild')
  await asyncio.sleep(.5)
  await send(a,t='social',op='challenge',to=ident)
  assert (await recv(a,'start'))['seat']==0
  await b.close()
  assert (await recv(a,'hero'))['data']['karma']==-1
  await a.close()
  print('WILD PASS')
 finally:p.terminate();p.wait()
asyncio.run(extra())
