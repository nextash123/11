#!/usr/bin/env python3
from pathlib import Path
import json, os, resource, signal, subprocess
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'out/tests'
def run():
    OUT.mkdir(parents=True,exist_ok=True)
    resource.setrlimit(resource.RLIMIT_CORE,(0,0))
    for name in ['managed_call','player_dictionary','guest_reset','identity']:
        cmd=['g++','-std=c++17','-O2','-I',str(ROOT),str(ROOT/f'tests/test_{name}.cpp')]
        if name=='identity':cmd += [str(ROOT/'PanelIdentity.cpp'),'-lcrypto']
        cmd+=['-o',str(OUT/name)]
        subprocess.run(cmd,check=True)
        subprocess.run([str(OUT/name)],check=True)
        print('PASS',name,flush=True)
    raw=(OUT/'identity').read_bytes();mutant=OUT/'identity_mutant';checked=0
    for needle in [b'FF Panel 5656\0',b'https://t.me/freefirefilesob56\0']:
        assert raw.count(needle)==1,(needle,raw.count(needle))
        start=raw.index(needle)
        for i in range(len(needle)):
            data=bytearray(raw);data[start+i]^=1
            mutant.write_bytes(data);mutant.chmod(0o700)
            p=subprocess.run([str(mutant)],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
            assert p.returncode==-signal.SIGABRT,(i,p.returncode)
            checked+=1
    mutant.unlink()
    result={'managed_call':'passed','player_dictionary':'passed','guest_reset':'passed','identity':'passed','identity_byte_mutations_rejected':checked,'iphone_runtime_tested':False}
    (ROOT/'reports/host_tests.json').write_text(json.dumps(result,indent=2)+'\n')
    print('PASS',checked,'identity byte mutations')
if __name__=='__main__':run()
