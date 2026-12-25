#include "PanelIdentity.h"
#import <UIKit/UIKit.h>
void PanelOpenChannel(){
    PanelVerifyIdentity();
    dispatch_async(dispatch_get_main_queue(),^{
        NSURL* url=[NSURL URLWithString:[NSString stringWithUTF8String:PanelChannel()]];
        [UIApplication.sharedApplication openURL:url options:@{} completionHandler:nil];
    });
}
