"""Real loopback WebSockets, isolated profiles and a second test directory."""
import asyncio, json, os, secrets, subprocess, tempfile, time
from pathlib import Path
import websockets

class Peer:
    def __init__(self, token=None):
        self.key=token or secrets.token_hex(32)
        self.events={}
        self.frame={}
        self.samples=[]
        self.chat=[]
    async def send(self,**payload):
        await self.ws.send(json.dumps(payload))
    async def social(self,op,**kw):
        await self.send(t="social",op=op,**kw)
    async def circle(self,cmd,who=None,**kw):
        await asyncio.sleep(.14)
        await self.social("circle",cmd=cmd,to=who.id if who else -1,**kw)
    async def read(self):
        async for packet in self.ws:
            m=json.loads(packet)
            event=m["t"]
            if event=="ping":
                await self.send(t="pong")
            elif event=="plaza":
                self.frame=m
                self.samples.append(time.monotonic())
            elif event=="hero":self.hero=m["data"]
            elif event=="chat":self.chat.append(m["line"])
            self.events[event]=m
    async def until(self,check,seconds=5):
        async with asyncio.timeout(seconds):
            while not check():
                if self.task.done():
                    await self.task
                    raise RuntimeError("connection closed")
                await asyncio.sleep(.025)
    async def connect(self):
        self.ws=await websockets.connect("ws://127.0.0.1:"+os.getenv("JADE_TEST_PORT","8855"))
        self.task=asyncio.create_task(self.read())
        await self.send(t="auth",v=800,build=1307,ticket=self.key)
        await self.until(lambda:"hi" in self.events)
        await self.social("enter")
        await self.until(lambda:self.frame)
        self.id=self.frame["id"]
        return self
    def row(self):
        return next(r for r in self.frame["list"] if r[0]==self.id)
    async def close(self):
        await self.ws.close()
        await self.task
    async def invite(self,b,kind):
        await self.circle(kind,b)
        await b.until(lambda:b.events.get("circle",{}).get("inv",[]) and b.events["circle"]["inv"][2]==kind)
        nonce=b.events["circle"]["inv"][0]
        await b.circle("accept",nonce=nonce+1)
        assert not b.row()[6] if kind=="group" else True
        await b.circle("accept",nonce=nonce)
        return nonce

async def social_test(folder,extra):
    a,b,c=[await Peer().connect() for _ in range(3)]
    await a.circle("inspect",b)
    await a.until(lambda:"inspect" in a.events)
    assert a.events["inspect"]["info"][10]==b.hero["circle"]["uid"]
    await a.invite(b,"friend")
    await a.until(lambda:len(a.hero["circle"]["friends"])==1)
    assert a.hero["circle"]["uid"] in b.hero["circle"]["friends"]
    await asyncio.sleep(1.6)
    nonce=await a.invite(b,"group")
    await b.until(lambda:b.row()[6] and a.row()[6]==b.row()[6])
    await b.circle("accept",nonce=nonce)
    await a.social("chat",channel="Grupo",text="grupo confidencial")
    await b.until(lambda:b.chat)
    assert not c.chat
    await asyncio.sleep(1.3)
    await a.social("chat",channel="Privado",to=b.id,text="só nós")
    await b.until(lambda:len(b.chat)==2)
    assert not c.chat
    for peer in [a,b]:await peer.social("route",zone=1)
    await a.until(lambda:a.row()[10]==1 and len(a.frame["list"])==2)
    await c.until(lambda:len(c.frame["list"])==1)
    await a.social("move",x=999,y=0,run=True)
    await asyncio.sleep(.38)
    assert a.row()[2]==5.5
    await a.social("art",slot=3)
    await b.until(lambda:any(r[0]==a.id and r[27]==3 for r in b.frame["list"]))
    async with asyncio.timeout(9):
        while a.frame["encounter"][0]>0:
            for peer in (a,b):await peer.social("strike",damage=999999)
            await asyncio.sleep(.46)
    await a.until(lambda:a.hero["circle"]["partners"]==1)
    assert b.hero["circle"]["partners"]==1 and a.hero["wins"]==b.hero["wins"]==1
    assert len(a.hero["circle"]["log"])>=2 and c.hero["wins"]==0
    await b.social("move",x=1,y=0)
    await asyncio.sleep(.42)
    pos,team=b.row()[2],b.row()[6]
    await b.close()
    await asyncio.sleep(.3)
    b=await Peer(b.key).connect()
    assert abs(b.row()[2]-pos)<.15 and b.row()[6]==team and b.row()[10]==1
    await b.circle("flag")
    await asyncio.sleep(.25)
    assert not b.row()[11]
    await b.circle("exit")
    await b.until(lambda:not b.row()[6])
    await a.invite(b,"duel")
    await b.until(lambda:"start" in b.events)
    assert "start" not in c.events
    await a.close()
    await b.until(lambda:"state" in b.events and b.events["state"]["end"]>=0)
    assert b.hero["karma"]==0
    for peer in [b,c]:await peer.close()
    copies=list(Path(extra).glob("jade-*.cfg"))
    local=list(Path(folder).rglob("jade-*.cfg"))
    assert copies and local and copies[0].read_bytes()==local[0].read_bytes()
    print("INSPECTION, FRIENDSHIP, GROUP, REPLAY, CHAT, MOVEMENT, SKILL, JOINT KILL, RETURN, DUEL, TWO COPIES PASS",flush=True)

async def load():
    peers=await asyncio.gather(*(Peer().connect() for _ in range(32)))
    await asyncio.sleep(.6)
    for player in peers:player.samples.clear()
    start=time.monotonic()
    for t in range(50):
        await asyncio.gather(*(p.social("move",x=(1 if t%20<10 else -1),y=0,seq=t) for p in peers))
        await asyncio.sleep(.1)
    elapsed=time.monotonic()-start
    counts=[len(p.samples) for p in peers]
    assert all(p.row() and len(p.frame["list"])<=16 for p in peers)
    assert min(counts)>20
    print("32 SOCKETS, %.2f s, MIN %d MAX %d FRAMES, 16 VISIBLE PASS"%(elapsed,min(counts),max(counts)),flush=True)
    await asyncio.gather(*(p.close() for p in peers))

async def main():
    for test in [social_test,load]:
        with tempfile.TemporaryDirectory() as home,tempfile.TemporaryDirectory() as extra:
            env=dict(os.environ,XDG_DATA_HOME=home,JADE_BACKUP_DIR=extra)
            env.pop("JADE_DEPLOY",None)
            proc=subprocess.Popen(["godot","--headless","-s","servidor/server.gd"],env=env)
            try:
                await asyncio.sleep(1.5)
                assert proc.poll() is None
                if test==load:await load()
                else:await social_test(home,extra)
            finally:
                proc.terminate()
                proc.wait()
if __name__=="__main__":asyncio.run(main())
