#include "../fishhook/patch.h"
#include "MetaFreeOffsets.h"
#include <mach-o/loader.h>
#include <mach-o/dyld.h>
#include <cstring>
#include <mutex>
// Read-only address resolution. No legacy instruction patching is built.
namespace {
struct Image { const mach_header_64* header=nullptr; intptr_t slide=0; };
std::mutex imageMutex;
Image target;
bool findTarget(Image& result) {
    for(uint32_t i=0;i<_dyld_image_count();++i){
        const auto* h=reinterpret_cast<const mach_header_64*>(_dyld_get_image_header(i));
        if(!h || h->magic!=MH_MAGIC_64 || h->cputype!=CPU_TYPE_ARM64 || h->sizeofcmds>1048576)continue;
        const uint8_t* cmd=reinterpret_cast<const uint8_t*>(h+1);
        const uint8_t* end=cmd+h->sizeofcmds;
        for(uint32_t j=0;j<h->ncmds;++j){
            if(size_t(end-cmd)<sizeof(load_command)) break;
            const auto* lc=reinterpret_cast<const load_command*>(cmd);
            if(lc->cmdsize<sizeof(load_command) || lc->cmdsize>size_t(end-cmd))break;
            if(lc->cmd==LC_UUID && lc->cmdsize>=sizeof(uuid_command) &&
               !std::memcmp(reinterpret_cast<const uuid_command*>(cmd)->uuid,MetaFree::kTargetUUID,16)){
                result={h,_dyld_get_image_vmaddr_slide(i)};return true;
            }
            cmd+=lc->cmdsize;
        }
    }
    return false;
}
}
uint64_t getRealOffset(uint64_t rva){
    if(!rva)return 0;
    Image image;
    {
        std::lock_guard<std::mutex> lock(imageMutex);
        if(!target.header && !findTarget(target))return 0;
        image=target;
    }
    const uint64_t va=MetaFree::kPreferredImageBase+rva;
    if(va<rva)return 0;
    const uint8_t* cmd=reinterpret_cast<const uint8_t*>(image.header+1);
    const uint8_t* end=cmd+image.header->sizeofcmds;
    for(uint32_t j=0;j<image.header->ncmds;++j){
        if(size_t(end-cmd)<sizeof(load_command))break;
        const auto* lc=reinterpret_cast<const load_command*>(cmd);
        if(lc->cmdsize<sizeof(load_command) || lc->cmdsize>size_t(end-cmd))break;
        if(lc->cmd==LC_SEGMENT_64 && lc->cmdsize>=sizeof(segment_command_64)){
            const auto* seg=reinterpret_cast<const segment_command_64*>(cmd);
            if((seg->initprot&VM_PROT_EXECUTE) && va>=seg->vmaddr && va-seg->vmaddr<seg->vmsize)
                return uint64_t(image.slide)+va;
        }
        cmd+=lc->cmdsize;
    }
    return 0;
}
