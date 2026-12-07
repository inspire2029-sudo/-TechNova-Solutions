# TechNova Solutions
## مشروع إدارة بيئة شركة باستخدام Linux

**الحالة النهائية**  
اكتمل تنفيذ المشروع والتوثيق والاختبارات والأدلة المصورة، وتم دمج Pull Request رقم 1 في الفرع `main`.

**بيئة التطوير والاختبار**  
جهاز التطوير Fedora Workstation 44 — الاختبارات في بيئة Ubuntu 26.04.1 LTS VM

## نظرة عامة

المشروع بيقدم بيئة إدارية متكاملة لشركة افتراضية باسم TechNova Solutions. بيغطي إدارة الموظفين والأقسام والملفات والصلاحيات والبحث والنسخ الاحتياطي والاستعادة ومراقبة موارد النظام من خلال وحدات Bash مترابطة.

## مكونات بيئة الشركة

| العنصر | التنفيذ |
|---|---|
| الأقسام | IT وHR وFinance وMarketing |
| مجموعات Linux | `it` و`hr` و`finance` و`marketing` |
| حسابات الموظفين | 8 حسابات موزعة بواقع حسابين لكل قسم |
| مجلد الشركة | `/srv/technova` |
| مجلد النسخ الاحتياطي | `/var/backups/technova` |
| مجلد الاستعادة | `/var/tmp/technova-restore` |
| سجل الإعداد | `/var/log/technova/setup.log` |

## الوظائف المنفذة

- إدارة أربع مجموعات وثمانية حسابات موظفين وربط كل حساب بالمجموعة الأساسية لقسمه
- إنشاء Home Directory مستقل لكل موظف بصلاحية `0700`
- إنشاء هيكل ملفات مستقل للأقسام وبيانات تجريبية
- تطبيق الملكية والصلاحيات باستخدام `chown` و`chgrp` و`chmod` وPOSIX ACL وSetGID
- عزل الوصول بين الأقسام واختبار الصلاحيات بحسابات الموظفين
- البحث عن الملفات باستخدام `find` والبحث داخل المحتوى باستخدام `grep`
- تنفيذ Create وCopy وMove وRename وDelete داخل مساحة اختبار مؤقتة
- إنشاء Finance Backup بصيغة `tar.gz` والتحقق من SHA-256 ومحتويات الأرشيف
- استعادة البيانات في مجلد مستقل ومقارنة الملف المستعاد بالأصل باستخدام `cmp`
- مراقبة CPU والذاكرة وSwap والجلسات والعمليات ومساحة الأقراص واستهلاك مجلدات الأقسام
- توفير واجهة Bash موحدة واختبارات آلية وتغليف Source ZIP

## بنية المشروع

| المسار | الوظيفة |
|---|---|
| `config/company.conf` | تعريف الأقسام والحسابات والمسارات |
| `scripts/technova.sh` | واجهة الأوامر الموحدة |
| `scripts/setup.sh` | ربط وحدات الإعداد بالترتيب |
| `scripts/modules/01_users_groups.sh` | المستخدمون والمجموعات |
| `scripts/modules/02_directories_files.sh` | المجلدات والملفات |
| `scripts/modules/03_permissions.sh` | الملكية والصلاحيات وACL |
| `scripts/modules/04_backup.sh` | النسخ الاحتياطي والتحقق والاستعادة |
| `scripts/modules/05_search.sh` | البحث عن الملفات والنصوص |
| `scripts/modules/06_file_operations.sh` | عمليات إدارة الملفات |
| `scripts/system_monitor.sh` | مراقبة موارد النظام |
| `tests/` | اختبارات الوحدات والقبول والتزامن وحقن الأعطال |
| `docs/` | التقرير الهندسي ومرجع الأوامر ومصفوفات الاختبار |
| `evidence/` | سجل القبول وصور التنفيذ والاختبار |

## نتائج الاختبارات

| الاختبار | النتيجة |
|---|---|
| Bash Syntax | PASS |
| Configuration | PASS |
| Security | PASS |
| Search | PASS |
| File Operations | PASS |
| System Monitoring | PASS |
| CLI | PASS |
| ZIP Packaging | PASS |
| ShellCheck | PASS |
| Ubuntu Administrative Acceptance | PASS |
| Fault Injection | PASS |
| Concurrency | PASS |

**GitHub Actions Run #70** على Merge Commit نجح في الوظيفتين، وشمل اختبارات Bash وShellCheck واختبار القبول الإداري على Ubuntu.

- [GitHub Actions Run 70](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47939198183)
- [Source ZIP Artifact](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47939198183/artifacts/16112208971)
- [Ubuntu Acceptance Evidence Artifact](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47939198183/artifacts/16113876719)

## أدلة التنفيذ

تتضمن حزمة الصور 8 صور أساسية و3 صور تكميلية محفوظة داخل `evidence/screenshots/`. وتشمل الأدلة بيئة Ubuntu والمستخدمين والمجموعات والصلاحيات والبحث والنسخ الاحتياطي والمراقبة وسيناريو الموظف الجديد واستعادة الملف المفقود.

- [فهرس صور التنفيذ](evidence/screenshots/README.md)
- [سجل الأدلة](evidence/README.md)

## حالة الدمج

| العنصر | القيمة |
|---|---|
| Pull Request | [#1](https://github.com/inspire2029-sudo/-TechNova-Solutions/pull/1) |
| الحالة | Closed and Merged |
| الفرع الأساسي | `main` |
| Merge Commit | `b21145196461141779c76582dc3710cf2d2c6898` |
| CI بعد الدمج | Run #70 — SUCCESS |

## حدود التقييم التقني

المشروع بيئة تعليمية لإدارة Linux، واختباراته لا تمثل تدقيقًا أمنيًا مستقلًا أو اعتمادًا لتشغيل بيانات إنتاجية حساسة. ويتضمن تقرير الأمان وصفًا للمخاطر التقنية المعروفة وحدود نطاق الاختبار.
