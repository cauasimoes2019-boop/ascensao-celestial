import json,hashlib,base64,subprocess,sys,pathlib
folder=pathlib.Path('release/jade2')
folder.mkdir(parents=True,exist_ok=True)
version,code,notes,pem=sys.argv[1:]
pck=folder/f'jade-{int(code)}.pck'
assert pck.stat().st_size<=32*1024**2
data={'app':'br.celestial.mirante.jade.nova','engine':3,'version':version,'build':int(code),'notes':notes,'bytes':pck.stat().st_size,'sha256':hashlib.sha256(pck.read_bytes()).hexdigest()}
payload=json.dumps(data,separators=(',',':'),ensure_ascii=False)
sig=subprocess.run(['openssl','dgst','-sha256','-sign',pem],input=payload.encode(),capture_output=True,check=True).stdout
(folder/'canal.json').write_text(json.dumps({'payload':payload,'signature':base64.b64encode(sig).decode()},ensure_ascii=False))
print(data)
