"""Three clients for the visual test. Only targets localhost."""
import asyncio
from networkG import Peer
async def run():
    squad=[]
    for name in ["Orvalho","Chama","Vento"]:
        b=await Peer().connect()
        squad.append(b)
        await b.send(t="name",name=name)
        await b.until(lambda:"alias" in b.hero)
    for _ in range(6):
        for b,(x,y) in zip(squad,[(.84,-.51),(-.63,-.75),(.05,-.98)]):
            await b.social("move",x=x,y=y)
        await asyncio.sleep(.19)
    while True:
        await asyncio.sleep(.4)
        for b in squad:
            inv=b.events.get("circle",{}).get("inv",[])
            if inv and inv[2]=="group":await b.circle("accept",nonce=inv[0])
asyncio.run(run())
