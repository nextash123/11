#pragma once
#include <cstdint>
#include <cstddef>
#include <cstring>
#include "MetaFreeOffsets.h"

// OB56 uses mscorlib's _entries dictionary. Generic field offsets are not
// present in static field registration. Ask the matching IL2CPP runtime for
// its actual inflated classes, field offsets and entry stride instead.
namespace FK5DictionaryRuntime {
template <typename Fn> inline Fn bind(uintptr_t rva) {
    return reinterpret_cast<Fn>(getRealOffset(rva));
}
struct API {
    void *(*objectClass)(void *) = bind<decltype(objectClass)>(MetaFree::ObjectGetClass);
    void *(*field)(void *, const char *) = bind<decltype(field)>(MetaFree::ClassGetField);
    size_t (*offset)(void *) = bind<decltype(offset)>(MetaFree::FieldGetOffset);
    void *(*elementClass)(void *) = bind<decltype(elementClass)>(MetaFree::ClassGetElement);
    int32_t (*valueSize)(void *, uint32_t *) = bind<decltype(valueSize)>(MetaFree::ClassValueSize);
    uintptr_t (*arrayLength)(void *) = bind<decltype(arrayLength)>(MetaFree::ArrayLength);
    uint32_t (*arrayHeader)() = bind<decltype(arrayHeader)>(MetaFree::ArrayHeaderSize);
    uint32_t (*objectHeader)() = bind<decltype(objectHeader)>(MetaFree::ObjectHeaderSize);
    bool valid() const {
        return objectClass && field && offset && elementClass && valueSize &&
               arrayLength && arrayHeader && objectHeader;
    }
};
inline API &api() { static API value; return value; }
template <typename T> inline T read(const void *object, size_t offset) {
    T value{};
    std::memcpy(&value, static_cast<const char *>(object)+offset, sizeof(value));
    return value;
}
struct Layout {
    void *dictionaryClass = nullptr;
    void *entryClass = nullptr;
    size_t entries = 0, count = 0, freeCount = 0, hash = 0, value = 0;
    size_t stride = 0, arrayHeader = 0;
    bool ready = false;
    bool resolve(void *dictionary, void *array = nullptr) {
        API &a = api();
        if (!a.valid()) return false;
        void *klass = a.objectClass(dictionary);
        if (!klass) return false;
        if (klass != dictionaryClass) {
            ready = false; dictionaryClass = klass; entryClass = nullptr;
            const size_t header = a.objectHeader();
            if (header < 8 || header > 128) return false;
            auto get = [&](const char *name, size_t &result, size_t width) {
                void *f = a.field(klass, name);
                if (!f) return false;
                result = a.offset(f);
                return result >= header && result <= 4096-width;
            };
            if (!get("_entries",entries,sizeof(void *)) || !get("_count",count,4) ||
                !get("_freeCount",freeCount,4)) { dictionaryClass=nullptr; return false; }
        }
        if (!array) array = read<void *>(dictionary, entries);
        if (!array) return false;
        void *arrayClass = a.objectClass(array);
        void *element = arrayClass ? a.elementClass(arrayClass) : nullptr;
        if (!element) return false;
        if (element != entryClass || !ready) {
            ready = false;
            uint32_t alignment = 0;
            int32_t size = a.valueSize(element, &alignment);
            arrayHeader = a.arrayHeader();
            const size_t objectHeader = a.objectHeader();
            void *hashField = a.field(element,"hashCode");
            void *valueField = a.field(element,"value");
            if (size <= 0 || size > 256 || arrayHeader < objectHeader ||
                arrayHeader > 128 || !hashField || !valueField) return false;
            // IL2CPP reports value-type fields relative to a boxed object.
            size_t h = a.offset(hashField), v = a.offset(valueField);
            if (h < objectHeader || v < objectHeader) return false;
            h -= objectHeader; v -= objectHeader;
            if (h+sizeof(int32_t) > size_t(size) || v+sizeof(void *) > size_t(size)) return false;
            hash=h; value=v; stride=size_t(size); entryClass=element; ready=true;
        }
        return ready;
    }
};
inline Layout &layout() { static Layout value; return value; }
} // namespace FK5DictionaryRuntime

struct IL2CppPlayerDict {
    void *dict = nullptr;
    void *entries = nullptr;
    int slots = 0, live = 0;
    size_t stride = 0, hashOffset = 0, valueOffset = 0, dataOffset = 0;

    explicit IL2CppPlayerDict(void *d) : dict(d) {
        using namespace FK5DictionaryRuntime;
        if (!d) return;
        Layout &l = layout();
        if (!l.resolve(d)) return;
        entries = read<void *>(d,l.entries);
        if (!entries) return;
        const int count = read<int32_t>(d,l.count), free = read<int32_t>(d,l.freeCount);
        const uintptr_t capacity = api().arrayLength(entries);
        if (count <= 0 || count > 1024 || free < 0 || free > count ||
            capacity == 0 || capacity > 8192 || uintptr_t(count) > capacity) return;
        slots=count; live=count-free; stride=l.stride;
        hashOffset=l.hash; valueOffset=l.value; dataOffset=l.arrayHeader;
    }
    int getLiveCount() const { return live; }
    int getCount() const { return slots; }
    bool isValid() const { return slots > 0 && live > 0; }
    void *getPlayer(int index) const {
        using namespace FK5DictionaryRuntime;
        if (index < 0 || index >= slots || !entries) return nullptr;
        const size_t base = dataOffset+size_t(index)*stride;
        // This build's Entry.hashCode is signed int; removed slots are -1.
        if (read<int32_t>(entries,base+hashOffset) < 0) return nullptr;
        return read<void *>(entries,base+valueOffset);
    }
};
