#pragma once
#include "Offsets.hpp"
#include "ManagedCall.h"
#include <cstring>
namespace OB56 {
enum class GuestResetResult { WrongBuild, InMatch, NotReady, Requested };
inline GuestResetResult requestGuestReset() {
    if(!getRealOffset(Offsets::ResetGuest))return GuestResetResult::WrongBuild;
    if(call<void*>(Offsets::CurrentMatch) && call<void*>(Offsets::GetLocalPlayer))
        return GuestResetResult::InMatch;
    void* manager=call<void*>(Offsets::GuestManager);
    if(!manager)return GuestResetResult::NotReady;
    void* sdk=nullptr;
    std::memcpy(&sdk,static_cast<char*>(manager)+Offsets::GuestSDKBind,sizeof(sdk));
    if(!sdk)return GuestResetResult::NotReady;
    call<void>(Offsets::ResetGuest,manager);
    return GuestResetResult::Requested;
}
}
