# Stage 06 — Audio-reactive visual layer

Прочитай AGENTS.md, V0.1_SPEC, ARCHITECTURE, ASSETS, ACCEPTANCE. Цель — добавить визуальную реактивность, не музыкальный плеер, не синтез песен, не скрытый захват аудио.

- Введи AudioFeatureSource contract: norm bass/mid/treble, validity/source type, sampling rate metadata если нужно. Null по умолчанию, deterministic non-musical envelope для теста, bounded smoothing/decay, clamp и управление интенсивностью.
- Свяжи это с аккуратными визуальными компонентами (предпочтительно немного city window emission/тонкие частицы или световая интенсивность, не превращай апартаменты в клуб). Никаких резких вспышек; reduced-motion/disable влияет на эффект. Пользователь явно включает Audio-reactive mode. Подпись «Test signal» для симулятора, не «System audio».
- Timebox platform capability spike: выясни доступность реального захвата системного звука на текущей ОС из проверенных API. Только если реально поддержан/разрешён, реализуй отдельный provider с opt-in, без микрофона по умолчанию, без записи или сети. Не записывай или распространяй музыку, не добавляй музыку в runtime. Если невозможно без платформы/разрешений, оставь интерфейс и labeled unavailable; это честная частичная реализация P1.
- Тесты deterministic envelope, zero/clamp, disable/disconnect/decay, opt-out, visual target max ranges; при доступной GUI проверь эффект. Реальная реакция системного аудио подтверждается только physical source test, иначе NOT RUN/DEFERRED. Не ставь зависимости только чтобы симулировать «реальный» capture.
- Проверь не ломается ли UX и performance при disabled.

Done: FL-10 visual mechanics; actual source отдельно. STATUS, локальные коммиты напр. `feat: add opt-in audio-reactive visuals`. Следующий codex/07_DESKTOP_HOST.md.
