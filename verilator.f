// Строгий режим проверки синтезируемости
-Wall
--lint-only

// Пути к исходникам всех ваших проектов в репозитории
-Iled_blink/src
-Ipmod_controller/src

// Если в проектах появятся подпапки с IP-ядрами Gowin (например, gowin_rpll), добавьте их так:
// -Ipmod_controller/src/gowin_rpll

// Подавление предупреждений, мешающих при работе с IP-ядрами Gowin
-Wno-DECLFILENAME
-Wno-PINMISSING
-Wno-UNUSED
-Wno-PROCASSINIT
