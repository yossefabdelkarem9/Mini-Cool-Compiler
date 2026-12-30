# Mini-Cool

## الملفات
| الفولدر | المحتوى |
|---|---|
| assignment1 | scanner.l (قواعد Flex) ، tokens.h (أرقام التوكنز) ، main.c (الطباعة) ، ملفات الاختبار .cl |
| assignment2 | scanner.l (نفس السكانر لكن مع Bison) ، parser.y (الجرامر) ، good.cl ، bad.cl |
| assignment3 | scanner.l ، parser.y (يبني الشجرة) ، node.h ، tree.c (طباعتها) ، interp.c (تنفيذها) |

فولدر expected جوه كل أسيمنت فيه الناتج المتوقع لكل ملف اختبار.

## التشغيل على ويندوز
1. ثبّت gcc (MinGW-w64 مثلاً من MSYS2 أو WinLibs) وتأكد بالأمر `gcc --version`.
2. نزّل winflexbison وفك الضغط وضيف الفولدر في PATH، وتأكد بالأمرين `win_flex --version` و `win_bison --version`.
   (محتاج Flex 2.6 و Bison 3؛ النسخ القديمة من GnuWin32 مش هتشتغل.)
3. افتح cmd جوه فولدر الأسيمنت:

Assignment 1:

    build.bat
    scanner.exe test.cl

Assignment 2:

    build.bat
    parser.exe good.cl
    parser.exe bad.cl

Assignment 3:

    build.bat
    parser.exe good.cl
    parser.exe err1.cl

مقارنة الناتج بالمتوقع:

    parser.exe good.cl > out.txt
    fc out.txt expected\good.txt

في PowerShell اكتب `.\build.bat` و `.\parser.exe good.cl` (ومتستخدمش `<`).

## التشغيل على Linux
    sudo apt install flex bison gcc make
    cd assignment1 && make && ./scanner test.cl

## ملاحظات على نقاط المواصفات مش محددة فيها
- الـ STRING اللي جواه سطر جديد بيتطبع `\n` علشان كل توكن يفضل في سطر واحد.
- `3.` و `.5` مش float: بيطلع رقم صحيح و ERROR للنقطة.
- خطأ "if من غير fi" في آخر الملف بياخد رقم السطر اللي بعد آخر سطر (لو الملف منتهي بسطر جديد)، لأن السكانر عدّ الـ newline.
