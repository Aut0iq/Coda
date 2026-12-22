## Coda 0.1.3

- Отмечайте треки внутри альбома и собирайте общий список из нескольких релизов. При повторе загрузки Coda помнит, какие треки вы исключили.
- Coda загружает все страницы альбомов и треков, доступные через Deezer. Разные издания с одинаковым названием остаются в списке.
- При открытии сервера приложение запрашивает обновление API до своей версии. Сервер дождётся свободной очереди. **Для перехода с 0.1.2 и более ранних версий** один раз выберите «Меню» → «Обновить сервер» и подключитесь по SSH. Автообновление работает с systemd и официальным образом Coda.

- Pick individual tracks and queue multiple releases together. Retries remember your selection.
- Coda loads every album and track page available from Deezer and keeps distinct editions with matching titles.
- Opening a server requests the matching API version. The server waits for an idle queue. **Servers on 0.1.2 or earlier** need one manual SSH update through the menu. Automatic updates require systemd and the official Coda image.

## Which file to download · Какой файл скачать

| File · Файл | For · Для кого |
|---|---|
| **`coda-<version>-arm64-v8a.apk`** | Almost every phone and tablet made after ~2017 — **start here**. Почти любой телефон и планшет после 2017 года — **начни с него**. |
| `coda-<version>-armeabi-v7a.apk` | Older 32-bit ARM devices. Старые 32-битные ARM-устройства. |
| `coda-<version>-x86_64.apk` | Android emulators on a PC, Chromebooks, x86 tablets. Эмуляторы на ПК, Chromebook, x86-планшеты. |
| `coda-<version>-x86.apk` | Old 32-bit x86 devices and emulators. Старые 32-битные x86-устройства и эмуляторы. |
| `coda-<version>-universal.apk` | Not sure? Works on all of the above, but the file is about 2.5× bigger. Не уверен? Подойдёт везде, но файл примерно в 2,5 раза больше. |

**Install · Установка:** open the APK on the device and allow “install unknown apps” for the app you opened it from.
Откройте APK на устройстве и разрешите «установку из неизвестных источников» для приложения, из которого открываете файл.

`SHA256SUMS.txt` lets you verify the download · файл `SHA256SUMS.txt` нужен для проверки загрузки.

The APKs are signed with the standard Android debug key: fine for sideloading, not for Google Play. An update installs
over the previous one only if it was signed with the same key.
APK подписаны стандартным отладочным ключом Android: для установки напрямую подходит, для Google Play — нет. Обновление
встаёт поверх предыдущей версии только если подписано тем же ключом.

Need help setting up a server? See the [README](https://github.com/aut0iq/Coda#readme) ·
Нужна помощь с настройкой сервера? Смотри [README](https://github.com/Aut0iq/Coda#русский).

---
