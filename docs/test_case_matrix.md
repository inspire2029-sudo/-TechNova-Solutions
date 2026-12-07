
# Test Case Matrix — TechNova Solutions

تاريخ المراجعة: 7 ديسمبر 2026  
Commit المختبر: e39055712b9b9be31a97337e69bc914ae01914af

## مرجع الحالات

- PASS: الاختبار اتنفذ في البيئة المحددة ونتيجته اتراجعت.
- PARTIAL: فيه جزء اتنفذ، لكن نطاق الاختبار لا يغطي كل المطلوب.
- NOT EXECUTED: الاختبار لم ينفذ بعد.
- BLOCKED: محتاج VM أو ملف Rubric غير متاح.
- FAIL: ظهر فشل فعلي ولم يتم إغلاقه.

## Local / Static Tests

| Test ID | الوصف | Expected Result | Actual Result | Status | Evidence |
|---|---|---|---|---|---|
| CFG-001 | تحميل إعدادات الأقسام والحسابات | 4 مجموعات و8 حسابات فريدة | الإعدادات اجتازت فحص CI | PASS | Run 47817363163 |
| SEC-001 | رفض Company Root يساوي / | رفض الإعداد | اترفض | PASS | tests/test_security.sh |
| SEC-002 | رفض Path Traversal في إعدادات المسارات | رفض الإعداد | اترفض | PASS | tests/test_security.sh |
| SEC-003 | رفض Symlink في جذر تشغيل حساس | رفض الإعداد | اترفض | PASS | tests/test_security.sh |
| SEC-004 | رفض تداخل Company وBackup Roots | رفض الإعداد | اترفض | PASS | tests/test_security.sh |
| SRCH-001 | البحث بجزء من اسم ملف | إظهار التطابق | نجح | PASS | tests/test_search.sh |
| SRCH-002 | البحث عن امتداد CSV | إظهار ملفات الامتداد | نجح | PASS | tests/test_search.sh |
| SRCH-003 | البحث عن نص حرفي | إظهار السطر المطابق | نجح | PASS | tests/test_search.sh |
| SRCH-004 | كشف Missing Path | MISSING عند الغياب | نجح | PASS | tests/test_search.sh |
| SRCH-005 | رفض Absolute/Traversal/Symlink path | رفض المسارات غير الآمنة | نجح | PASS | tests/test_search.sh |
| FILE-001 | Create/Copy/Move/Rename/Delete | نجاح العمليات وتنظيف Workspace | نجح | PASS | tests/test_file_operations.sh |
| MON-001 | Monitoring read-only | CPU/Memory/Disk/Processes | نجح | PASS | tests/test_monitor.sh |
| CLI-001 | CLI help | عرض الوظائف من غير إجراء إداري | نجح | PASS | tests/test_cli.sh |
| PKG-001 | إنشاء ZIP | ZIP سليم ويحتوي ملفات المشروع | نجح | PASS | tests/test_package.sh, Run 47817363163 |
| PKG-002 | سياسة ZIP | لا استبدال ولا Backups/Secrets/.git | نجح | PASS | tests/test_package.sh |
| STATIC-001 | Bash syntax | كل ملفات Bash سليمة | نجح | PASS | Push + PR CI |
| STATIC-002 | ShellCheck warning level | لا تحذيرات بمستوى warning | نجح | PASS | Push + PR CI |

## Ubuntu Administrative Acceptance — Container

| Test ID | الوصف | Expected Result | Actual Result | Status | Evidence |
|---|---|---|---|---|---|
| ENV-001 | التحقق من Ubuntu 26.04.1 AMD64 | Ubuntu 26.04.1 / x86_64 | Container أكد Ubuntu 26.04.1 | PASS — Container | Run 47817363163 |
| USER-001 | إنشاء 4 Groups و8 Users | الأسماء والتوزيع الصحيح | اجتاز | PASS — Container | Acceptance Artifact |
| USER-002 | Home/Primary Group/Shell | القيم مطابقة للإعداد | اجتاز | PASS — Container | Acceptance Artifact |
| USER-003 | منع العضويات الإضافية وsudo/wheel/adm | كل مستخدم في مجموعة القسم فقط | اجتاز | PASS — Container | Acceptance Artifact |
| USER-004 | تعارض حساب موجود بعضوية إضافية | Setup يرفض الحالة | اجتاز | PASS — Container | Acceptance Artifact |
| GROUP-001 | مجموعة قسم بها عضو إضافي | Setup يرفض الحالة | اجتاز | PASS — Container | Acceptance Artifact |
| FS-001 | إنشاء هيكل الأقسام | وجود الأقسام الأربعة | اجتاز | PASS — Container | Acceptance Artifact |
| FS-002 | Idempotent Setup وحفظ ملف موجود | التشغيل الثاني لا يستبدل محتوى الملف | اجتاز | PASS — Container | Acceptance Artifact |
| PERM-001 | Owner/Group/Mode | root:department و2770/0660 | اجتاز | PASS — Container | Acceptance Artifact |
| PERM-002 | SetGID وDefault ACL | ملف جديد يرث المجموعة والوضع | اجتاز للأقسام الأربعة | PASS — Container | Acceptance Artifact |
| PERM-003 | Cross-department isolation | منع الدخول غير المصرح بين الأقسام | اجتاز | PASS — Container | Acceptance Artifact |
| BACKUP-001 | Finance Backup وSHA-256 | أرشيف صالح وChecksum صحيح | اجتاز | PASS — Container | Acceptance Artifact |
| RESTORE-001 | Restore معزول وcmp | الاستعادة منفصلة والملف مطابق | اجتاز | PASS — Container | Acceptance Artifact |
| BACKUP-002 | رفض Archive تالف | SHA-256/TAR يرفضه | اجتاز | PASS — Container | Acceptance Artifact |
| BACKUP-003 | رفض Symbolic Link archive | Verify يرفضه | اجتاز | PASS — Container | Acceptance Artifact |
| BACKUP-004 | رفض Hard Link archive | Verify يرفضه | اجتاز | PASS — Container | Acceptance Artifact |
| BACKUP-005 | رفض Symlink في مصدر Backup | create يرفضه | اجتاز | PASS — Container | Acceptance Artifact |
| MON-002 | تشغيل Monitoring في القبول الإداري | انتهاء السكريبت بنجاح | اجتاز | PASS — Container | Acceptance Artifact |

## Tests still open

| Test ID | الوصف | Expected Result | Actual Result | Status | Evidence |
|---|---|---|---|---|---|
| RACE-001 | تشغيل Backup متزامن مرتين بنفس timestamp | نسخة واحدة فقط تُنشر، والتانية ترفض من غير تلف | نسخة واحدة اتنشرت واجتازت Checksum، ولم تتبق ملفات مؤقتة | PASS — Ubuntu Container | Run 47818800573 |
| RACE-002 | تشغيل إنشاء ملف بيانات متزامن | ملف نهائي كامل، لا overwrite أو ملفات مؤقتة | 8 ملفات اكتملت بملكية وصلاحيات معتمدة | PASS — Ubuntu Container | Run 47818800573 |
| INT-FAIL-001 | Fault Injection لوحدة Setup أساسية | Setup يرجع non-zero ولا يشغل الوحدة التالية | Exit Code 42 والوحدة التالية لم تعمل | PASS — Ubuntu Container | Run 47818800573 |
| VM-001 | Ubuntu Server 26.04.1 VM كاملة | نجاح Acceptance على VM مثبتة | لم تنشأ/تختبر في هذه الجلسة | BLOCKED | يتطلب VM فعلية |
| RUBRIC-001 | مراجعة ورقة التكليف الأصلية وRubric | تتبع كل بند حرفيًا | الملف الأصلي غير متاح | BLOCKED | يلزم ملف الدكتور |

## CI Runs

- Push run: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818800573
- PR run: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818810209
- Source ZIP Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818800573/artifacts/16059007224
- Ubuntu Acceptance Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818800573/artifacts/16059038963

**Important:** Container PASS لا يتحول إلى VM PASS. ولا يتحول Test إلى PASS بمجرد وجود سكريبت.
