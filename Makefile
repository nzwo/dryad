CC = gcc

CFLAGS = -std=c99 -Wall -Wextra -O3 -fvisibility=hidden
NAME = libdryad.a

INC_DIRS = include
INC_FLAGS = $(addprefix -I,$(INC_DIRS))

PKGS =

BACKEND ?= ALSA

ifeq ($(BACKEND),ALSA)
    CFLAGS += -DDRYAD_ALSA
    PKGS += alsa
endif

PKG_CFLAGS = $(shell pkg-config --cflags $(PKGS))

SRCS = $(shell find src -name "*.c")
OBJS = $(SRCS:%.c=build/%.o)
DEPS = $(OBJS:.o=.d)

all: $(NAME)

-include $(DEPS)

$(NAME): $(OBJS)
	@echo "Archiving $@..."
	@ar rcs $@ $(OBJS)

build/%.o: %.c
	@mkdir -p $(dir $@)
	@echo "CC $<"
	@$(CC) $(CFLAGS) $(PKG_CFLAGS) $(INC_FLAGS) -MMD -MP -c $< -o $@

clean:
	@echo "Cleaning..."
	rm -rf build $(NAME)

print-libs:
	@echo $(abspath libdryad.a)
	@pkg-config --libs $(PKGS)

print-incs:
	@for dir in $(INC_FLAGS); do \
	    case $$dir in \
	        -I*) echo -n "-I$(abspath $${dir#-I}) " ;; \
	        *) echo -n "$$dir " ;; \
	    esac; \
	done
	@echo

.PHONY: all clean print-libs print-incs