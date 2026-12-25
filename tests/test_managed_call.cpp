#include <cassert>
#include <cstdint>
struct Vector { float x,y,z; };
static bool loaded=false;
static int object;
static Vector position(void* p,const void* method){assert(p==&object && !method);return {1,2,3};}
static void set(void* p,Vector v,bool flag,const void* method){assert(p==&object && v.x==4 && v.y==5 && v.z==6 && !flag && !method);}
static void* current(const void* method){assert(!method);return &object;}
static uint64_t getRealOffset(uint64_t rva){
    if(!loaded)return 0;
    if(rva==1)return reinterpret_cast<uintptr_t>(&position);
    if(rva==2)return reinterpret_cast<uintptr_t>(&set);
    if(rva==3)return reinterpret_cast<uintptr_t>(&current);
    return 0;
}
#include "RequireESP/ManagedCall.h"
int main(){
    assert(!OB56::call<void*>(3));
    loaded=true;
    assert(OB56::call<void*>(3)==&object);
    Vector v=OB56::call<Vector>(1,static_cast<void*>(&object));
    assert(v.x==1 && v.y==2 && v.z==3);
    OB56::call<void>(2,static_cast<void*>(&object),Vector{4,5,6},false);
    assert(!OB56::call<void*>(0));
    OB56::call<void>(0);
}
