#include <cassert>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include "RequireESP/MetaFreeOffsets.h"
static int dictClass, arrayClass, entryClass, invalidClass;
struct Dict { void *klass; void *monitor; void *buckets; void *entries; int count,freeList,freeCount,version; };
struct Entry { int hash,next; uint8_t key; uint8_t padding[7]; void *value; };
struct Array { void *klass; void *monitor; void *bounds; uintptr_t length; Entry data[4]; };
static void *objectClass(void *p){return *static_cast<void **>(p);}
static void *field(void *klass,const char *name){
    uintptr_t off=0;
    if(klass==&dictClass){
        if(!strcmp(name,"_entries"))off=offsetof(Dict,entries);
        if(!strcmp(name,"_count"))off=offsetof(Dict,count);
        if(!strcmp(name,"_freeCount"))off=offsetof(Dict,freeCount);
    }else if(klass==&entryClass){
        if(!strcmp(name,"hashCode"))off=16+offsetof(Entry,hash);
        if(!strcmp(name,"value"))off=16+offsetof(Entry,value);
    }
    return reinterpret_cast<void *>(off);
}
static size_t offset(void *f){return reinterpret_cast<uintptr_t>(f);}
static void *elementClass(void *p){return p==&arrayClass?&entryClass:nullptr;}
static int32_t valueSize(void *,uint32_t *alignment){*alignment=8;return sizeof(Entry);}
static uintptr_t arrayLength(void *p){return static_cast<Array *>(p)->length;}
static uint32_t arrayHeader(){return offsetof(Array,data);}
static uint32_t objectHeader(){return 16;}
static uint64_t getRealOffset(uint64_t rva){
    switch(rva){
#define API(name,fn) case MetaFree::name:return reinterpret_cast<uintptr_t>(&fn)
        API(ObjectGetClass,objectClass); API(ClassGetField,field); API(FieldGetOffset,offset);
        API(ClassGetElement,elementClass); API(ClassValueSize,valueSize); API(ArrayLength,arrayLength);
        API(ArrayHeaderSize,arrayHeader); API(ObjectHeaderSize,objectHeader);
#undef API
        default:return 0;
    }
}
#include "RequireESP/PlayerDictionary.h"
int main(){
    int first,third;
    Array a{};a.klass=&arrayClass;a.length=4;
    a.data[0]={0,-1,1,{},&first};a.data[1]={-1,-1,2,{},&first};
    a.data[2]={7,-1,3,{},&third};
    Dict d{};d.klass=&dictClass;d.entries=&a;d.count=3;d.freeCount=1;
    IL2CppPlayerDict p(&d);
    assert(p.isValid()&&p.getCount()==3&&p.getLiveCount()==2);
    assert(p.getPlayer(0)==&first&&p.getPlayer(1)==nullptr&&p.getPlayer(2)==&third);
    assert(!p.getPlayer(-1)&&!p.getPlayer(3));
    d.count=5;assert(!IL2CppPlayerDict(&d).isValid());d.count=3;
    d.freeCount=4;assert(!IL2CppPlayerDict(&d).isValid());d.freeCount=1;
    a.length=9000;assert(!IL2CppPlayerDict(&d).isValid());a.length=4;
    d.entries=nullptr;assert(!IL2CppPlayerDict(&d).isValid());d.entries=&a;
    d.klass=&invalidClass;assert(!IL2CppPlayerDict(&d).isValid());d.klass=&dictClass;
    assert(IL2CppPlayerDict(&d).getPlayer(2)==&third);
    assert(!IL2CppPlayerDict(nullptr).isValid());
}
