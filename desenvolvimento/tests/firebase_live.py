"""Opt-in integration test. Creates one disposable Firebase user and deletes it.
Set JADE_FIREBASE_WEB_KEY and JADE_FIREBASE_PROJECT in the environment.
Run from the Godot server project directory with port 8855 free.
No verification email is sent.
"""
import asyncio
import json
import os
import secrets
import subprocess
import tempfile
import urllib.error
import urllib.request
import websockets

KEY = os.environ["JADE_FIREBASE_WEB_KEY"]
PROJECT = os.environ["JADE_FIREBASE_PROJECT"]

def call(endpoint, body):
    url = "https://identitytoolkit.googleapis.com/v1/accounts:" + endpoint + "?key=" + KEY
    req = urllib.request.Request(url, data=json.dumps(body).encode(), headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=15) as r:
            return json.load(r)
    except urllib.error.HTTPError as e:
        raise RuntimeError(json.load(e).get("error", {}).get("message", "HTTP error")) from None

async def server_check(token):
    with tempfile.TemporaryDirectory() as home:
        process = subprocess.Popen(["godot", "--headless", "-s", "servidor/server.gd"],
            env=dict(os.environ, XDG_DATA_HOME=home))
        try:
            await asyncio.sleep(1.2)
            async with websockets.connect("ws://127.0.0.1:8855") as ws:
                async def receive(kind):
                    async with asyncio.timeout(18):
                        while True:
                            msg = json.loads(await ws.recv())
                            if msg["t"] == "ping":
                                await ws.send('{"t":"pong"}')
                            if msg["t"] == kind:
                                return msg
                await ws.send(json.dumps({"t": "auth", "v": 800, "ticket": secrets.token_hex(32)}))
                assert (await receive("hi"))["api"] == KEY
                await ws.send(json.dumps({"t": "identity", "token": token, "link": True}))
                response = await receive("identity")
                assert "device" not in response and not response.get("linked", False)
                assert "verificação" in response.get("msg", "")
                print("LIVE SERVER UNVERIFIED ACCOUNT REJECTION PASS")
        finally:
            process.terminate()
            process.wait()

def main():
    email = "jade-qa-" + secrets.token_hex(8) + "@example.invalid"
    password = secrets.token_urlsafe(24)
    token = None
    try:
        signup = call("signUp", {"email": email, "password": password, "returnSecureToken": True})
        token = signup["idToken"]
        login = call("signInWithPassword", {"email": email, "password": password, "returnSecureToken": True})
        assert login["localId"] == signup["localId"]
        record = call("lookup", {"idToken": login["idToken"]})["users"][0]
        assert record["localId"] == signup["localId"] and not record["emailVerified"]
        print("FIREBASE LIVE SIGNUP LOGIN LOOKUP PASS")
        asyncio.run(server_check(login["idToken"]))
    finally:
        if token:
            call("delete", {"idToken": token})
            print("TEMPORARY FIREBASE ACCOUNT DELETED")

if __name__ == "__main__":
    main()
