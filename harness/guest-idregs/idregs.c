// Read the ID registers a guest process sees. Linux emulates MRS of ID_AA64* at EL0 but hides most fields (only
// "user visible" ones are returned), so only fields known to be visible are decoded: the pointer-auth ones in
// ID_AA64ISAR1_EL1. The other registers are printed raw. Prints no serials.
#include <stdio.h>
#include <stdint.h>
#define RD(r) ({ uint64_t v; __asm__ volatile("mrs %0, " #r : "=r"(v)); v; })
static unsigned f(uint64_t v, int lo) { return (v >> lo) & 0xf; }
int main(void) {
  uint64_t i1 = RD(ID_AA64ISAR1_EL1);
  printf("ID_AA64ISAR1_EL1 %016llx: APA %u API %u GPA %u GPI %u (API 4 = IMP DEF address auth with FPAC; GPI 1 = IMP DEF generic auth)\n",
         (unsigned long long)i1, f(i1, 4), f(i1, 8), f(i1, 24), f(i1, 28));
  printf("ID_AA64MMFR0_EL1 %016llx (EL0 view, masked: TGran fields NOT readable this way)\n", (unsigned long long)RD(ID_AA64MMFR0_EL1));
  printf("ID_AA64MMFR1_EL1 %016llx (EL0 view, masked)\n", (unsigned long long)RD(ID_AA64MMFR1_EL1));
  printf("ID_AA64ISAR2_EL1 %016llx\n", (unsigned long long)RD(ID_AA64ISAR2_EL1));
  return 0;
}
