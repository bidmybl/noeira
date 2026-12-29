# Stage 04 — Interactive objects, Creator and persistence

Прочитай AGENTS.md, ARCHITECTURE, V0.1_SPEC, ACCEPTANCE, текущее состояние. Цель: сделать мир личным, а не просто наблюдаемым.

- Создай reusable interactable component + allowlisted action registry с типизированным/валидированным payload и stable IDs. Не исполняй произвольные скрипты/пути из save. В Immersive E или указатель с raycast на дистанции; покажи маленькую контекстную подсказку и clear state (не постоянный HUD).
- Подключи к существующим физическим объектам: лампа действительно меняет свет, штора/жалюзи открывает/закрывает вид, дисплей изменяет визуальное состояние, clock отображает выбранное время мира. Нет фейковых всплывающих сообщений вместо действия.
- Реализуй Creator как lightweight in-world editor, не Blender: выбор predefined prefab (lamp/decor/clock), placement на валидной поверхности с preview, transform move/rotate, delete с подтверждением/undo, inspect допустимых properties (например tint/intensity); доступные совместимые action bindings. Ограничь границы комнаты, ID, типы, значения и расположение. Не допускай произвольных мешей/скриптов или несогласованных действий; ошибка отображается ненавязчиво.
- Добавь StateStore schema version, safe write/debounce/backup recovery, сохранение atmosphere, scene id, preset, существующих и созданных object states/transforms/properties. user:// только. Нормальный перезапуск не восстанавливает pointer capture; safe mode. Сброс мира подтверждается; corrupt/unknown schema не крашит.
- Unit/runtime tests: action validity, invalid placement/duplicate, create/move/rotate/remove, restore roundtrip через временную директорию, unknown type/schema, corrupt data, reset/camera safe. Manual creator iteration если GUI есть, убедись что объект реально виден/реагирует и сохранён. Не называй тесты GUI при headless.
- Никакой note CRUD; будущем workspace использует тот же action seam. Не создавай произвольную plugin-систему.

Done: FL-06/07/08. STATUS с acceptance evidence, локальные коммиты по модулям напр. `feat: enable world object interactions`, `feat: add object creator and save state`. Следующий codex/05_SHELL.md.
