#!/bin/sh
# suite_on_linux.sh COMPILER [TEST_FOLDER...]: on Linux, from spite_spec, builds every test (or the tests/<name> folders
# given) with COMPILER, a compiler built for Linux, as the runner's --linux does on Windows (a fresh copy in .copies/<name>,
# the test's flags.txt, ../spite_standard_library unless the flags name a library; a Linux refusal is counted, not failed),
# SPITE_JOBS at a time (default 4), into .linux_suite, then runs them there with run_on_linux.sh. No Windows machine
# is needed. Exits 1 when a test fails to build or to run. ../README.md#the-suite-on-linux
set -u
compiler=${1:?name the compiler built for Linux}
shift
case "$compiler" in /*) ;; *) compiler=$(pwd)/$compiler ;; esac
[ -x "$compiler" ] || chmod +x "$compiler" || exit 1
here=$(pwd)
[ -d tests ] && [ -f runner/run_on_linux.sh ] || { echo "run it from spite_spec"; exit 1; }
suite=$here/.linux_suite
copies=$here/.copies
library=$(cd .. && pwd)/spite_standard_library
jobs=${SPITE_JOBS:-4}
if [ "${SUITE_ON_LINUX_ONE:-}" = 1 ]; then
  folder=${1%/}
  name=$(basename "$folder")
  copy=$copies/$name
  rm -rf -- "${copy:?}"
  mkdir -p "$copy" && (cd "$folder" && tar cf - --exclude=.spite .) | (cd "$copy" && tar xf -)
  project=$copy
  [ -f "$copy/$name/$name.spite" ] && project=$copy/$name
  flags=""
  [ -f "$folder/flags.txt" ] && flags=$(tr -d '\r\n' < "$folder/flags.txt" | sed 's/--target-operating-system=linux//g')
  library_flag="--standard-library-path=$library"
  case "$flags" in *--standard-library-path*) library_flag="" ;; esac
  # shellcheck disable=SC2086
  errors=$(cd "$project" && "$compiler" $library_flag $flags --target-operating-system=linux --build 2>&1 1>/dev/null)
  if [ $? != 0 ]; then
    refusal=$(printf '%s\n' "$errors" | grep -m1 -E '_built_for_linux|a Linux build|for another system than this compiler')
    if [ -n "$refusal" ]; then echo "REFUSED $folder: $refusal"; exit 0; fi
    echo "FAIL $folder: it did not compile for Linux: $(printf '%s\n' "$errors" | sed "s#$copy#$folder#g" | head -5)"
    exit 0
  fi
  shipped=$suite/$folder
  mkdir -p "$shipped" && (cd "$folder" && tar cf - --exclude=.spite .) | (cd "$shipped" && tar xf -)
  shipped_project=$shipped
  [ "$project" != "$copy" ] && shipped_project=$shipped/$name
  mkdir -p "$shipped_project/.spite" && mv "$project/.spite/build" "$shipped_project/.spite/build"
  printf '%s\n%s\n' "$copy" "${copy#"$here"/}" > "$shipped/built_in.txt"
  rm -rf -- "${copy:?}"
  echo "BUILT $folder"
  exit 0
fi
rm -rf -- "${suite:?}" "${copies:?}"
mkdir -p "$suite/tests" "$copies"
if [ $# = 0 ]; then
  set -- $(for wanted in tests/*/expected_exit_code.txt; do dirname "$wanted"; done)
fi
started=$(date +%s)
built_lines=$(printf '%s\n' "$@" | SUITE_ON_LINUX_ONE=1 xargs -P "$jobs" -n 1 sh "$0" "$compiler")
printf '%s\n' "$built_lines" | grep -E '^(FAIL|REFUSED)'
built=$(printf '%s\n' "$built_lines" | grep -c '^BUILT')
refused=$(printf '%s\n' "$built_lines" | grep -c '^REFUSED')
build_failed=$(printf '%s\n' "$built_lines" | grep -c '^FAIL')
echo "$built built for Linux, $refused refused for Linux, $build_failed failed to build ($(( $(date +%s) - started )) s)"
rm -rf -- "${copies:?}"
sh runner/run_on_linux.sh "$suite"
ran=$?
[ "$build_failed" = 0 ] && [ "$ran" = 0 ]
