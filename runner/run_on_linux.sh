#!/bin/sh
# run_on_linux.sh: on Linux, from spite_spec, runs every test whose runs_on.txt says linux and that the runner built
# on Windows (tests/<name>/.spite/build/<name>.exe, or tests/<name>/<name>/.spite/...), and compares its exit code and
# both streams with expected_exit_code.txt and expected_output.txt. Prints PASS or FAIL per test; exits 1 on a failure.
failed=0
passed=0
for marker in tests/*/runs_on.txt; do
  folder=$(dirname "$marker")
  [ "$(tr -d '\r\n' < "$marker")" = linux ] || continue
  name=$(basename "$folder")
  project=$folder
  [ -f "$folder/$name/$name.spite" ] && project=$folder/$name
  executable=$project/.spite/build/$name.exe
  if [ ! -f "$executable" ]; then
    echo "FAIL $folder: $executable was not built (run the runner on Windows first)"; failed=$((failed + 1)); continue
  fi
  chmod +x "$executable"
  input=/dev/null
  [ -f "$folder/input.txt" ] && input=$folder/input.txt
  arguments=""
  [ -f "$folder/arguments.txt" ] && arguments=$(tr -d '\r\n' < "$folder/arguments.txt")
  output=$("$executable" $arguments < "$input" 2>&1)
  code=$?
  wanted=$(tr -d '\r\n' < "$folder/expected_exit_code.txt")
  if [ "$code" != "$wanted" ]; then
    echo "FAIL $folder: it answered $code, and $wanted was expected"; failed=$((failed + 1)); continue
  fi
  if [ -f "$folder/expected_output.txt" ]; then
    expected=$(tr -d '\r' < "$folder/expected_output.txt")
    if [ "$output" != "$expected" ]; then
      echo "FAIL $folder: the output differs"; echo "  expected: $expected"; echo "  got:      $output"
      failed=$((failed + 1)); continue
    fi
  fi
  echo "PASS $folder"; passed=$((passed + 1))
done
echo "$passed passed, $failed failed"
[ "$failed" = 0 ]
