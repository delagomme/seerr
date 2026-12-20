#!/bin/sh
# Fails when the LIMIT_ONE_SEASON permission bit is missing or when its
# value is also claimed by another line of the permissions file, as would
# happen if upstream assigns 536870912 to a permission of its own.
set -eu

file="${1:-server/lib/permissions.ts}"
value=536870912
line="[[:space:]]*LIMIT_ONE_SEASON = $value,[[:space:]]*"

if [ ! -f "$file" ]; then
  echo "check-season-limit-bit: $file not found" >&2
  exit 1
fi

if ! grep -Eq "^$line\$" "$file"; then
  echo "check-season-limit-bit: LIMIT_ONE_SEASON = $value missing from $file" >&2
  exit 1
fi

others=$(grep -n "$value" "$file" | grep -Ev "^[0-9]+:$line\$" || true)
if [ -n "$others" ]; then
  echo "check-season-limit-bit: $value is also used in $file:" >&2
  echo "$others" >&2
  exit 1
fi

count=$(grep -c "LIMIT_ONE_SEASON" "$file")
if [ "$count" -ne 1 ]; then
  echo "check-season-limit-bit: LIMIT_ONE_SEASON appears $count times in $file" >&2
  exit 1
fi

echo "check-season-limit-bit: LIMIT_ONE_SEASON = $value is unique in $file"
