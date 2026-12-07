# ملخص بيئة النشر والتشغيل — TechNova Solutions

## بيئة التطوير والاختبار

جهاز التطوير Fedora Workstation 44 — الاختبارات في بيئة Ubuntu 26.04.1 LTS VM

## مواصفات بيئة Ubuntu

| العنصر | القيمة |
|---|---|
| التوزيعة | Ubuntu 26.04.1 LTS |
| المعمارية | AMD64 / x86_64 |
| Hostname | technova |
| Kernel | 7.0.0-48-generic |
| Hypervisor | KVM |
| المستخدم الإداري | techadmin |

## مسارات النظام

| المسار | المحتوى |
|---|---|
| `/srv/technova` | بيانات الأقسام الأربعة |
| `/var/backups/technova` | Finance Backup وملفات SHA-256 |
| `/var/tmp/technova-restore` | مجلدات الاستعادة المنفصلة |
| `/var/log/technova` | سجل Setup |
| `/home` | Home Directories للموظفين |

## تسلسل التهيئة

تتكون التهيئة من ثلاث وحدات مترابطة

1. `01_users_groups.sh` لإنشاء المجموعات والحسابات والتحقق من الهوية وHome Directory
2. `02_directories_files.sh` لإنشاء هيكل الأقسام والملفات التجريبية
3. `03_permissions.sh` لتطبيق الملكية وModes وSetGID وDefault ACL

## وظائف الواجهة الموحدة

| الأمر | الوظيفة |
|---|---|
| `technova.sh setup` | تهيئة حسابات الشركة ومجلداتها وصلاحياتها |
| `technova.sh search` | البحث عن الملفات والنصوص |
| `technova.sh files demo` | عمليات الملفات التجريبية |
| `technova.sh backup create` | إنشاء النسخ الاحتياطية |
| `technova.sh backup list` | عرض الأرشيفات |
| `technova.sh backup verify` | فحص SHA-256 ومحتوى الأرشيف |
| `technova.sh backup restore` | الاستعادة في مسار منفصل |
| `technova.sh monitor` | تقرير موارد النظام |

## سجل التنفيذ

سجل Setup محفوظ في `/var/log/technova/setup.log`. وسجل اختبار القبول الإداري محفوظ في `evidence/ubuntu-acceptance-20261207T204420Z.log`.

## التغليف

تتضمن عملية التغليف Source ZIP مبنيًا من الملفات المتتبعة في Git HEAD. ويتضمن فحص الحزمة سلامة ZIP والملفات المطلوبة وسياسة استبعاد ملفات النسخ الاحتياطي والمفاتيح وبيانات Git الداخلية.
