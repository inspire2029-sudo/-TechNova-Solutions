# التحديات العملية — TechNova Solutions

## التحدي 1: العثور على سجل الأصول

```bash
bash scripts/technova.sh search files it inventory
```

`find` بيدور داخل IT فقط وبيطبع المسارات المطابقة. لو مفيش نتيجة، الأمر بيرجع Exit Code غير صفر.

## التحدي 2: البحث عن امتداد CSV

```bash
bash scripts/technova.sh search files hr .csv
```

نفس واجهة البحث بتقبل أي جزء من الاسم، والامتداد `.csv` مثال على البحث بامتداد الملف.

## التحدي 3: البحث داخل محتوى Finance

```bash
bash scripts/technova.sh search text finance budget
```

`grep --recursive --fixed-strings` بيدور عن كلمة budget كنص حرفي داخل ملفات Finance.

## التحدي 4: رفض الوصول لقسم غير مصرح

```bash
sudo runuser -u adham -- test -x /srv/technova/finance
printf 'Exit code: %s\n' "$?"
```

المتوقع Exit Code غير صفر؛ لأن adham من Marketing ومش عضو في finance. الاختبار لازم يتنفذ على Ubuntu VM بعد التهيئة.

## التحدي 5: التأكد من سلامة Backup

```bash
sudo bash scripts/technova.sh backup create finance
sudo bash scripts/technova.sh backup list
sudo bash scripts/technova.sh backup verify ARCHIVE_NAME
sudo bash scripts/technova.sh backup restore ARCHIVE_NAME
```

استخدمي اسم الأرشيف الناتج فعليًا، وبعد Restore قارني الملف المستعاد بالأصل باستخدام `cmp`.

## التحدي 6: إعادة Setup مع حماية البيانات

شغّلي Setup للمرة التانية بعد إنشاء ملف اختبار داخل أحد الأقسام ومحتواه معروف. المتوقع إن المحتوى يفضل كما هو. أي حساب موجود بعضوية إضافية غير معتمدة لازم يوقف Setup بدل ما السكريبت يحذف العضوية أو يتجاهلها.

## التحدي 7: أرشيف تالف أو يحتوي على Symlink

اختبار القبول بيصنع نسخة Backup تالفة وأرشيفًا تجريبيًا يحتوي على Symlink، وبيتأكد إن Verify بيرفضهم. السيناريو ده بيختبر سلامة المدخلات قبل Restore، ومش معناه إن أي أرشيف مجهول المصدر آمن لمجرد إن اسمه صحيح.


## التحدي 8: تحديد امتداد الملفات

~~~bash
bash scripts/technova.sh search extension it .csv
~~~

المطلوب إظهار ملفات CSV العادية داخل IT فقط. لو مفيش نتيجة، الأمر بيرجع Exit Code غير صفر.

## التحدي 9: اكتشاف ملف مفقود

~~~bash
bash scripts/technova.sh search missing hr records/missing.csv
~~~

لو الملف مش موجود، الناتج بيبدأ بـ MISSING وExit Code يساوي صفر. لو الملف موجود، أو المسار مطلق، أو فيه ..، أو بيمر من Symbolic Link، العملية بتترفض.

## التحدي 10: تجهيز ZIP للتسليم

من Fedora وبعد Commit:

~~~bash
bash scripts/package.sh
~~~

الحزمة بتتعمل من آخر Commit فقط، وبتتحقق بـPython zipfile. ما بتستبدلش ملف موجود، وما بتضمّنش ملفات Runtime أو Backups.
