#include <cassert>
#include <cstdint>
#include <cstring>
#include "RequireESP/Offsets.hpp"
static bool loaded=false,inMatch=false,local=false,managerReady=false;
static int calls=0,dummy;
alignas(void*) static char manager[Offsets::GuestSDKBind+sizeof(void*)];
static void* match(const void* m){assert(!m);return inMatch ? &dummy : nullptr;}
static void* player(const void* m){assert(!m);return local ? &dummy : nullptr;}
static void* getManager(const void* m){assert(!m);return managerReady ? manager : nullptr;}
static void reset(void* p,const void* m){assert(p==manager && !m);++calls;}
static uint64_t getRealOffset(uint64_t rva){
    if(!loaded)return 0;
    if(rva==Offsets::CurrentMatch)return reinterpret_cast<uintptr_t>(&match);
    if(rva==Offsets::GetLocalPlayer)return reinterpret_cast<uintptr_t>(&player);
    if(rva==Offsets::GuestManager)return reinterpret_cast<uintptr_t>(&getManager);
    if(rva==Offsets::ResetGuest)return reinterpret_cast<uintptr_t>(&reset);
    return 0;
}
#include "RequireESP/GuestReset.h"
int main(){
    using R=OB56::GuestResetResult;
    assert(OB56::requestGuestReset()==R::WrongBuild && !calls);
    loaded=true;inMatch=true;local=true;
    assert(OB56::requestGuestReset()==R::InMatch && !calls);
    inMatch=false;local=false;
    assert(OB56::requestGuestReset()==R::NotReady && !calls);
    managerReady=true;
    assert(OB56::requestGuestReset()==R::NotReady && !calls);
    void* sdk=&dummy;std::memcpy(manager+Offsets::GuestSDKBind,&sdk,sizeof(sdk));
    assert(OB56::requestGuestReset()==R::Requested && calls==1);
}
