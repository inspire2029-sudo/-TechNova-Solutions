# خطة ضمان الجودة والاختبارات

## أنواع الاختبارات

| النوع | الهدف | التنفيذ |
|---|---|---|
| Bash Syntax | اكتشاف أخطاء تركيب Bash | bash -n |
| Configuration | مراجعة الأقسام والحسابات والإعدادات | tests/test_config.sh |
| Search Functional | اختبار البحث والرفض عند القسم غير المعتمد | tests/test_search.sh |
| File Operations | إنشاء ونسخ ونقل وإعادة تسمية وحذف | tests/test_file_operations.sh |
| Monitoring | التحقق من عرض مؤشرات النظام | tests/test_monitor.sh |
| Shell Lint | مراجعة قواعد Shell scripting | ShellCheck |
| Ubuntu Acceptance | اختبار الحسابات والمجموعات والصلاحيات والنسخ على النظام الفعلي | tests/ubuntu_acceptance.sh |
| Manual Review | مراجعة الملفات والنتائج وتوثيقها | مراجعة بشرية على الـVM |

## تشغيل الاختبارات الآمنة

~~~bash
bash tests/run.sh
~~~

الاختبارات دي لا تنشئ Users أو Groups على النظام. اختبارات الملفات بتستخدم مجلدات مؤقتة وتزيلها بعد الانتهاء.

## اختبار القبول

اختبار القبول بيغير النظام؛ عشان كده محتاج موافقة صريحة وبيئة Ubuntu 26.04.1 مخصصة:

~~~bash
sudo env TECHNOVA_ALLOW_SYSTEM_TESTS=YES bash tests/ubuntu_acceptance.sh
~~~

الاختبار بيشغل Setup مرتين، ويتحقق من الحسابات والمجموعات والـHome Directories، ويختبر الكتابة في القسم وميراث المجموعة والصلاحية للملف الجديد، ويختبر منع الوصول إلى Finance، والبحث وعمليات الملفات وFinance Backup وChecksum وRestore ومقارنة الملف المستعاد، ومراقبة النظام.

## معايير إعلان النجاح

- مايتقالش PASS إلا بعد تنفيذ الاختبار ومراجعة النتيجة.
- اختبار Syntax مش دليل على صحة منطق الصلاحيات.
- نجاح اختبار البحث في مجلد مؤقت مش دليل على نجاح البحث في بيانات Ubuntu الفعلية.
- اختبارات التكامل لازم تتنفذ في Ubuntu، مش في Debian أو Fedora.
- أي اختبار ما اتنفذش يتسجل NOT EXECUTED، وأي اختبار منعته بيئة التنفيذ يتسجل BLOCKED.
- التقرير النهائي لازم يذكر البيئة والتاريخ والنتيجة الفعلية.

## حالة الاختبارات

نتائج CI المسجلة في GitHub Actions تثبت نجاح فحوص Syntax واختبارات Config وSearch وFile Operations وMonitoring وShellCheck على Runner Ubuntu 24.04.

ده لا يثبت نجاح اختبار القبول الإداري على Ubuntu 26.04.1. الاختبار ده لازم يتنفذ داخل الـVM المستهدفة وتُحفظ نتائجه الحقيقية.
