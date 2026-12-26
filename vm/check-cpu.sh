#!/bin/bash
# Guest: AVX2 gate.
set -euo pipefail
[ "$(uname -m)" = x86_64 ] && echo "uname -m: x86_64"
for f in avx avx2 bmi1 bmi2 fma f16c abm movbe xsave; do
  grep -qw "$f" /proc/cpuinfo && echo "ok $f" || { echo "MISSING $f"; exit 1; }
done
/lib64/ld-linux-x86-64.so.2 --help | grep 'x86-64-v3 (supported'
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
cat > "$d/a.c" <<'C'
#include <immintrin.h>
#include <stdio.h>
int main(void){ __m256i v=_mm256_add_epi32(_mm256_set1_epi32(2),_mm256_set1_epi32(3));
  printf("%d\n",_mm256_extract_epi32(v,7)); return 0; }
C
gcc -mavx2 -O0 "$d/a.c" -o "$d/a"
out=$("$d/a"); echo "avx2 program prints: $out"; [ "$out" = 5 ]
