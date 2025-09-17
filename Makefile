CC     := gcc
CFLAGS := -g -Wall -Wextra -O0
TARGET := src/app      # бинарник будет в src/
SRC    := $(wildcard src/*.c)
OBJ    := $(SRC:.c=.o)

.PHONY: all build clean rebuild dirs

all: build

build: dirs $(TARGET)

$(TARGET): $(OBJ)
	$(CC) $(CFLAGS) -o $@ $(OBJ)

dirs:
	mkdir -p $(dir $(TARGET))

clean:
	rm -f $(TARGET) src/*.o

rebuild: clean build
