# البحث والنسخ الاحتياطي والاستعادة

## البحث

واجهة البحث الموحدة بتقصر البحث على القسم المحدد:

```bash
bash scripts/technova.sh search files it inventory
bash scripts/technova.sh search files hr .csv
bash scripts/technova.sh search text finance budget
```

`find` بيبحث في أسماء الملفات، والبحث عن `.csv` مثال على البحث بالامتداد. `grep --recursive --fixed-strings` بيدور على نص حرفي داخل الملفات. عدم وجود نتيجة في بحث الاسم بيرجع Exit Code غير صفري.

## إنشاء Backup

```bash
sudo bash scripts/technova.sh backup create finance
sudo bash scripts/technova.sh backup create all
sudo bash scripts/technova.sh backup list
```

الأرشيف بصيغة `tar.gz`، وبيتم تضمين ACLs وExtended Attributes وNumeric Ownership. مجلد النسخ الاحتياطي `root:root` بوضع `0700`، والأرشيف والـChecksum `0600`.

الإنشاء بيتم داخل Workspace مؤقت محمي. بعد اكتمال الضغط والـChecksum وفحص المحتوى، بيتنشر الأرشيف وملف الـChecksum بأسماء نهائية من غير استبدال ملف موجود. أي مجلد قسم فيه Symlink أو عنصر خاص بيرفض إنشاء النسخة.

## Verify

```bash
sudo bash scripts/technova.sh backup verify ARCHIVE_NAME
```

التحقق بيشمل:

1. مطابقة اسم الأرشيف للنمط المعتمد.
2. مقارنة SHA-256 الفعلي بالقيمة المخزنة، والتأكد إن ملف الـChecksum بيشير لنفس اسم الأرشيف.
3. التأكد إن المسارات داخل الأرشيف تابعة للقسم الصحيح ومفيهاش مسارات مطلقة أو رجوع للخلف.
4. قبول الملفات العادية والمجلدات فقط؛ Symbolic Links وHard Links والعناصر الخاصة مرفوضة.

## Restore

```bash
sudo bash scripts/technova.sh backup restore ARCHIVE_NAME
```

Restore بيعمل مجلد جديد تحت `/var/tmp/technova-restore`، ويمنع استبدال مجلد موجود. الاستعادة لا تستخدم مالكي النظام الأصليين، وبتقفل المجلدات على `0700` والملفات على `0600`. لو العملية فشلت، مجلد الاستعادة الجزئي بيتنضف.

الهدف اختبار قابلية الاسترجاع، مش استبدال بيانات التشغيل. مسؤول النظام يراجع المحتويات قبل أي نقل لاحق.
