#!/bin/sh

# Exit with error message
# $1 exit value
# $2 error message
_exit_err() {
	printf "%s: %s\n" "$0" "$2" >&2
	exit "$1"
}

# Get + validate executable file
exe_path="$1" && readonly exe_path
[ -z "$exe_path" ] && _exit_err 2 "Executable file not given"
! [ -f "$exe_path" ] && _exit_err 2 "${exe_path}: File not found"
! [ -x "$exe_path" ] && _exit_err 2 "${exe_path}: File not executable"

# Get test dir
test_dir="$2" && readonly test_dir
[ -z "$test_dir" ] && _exit_err 2 "Test directory not given"

# Get test name
test_name="$3" && readonly test_name
[ -z "$test_name" ] && _exit_err 2 "Test name not given"

# Determine prefix of test paths
dir_path="$(dirname "$0")/${test_dir}"
test_path_prefix="${dir_path}/${test_name}"
! [ -d "$dir_path" ] && _exit_err 2 "${dir_path}: Directory not found"

# Find file storing stdin
in_path="${test_path_prefix}.in"
! [ -f "$in_path" ] && _exit_err 3 "${in_path}: File not found"

# Determine expected execution output
exe_expected=
case "$test_dir" in
	"positive")
		# Find file storing expected stdout
		out_path="${test_path_prefix}.out"
		! [ -f "$out_path" ] && _exit_err 3 "${out_path}: File not found"

		# Build expected stdout
		exe_expected="$(cat "$out_path")"
		;;

	"negative")
		# Arrange - Find file storing expected stderr
		err_path="${test_path_prefix}.err"
		! [ -f "$err_path" ] && _exit_err 3 "${err_path}: File not found"

		# Arrange - Build expected stderr
		exe_expected="$(printf "%s%s" "$in_path" "$(cat "$err_path")")"
		;;

	*)
		_exit_err 3 "${test_dir}: Test directory invalid"
		;;
esac

# Execute and concat both stdout and stderr
exe_result="$("$exe_path" -e "$in_path" 2>&1)"

# Assert stdout + stderr result matches expected
if [ "$exe_result" = "$exe_expected" ]; then
	exit 0
else
	exit 1
fi
