cmake_minimum_required(VERSION 3.14)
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
    message(SEND_ERROR "Curses: Library not found. Cannot build ngc-emu")
endif()

enable_testing()

# ngc-asm - end-to-end approval tests
set(asm_tests_dir "${PROJECT_SOURCE_DIR}/test/asm")
foreach(test_type positive negative)

    # Validate dir for test type exists
    set(tests_type_dir "${asm_tests_dir}/${test_type}")
    if (NOT IS_DIRECTORY ${tests_type_dir})
        message(SEND_ERROR "${tests_type_dir}: Directory not found. Cannot add ngc-asm tests")
        continue()
    endif()

    # Add test for each .in file in dir for test type
    file(GLOB tests_in CONFIGURE_DEPENDS "${tests_type_dir}/*.in")
    foreach(test_in ${tests_in})
        get_filename_component(test_name "${test_in}" NAME_WE)
        set(test_slug "${test_type}/${test_name}")
        add_test(
            NAME "asm/${test_slug}"
            COMMAND
                "${CMAKE_COMMAND}"
                "-DASM_EXE=$<TARGET_FILE:ngc-asm>"
                "-DASM_TEST_SLUG=${test_slug}"
                "-DOUTPUT_DIR=${PROJECT_BINARY_DIR}/test/asm"
                -P "${asm_tests_dir}/test.cmake"
        )
    endforeach()

endforeach()
