cmake_minimum_required(VERSION 3.21)

# Validate required arguments are provided
foreach (var ASM_EXE ASM_TEST_SLUG OUTPUT_DIR)
    if (NOT DEFINED ${var})
        message(FATAL_ERROR "${var}: Argument not provided")
    endif()
endforeach()

# Validate ngc-asm executable argument
if (NOT EXISTS "${ASM_EXE}")
    message(FATAL_ERROR "${ASM_EXE}: File not found")
endif()

# Validate test slug argument
set(ASM_TEST_STDIN_FILE "${CMAKE_CURRENT_LIST_DIR}/${ASM_TEST_SLUG}.in")
if (NOT EXISTS "${ASM_TEST_STDIN_FILE}")
    message(FATAL_ERROR "${ASM_TEST_STDIN_FILE}: File not found")
endif()

# Create output directory for test
set(ASM_TEST_OUTPUT_DIR "${OUTPUT_DIR}/${ASM_TEST_SLUG}")
file(MAKE_DIRECTORY "${ASM_TEST_OUTPUT_DIR}")

# Create file containing expected stdout for test
set(ASM_TEST_STDOUT_EXPECTED_FILE "${ASM_TEST_OUTPUT_DIR}/expected.out")
if (EXISTS "${CMAKE_CURRENT_LIST_DIR}/${ASM_TEST_SLUG}.out")
    file(COPY_FILE "${CMAKE_CURRENT_LIST_DIR}/${ASM_TEST_SLUG}.out" "${ASM_TEST_STDOUT_EXPECTED_FILE}")
else()
    file(WRITE "${ASM_TEST_STDOUT_EXPECTED_FILE}" "")
endif()

# Create file containing expected stderr for test
set(ASM_TEST_STDERR_EXPECTED_FILE "${ASM_TEST_OUTPUT_DIR}/expected.err")
if (EXISTS "${CMAKE_CURRENT_LIST_DIR}/${ASM_TEST_SLUG}.err")
    file(READ "${CMAKE_CURRENT_LIST_DIR}/${ASM_TEST_SLUG}.err" ASM_TEST_STDERR_EXPECTED_MESSAGE)
    file(WRITE "${ASM_TEST_STDERR_EXPECTED_FILE}" "${ASM_TEST_STDIN_FILE}${ASM_TEST_STDERR_EXPECTED_MESSAGE}\n")
else()
    file(WRITE "${ASM_TEST_STDERR_EXPECTED_FILE}" "")
endif()

# Execute test, creating files containing actual stdout + stderr
execute_process(
    COMMAND "${ASM_EXE}" -e "${ASM_TEST_STDIN_FILE}"
    OUTPUT_FILE "${ASM_TEST_OUTPUT_DIR}/actual.out"
    ERROR_FILE "${ASM_TEST_OUTPUT_DIR}/actual.err"
)

# Compare actual stdout + stderr with expected
foreach(stream out err)
    file(DIFFERENT stream_different FILES "${ASM_TEST_OUTPUT_DIR}/expected.${stream}" "${ASM_TEST_OUTPUT_DIR}/actual.${stream}")
    if (stream_different)
        message(FATAL_ERROR "std${stream} did not match expected. Actual and expected std${stream} available in ${ASM_TEST_OUTPUT_DIR}")
    endif()
endforeach()
