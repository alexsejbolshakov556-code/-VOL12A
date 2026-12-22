"""Integration checks from a fresh Linux build; Python 3 standard library only."""
import pathlib, subprocess, sys, time, urllib.parse, urllib.request, urllib.error, tempfile, shutil
base=pathlib.Path(sys.argv[1]).resolve(); n=0
with tempfile.TemporaryDirectory() as tmp:
    folder=pathlib.Path(tmp); shutil.copy2(base/'PocketCalc',folder/'PocketCalc');shutil.copytree(base/'assets',folder/'assets')
    url='http://127.0.0.1:18639/'
    def start():
        global proc
        proc=subprocess.Popen([str(folder/'PocketCalc'),'--no-browser'],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        for _ in range(50):
            try:
                with urllib.request.urlopen(url,timeout=.3) as r:
                    assert r.status==200
                return
            except OSError:time.sleep(.1)
        raise RuntimeError('No server response')
    def stop():
        proc.terminate();proc.wait(timeout=5)
    def req(action='list',a='',op='',b='',idx='0'):
        q=urllib.request.Request(url+'calc',data=urllib.parse.urlencode(dict(action=action,a=a,op=op,b=b,id=idx)).encode(),headers={'X-Calc':'1'})
        try:
            with urllib.request.urlopen(q,timeout=3) as r:return r.status,r.read().decode().strip()
        except urllib.error.HTTPError as e:return e.code,e.read().decode()
    def check(label,ok):
        global n
        assert ok,label
        n+=1;print(f'PASS {n:02} {label}')
    hist=folder/'history.txt'
    start()
    try:
        check('empty history',req()==(200,''))
        for a,op,b,result in [('32','+','18','50'),('50','-','73','-23'),('7,5','*','4','30'),('144','/','12','12')]:
            code,body=req('add',a,op,b)
            check(f'{a} {op} {b}',code==200 and body.splitlines()[0]==f'{a} {op} {b} = {result}')
        saved=hist.read_bytes()
        for a,op,b in [('144','/','0'),('','+','2'),('1..2','+','3'),('12345678901234567','+','1')]:
            check('reject '+repr((a,op,b)),req('add',a,op,b)[0]==400 and hist.read_bytes()==saved)
        stop();start()
        check('restart',len(req()[1].splitlines())==4)
        check('edit',req('edit','144','/','6')[1].startswith('144 / 6 = 24'))
        check('invalid index',req('delete',idx='99')[0]==400)
        check('delete',len(req('delete')[1].splitlines())==3)
        prior=hist.read_bytes()
        hist.write_text('broken = 5\n')
        check('reject malformed history',req()[0]==400 and hist.read_text()=='broken = 5\n')
        hist.write_text('2 + 3 = 99\n')
        check('reject wrong saved result',req()[0]==400)
        hist.write_bytes(prior)
        hist.rename(folder/'history.txt.bak')
        check('recover interrupted save',req()[0]==200 and hist.read_bytes()==prior)
        (folder/'history.txt.tmp').mkdir()
        check('write failure keeps history',req('add','1','+','1')[0]==400 and hist.read_bytes()==prior)
        (folder/'history.txt.tmp').rmdir()
        hist.write_text('1 + 1 = 2\n'*200)
        code,body=req('add','9','+','1')
        check('history limit',code==200 and len(body.splitlines())==200 and body.startswith('9 + 1 = 10'))
    finally:stop()
print('PASSED',n)
