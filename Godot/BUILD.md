# Сборка для Windows x64
Открой project.godot в Godot 4.7.2 и установи шаблоны экспорта той же версии в меню редактора. Для теста нажми F5.

Для сборки создай каталог win рядом с каталогом Godot. Из каталога Godot запусти команды, подставив путь к редактору вместо godot, если он отсутствует в PATH.

```
godot --headless --import
godot --headless --export-release Windows ../win/22-22.exe
```

Сохрани EXE и PCK вместе. При распространении приложи README.txt и файлы [LICENSE.txt](https://github.com/godotengine/godot/blob/4.7.2-stable/LICENSE.txt) и [COPYRIGHT.txt](https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt) из репозитория движка.

Для 0.3 приложи также Manrope-OFL.txt и Oswald-OFL.txt. Проверка после импорта выполняется из каталога Godot командой `godot --headless -s smoke.gd`. В тесте вместо микрофона используется синтетический сигнал. Ожидается строка PASS.

Фон winter.png создан с помощью генерации изображений для меню игры. Атмосферная дорожка midnight.wav и звук кнопки tap.wav синтезированы для проекта. Тест smoke.gd проверяет переходы, высоту капсулы, препятствие, приближение на разных шагах времени и обработку тестового аудиосигнала.
