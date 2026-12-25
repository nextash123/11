#!/usr/bin/env python3
"""Build arm64 iOS dylib with clang++, ld64.lld and an iPhoneOS SDK."""
from pathlib import Path
import argparse, os, shutil, subprocess
ROOT=Path(__file__).resolve().parents[1]
SOURCES=['Esp_Full.mm','menu.mm','AppLanguage.cpp','AppLanguage.mm',
         'load/load.mm','load/imguiload.mm','load/StreamerModeProtect.mm',
         'RequireESP/AddressResolver.mm','RequireESP/Runtime.mm','PanelIdentity.cpp','PanelChannel.mm',
         'LIB/IMGUI/imgui.cpp','LIB/IMGUI/imgui_draw.cpp','LIB/IMGUI/imgui_tables.cpp',
         'LIB/IMGUI/imgui_widgets.cpp','LIB/IMGUI/imgui_impl_metal.mm']
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--sdk',required=True)
    p.add_argument('--cxx',default=os.getenv('CXX','clang++'))
    p.add_argument('--linker',default=os.getenv('LD64_LLD','ld64.lld'))
    p.add_argument('--libcxx',default=os.getenv('LIBCXX_INCLUDE'))
    a=p.parse_args();sdk=Path(a.sdk).resolve()
    cxx=shutil.which(a.cxx);ld=shutil.which(a.linker)
    if not cxx or not ld:p.error('clang++ and ld64.lld are required')
    if not (sdk/'System/Library/Frameworks/UIKit.framework').is_dir():p.error('Invalid iPhoneOS SDK')
    out=ROOT/'out';out.mkdir(exist_ok=True);obj=out/'obj';obj.mkdir(exist_ok=True)
    flags=['-target','arm64-apple-ios15.0','-isysroot',str(sdk),'-I',str(ROOT),'-std=c++17','-stdlib=libc++','-fno-rtti','-fvisibility=hidden','-fstack-protector-strong','-DNDEBUG','-O2','-Wall','-Wno-deprecated-declarations','-Wno-unused-variable','-Wno-unused-value','-Wno-unused-function','-Wno-nullability-completeness','-Wno-unknown-pragmas']
    if a.libcxx:flags+=['-nostdinc++','-isystem',str(Path(a.libcxx).resolve())]
    objects=[]
    for s in SOURCES:
        target=obj/(s.replace('/','_')+'.o');print('CC',s,flush=True)
        subprocess.run([cxx,*flags,*(['-fobjc-arc'] if s.endswith('.mm') else []),'-c',str(ROOT/s),'-o',str(target)],check=True)
        objects.append(str(target))
    target=out/'FF_Panel_5656_Monite_OB56_NO_API.dylib'
    cmd=[ld,'-arch','arm64','-platform_version','ios','15.0','16.5','-dylib','-install_name','@rpath/'+target.name,'-syslibroot',str(sdk),*objects]
    for f in ['UIKit','Foundation','QuartzCore','CoreGraphics','CoreText','Metal','MetalKit']:cmd+=['-framework',f]
    cmd+=['-lc++','-lobjc','-lSystem','-o',str(target)]
    subprocess.run(cmd,check=True);print('BUILT',target,target.stat().st_size,flush=True)
if __name__=='__main__':main()
