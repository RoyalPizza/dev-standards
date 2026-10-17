# C++ Standard (C-style, C++20 compiler)

Base: C written in the style of Charles Petzold's *Programming Windows*: plain structs, free functions, `switch`-based dispatch, explicit control flow. A small allowlist of C++ features is permitted. Simplicity and readability come first. When in doubt, write it the way C would.

## Files
- UTF-8, LF line endings.
- Folders `kebab-case`. Files `snake_case`: `src/packet_queue.cpp`.
- Headers `.h`, sources `.cpp`. A module is a `.h`/`.cpp` pair: `packet_queue.h` + `packet_queue.cpp`.
- `#pragma once` in every header. No include guards.
- Headers hold struct definitions, constants, and function declarations. Function bodies go in the `.cpp`.

## Includes
- Order, blank line between groups: own header (in `.cpp`), project headers, platform headers (`<windows.h>` etc.), standard library.
- Project includes with quotes, paths from the source root: `#include "net/packet_queue.h"`. No `../`.
- Include what you use. Don't rely on transitive includes.

## Naming
- `PascalCase`: struct and enum types.
- `snake_case`: functions, variables, parameters, struct members.
- `CONSTANT_CASE`: constants, enum members, macros.
- Module prefix on public functions: `packet_queue_push(...)`, `packet_queue_is_full(...)`.
- Booleans: `is_`/`has_`/`can_`.
- No Hungarian notation. No `m_`/`g_` prefixes.
- No abbreviations except `id`, `ui`, `hp`, `ptr`, `len`, `buf`, loop `i`/`j`. Platform API names (`hwnd`, `msg`, `hdc`) are fine when talking to that API.

## Formatting
- 4 spaces. No tabs. Lines < 100 chars.
- Allman braces: opening brace on its own line for functions, structs, and control flow.
- Always braces on `if`/`else`/`for`/`while`, even single statements.
- `Type* ptr`, `Type& ref` (attached to the type).
- One declaration per line.
- Blank line between logical steps inside a function.

## Allowed C++
Only these. Anything not listed is not allowed.
- `std::vector`, `std::array`, `std::string`, `std::string_view`, `std::unordered_map`.
- `<algorithm>` functions on the above (`std::sort`, `std::find`, ...).
- References, `const`, `constexpr`, `nullptr`, `enum class`, `static_assert`.
- Range-based `for`. Default member initializers in structs.
- `auto` only for iterators and when the type is spelled on the same line.
- One namespace per project wrapping all code, if the project needs one.

## Not allowed
- `class`, member functions, constructors/destructors, access specifiers.
- Inheritance, `virtual`, operator overloading.
- Writing templates (using allowed std templates is fine).
- Lambdas, `std::function`, function objects.
- Exceptions, RTTI (`dynamic_cast`, `typeid`).
- Smart pointers, `std::shared_ptr`, `std::optional`, `std::variant`, `std::any`.
- iostreams (`std::cout`, `std::cin`).
- `using namespace`. Macros except platform/compiler switches and logging call-site capture.
- Third-party libraries unless the project explicitly lists them.

## Data and functions
- Data lives in plain `struct`s. Behavior lives in free functions that take the struct by pointer or reference.
- Pass by `const&` to read, by `&` or pointer to modify, by value for small types.
- Module-private functions and data: `static` in the `.cpp`.
- No mutable globals across files. A module may keep file-level `static` state when it is genuinely single-instance (the window, the audio device).
- No magic numbers: named `constexpr` constants.
- Prefer duplicated code over shared abstractions. Finished code must not break when other code changes.
- Keep functions short; one job each. Early return over nested `if`.

```cpp
struct PacketQueue
{
    std::vector<Packet> packets;
    int capacity = 0;
};

void packet_queue_init(PacketQueue& queue, int capacity)
{
    queue.packets.reserve(capacity);
    queue.capacity = capacity;
}

bool packet_queue_push(PacketQueue& queue, const Packet& packet)
{
    if ((int)queue.packets.size() >= queue.capacity)
    {
        return false;
    }

    queue.packets.push_back(packet);
    return true;
}
```

## Control flow
- Dispatch on events/messages/states with a `switch` on an `enum class` or message ID. One `case` per event; keep each `case` short and call a function if it grows.
- Every `switch` on an enum handles all members. `default` only for open sets (OS messages).
- Main loop is written out explicitly: poll input, update, draw.
- State in variables and enums. No callbacks or event systems except where the platform requires them (`WndProc`).

```cpp
LRESULT CALLBACK window_proc(HWND hwnd, UINT msg, WPARAM wparam, LPARAM lparam)
{
    switch (msg)
    {
        case WM_SIZE:
            on_resize(LOWORD(lparam), HIWORD(lparam));
            return 0;

        case WM_DESTROY:
            PostQuitMessage(0);
            return 0;
    }

    return DefWindowProc(hwnd, msg, wparam, lparam);
}
```

## Memory
- Dynamic storage: `std::vector` / `std::string`. Avoid raw heap allocation.
- When a heap object is unavoidable: explicit `_create`/`_destroy` function pair in the same module, using `new`/`delete`. Every `create` has exactly one matching `destroy` call site.
- Raw pointers are non-owning unless returned by a `_create` function.
- Platform handles (files, windows, GPU objects) are released by an explicit `_shutdown`/`_close` function, in reverse order of creation.

## Error handling
- Functions that can fail return `bool` (or an `enum class` error code when the caller needs to tell failures apart). Results go through an out parameter.
- Check every return value. No silent failures.
- Programmer mistakes: `assert`. Stripped in release; no side effects inside `assert`.

## Logging
- All logging, warnings, and errors go through the project's logging module. No direct `printf`, `std::cout`, or `OutputDebugString` outside it.

## Building
- No build system (no CMake, Make, MSBuild projects, Ninja, premake). Builds are plain scripts that call the native compiler directly.
- `build.bat` for Windows (MSVC `cl`). `build.sh` for Linux (`g++`) and macOS (`clang++`); pick the compiler from `uname`.
- Scripts live in the project root. Output goes to `build/`.
- Debug by default. Pass `release` as the first argument for an optimized build.
- C++20. Warnings as errors.

```bat
@echo off
if not exist build mkdir build
set FLAGS=/nologo /std:c++20 /W4 /WX /EHsc /Zi /Od /Fo:build\ /Fd:build\
if "%1"=="release" set FLAGS=/nologo /std:c++20 /W4 /WX /EHsc /O2 /DNDEBUG /Fo:build\
cl %FLAGS% src\*.cpp /Fe:build\app.exe /link user32.lib gdi32.lib
```

```sh
#!/bin/sh
set -e
mkdir -p build
if [ "$(uname)" = "Darwin" ]; then CXX=clang++; else CXX=g++; fi
FLAGS="-std=c++20 -Wall -Wextra -Werror -g -O0"
if [ "$1" = "release" ]; then FLAGS="-std=c++20 -Wall -Wextra -Werror -O2 -DNDEBUG"; fi
$CXX $FLAGS src/*.cpp -o build/app
```

## Comments
- Short comment above each function in the header saying what it does and what it returns on failure.
- Comments explain why, not what.
- No commented-out code.
