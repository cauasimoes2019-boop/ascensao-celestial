"""Scratch-only protocol test. Supply matching 0.12 and 0.13-G project roots."""
import asyncio, os, secrets, subprocess, sys, tempfile, websockets
from migrate8 import wait, send

async def exercise(previous,build):
    token=secrets.token_hex(32)
    with tempfile.TemporaryDirectory() as folder:
        for step,project in enumerate((previous, ".", ".")):
            env=dict(os.environ,XDG_DATA_HOME=folder)
            env.pop("JADE_DEPLOY",None)
            proc=subprocess.Popen(["godot","--headless","--path",project,"-s","servidor/server.gd"],env=env)
            try:
                await asyncio.sleep(1.3)
                assert proc.poll() is None
                async with websockets.connect("ws://127.0.0.1:8855") as w:
                    await send(w,t="auth",ticket=token,v=800,build=1308 if step else build)
                    hero=(await wait(w,"hero"))["data"]
                    await wait(w,"hi")
                    if step:
                        for key,val in old.items():
                            if key not in ("qi","carry","since"):assert hero[key]==val,key
                        assert hero["qi"]>=old["qi"]
                    if step==0:
                        await send(w,t="name",name="Aurora")
                        await wait(w,"hero")
                        await asyncio.sleep(.61)
                        await send(w,t="life",op="meditate",i=0)
                        await wait(w,"hero")
                        await asyncio.sleep(.32)
                        await send(w,t="action",action="weapon")
                        old=(await wait(w,"hero"))["data"]
                        assert old["weapon"]==1
                    elif step==1:
                        assert hero["guild"]["school"]==-1 and hero["guild"]["xp"]==[0]*9
                        assert hero["living"]["rep"]==0
                        assert hero["martial"]["weapon"]==old.get("martial",old)["weapon"]
                        await send(w,t="social",op="enter")
                        for op,idx in [("arm",12),("bind",99),("arm",11),("bind",4)]:
                            await send(w,t="social",op=op,index=idx,slot=1)
                            await asyncio.sleep(.35)
                        armed=(await wait(w,"hero"))["data"]
                        assert armed["martial"]["weapon"]==11 and armed["martial"]["slots"]==[0,1,2,3]
                        old=(await wait(w,"hero"))["data"]
                        assert old["weapon"]==1 and old["martial"]["slots"]==[0,4,2,3]
                        await asyncio.sleep(.35)
                        pulse=(await wait(w,"plaza"))["pulse"]
                        assert pulse
                        for npc in [9, 5, 0, 0]:
                            await send(w,t="social",op="pulse",epoch=pulse[0][0],zone=0,npc=npc,choice=0)
                            await asyncio.sleep(.36)
                        old=(await wait(w,"hero"))["data"]
                        assert old["living"]["rep"]==1 and len(old["living"]["friends"])==1
                        frame=await wait(w,"plaza")
                        epoch=int(frame["field"][0])//300
                        for seq,action in [(9,"work"),(0,"work"),(0,"work"),(1,"trial")]:
                            await send(w,t="social",op="guild",action=action,i=0,zone=0,seq=seq,epoch=epoch)
                            await asyncio.sleep(.3)
                        made=(await wait(w,"hero"))["data"]
                        assert made["guild"]["xp"][0]==1
                        old=(await wait(w,"hero"))["data"]
                        assert old["guild"]["trial"]==0 and old["guild"]["seq"]==2
                    else:
                        assert hero["alias"]=="Aurora" and hero["martial"]["weapon"]==11
                        print(build,"→ 1308, LEGACY FIELDS, ARMORY, CRAFT, TRIAL, REPLAY, RESTART PASS")
            finally:
                proc.terminate()
                proc.wait()
for version,path in zip([1200,1307],sys.argv[1:],strict=True):
    asyncio.run(exercise(path,version))
