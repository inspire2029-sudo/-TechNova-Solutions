# مصفوفة تتبع متطلبات تكليف Linux — TechNova Solutions

## المصدر الأكاديمي

المصدر هو ملف **Linux – Course Project**، قسم IT، المستوى الثاني، جامعة برج العرب التكنولوجية، د. إيمان شوقي. تتضمن الورقة متطلبات إدارة المستخدمين والمجموعات والملفات والصلاحيات والبحث والنسخ الاحتياطي ومراقبة النظام، إضافة إلى التحديات العملية والتسليم والدرجات والتقييم.

## حالات التتبع

- PASS — تنفيذ واختبار مدعوم بدليل
- IMPLEMENTED — الوظيفة أو المستند موجود
- N/A — بند أكاديمي خارج نطاق التنفيذ البرمجي

## المتطلبات الأساسية

| ID | المتطلب | التنفيذ والدليل | الحالة |
|---|---|---|---|
| ENV-01 | بيئة Ubuntu Linux عملية | Ubuntu 26.04.1 LTS VM باسم technova بمعمارية x86_64 | PASS |
| USER-01 | حسابات الموظفين | 8 حسابات في config وUsers Module | PASS |
| USER-02 | مجموعات IT وHR وFinance وMarketing | 4 مجموعات وربط Primary Group | PASS |
| USER-03 | أوامر إدارة المستخدمين والمجموعات | users_groups.md وcommand_reference.md | PASS |
| FS-01 | هيكل الأقسام والملفات | /srv/technova وبيانات الأقسام | PASS |
| FS-02 | Create وCopy وMove وRename وDelete | File Operations Module والاختبارات | PASS |
| PERM-01 | chmod للملفات والمجلدات | 2770 و0660 و0700 | PASS |
| PERM-02 | chown وchgrp وتعيين الملكية | root:department وuser:department | PASS |
| PERM-03 | اختبار الصلاحيات حسب الدور | عزل كل موظف عن الأقسام الثلاثة الأخرى | PASS |
| SRCH-01 | البحث باستخدام find | بحث الاسم والامتداد والملف المفقود | PASS |
| SRCH-02 | البحث باستخدام grep | بحث نصي حرفي داخل ملفات القسم | PASS |
| BKP-01 | نسخ احتياطي وضغط الملفات | Finance tar.gz مع ACL وxattrs | PASS |
| BKP-02 | Verify وSHA-256 | فحص الأرشيف والبصمة وأنواع العناصر | PASS |
| BKP-03 | Restore | استعادة منفصلة ومقارنة cmp | PASS |
| MON-01 | معلومات النظام والمستخدمون المسجلون | uptime وCPU وMemory وw | PASS |
| MON-02 | العمليات والقرص واستهلاك المجلدات | ps وdf وdu وsort | PASS |
| AUTO-01 | Bash Automation | CLI وSetup مترابطان مع Backup وSearch وMonitoring | IMPLEMENTED |

## التحديات العملية

| ID | التحدي | الدليل | الحالة |
|---|---|---|---|
| CH-01 | إضافة موظف جديد وتعيين صلاحياته | 07-new-employee-onboarding.png و07-employee-cleanup.png | PASS |
| CH-02 | منع الوصول غير المصرح إلى Finance | 03-permissions-access.png واختبار القبول | PASS |
| CH-03 | العثور على ملف في مسار خاطئ واستعادته | 08-misplaced-file-recovery.png | PASS |
| CH-04 | Finance Backup | 05-finance-backup-restore.png وسجل القبول | PASS |
| CH-05 | تحديد المجلدات الأعلى استهلاكًا | 06-system-monitoring.png والصورة التكميلية | PASS |

## متطلبات التسليم

| التسليم | المحتوى | الحالة |
|---|---|---|
| Ubuntu Environment | Ubuntu 26.04.1 LTS VM | PASS |
| Users وGroups وDirectories وPermissions | إعداد النظام ونتائج القبول | PASS |
| Command Document | docs/command_reference.md | PASS |
| Screenshots | 8 صور أساسية و3 تكميلية | PASS |
| Final Report | docs/final_engineering_report.md | PASS |
| Bash Automation | scripts/technova.sh وscripts/setup.sh والوحدات | PASS |

## التقييم الأكاديمي

المشروع الأساسي 20 درجة. والدرجة الإضافية الخاصة بأتمتة Bash قيمتها 5 درجات، وترتبط بوظائف الأتمتة ونتيجة تشغيلها وشرحها ضمن التقييم الأكاديمي.

## نتائج التحقق النهائي

- Local Test Suite — Exit Code 0
- Ubuntu VM Acceptance — ACCEPTANCE RESULT: PASS
- GitHub Actions Run #70 — SUCCESS
- Pull Request #1 — Closed and Merged
- Merge Commit — `b21145196461141779c76582dc3710cf2d2c6898`

اكتملت المتطلبات التشغيلية والتحديات العملية والأدلة المصورة المسجلة في هذه المصفوفة.
