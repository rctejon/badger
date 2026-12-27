#!/bin/bash
# Guest (badger-rosetta): x86-64-v3 as x86-64 programs see it. check-cpu.sh reads the names in /proc/cpuinfo instead,
# and Rosetta leaves abm and xsave out there although CPUID reports them.
set -euo pipefail
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
cat > "$d/a.c" <<'C'
#include <immintrin.h>
#include <stdio.h>
int main(int argc, char **argv) { volatile int a = argc + 1, b = argc + 2; volatile unsigned long long s = 0xF0F0;
  __m256i v = _mm256_add_epi32(_mm256_set1_epi32(a), _mm256_set1_epi32(b));
  printf("v3=%d vpaddd=%d pext=%llu\n", !!__builtin_cpu_supports("x86-64-v3"), _mm256_extract_epi32(v, 7), (unsigned long long)_pext_u64(s, 0xFF00)); }
C
x86_64-linux-gnu-gcc -O1 -march=x86-64-v3 "$d/a.c" -o "$d/a"
out=$("$d/a"); echo "$out"; [ "$out" = "v3=1 vpaddd=5 pext=240" ]
/lib64/ld-linux-x86-64.so.2 --help | grep 'x86-64-v3 (supported'
