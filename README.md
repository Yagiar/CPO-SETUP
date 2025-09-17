# CPO-SETUP

Ниже краткая инструкция, как запустить виртуальную машину (Debian 12) через QEMU, собрать проект и запустить/отладить приложение из этой рабочей папки.

## 1) Запуск виртуалки (QEMU)

Предполагается, что у вас есть файл диска `hd0.qcow2` (см. комплект) и установлен QEMU.

Пример команды запуска (2 ГБ RAM, 4 vCPU, проброс SSH на 5555):

```bash
qemu-system-x86_64 -m 2048M -hda hd0.qcow2 -smp 4 -machine q35 -device e1000,netdev=net0 \
	-netdev user,id=net0,hostfwd=tcp::5555-:22
```

Пояснения:
- `-m 2048M` — оперативная память для VM (можно менять).
- `-smp 4` — число виртуальных CPU.
- `-netdev user,...,hostfwd=tcp::5555-:22` — пробрасывает порт 5555 на хосте в 22 (SSH) внутри VM.

Учётная запись по умолчанию:
- логин: `user`
- пароль: `student`

Проверка подключения с хоста:

```bash
ssh -p 5555 user@127.0.0.1
```

## 2) Подготовка окружения внутри VM (первый раз)

Выполните в VM (или по SSH):

```bash
sudo apt-get update
sudo apt-get install -y build-essential gdb rsync
mkdir -p /home/user/test
```

## 3) Синхронизация, сборка и запуск из VS Code(на винде в целом тоже самое, только hot-key отличается)

В этом репозитории настроены задачи VS Code в `.vscode/tasks.json`.

- Build (Cmd+Shift+B → «Build on VM»):
	1. Синхронизирует текущую папку в `/home/user/test` на VM (rsync по SSH 127.0.0.1:5555).
	2. Запускает `make rebuild` на VM.
	В результате бинарник появляется по пути `/home/user/test/src/app`.

- Run (Terminal → Run Task → «Run on VM»):
	Запускает приложение на VM: `/home/user/test/src/app`.

- Clean (Terminal → Run Task → «Clean on VM»):
	Делает `make clean` на VM.

Отладка (F5 → «Debug remote over ssh») использует GDB по SSH и автоматически запускает «Build on VM» перед стартом.

## 4) Ручные команды (если хотите без задач VS Code)

С хоста (macOS) можно выполнить те же действия вручную:

Синхронизация исходников в VM:
```bash
rsync -az --delete \
	--exclude 'src/app' --exclude 'src/*.o' \
	/Users/<user>/Downloads/test_CPO/ \
	-e 'ssh -p 5555' \
	user@127.0.0.1:/home/user/test/
```

Сборка на VM:
```bash
ssh -p 5555 user@127.0.0.1 'cd /home/user/test && make -j rebuild'
```

Запуск приложения на VM:
```bash
ssh -p 5555 user@127.0.0.1 '/home/user/test/src/app'
```

Проверка формата бинарника (должен быть ELF, а не Mach-O):
```bash
ssh -p 5555 user@127.0.0.1 'file /home/user/test/src/app'
```

## 5) Частые проблемы

- «not in executable format»: На VM оказался бинарник, собранный на macOS (Mach‑O). Решение: выполните «Clean on VM» → «Build on VM». В rsync уже настроено исключение `src/app` и `src/*.o`, чтобы не затирать ELF.
- Нет подключения по SSH: проверьте, что QEMU запущен с `hostfwd=tcp::5555-:22` и VM работает, затем `ssh -p 5555 user@127.0.0.1`.
- Нет компилятора на VM: установите `build-essential` (см. раздел 2).

## 6) Структура сборки

- Сборка управляется `Makefile` (CMake не требуется).
- Итоговый бинарник: `/home/user/test/src/app`.
- Исходники: `src/*.c`.

Готово! Если нужно — добавлю сюда раздел про настройку SSH‑ключей (чтобы не вводить пароль) и примеры с gdbserver.