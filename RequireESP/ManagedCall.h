#pragma once
#include <cstdint>
#include <type_traits>
#include <utility>
// Nongeneric IL2CPP methods have a trailing MethodInfo pointer. Retry resolution
// after a missing image instead of permanently caching a null function pointer.
namespace OB56 {
template<class Return, class... Args>
Return call(uintptr_t rva, Args... args) {
    using Native=Return(*)(Args...,const void*);
    auto fn=reinterpret_cast<Native>(getRealOffset(rva));
    if constexpr(std::is_void_v<Return>) {
        if(fn) fn(args...,nullptr);
    } else {
        return fn ? fn(args...,nullptr) : Return{};
    }
}
}
