# NGC Assembler Tests

End-to-end approval tests which are run against a compiled `ngc-asm` executable.

## Test structure

Approval tests are divided into positive and negative tests.

### Positive tests

Positive tests ensure when assembling a given assembly file input, the assembler returns an expected machine code output (`stdout`).
No error output (`stderr`) is expected.

| File path           | Description |
| ---                 | ---         |
| {test_name}.**in**  | Assembly file input. |
| {test_name}.**out** | Expected machine code output. Machine code output is in little-endian byte order. |

### Negative tests

Negative tests ensure when assembling a given assembly file input, the assembler returns an expected error output (`stderr`).
No machine code output (`stdout`) is expected.

| File path           | Description |
| ---                 | ---         |
| {test_name}.**in**  | Assembly file input. |
| {test_name}.**err** | Expected error output. |

Error outputs from `ngc-asm` are formatted as `<input-path>[:<line-number>]: <message>`.

Expected error outputs in **.err** files do not include `<input-path>`, so are formatted as `[:<line-number>]: <message>`.

## CTest usage

To run tests via CTest, in the main project directory:

```
$ cmake --build build
$ ctest --test-dir build
```

Each test is run using [test.cmake](./test.cmake).
The CMake script can be run independently as follows:

```
$ cmake -DASM_EXE=... -DASM_TEST_SLUG=... -DOUTPUT_DIR=... -P ./test.cmake
```

| Argument        | Description |
| ---             | ---         |
| `ASM_EXE`       | Path to `ngc-asm` executable. |
| `ASM_TEST_SLUG` | Directory and name of test to run, e.g. `positive/define_key`. |
| `OUTPUT_DIR`    | Path to directory to write files containing actual and expected stdout + stderr during test run. |

## Contributing

Please read [CONTRIBUTING.md](../../CONTRIBUTING.md) before making any contributions.
