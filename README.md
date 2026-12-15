<p align="center">
  <img src="assets/images/glass_croissant.png" width="140" alt="Корочка">
</p>

<h1 align="center">Корочка</h1>

<p align="center">Предзаказ свежей выпечки в пекарне «Корочка»</p>

<p align="center">
  <a href="../../actions/workflows/ci-cd.yml"><img src="../../actions/workflows/ci-cd.yml/badge.svg" alt="CI/CD"></a>
  <a href="../../releases/latest"><img src="https://img.shields.io/badge/version-1.0.0-E8833A" alt="Version"></a>
  <img src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/platform-Android%20%7C%20Web-3DDC84?logo=android&logoColor=white" alt="Platforms">
  <img src="https://img.shields.io/badge/Material-3-757575?logo=materialdesign&logoColor=white" alt="Material 3">
</p>

| Покупатель | Администратор |
|---|---|
| Каталог, корзина, заказ ко времени, отзывы, истории гостей, карта гостя | Очередь заказов, наличие товаров, отчёт за день |

## Установка

Нужен Flutter 3.50 или новее: [установка Flutter](https://docs.flutter.dev/get-started/install).

**Linux.** make обычно уже есть, если нет:

```bash
sudo apt install make
```

**Windows.** Добавить папку `flutter\bin` в `PATH`, поставить make и перезапустить терминал:

```powershell
winget install ezwinports.make
```

Команды дальше запускаются в PowerShell из папки проекта. Если нет Chrome, запускайте `make run DEVICE=edge`.

## Запуск

```bash
make get
make run
```

Без make можно запустить напрямую:

```bash
flutter pub get
flutter run -d chrome --dart-define-from-file=.env.test
```

## Команды

| Команда | Что делает |
|---|---|
| `make get` | Ставит зависимости |
| `make run` | Запускает в Chrome |
| `make run DEVICE=<id>` | Запускает на устройстве из `flutter devices` |
| `make test` | Тесты |
| `make check` | Формат, анализ и тесты, как в CI |
| `make format` | Форматирует код |
| `make build-web` | Web в `build/web`, регистрация закрыта |
| `make build-apk` | APK в `build/app/outputs/flutter-apk` |
| `make clean` | Чистит сборку |

## Демо-учётки

| Роль | Телефон | Пароль |
|---|---|---|
| Администратор | `+7 999 000-00-00` | `admin` |
| Покупатель | `+7 900 111-22-33` | `anna` |
| Покупатель | `+7 900 444-55-66` | `oleg` |

Пароли лежат в `.env.test`. Без него учёток нет.

## Подпись APK

Ключ лежит в `android/app/upload-keystore.jks`, настройки в `android/key.properties`. Без них APK подписывается debug-ключом.

```properties
storeFile=upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```
