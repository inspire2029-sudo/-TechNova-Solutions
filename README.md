# TechNova Solutions — Linux Systems Administration

مشروع عملي لبناء بيئة شركة افتراضية وإدارتها على Linux، بما يشمل الحسابات والمجموعات والملفات والصلاحيات والبحث والنسخ الاحتياطي ومراقبة النظام.

## بيئة التشغيل المستهدفة

- Ubuntu Server 26.04.1 LTS — AMD64.
- Bash 5.x.
- صلاحيات مسؤول النظام للعمليات الإدارية.
- أدوات النظام: GNU core utilities وutil-linux وfindutils وgrep وtar وgzip وacl وsha256sum.
- ShellCheck لمراجعة جودة سكريبتات Bash.

**تنبيه:** شغّل إعدادات النظام داخل Ubuntu VM مخصصة للمشروع فقط. لا تشغّل setup على Fedora أو جهازك الشخصي.

## الأقسام والحسابات

| القسم | المجموعة | المستخدمون |
|---|---|---|
| IT | it | haneen, abrar |
| HR | hr | amina, esraa |
| Finance | finance | aya, ahmed |
| Marketing | marketing | adham, yahya |

الحسابات لا تحصل على sudo تلقائيًا، ولا توجد كلمات مرور افتراضية داخل المستودع.

## المسارات الأساسية

- ملفات الشركة: /srv/technova
- النسخ الاحتياطية: /var/backups/technova
- الاستعادة التجريبية: /var/tmp/technova-restore
- السجلات: /var/log/technova

## التشغيل

بعد تثبيت Ubuntu Server 26.04.1 LTS ونسخ المستودع داخل الـVM، ثبّت الحزمة acl إذا لم تكن موجودة، ثم نفّذ:

~~~bash
chmod +x scripts/*.sh scripts/modules/*.sh tests/*.sh
sudo bash scripts/setup.sh
~~~

أوامر الاستخدام بعد الإعداد:

~~~bash
bash scripts/modules/05_search.sh files it inventory
bash scripts/modules/05_search.sh text finance budget
sudo bash scripts/modules/04_backup.sh create finance
sudo bash scripts/modules/04_backup.sh list
bash scripts/system_monitor.sh
~~~

التحقق من نسخة واستعادتها:

~~~bash
sudo bash scripts/modules/04_backup.sh verify ARCHIVE_NAME
sudo bash scripts/modules/04_backup.sh restore ARCHIVE_NAME
~~~

الاستعادة بتتم في مجلد جديد داخل /var/tmp/technova-restore، ومش بتكتب فوق ملفات الشركة الأصلية.

## الاختبارات

اختبارات آمنة لا تحتاج صلاحيات root:

~~~bash
bash tests/run.sh
~~~

اختبار القبول الإداري بيغيّر النظام بإنشاء حسابات ومجموعات ومجلدات ونسخ احتياطية. شغّله فقط داخل VM تجريبية قابلة للاسترجاع:

~~~bash
sudo env TECHNOVA_ALLOW_SYSTEM_TESTS=YES bash tests/ubuntu_acceptance.sh
~~~

## الإعدادات والتوثيق

الإعدادات المشتركة: config/company.conf

التصميم: docs/project_architecture.md

سياسة الصلاحيات: docs/permission_matrix.md

دليل التشغيل: docs/operations_runbook.md

تتبع المتطلبات: docs/requirements_traceability.md

التقرير الهندسي: docs/final_engineering_report.md

## حدود التحقق

اختبارات Bash الآمنة لا تثبت نجاح العمليات الإدارية على Ubuntu. لازم اختبار القبول الفعلي يتم داخل Ubuntu 26.04.1 VM، وتتحفظ نتائجه الحقيقية داخل evidence/ قبل اعتماد التسليم.

## التكامل المستمر

ملف .github/workflows/ci.yml بيشغّل مراجعة Bash واختبارات الإعداد والبحث عند Push أو Pull Request.
