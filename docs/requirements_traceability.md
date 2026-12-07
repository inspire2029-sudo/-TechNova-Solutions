# تتبع المتطلبات

## مصدر النطاق الحالي

الجدول ده مبني على نطاق المشروع اللي اتحدد للفريق: إدارة بيئة TechNova Solutions على Linux، أربعة أقسام، أربعة Groups، وثمانية حسابات، وإدارة ملفات وصلاحيات وبحث ونسخ احتياطي ومراقبة نظام.

ملف التكليف الأصلي وRubric التقييم مش موجودين داخل المستودع وقت إعداد النسخة دي؛ لذلك الجدول ده تتبع للنطاق المتفق عليه، مش شهادة مطابقة نهائية لورقة الدكتور. لازم يتراجع بندًا بندًا بعد إضافة التكليف الأصلي.

| المتطلب المعروف | مكان التنفيذ | وسيلة التحقق |
|---|---|---|
| Ubuntu Server LTS | docs/operations_runbook.md وcommon.sh | /etc/os-release داخل Ubuntu VM |
| أربعة أقسام ومجموعات | config/company.conf و01_users_groups.sh | getent group |
| ثمانية حسابات | config/company.conf و01_users_groups.sh | getent passwd وid |
| Home Directory منفصل | 01_users_groups.sh | stat -c |
| مجلدات الشركة والأقسام | 02_directories_files.sh | find تحت /srv/technova |
| ملفات بيانات تجريبية | 02_directories_files.sh | محتويات ملفات الأقسام |
| Create/Copy/Move/Rename/Delete | 06_file_operations.sh | tests/test_file_operations.sh |
| ملكية وصلاحيات | 03_permissions.sh | stat وgetfacl |
| عزل الأقسام وحماية Finance | 03_permissions.sh وubuntu_acceptance.sh | runuser واختبارات رفض الوصول |
| البحث باستخدام find وgrep | 05_search.sh | tests/test_search.sh |
| Backup وRestore | 04_backup.sh | SHA-256 ومقارنة الملف المستعاد |
| مراقبة النظام | system_monitor.sh | tests/test_monitor.sh ومراجعة المخرجات |
| التشغيل المتكامل | setup.sh | تشغيل Setup مرتين داخل VM |
| توثيق وديمو | docs/ وevidence/ | مراجعة الملفات وبروفة عملية |

## عناصر تحتاج مطابقة مع ورقة التكليف

- أسماء الملفات المطلوبة حرفيًا لو كانت محددة.
- أي أوامر أو مفاهيم إلزامية إضافية.
- صيغة التسليم المطلوبة من الدكتور.
- عدد Screenshots أو أنواع Evidence المطلوبة.
- أي Practical Challenges محددة بالنص.
- شكل الـBackup أو شروط الاحتفاظ المطلوبة لو كانت مختلفة عن التصميم الحالي.

ما نعلّمش أي بند نهائيًا على إنه مطابق قبل مراجعة مصدر التكليف الأصلي.
