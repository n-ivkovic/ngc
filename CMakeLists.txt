cmake_minimum_required(VERSION 3.20)
project(NGC C)

set(CMAKE_C_STANDARD 99)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

include(GNUInstallDirs)

# Set compiler warning levels
if (MSVC)
    add_compile_options(/W4)
else()
    add_compile_options(-Wall -Wextra -Wpedantic -Wvla)
endif()

# ngc - sources shared across executables
set(NGC_COMMON_SOURCES
    src/dynarr.c
    src/endianness.c
    src/print.c
)

# ngc-asm - build
add_executable(ngc-asm
    ${NGC_COMMON_SOURCES}
    src/asm/assemble.c
    src/asm/assemble_basic.c
    src/asm/assemble_full.c
    src/asm/cli.c
    src/asm/err.c
    src/asm/parse.c
    src/asm/parsed.c
    src/asm/str.c
)

# ngc-asm - install
install(TARGETS ngc-asm RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}")

find_package(Curses)

if (Curses_FOUND)

    # ngc-emu - build
    add_executable(ngc-emu
        ${NGC_COMMON_SOURCES}
        src/emu/emu.c
        src/emu/tui.c
    )
    target_link_libraries(ngc-emu PRIVATE "${CURSES_LIBRARIES}")
    target_include_directories(ngc-emu PRIVATE "${CURSES_INCLUDE_DIRS}")

    # ngc-emu - install
    install(TARGETS ngc-emu RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}")

else()
    message(SEND_ERROR "Cannot build ngc-emu - Curses library not found")
endif()

enable_testing()

# ngc-asm - positive approval tests
file(GLOB NGC_ASM_TEST_POSITIVE_IN CONFIGURE_DEPENDS "${PROJECT_SOURCE_DIR}/test/asm/positive/*.in")
foreach(test_in ${NGC_ASM_TEST_POSITIVE_IN})
    get_filename_component(test_name "${test_in}" NAME_WE)
    add_test(NAME "asm/positive/${test_name}" COMMAND "${PROJECT_SOURCE_DIR}/test/asm/test.sh" "$<TARGET_FILE:ngc-asm>" positive "${test_name}")
endforeach()

# ngc-asm - negative approval tests
file(GLOB NGC_ASM_TEST_NEGATIVE_IN CONFIGURE_DEPENDS "${PROJECT_SOURCE_DIR}/test/asm/negative/*.in")
foreach(test_in ${NGC_ASM_TEST_NEGATIVE_IN})
    get_filename_component(test_name "${test_in}" NAME_WE)
    add_test(NAME "asm/negative/${test_name}" COMMAND "${PROJECT_SOURCE_DIR}/test/asm/test.sh" "$<TARGET_FILE:ngc-asm>" negative "${test_name}")
endforeach()
