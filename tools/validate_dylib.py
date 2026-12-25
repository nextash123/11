#!/usr/bin/env python3
from pathlib import Path
import argparse, hashlib, json, struct
ROOT=Path(__file__).resolve().parents[1]
def validate(path):
    b=path.read_bytes();magic,cpu,subtype,kind,ncmds,sizeofcmds,flags,reserved=struct.unpack_from('<8I',b)
    assert magic==0xFEEDFACF and cpu==0x100000C and kind==6,'Not an arm64 Mach-O dylib'
    assert 32+sizeofcmds<=len(b)
    off=32;deps=[];signature=False;platform=None
    for _ in range(ncmds):
        cmd,size=struct.unpack_from('<II',b,off)
        assert size>=8 and off+size<=32+sizeofcmds
        if cmd in (12,0x80000018):
            name=struct.unpack_from('<I',b,off+8)[0];assert 24<=name<size
            deps.append(b[off+name:off+size].split(b'\0')[0].decode())
        if cmd==0x1D:signature=True
        if cmd==0x32:platform=struct.unpack_from('<III',b,off+8)
        off+=size
    assert off==32+sizeofcmds
    assert platform and platform[0]==2 and platform[1]==15<<16
    assert not any('curl' in d.lower() or 'dobby' in d.lower() for d in deps)
    forbidden=[b'api.monitecorporation.com',b'curl_easy_',b'NSURLSession',b'NSURLConnection',b'MoniteAPI-',b'SavedLoginKey',b'LastLoginFailed']
    for value in forbidden:assert value not in b,value
    assert b.count(b'FF Panel 5656\0')==1
    assert b.count(b'https://t.me/freefirefilesob56\0')==1
    mapping=json.loads((ROOT/'reports/ob56_mapping.json').read_text())
    header=(ROOT/'RequireESP/Offsets.hpp').read_text()
    for name,row in mapping['methods'].items():
        assert f'{name} = 0x{int(row["rva"],16):X};' in header,name
    for name,row in mapping['fields'].items():
        assert f'{name} = 0x{row["offset"]:X};' in header,name
    report={'filename':path.name,'size_bytes':len(b),'sha256':hashlib.sha256(b).hexdigest(),
            'format':'Mach-O arm64 MH_DYLIB','minimum_ios':'15.0','sdk':'16.5',
            'embedded_code_signature':signature,'dependencies':deps,'activation_api_present':False,
            'methods_mapped':len(mapping['methods']),'fields_mapped':len(mapping['fields']),
            'target_game_uuid':mapping['target_uuid'],'iphone_runtime_tested':False}
    (ROOT/'reports/build_validation.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report,indent=2))
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('dylib',nargs='?',type=Path,default=ROOT/'out/FF_Panel_5656_Monite_OB56_NO_API.dylib')
    validate(p.parse_args().dylib)
