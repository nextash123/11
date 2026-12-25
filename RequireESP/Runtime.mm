#include "Runtime.h"
#include "Offsets.hpp"
#include "../fishhook/patch.h"
#include "ManagedCall.h"
#include "GuestReset.h"
#include "../load/globals.h"
#include "../PanelIdentity.h"
#include <cstring>
bool OB56RuntimeReady() { return getRealOffset(Offsets::CurrentMatch)!=0; }
void OB56TickUtilities() {
    PanelVerifyIdentity();
    if(!swapweapon || !OB56RuntimeReady()) return;
    auto match=OB56::call<void*>(Offsets::CurrentMatch);
    auto player=OB56::call<void*>(Offsets::GetLocalPlayer);
    if(match && player) OB56::call<void>(Offsets::ResetSwapWeaponTime,player);
}
static NSString* RequestGuestReset() {
    switch(OB56::requestGuestReset()){
        case OB56::GuestResetResult::WrongBuild:return @"The matching OB56 binary is not loaded.";
        case OB56::GuestResetResult::InMatch:return @"Return to the login screen before resetting the guest login.";
        case OB56::GuestResetResult::NotReady:return @"The guest login SDK is not ready.";
        case OB56::GuestResetResult::Requested:return @"Guest reset requested. Return to login and select Guest. The game controls the result.";
    }
}
void PanelPresentGuestReset(UIViewController* presenter) {
    NSCAssert(NSThread.isMainThread,@"Guest reset must run on the main thread");
    UIViewController* host=presenter.view.window.rootViewController;
    if(!host) return;
    while(host.presentedViewController) host=host.presentedViewController;
    if([host isKindOfClass:UIAlertController.class]) return;
    presenter=host;
    UIAlertController* confirm=[UIAlertController alertControllerWithTitle:@"Reset Guest"
        message:@"This resets the local guest login. Link your current guest account first if you want to keep access."
        preferredStyle:UIAlertControllerStyleAlert];
    [confirm addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [confirm addAction:[UIAlertAction actionWithTitle:@"Reset" style:UIAlertActionStyleDestructive handler:^(UIAlertAction* action){
        NSString* result=RequestGuestReset();
        dispatch_async(dispatch_get_main_queue(),^{
            UIAlertController* info=[UIAlertController alertControllerWithTitle:@"Guest Login" message:result preferredStyle:UIAlertControllerStyleAlert];
            [info addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [presenter presentViewController:info animated:YES completion:nil];
        });
    }]];
    [presenter presentViewController:confirm animated:YES completion:nil];
}
