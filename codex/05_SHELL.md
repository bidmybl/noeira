# Stage 05 — Visual shell, settings and usability

Прочитай AGENTS.md, VISUAL_DIRECTION, V0.1_SPEC, ACCEPTANCE; проверь реальное состояние. Цель: закончить минимальный оригинальный визуальный интерфейс вокруг мира; UI вторичен. Не копируй интерфейс чужого продукта и не внедряй отдельный фреймворк.

- Создай единое компактное theme/theme tokens: restrained translucent dark panels, muted accents, хорошие margins, legible typography, focus state. Мир занимает основное пространство; у Ambient минимум UI, Immersive контекстная подсказка, Creator компактный inspector только при необходимости.
- Сделай рабочие переходы Ambient/Immersive/Creator; F1/видимый доступ к настройкам, Esc безопасно закрывает menu и release pointer. В standalone есть доступный Exit и способ вернуться к обычной работе. При resize не наслаивай интерфейс на мир. Не обещай native wallpaper до Stage 07.
- Свяжи settings с существующим Environment, preset, weather, local time, lighting, reduced motion, sensitivity, camera choice, сохранением состояния. Quality presets High/Medium/Low (реальные различия эффектов; renderer change только если механизм поддержан и требует restart при необходимости), caps Ambient 30/15 и Immersive 60, корректное low-power/pause поведение где доступно. Не скрывай fallback.
- Не показывай Notes, AI, Workspace, Studio, кнопки с TODO. Не добавляй декоративных текстов/пустых карточек. Временный audio пункт не показывать до реальной работы Stage 06.
- Проверяй реальный UI при 1280×720, 1920×1080 и resize: читаемость, keyboard navigation, отсутствие overlap/clipping, Esc/focus, каждый control реально меняет состояние, settings roundtrip; capture before/after. Если GUI нет, запиши NOT RUN и точные manual steps. Автотесты mode/settings/pause paths и регрессии.

Done: FL-09/12 части, все доступные проверки плюс STATUS. Локальные коммиты напр. `feat: add minimal world controls and quality presets`. Следующий codex/06_AUDIO_REACTIVITY.md.
