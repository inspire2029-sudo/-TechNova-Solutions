# البحث والنسخ الاحتياطي والاستعادة

## البحث

وحدة البحث بتقبل اسم القسم ونوع العملية، وبتقصر البحث على مجلد القسم المعتمد.

البحث عن اسم ملف:

~~~bash
bash scripts/modules/05_search.sh files it inventory
~~~

البحث عن نص حرفي داخل الملفات:

~~~bash
bash scripts/modules/05_search.sh text finance budget
~~~

استخدام grep مع fixed-strings بيخلي النص المطلوب يتعامل كعبارة حرفية بدل ما يتفسر كتعبير Regular Expression.

## النسخ الاحتياطي

النسخ الافتراضي لقسم Finance:

~~~bash
sudo bash scripts/modules/04_backup.sh create finance
~~~

ممكن تحديد قسم تاني أو عمل نسخة من كل الأقسام باستخدام all.

الأرشيف بيتضغط بصيغة tar.gz، وبيتم تضمين ACLs وExtended Attributes مع Numeric Ownership. مجلد النسخ الاحتياطي صلاحيتُه 0700، وملف الأرشيف وملف SHA-256 صلاحيتهم 0600.

## التحقق

الأمر verify بيقارن SHA-256 المحفوظ مع الأرشيف، وبعدها بيقرأ أسماء المحتويات ويتأكد إنها داخل أسماء الأقسام المسموح بيها، ومفيهاش مسارات مطلقة أو محاولات رجوع للخلف.

~~~bash
sudo bash scripts/modules/04_backup.sh list
sudo bash scripts/modules/04_backup.sh verify ARCHIVE_NAME
~~~

## الاستعادة

الأمر restore بيعمل مجلد جديد بالتاريخ والوقت تحت /var/tmp/technova-restore، وبيستخرج الأرشيف داخله من غير تغيير ملكية الملفات إلى مالكي النظام الأصليين.

~~~bash
sudo bash scripts/modules/04_backup.sh restore ARCHIVE_NAME
~~~

الاستعادة هنا اختبار استرجاع معزول، مش إجراء استبدال تلقائي لبيانات الإنتاج. مسؤول النظام يراجع المحتويات قبل اعتماد أي نقل.

## نقاط لازم تتراجع وقت اختبار القبول

1. صلاحية مجلد النسخ 0700.
2. صلاحية ملف الأرشيف وملف الـChecksum 0600.
3. نجاح SHA-256.
4. وجود ملف Finance الأصلي داخل النسخة.
5. استعادة الملف في مجلد منفصل.
6. تطابق الملف المستعاد مع الملف الأصلي باستخدام cmp أو sha256sum.
