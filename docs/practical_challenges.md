# التحديات العملية المقترحة

## التحدي 1: العثور على ملف مفقود

السيناريو: فريق IT مش عارف مكان ملف جرد الأصول.

الأمر:

~~~bash
bash scripts/modules/05_search.sh files it inventory
~~~

الشرح: find بيدور داخل مجلد IT فقط، وبيطبع المسارات المطابقة. قصر النطاق بيمنع خلط نتائج أقسام مختلفة.

## التحدي 2: البحث عن عبارة داخل الملفات

السيناريو: مسؤول Finance محتاج يلاقي الملفات اللي بتذكر كلمة budget.

~~~bash
bash scripts/modules/05_search.sh text finance budget
~~~

الشرح: grep recursive بيفتش جوه ملفات القسم، وfixed-strings بيعتبر الكلمة نصًا حرفيًا.

## التحدي 3: منع الوصول لقسم غير مصرح

السيناريو: مستخدم من Marketing يحاول يدخل مجلد Finance.

الاختبار يتنفذ بمستخدم حقيقي على Ubuntu VM:

~~~bash
sudo runuser -u adham -- test -x /srv/technova/finance
printf 'Exit code: %s\n' "$?"
~~~

النتيجة المتوقعة Exit Code غير صفر. لازم نراجع النتيجة فعليًا، وما نكتفيش بعرض صلاحيات chmod.

## التحدي 4: استرجاع بيانات Finance

السيناريو: عايزين نتأكد إن نسخة Finance قابلة للاسترجاع.

~~~bash
sudo bash scripts/modules/04_backup.sh create finance
sudo bash scripts/modules/04_backup.sh list
sudo bash scripts/modules/04_backup.sh verify ARCHIVE_NAME
sudo bash scripts/modules/04_backup.sh restore ARCHIVE_NAME
~~~

بعد الاستعادة، قارن الملف المستعاد بالأصل باستخدام cmp. الهدف إثبات سلامة البيانات، مش مجرد نجاح أمر tar.

## التحدي 5: إعادة تشغيل Setup

السيناريو: مسؤول النظام شغّل Setup مرة تانية.

النتيجة المتوقعة: المجموعات والحسابات الموجودة ما تتكررش، والملفات التجريبية الموجودة مايتكتبش فوق محتواها. لو فيه تعارض في Home Directory، السكريبت يوقف برسالة واضحة بدل تعديل بيانات غير متوقعة.
