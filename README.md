# 🎆 NewYear OS

Персональный Linux-дистрибутив на базе **Arch Linux** с окружением **KDE Plasma**,
собранный через **archiso**. Ориентирован на твою конфигурацию:

- **Графика:** AMD Radeon RX 580 (Polaris, GCN4) — драйверы `amdgpu` + Mesa/RADV Vulkan
- **Платформа:** Intel Xeon X99 (LGA2011-3) — `intel-ucode`, включён VT-d (`intel_iommu=on`)
- **Фокус:** игры + работа, с уклоном в игры

ISO является одновременно **live-средой** (можно попробовать без установки) и
**установочным носителем** (встроен `archinstall` для установки на диск).

---

## Содержание

- [Что внутри](#что-внутри)
- [Способы получить готовый ISO](#способы-получить-готовый-iso)
- [Сборка локально](#сборка-локально)
- [Установка на комп](#установка-на-комп)
- [Проверка драйверов RX 580](#проверка-драйверов-rx-580)
- [Сборка ISO в облаке (GitHub Actions)](#сборка-iso-в-облаке-github-actions)
- [Структура репозитория](#структура-репозитория)
- [Настройки и кастомизация](#настройки-и-кастомизация)

---

## Что внутри

### Окружение
- **KDE Plasma** — `kde-plasma-desktop`, sddm-kde, konsole, тема Breeze, интеграция с браузером

### Игры
- **Steam** + **ProtonUp-Qt** (GE-Proton для лучшей совместимости)
- **Lutris** — запуск не-Steam игр
- **Wine / wine-staging** — запуск Windows-игр
- **gamemode** (Feral GameMode) — governor для приоритета игр
- `vulkan-radeon` (RADV), `mesa`, `lib32-mesa`, `vulkan-tools`, `glxinfo`

### Работа / офис
- Firefox, Thunderbird, LibreOffice, GIMP, Kdenlive, Kolourpaint, Audacity
- Obs Studio (стримы/запись), Discord, Telegram Desktop
- Flatpak (дополнительные приложения)
- Git, Neovim, Vim, zsh, tmux, rclone — инструменты разработки

### Драйверы & система
- `amdgpu` + `linux-firmware-amd-gpu` — RX 580
- `intel-ucode` — микрокоды Xeon X99
- `linux-firmware-intel-i915`, PipeWire + PulseAudio, NetworkManager, Bluetooth
- Boot-загрузчики: Syslinux (BIOS) + systemd-boot (UEFI), memtest86+

> Все пакеты — из официальных Arch репозиториев (core/extra/multilib).
> Пакет `ttf-mscorefonts-installer` (шрифты для Windows-игр) — из AUR,
> не входит в ISO; установишь вручную после установки, если нужен:
> `sudo pacman -S ttf-mscorefonts-installer` (или через AUR-хелпер).

---

## Способы получить готовый ISO

### Вариант 1 — Скачать готовый релиз (проще всего)

Готовый ISO собирается автоматически GitHub Actions и выкладывается в
[Releases](../../releases).

1. Открой репозиторий → вкладка **Releases**.
2. Скачай файл `newyearos-<версия>-x86_64.iso` (и контрольную сумму `.sha256`).
3. Проверь целостность:
   ```bash
   sha256sum -c newyearos-*.iso.sha256
   ```
4. Запиши ISO на флешку (см. [Установка на комп](#установка-на-комп)).

> Релиз появляется после первого успешного прогона workflow
> (ручной запуск **Actions → Build NewYear OS ISO → Run workflow**,
> или после контролируемого пуш-тейга `v*`).

### Вариант 2 — Собрать сам (на своей Arch-машине)

См. раздел [Сборка локально](#сборка-локально).

---

## Сборка локально

Требуется **Arch Linux** (rolling) с правом root и доступом к официальным зеркалам.

### 1. Установить зависимости
```bash
git clone <ссылка-на-репозиторий> newyearOS
cd newyearOS
sudo ./scripts/install-deps.sh
```

### 2. Собать ISO
```bash
sudo ./scripts/build.sh
```

Готовый образ появится в `./output/`:
```
newyearos-<дата>-x86_64.iso
```

### 3. Проверить контрольную сумму
```bash
sha256sum output/newyearos-*.iso
```

> Сборка занимает несколько минут и скачивает ~1–2 GB пакетов.
> Она должна выполняться на реальном Arch-системе (или в Arch-контейнере),
> потому что `mkarchiso` использует `pacstrap` и live-окружение Arch.

---

## Установка на комп

### Подготовка флешки
```bash
# 1. Скачиваешь ISO
# 2. Записываешь в флешку (размер = размеру ISO). Размер ~4-6 GB.
sudo dd if=newyearos-*.iso of=/dev/sdX bs=4M status=progress conv=fsync
#   /dev/sdX — без номера раздела, ВСЁ НА ФЛЕШКЕ. Сначала  backed up!
```

> Для UEFI-систем рекомендуется создать загрузочный UEFI-раздел (FAT32)
> или использовать tools вроде `Rufus`/`Ventoy`. ISO поддерживает
> **BIOS (syslinux)** и **UEFI (systemd-boot)** одновременно.

### Загрузка
1. Вкрути флешку, зайди в BIOS/UEFI, выбери флешку как загрузочный носитель.
2. Загрузится загрузчик **NewYear OS** со сплэшем.
3. Дождись загрузки KDE Plasma — залогинится пользователь `newyear`
   (автоплатформа, без пароля — это live-окружение).

### Установка на диск
1. Открой **Konsole** (или другой терминал).
2. Запусти инсталлятор:
   ```bash
   sudo archinstall
   ```
3. Следуй guided-запрошам:
   - Выбери **зеркало** (по умолчанию уже стоит российское, можно выбрать любое).
   - Выбери **таргет** (разделение): automatic или manual.
   - Выбери **файловую систему** (ext4 / btrfs / zfs).
   - Выбери **desktop**: `kde` (или `kde` профиль из archinstall).
   - Укажи **username** и **hostname** (например, `newyearos`).
   - Установи **bootloader**: `systemd-boot` (UEFI) или `grub`.
4. После перезагрузки ты вишь настроенную KDE-систему.

> На первоначальной загрузке появится welcome-окно с подсказками
> (скрипт `/root/newyearos-welcome.sh`).

---

## Проверка драйверов RX 580

После загрузки в терминале:

```bash
# Проверка OpenGL
glxinfo | grep -A2 "OpenGL renderer"
# Ожидается: "AMD Radeon RX 580 ..."

# Проверка Vulkan
vulkaninfo --summary | grep "GPU"
# Ожидается: radeon / Polaris
```

Если драйверы работают — GPU распознан, игры запустятся через
Steam/Proton либо Lutris.

---

## Сборка ISO в облаке (GitHub Actions)

Workflow `.github/workflows/build-iso.yml` собирает ISO в контейнере
`archlinux:latest` и выкладывает результат:

- как **artifact** (30 дней), и
- в **GitHub Release** (при тейгах `v*` или ручном запуске).

### Способы запустить
1. **Ручной:** Actions → «Build NewYear OS ISO» → «Run workflow».
2. **Автоматический:** Push в `main` (без релиза) или push-тейг `v1.0.0`.
3. **Расписание:** еженедельно по выходным.

После завершения в Release появится файл `.iso` + `.sha256`/`.md5`/`.sha512`.

> Примечание: GitHub Actions использует Arch-контейнер и имеет доступ к
> официальным зеркалам, поэтому сборка в облаке проходит корректно,
> даже если у тебя локально нет Arch.

---

## Структура репозитория

```
newyearOS/
├── archiso/
│   └── mkarchiso              # vendored-скрипт сборки (из archiso master)
├── configs/newyearos/         # профиль дистрибутива
│   ├── profiledef.sh          # имя ISO, загрузчики, squashfs-настройки
│   ├── pacman.conf            # конфиг pacman (репозитории, сигнатура)
│   ├── packages.x86_64        # список пакетов для ISO
│   ├── bootstrap_packages     # пакеты для bootstrap-режима
│   ├── syslinux/              # BIOS-загрузчик (меню, сплэш)
│   ├── efiboot/               # UEFI-загрузчик (systemd-boot)
│   └── airootfs/              # overlay-корневая filesystem
│       ├── etc/               # hostname, locale, mirrorlist, systemd-units
│       └── root/
│           └── customize_airootfs.sh   # кастомизация live-среды
├── scripts/
│   ├── install-deps.sh        # установка зависимостей сборки
│   └── build.sh               # локальная сборка ISO
├── .github/workflows/
│   └── build-iso.yml          # облачная сборка + релиз
└── README.md
```

---

## Настройки и кастомизация

### Добавить/убрать пакеты
Редактируй `configs/newyearos/packages.x86_64` — один пакет на строку.
После изменения пересобери ISO (локально или через Actions).

### Изменить сплэш / оформление
- Сплэш загрузчика: `configs/newyearos/syslinux/splash.png` (640×480).
- Заголовки меню: `configs/newyearos/syslinux/archiso_head.cfg`,
  `configs/newyearos/efiboot/loader/entries/01-archiso-linux.conf`.

### Изменить кастомизацию live-среды
Редактируй `configs/newyearos/airootfs/root/customize_airootfs.sh`:
- hostname, локали, timezone
- создание пользователя и автоплатформ
- настройки KDE, драйверов RX 580, welcome-скрипт

### Зеркала
`configs/newyearos/airootfs/etc/pacman.d/mirrorlist` — по умолчанию
российские зеркала (Яндекс, Федора, PNL) + official.
Можно изменить под свои нужды.

---

## Технические детали

- **Base:** Arch Linux (rolling) + archiso (proфиль на основе `releng`)
- **Загрузчики:** Syslinux (BIOS) + systemd-boot (UEFI), mixed-mode для x86_64
- **Rootfs:** squashfs (xz-сжатие)
- **Установка:** `archinstall` (guided), KDE Plasma по умолчанию
- **Live-окружение:** пользователь `newyear` (autologin, без пароля)

## Лицензия

Остальную часть — как Arch Linux (GPL). Собранный ISO и проект
распространяется «как есть» для личного использования.
