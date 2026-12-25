# LibreCAD для AltLinux: свежая версия из Sisyphus, собранная под p11

Клон gear-репозитория ALT `https://git.altlinux.org/gears/l/librecad.git`.
Ветка **`afalina`** = тег ALT `2.2.1.6-alt1` (ветка sisyphus) и наши правки:

- `Release: alt1.afalina1` и запись в `%changelog` (`librecad.spec`);
- `update-sources.sh` и этот файл.

Своих изменений в программе нет: в p11 лежит 2.2.0.2 (апрель 2024), в Sisyphus
последний стабильный выпуск 2.2.1.6 (октябрь 2026). Release выше `alt1`, поэтому
apt выбирает наш пакет. Когда в p11 придёт версия не старее нашей, форк можно
бросить: удалить rpm из `~/aflinux/repo` и брать пакет из p11.

Ветки ALT (`sisyphus`, `p11`) не трогаем, все правки только в `afalina`.

Пакеты: `librecad` (программа), `librecad-data` (шрифты, штриховки, библиотека
деталей, переводы; ставится сам), `librecad-plugins` (дополнения).

## Описание программы

### Что это и для чего

LibreCAD это двумерный САПР: планы помещений, чертежи деталей, схемы. Рабочий
формат DXF, чертежи DWG открываются, но не сохраняются. Для трёхмерных моделей
нужен FreeCAD. Кроме окна есть консольный режим: перевод DXF в PDF, PNG и SVG.

### Установка

От root:

```bash
apt-get update && apt-get install librecad librecad-plugins
```

### Настройка

| Что | Где |
|---|---|
| единицы, язык окна и команд | спрашивает при первом запуске, русский подставляется сам |
| остальные настройки | меню «Параметры» |
| файл настроек | `~/.config/LibreCAD/LibreCAD.conf` |
| шрифты, штриховки, библиотека | `/usr/share/librecad` |
| дополнения | `/usr/lib64/librecad/plugins`, меню «Дополнения» |

### Как пользоваться

1. Файл → Создать, в параметрах чертежа задать единицы и формат листа.
2. Завести слои (оси, контуры, размеры) и выбрать текущий.
3. Чертить инструментами слева или командами в командной строке программы.
4. Включить привязки (концы, центры, пересечения) на нижней панели.
5. Проставить размеры и текст, сохранить в DXF.
6. Предварительный просмотр печати: масштаб и положение на листе, затем печать
   или экспорт в PDF.

### Примеры

Чертёж в PDF, вписать в лист A4 (альбомный):

```bash
librecad dxf2pdf -a -p 297x210 -o plan.pdf plan.dxf
```

В масштабе 1:100, чёрно-белый, сразу несколько файлов в каталог:

```bash
librecad dxf2pdf -c -m -s 0.01 -t ~/pdf *.dxf
```

Картинка и SVG:

```bash
librecad dxf2png -r 2000x1000 -o plan.png plan.dxf
librecad dxf2svg -o plan.svg plan.dxf
```

На сервере без графики добавить перед командой `QT_QPA_PLATFORM=offscreen`.

### Быстрые команды

| Задача | Команда |
|---|---|
| запуск | `librecad` |
| открыть чертёж | `librecad чертёж.dxf` |
| справка | `librecad --help` |
| ключи перевода в PDF | `librecad dxf2pdf -h` |
| подробный журнал в терминал | `librecad -d6` |
| сбросить настройки | переименовать `~/.config/LibreCAD` |

Программа упала: отчёт лежит в `~/.local/share/crash-*.log`.

### Что проверено

Пакет поставлен в чистую систему p11. Окно открыло DXF с отрезком и окружностью,
интерфейс русский, меню «Дополнения» есть. Все команды из раздела «Примеры»
выполнены и создали файлы.
Чертежи DWG, печать на принтер и работа отдельных дополнений не проверялись.

## Сборка и выкладка

```bash
cd ~/aflinux/git/RPM/librecad
git checkout afalina
~/aflinux/git/RPM/build-gear.sh librecad
```

rpm попадает в `~/aflinux/repo/x86_64/RPMS.aflinux`, src.rpm в
`~/aflinux/repo/srpm`, индексы пересобираются, ветки и теги уходят на GitHub.

## Обновление на новую версию ALT

### Скриптом

```bash
cd ~/aflinux/git/RPM/librecad
./update-sources.sh          # до новейшего тега ветки sisyphus
./update-sources.sh -t ТЕГ   # до указанного тега ALT
./update-sources.sh -c       # то же + сборка и выкладка (build-gear.sh)
```

Скрипт вызывает общий `../update-alt-fork.sh`: забирает теги ALT, вливает
новый тег в ветку `afalina` (`git merge`, история сохраняется), собирает
spec трёхсторонним слиянием (Version, Release и changelog из ALT, наши
строки сохраняются), ставит Release `<релиз ALT>.afalina1`, пишет
changelog, коммитит и ставит тег. Версия не новее: `already up to date`.

Новая версия Sisyphus может требовать библиотеки новее, чем в p11: тогда сборка
в hasher падает на BuildRequires. Варианты: остаться на прежнем теге
(`git reset --hard <прежний тег afalina>` и удалить новый тег) или дождаться
библиотеки в p11.

### Вручную

1. Забрать теги ALT: `git fetch origin --tags`, посмотреть
   `git log --oneline origin/sisyphus -5`.
2. Влить новый тег в afalina: `git merge <тег>` (например 2.2.1.7-alt1).
   Конфликт в spec: взять spec из тега (`git checkout <тег> -- librecad.spec`)
   и заново вписать `Release: <релиз>.afalina1`.
3. Запись в changelog:
   `add_changelog -e "- Rebuild of Sisyphus <версия> for p11 (AltLinux)." librecad.spec`
4. `git commit -a && gear-create-tag`
5. `~/aflinux/git/RPM/build-gear.sh librecad`

## Что встроено и почему

Системные: Qt 5.15, FreeType, muParser, boost. Встроены в исходники LibreCAD и
собираются вместе с ним: libdxfrw (чтение и запись DXF и DWG; в p11 версия 0.6.3
2016 года, LibreCAD развивает свою копию) и jwwlib (формат JWW, отдельного пакета в p11 нет).
Рецепта для LibreCAD в epm нет, сравнивать не с чем.

## Зеркало на GitHub

Репозиторий https://github.com/antioff/librecad (публичный: GPLv2, форк gear
ALT), remote `github`. Пуш идёт сам в конце каждой `build-gear.sh librecad`;
после коммита без сборки: `~/aflinux/git/RPM/push-github.sh librecad`.
