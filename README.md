# SpaceMemory

Игра Concentration (поиск пар карточек) для iOS по лекциям курса АМУ (на основе Stanford CS193p): Swift, UIKit, Storyboard, паттерн MVC.

## Возможности

- Экран настроек перед игрой: тема (Космос, Погода, Цифры) и размер поля (8, 12 или 16 пар).
- Тема «Цифры»: парой считаются две карты с суммой 10.
- Несовпавшие карты сами закрываются через 1,5 секунды.
- Счёт: +1 за пару, −2 за промах (не ниже нуля). Счётчик ходов Flips.
- Кнопки: «New Game» (снова открывает настройки), «Shuffle» (перемешать закрытые карты), «Hint» (одна подсказка за игру, −2 очка).
- По окончании игры показывается окно с результатом.

## Что внутри

- `Card.swift` — модель карты: `struct Card: Hashable`, `identifier`, значение для темы «Цифры».
- `Theme.swift` — `enum Theme` с наборами эмодзи.
- `Concentration.swift` — модель игры: `chooseCard(at:)`, `indexOfTheOneAndOnlyFaceUpCard`, счёт, `shuffle()`, `hint()`, `extension Collection { oneAndOnly }`.
- `ViewController.swift` — контроллер игры: карты создаются кодом в Stack View, `updateViewFromModel()`, словарь `[Card: String]` для эмодзи.
- `SettingsViewController.swift` — экран настроек (два Segmented Control и кнопка «Взлёт!»).
- `Main.storyboard` — два экрана на Auto Layout.

## Как запустить

1. Code → Download ZIP, распаковать.
2. Открыть `SpaceMemory.xcodeproj` в Xcode 14 или новее.
3. Выбрать симулятор iPhone (или My Mac (Designed for iPad)) и нажать ▶.
