# SpaceMemory

Игра на поиск пар карточек (Concentration) для iOS, Swift + UIKit, паттерн MVC.

Тёмная космическая тема. Карты — своя view с рисованием через Core Graphics (градиент и звёзды на рубашке), сетка из вложенных UIStackView на Auto Layout, нижняя панель с иконками SF Symbols, таймер, совпавшие пары исчезают. Модель — struct Concentration с mutating-методами, extension Int.arc4random, словарь [Card: String] для эмодзи.

## Как запустить

1. Скачать: Code → Download ZIP, распаковать.
2. Открыть `SpaceMemory.xcodeproj` в Xcode 14 или новее.
3. Выбрать симулятор iPhone (или My Mac (Designed for iPad)) и нажать ▶.

Для запуска на своём iPhone: Signing & Capabilities → Team → свой Apple ID, и поменять Bundle Identifier на уникальный.
