cmake_minimum_required(VERSION 3.14)

add_subdirectory(../bsp bsp)

include(../bsp/toolchain.cmake)

project(lab5)

enable_language(ASM)
enable_language(C)
enable_language(CXX)

add_executable(lab5.elf)

target_sources(lab5.elf
    PRIVATE
        main.c
)

target_include_directories(lab5.elf
    PRIVATE
    PUBLIC
)

target_link_libraries(lab5.elf
    PRIVATE
        -T "${BspLinkerScript}" -nostdlib
        "${ExtraArchiveLibraries}"
        -Wl,--start-group "${BspLibraryName}" -lc -lstdc++ -lgcc -lm -Wl,--end-group
)

# Create objdump from ELF.
set(objdump lab5.elf.objdump)
add_custom_command(
    OUTPUT "${objdump}"
    DEPENDS lab5.elf
    COMMAND "${ToolchainObjdump}" "${ToolchainObjdumpFlags}" lab5.elf >
            "${objdump}"
    COMMENT "Creating ${objdump}."
    VERBATIM
)
add_custom_target(create-objdump ALL DEPENDS "${objdump}")

# Report space free for stack + heap. Note that the file below is never created
# so the report is always output on build.
set(stack_report_file lab5.elf.stack_report)
add_custom_command(
    OUTPUT "${stack_report_file}"
    DEPENDS lab5.elf
    COMMAND niosv-stack-report -p "${ToolchainPrefix}" lab5.elf
    COMMENT "Reporting memory available for stack + heap in lab5.elf."
    VERBATIM
)
add_custom_target(niosv-stack-report ALL DEPENDS "${stack_report_file}")

# Generate HEX file(s) from lab5.elf using elf2hex tool.
# Note : If ECC Full is enabled, width of 39 is set for NiosV TCM. Otherwise, 32.
add_custom_command(
    OUTPUT "onchip_memory2_0.hex"
    DEPENDS lab5.elf
    COMMAND elf2hex lab5.elf -o onchip_memory2_0.hex -b 0x00000000 -w 32 -e 0x0003FFFF -r 4
    COMMENT "Creating onchip_memory2_0.hex."
    VERBATIM
)
add_custom_command(
    OUTPUT "sdram.hex"
    DEPENDS lab5.elf
    COMMAND elf2hex lab5.elf -o sdram.hex -b 0x08000000 -w 32 -e 0x0BFFFFFF -r 4
    COMMENT "Creating sdram.hex."
    VERBATIM
)
add_custom_target(create-hex ALL DEPENDS "onchip_memory2_0.hex" "sdram.hex")
