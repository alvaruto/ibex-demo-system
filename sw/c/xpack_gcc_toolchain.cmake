set(TOOLCHAIN_ROOT "$ENV{HOME}/Library/xPacks/@xpack-dev-tools/riscv-none-elf-gcc/15.2.0-1.1/.content")

set(LINKER_SCRIPT "${CMAKE_CURRENT_LIST_DIR}/../common/link.ld")
set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)
set(CMAKE_C_COMPILER "${TOOLCHAIN_ROOT}/bin/riscv-none-elf-gcc")
set(CMAKE_ASM_COMPILER "${TOOLCHAIN_ROOT}/bin/riscv-none-elf-gcc")
set(CMAKE_OBJCOPY "${TOOLCHAIN_ROOT}/bin/riscv-none-elf-objcopy")
set(CMAKE_C_FLAGS_INIT
    "-march=rv32imc_zicsr_zifencei -mabi=ilp32 -mcmodel=medany -Wall -fvisibility=hidden -ffreestanding")
set(CMAKE_ASM_FLAGS_INIT "-march=rv32imc_zicsr_zifencei -mabi=ilp32")
set(CMAKE_EXE_LINKER_FLAGS_INIT "-nostdlib -T \"${LINKER_SCRIPT}\"")
set(CMAKE_C_STANDARD_LIBRARIES_INIT "-lc -lgcc")
