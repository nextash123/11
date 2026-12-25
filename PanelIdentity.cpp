#include "PanelIdentity.h"
#include <cstdint>
#include <cstdlib>
#include <cstring>
#ifdef __APPLE__
#include <CommonCrypto/CommonDigest.h>
#else
#include <openssl/sha.h>
#endif
static volatile const char kTitle[] __attribute__((used))="FF Panel 5656";
static volatile const char kChannel[] __attribute__((used))="https://t.me/NextashX";
static const uint8_t kSeal[32]={0xc2,0x6e,0xac,0xa0,0x82,0xc0,0x6d,0x71,0x86,0xa2,0xfe,0xea,0x65,0xbd,0xf7,0x46,0x71,0x2b,0xf6,0x35,0xd3,0x29,0x81,0x78,0x7b,0xdf,0x62,0xbf,0x22,0x16,0xb6,0x4b};
void PanelVerifyIdentity() {
    uint8_t bytes[sizeof(kTitle)+sizeof(kChannel)],digest[32];
    for(size_t i=0;i<sizeof(kTitle);++i)bytes[i]=kTitle[i];
    for(size_t i=0;i<sizeof(kChannel);++i)bytes[sizeof(kTitle)+i]=kChannel[i];
#ifdef __APPLE__
    CC_SHA256(bytes,sizeof(bytes),digest);
#else
    SHA256(bytes,sizeof(bytes),digest);
#endif
    if(std::memcmp(digest,kSeal,sizeof(digest))) std::abort();
}
const char* PanelTitle(){PanelVerifyIdentity();return const_cast<const char*>(kTitle);}
const char* PanelChannel(){PanelVerifyIdentity();return const_cast<const char*>(kChannel);}
