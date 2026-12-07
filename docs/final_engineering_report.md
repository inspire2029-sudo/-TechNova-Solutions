# التقرير الهندسي النهائي — TechNova Solutions

## 1. الملخص التنفيذي

تم بناء بيئة إدارة Linux لشركة افتراضية باسم TechNova Solutions. يغطي التنفيذ فصل أربعة أقسام تنظيمية وإدارة ثمانية حسابات موظفين وبنية ملفات وصلاحيات قائمة على Least Privilege، إلى جانب البحث والنسخ الاحتياطي والاستعادة ومراقبة موارد النظام.

**بيئة التطوير والاختبار**  
جهاز التطوير Fedora Workstation 44 — الاختبارات في بيئة Ubuntu 26.04.1 LTS VM

## 2. البيئة والنطاق

| العنصر | القيمة |
|---|---|
| OS | Ubuntu 26.04.1 LTS |
| Hostname | technova |
| Architecture | AMD64 / x86_64 |
| Kernel وقت اختبار القبول | 7.0.0-48-generic |
| Hypervisor | KVM |
| Company Root | /srv/technova |
| Backup Root | /var/backups/technova |
| Restore Root | /var/tmp/technova-restore |

## 3. هيكل الشركة والحسابات

| Department | Group | Accounts |
|---|---|---|
| IT | it | haneen, abrar |
| HR | hr | amina, esraa |
| Finance | finance | aya, ahmed |
| Marketing | marketing | adham, yahya |

كل حساب مرتبط بالمجموعة الأساسية للقسم وله Home Directory مستقل. الحسابات تبدأ بكلمة مرور مقفولة، ولا يحصل الموظفون على عضوية إدارية تلقائية.

## 4. هيكل الملفات

جذر الشركة `/srv/technova` ويحتوي على مجلد مستقل لكل قسم وبيانات اصطناعية. وحدة الملفات تنشئ العناصر الناقصة وتحافظ على محتوى الملفات الموجودة. وعمليات الملفات اليومية تتم داخل Workspace مؤقت مستقل.

## 5. نموذج الصلاحيات

| العنصر | Owner:Group | Mode | الوظيفة |
|---|---|---:|---|
| Company Root | root:root | 0711 | عبور إلى مسارات الأقسام |
| Department directories | root:department | 2770 | عزل القسم وSetGID |
| Department files | root:department | 0660 | قراءة وكتابة لأعضاء القسم |
| Employee Home | username:department | 0700 | عزل مجلد الموظف |
| Backup root | root:root | 0700 | حماية الأرشيفات |
| Backup / Checksum | root:root | 0600 | وصول إداري |
| Restore staging | root:root | 0700 | استعادة معزولة |

Default ACL تضبط الوصول الموروث. اختبار القبول أنشأ ملفات جديدة تحت الأقسام الأربعة وتحقق من Group وMode. كما اختبر منع الوصول بين الأقسام لكل موظف من الموظفين الثمانية.

## 6. البحث وإدارة البيانات

توفر الواجهة الموحدة بحث الملفات باستخدام find حسب الاسم والامتداد، والبحث النصي باستخدام grep مع fixed strings. وتوجد حالة Missing Path للتحقق من غياب ملف متوقع مع رفض المسارات غير الآمنة.

وحدة عمليات الملفات تنفذ Create وCopy وMove وRename وDelete داخل مجلد مؤقت مع مقارنة النسخ باستخدام cmp.

## 7. النسخ الاحتياطي والاستعادة

ينشئ النظام Finance Backup مضغوطًا بصيغة tar.gz، مع ACL وExtended Attributes وNumeric Ownership. يتم توليد SHA-256 والتحقق من الأرشيف قبل نشره. ويرفض Verify الأرشيف التالف والروابط الرمزية والصلبة والعناصر الخاصة. وتتم الاستعادة في مجلد منفصل تحت `/var/tmp/technova-restore`، ثم تتم مقارنة الملف المستعاد بالأصل باستخدام cmp.

## 8. مراقبة النظام

يعرض تقرير System Monitoring اسم الجهاز ومدة التشغيل وCPU sample وLoad Average والذاكرة وSwap والجلسات التفاعلية وأعلى العمليات، إضافة إلى أحجام أقسام الشركة وتفصيل المجلدات باستخدام du وsort.

## 9. الاختبارات والنتائج

### الاختبارات المحلية

نجح `bash tests/run.sh` بنتيجة Exit Code 0. وشملت الاختبارات Bash syntax وConfiguration وSecurity وSearch وFile Operations وMonitoring وCLI وZIP Packaging وShellCheck.

### Ubuntu VM Administrative Acceptance

النتيجة النهائية لسجل القبول:

`ACCEPTANCE RESULT: PASS`

اسم السجل:

`evidence/ubuntu-acceptance-20261207T204420Z.log`

غطى الاختبار إعداد الحسابات والمجموعات والملفات والصلاحيات وSetGID وDefault ACL والبحث وعمليات الملفات وFinance Backup وVerify وRestore وcmp والمراقبة وFault Injection وConcurrency.

### GitHub Actions

- [Run #70](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47939198183) — SUCCESS
- Bash syntax وFunctional checks وShellCheck — PASS
- Ubuntu 26.04 administrative acceptance — PASS
- Source ZIP وUbuntu Acceptance Evidence — تم رفعهما كـArtifacts

## 10. الأتمتة

الواجهة `scripts/technova.sh` توفر Setup لتشغيل وحدات Users/Groups وDirectories/Files وPermissions بالترتيب، كما توفر أوامر مستقلة للبحث والملفات والنسخ الاحتياطي والمراقبة. وتضم حزمة الاختبارات فحص Syntax والتحقق الوظيفي وShellCheck واختبار قبول إداري.

## 11. المخاطر والحدود التقنية

- يوجد خطر TOCTOU نظري بين فحص مكونات المسار وتنفيذ التغيير
- حساب root يمتلك صلاحيات النظام الكاملة بطبيعة Linux
- كلمات مرور الحسابات لا تُخزن ضمن ملفات المصدر
- الاختبارات لا تمثل اختبار اختراق مستقلًا أو اعتمادًا أمنيًا للإنتاج

## 12. التحديات العملية والأدلة

- Employee onboarding: إنشاء `it_newhire` وربطه بمجموعة IT والتحقق من سماح IT ورفض Finance ثم حذف الحساب ومجلده المنزلي
- Department isolation: نجاح الوصول للقسم الصحيح ورفض الوصول للأقسام الأخرى
- Misplaced-file recovery: العثور على ملف تجريبي في HR ونقله إلى IT والتحقق من المحتوى والوجهة
- Finance Backup: إنشاء الأرشيف والتحقق من SHA-256 والاستعادة ومقارنة الملف الأصلي بالمستعاد
- Monitoring: عرض استهلاك مجلدات الأقسام والعمليات الأعلى استهلاكًا

تتضمن حزمة الأدلة 8 صور أساسية و3 صور تكميلية داخل `evidence/screenshots/`.
