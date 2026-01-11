CC=arm-none-eabi-gcc
OBJCOPY=arm-none-eabi-objcopy
PROJECT_NAME=STM32F407VGT6
SPL=${HOME}/Libraries/STM32F4xx_DSP_StdPeriph_Lib_V1.9.0
#MY_LIBRARY=${HOME}/ProgrammingLibraries/MyProgrammingLibraries/STM32F4
FLASH=${SPL}/linkers/STM32F407VGTX_FLASH.ld

# source code files
SRCS=startup_stm32f40_41xxx.s main.c

SRCS += system_stm32f4xx.c

# set compiler flags
CFLAGS = -mcpu=cortex-m4 -g3 -std=c17
CFLAGS += -mfpu=fpv4-sp-d16 -mfloat-abi=hard -mthumb
CFLAGS += -DUSE_STDPERIPH_DRIVER -DSTM32F40_41xxx
CFLAGS += -Os -flto -ffunction-sections -fdata-sections -Wall
CFLAGS += -T${FLASH}
CFLAGS += -Wl,--gc-sections
CFLAGS += -Wl,--no-warn-rwx-segments
CFLAGS += -Wl,--print-memory-usage -static
CFLAGS += --specs=nano.specs
#CFLAGS += --specs=rdimon.specs
CFLAGS += -Wl,--start-group
#CFLAGS += -lgcc -lrdimon
CFLAGS += -lc -lm
CFLAGS += -Wl,--end-group

CFLAGS += -I.
CFLAGS += -I${SPL}/Libraries/CMSIS/Include
CFLAGS += -I${SPL}/Libraries/STM32F4xx_StdPeriph_Driver/inc
CFLAGS += -I${MY_LIBRARY}/Include

# object files
OBJS=$(SRCS:.c=.o)

# set search path for library source code files
vpath %.c ${SPL}/Libraries/STM32F4xx_StdPeriph_Driver/src \
vpath %.c ${MY_LIBRARY}/Source \

# rule to compile project's files
.PHONY: all load clean
all: project
project: ${PROJECT_NAME}.elf
${PROJECT_NAME}.elf: ${SRCS}
	${CC} ${CFLAGS} $^ -o $@
	${OBJCOPY} -O ihex ${PROJECT_NAME}.elf ${PROJECT_NAME}.hex
	${OBJCOPY} -O binary ${PROJECT_NAME}.elf ${PROJECT_NAME}.bin

# flash the code into the STM32 chip
load: project
	st-flash write ${PROJECT_NAME}.bin 0x08000000

# clean up the project
clean:
	rm -f *.o *.elf *.hex *.bin
