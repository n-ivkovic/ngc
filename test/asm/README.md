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

To run all tests via CTest, in the main project directory:

```
$ cmake --build build
$ ctest --test-dir build
```

## Single test CLI usage

To run a single test:

```
$ ./test.sh <exe_path> <test_dir> <test_name>
```

| Option        | Description |
| ---           | ---         |
| `<exe_path>`  | Path to `ngc-asm` executable. |
| `<test_dir>`  | Directory of test to run: `positive` or `negative`. |
| `<test_name>` | Name of test within directory to execute. |

Exit statuses:

| Value | Description |
| ---   | ---         |
| 0     | Test passed. |
| 1     | Test failed. |
| 2     | Invalid command options. |
| 3     | Invalid test structure. |

## Contributing

Please read [CONTRIBUTING.md](../../CONTRIBUTING.md) before making any contributions.
