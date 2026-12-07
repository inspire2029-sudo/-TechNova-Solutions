# خطة ضمان الجودة والاختبارات

## أنواع الاختبارات

| النوع | الهدف | التنفيذ |
|---|---|---|
| Bash Syntax | اكتشاف أخطاء تركيب Bash | bash -n |
| Configuration | مراجعة الأقسام والحسابات والإعدادات | tests/test_config.sh |
| Search Functional | اختبار البحث والرفض عند القسم غير المعتمد | tests/test_search.sh |
| File Operations | إنشاء ونسخ ونقل وإعادة تسمية وحذف | tests/test_file_operations.sh |
| Monitoring | التحقق من عرض مؤشرات النظام الحقيقية | tests/test_monitor.sh |
| Shell Lint | مراجعة قواعد Shell scripting | ShellCheck |
| Ubuntu Acceptance | اختبار الحسابات والمجموعات والصلاحيات والنسخ على Ubuntu | tests/ubuntu_acceptance.sh |
| Manual Review | مراجعة الملفات والنتائج والتوثيق | مراجعة بشرية على الـVM |

## تشغيل الاختبارات الآمنة

~~~bash
bash tests/run.sh
~~~

الاختبارات دي لا تنشئ Users أو Groups على النظام. اختبارات الملفات بتستخدم مجلدات مؤقتة وتزيلها بعد الانتهاء، واختبار المراقبة بيقرأ مؤشرات النظام الحالي.

## اختبار القبول الإداري

اختبار القبول بيغير النظام؛ عشان كده محتاج موافقة صريحة وبيئة Ubuntu مخصصة:

~~~bash
sudo env TECHNOVA_ALLOW_SYSTEM_TESTS=YES bash tests/ubuntu_acceptance.sh
~~~

الاختبار بيشغل Setup مرتين، ويتحقق من الحسابات والمجموعات والـHome Directories، ويختبر الكتابة في القسم وميراث المجموعة وصلاحية الملف الجديد، ويختبر منع الوصول إلى Finance، والبحث وعمليات الملفات وFinance Backup وChecksum وRestore ومقارنة الملف المستعاد، ومراقبة النظام.

## نتائج التنفيذ الفعلية

في 7 ديسمبر 2026، اكتمل تشغيل GitHub Actions رقم 47789775020 بنجاح على فرع feat/technova-implementation.

**Job 1 — Bash syntax, functional checks and ShellCheck**
- فحص تركيب كل ملفات Bash باستخدام bash -n: PASS.
- فحص إعدادات الشركة والأقسام الأربعة والحسابات الثمانية: PASS.
- اختبار البحث عن اسم ملف والنص ورفض قسم غير معتمد: PASS.
- اختبار Create وCopy وMove وRename وDelete وتنظيف مجلد التجربة: PASS.
- اختبار مخرجات مراقبة CPU والذاكرة والقرص والعمليات: PASS.
- مراجعة ShellCheck بمستوى warning: PASS.

**Job 2 — Ubuntu 26.04 administrative acceptance**
- تأكيد أن بيئة الاختبار أعلنت Ubuntu 26.04.1 LTS: PASS.
- إنشاء أربع مجموعات وثمانية حسابات: PASS.
- تشغيل Setup مرتين من غير تكرار أو إفساد الحالة: PASS.
- التحقق من Home Directories والـPrimary Groups: PASS.
- السماح لموظفي القسم بالوصول والكتابة في قسمهم: PASS.
- التحقق من SetGID وDefault ACL على الملفات الجديدة وصلاحية 0660: PASS.
- منع مستخدمي الأقسام الأخرى من دخول Finance: PASS.
- البحث بالاسم والبحث داخل محتوى Finance: PASS.
- عمليات الملفات التجريبية: PASS.
- إنشاء نسخة Finance، والتحقق من SHA-256، والاستعادة في مجلد مستقل، ومقارنة الملف المستعاد بالأصل: PASS.
- تشغيل System Monitoring: PASS.

سجل الاختبار محفوظ كـGitHub Actions Artifact باسم:

technova-ubuntu-26.04-acceptance-evidence

رابط التشغيل:
https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47789775020

## حدود النتيجة

الاختبار الإداري اتنفذ داخل Container مبني على صورة Ubuntu الرسمية 26.04.1 LTS، وبصلاحيات root معزولة عن جهاز المستخدم. ده اختبار حقيقي على Userspace الخاص بـUbuntu 26.04.1، لكنه مش بديل عن تجربة المشروع على Ubuntu Server VM كاملة بالـISO والـKernel وإعدادات الشبكة الفعلية.

لازم قبل التسليم الأكاديمي:
- تشغيل نفس اختبار القبول داخل Ubuntu Server VM المخصصة.
- حفظ Screenshots من البيئة الفعلية.
- مطابقة كل بند مع ورقة التكليف وRubric الدكتور.
- تسجيل أي اختلاف أو اختبار إضافي مطلوب.

مايتقالش إن المشروع اجتاز اختبار الـVM أو إنه مطابق لكل بنود الدكتور قبل تنفيذ الخطوات دي.
