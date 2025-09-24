# Карусель — стартовый экран (SwiftUI, iOS 15+)

Модульная архитектура на SwiftUI с темой, MVVM, координатором и сервисами. Готово к расширению под новые платформы.

## Структура

- `Resources/DesignTokens.swift` — тема (цвета, типографика, отступы, радиусы).
- `Models/Platform.swift` — модель платформы, конфиги, сервисы и протоколы.
- `Services/MicrophoneService.swift` — разрешения микрофона (протокол + Mock).
- `Services/PlatformService.swift` — провайдер платформ (Mock/Default).
- `Coordinator/StartCoordinator.swift` — навигация.
- `ViewModels/PlatformCardViewModel.swift` — состояние карточки, микрофон.
- `Views/PlatformCard.swift` — переиспользуемая карточка.
- `Views/MainView.swift` — список карточек и тулбар.
- `Resources/Localizable.strings (English).strings`, `Resources/Localizable.strings (Russian).strings` — локализация.
- `Tests/PlatformCardViewModelTests.swift`, `Tests/StartViewTests.swift` — примеры тестов.

## Интеграция в Xcode

1. Скопируйте файлы из папок `Models/`, `Services/`, `Coordinator/`, `ViewModels/`, `Views/`, `Resources/` в проект.
2. Добавьте `Localizable.strings` для `English` и `Russian` (Base по желанию).
3. Добавьте ассеты в `Assets.xcassets` (см. ниже).
4. Убедитесь, что таргет iOS 15+.

### Info.plist

Добавьте ключ и описание использования микрофона:

- `NSMicrophoneUsageDescription` — "Voice capture for composing posts" / "Доступ к микрофону для записи голоса".

## Запуск превью

Откройте `MainView.swift` и включите Canvas. Превью используют `MockPlatformService` и `MockMicrophoneService`.

## Тесты

- Unit: `PlatformCardViewModelTests` проверяет переход состояния при разрешении.
- UI (пример): `StartViewTests` — проверяет наличие трёх кнопок действий (по локализованным названиям).
- Запуск: Product → Test или `⌘U`.

## Ассеты и экспорт из Figma

Ожидаемые имена ассетов:

- Логотипы:
  - `logo_linkedin.svg` (+fallback PNG@2x)
  - `logo_instagram.svg` (+fallback PNG@2x)
- Иконки действий:
  - `icon_pencil.pdf` (или SF Symbols `pencil`)
  - `icon_mic.pdf` (или SF Symbols `mic.fill`)
  - `icon_settings.pdf` (или SF Symbols `slider.horizontal.3`)
- Градиенты (каталог цветов/градиентов):
  - `#0E76A8` → `#004182` (LinkedIn)
  - `#F58529` → `#DD2A7B` → `#8134AF` → `#515BD4` (Instagram)

Рекомендации по экспорту:

- Логотипы: SVG (в Xcode как PDF/SVG с Preserve Vector Data), дополнительно PNG@2x как запас.
- Иконки: 24x24 PDF, Single Scale.
- Убедитесь в правильных названиях файлов как указано выше.

## Локализация

Ключи:

- `create_title_<platform>`
- `create_subtitle_<platform>`
- `action_type`, `action_speak`, `action_settings`

Использование в коде через `LocalizedStringKey`.

## Как добавить новую платформу (3–5 шагов)

1. Добавьте `case` в `PlatformType` и конфиг в `PlatformService` (градиент, `logoAssetName`, `titleKey`, `subtitleKey`). // TODO: Add new platform here
2. Добавьте строки в `Localizable.strings` для EN/RU (`create_title_<platform>`, `create_subtitle_<platform>`).
3. Положите логотип `logo_<platform>.svg` в `Assets.xcassets`.
4. (Опционально) Реализуйте специфический сервис/действия и навигацию в `StartCoordinator`.
5. Проверьте превью и Accessibility.

## Темизация

Меняйте значения в `DesignTokens` (цвета, шрифты, отступы, радиусы). Все компоненты используют токены.

## Пример использования

В `Carousel_testApp.swift` замените содержимое на:

```swift
import SwiftUI

@main
struct Carousel_testApp: App {
    var body: some Scene {
        WindowGroup {
            MainView()
                .preferredColorScheme(.dark)
        }
    }
}
```

## Команды (если используете SwiftPM)

```bash
swift build
swift test
```


