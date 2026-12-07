# Test Case Matrix — TechNova Solutions

تاريخ آخر مراجعة: 8 ديسمبر 2026  
Commit التنفيذ والأدلة الذي اجتاز CI: `fad3be96ab2e17a806e9aed6c667bb0636c17318`

## تعريف الحالات

- PASS: نُفذ الاختبار وظهرت النتيجة المتوقعة في البيئة المذكورة.
- PARTIAL: جزء من المتطلب اجتاز الاختبار وجزء آخر متبقٍ.
- PENDING: لم يُنفذ بعد.
- FAIL: فشل فعلي مفتوح.

## Local / Static / Functional

| ID | الاختبار | النتيجة | الحالة |
|---|---|---|---|
| CFG-001 | تحميل 4 أقسام و8 حسابات فريدة | اجتاز | PASS |
| SEC-001 | رفض Company Root يساوي / | اترفض | PASS |
| SEC-002 | رفض Path Traversal | اترفض | PASS |
| SEC-003 | رفض Symlink في جذر حساس | اترفض | PASS |
| SEC-004 | رفض تداخل الجذور | اترفض | PASS |
| SRCH-001 | البحث بالاسم | اجتاز | PASS |
| SRCH-002 | البحث بالامتداد | اجتاز | PASS |
| SRCH-003 | البحث بنص حرفي باستخدام grep | اجتاز | PASS |
| SRCH-004 | Missing Path | اجتاز | PASS |
| SRCH-005 | رفض Absolute/Traversal/Symlink paths | اجتاز | PASS |
| FILE-001 | Create/Copy/Move/Rename/Delete | اجتاز وتنظف Workspace | PASS |
| MON-001 | Metrics والجلسات والقرص والعمليات واستهلاك الأقسام | اجتاز | PASS |
| CLI-001 | CLI help دون تنفيذ عملية إدارية | اجتاز | PASS |
| PKG-001 | إنشاء ZIP وفحص سلامته | اجتاز | PASS |
| PKG-002 | منع overwrite واستبعاد Runtime/Secrets/.git | اجتاز | PASS |
| STATIC-001 | bash -n لكل Bash scripts | اجتاز | PASS |
| STATIC-002 | ShellCheck --severity=warning | لا warnings أو errors | PASS |

الدليل المحلي: bash tests/run.sh، Exit Code 0.

## Ubuntu 26.04.1 LTS VM Acceptance

| ID | الاختبار | النتيجة | الحالة |
|---|---|---|---|
| ENV-001 | Ubuntu 26.04.1 وAMD64 | VM hostname technova وx86_64 | PASS |
| USER-001 | أربع Groups وثمانية Users | اجتاز | PASS |
| USER-002 | Home/Primary Group/Shell | اجتاز للثمانية | PASS |
| USER-003 | منع sudo/wheel/adm والعضويات الإضافية | اجتاز | PASS |
| USER-004 | رفض حساب موجود بعضوية غير معتمدة | اجتاز | PASS |
| GROUP-001 | رفض عضو إضافي في Group قسم | اجتاز | PASS |
| FS-001 | بناء الأقسام والملفات | اجتاز | PASS |
| FS-002 | Setup rerun وحفظ محتوى ملف موجود | اجتاز | PASS |
| PERM-001 | Owner/Group/Mode | root:department و2770/0660 | PASS |
| PERM-002 | SetGID وDefault ACL | اجتاز للأقسام الأربعة | PASS |
| PERM-003 | Cross-department isolation | كل موظف مُنع من الأقسام الثلاثة الأخرى | PASS |
| BKP-001 | Finance Backup وSHA-256 | اجتاز | PASS |
| BKP-002 | Restore معزول وcmp | المحتوى المستعاد مطابق للأصل | PASS |
| BKP-003 | رفض Archive تالف | اجتاز | PASS |
| BKP-004 | رفض Symlink وHard Link داخل Archive | اجتاز | PASS |
| BKP-005 | رفض Symlink في مصدر Backup | اجتاز | PASS |
| MON-002 | System Monitoring | اجتاز | PASS |
| INT-FAIL-001 | Fault Injection / Fail Fast | Exit Code 42 ولم تعمل الوحدة التالية | PASS |
| RACE-001 | Backup concurrency | فائز واحد وChecksum سليم | PASS |
| RACE-002 | File creation concurrency | 8 ملفات كاملة وMode/Owner صحيح | PASS |

سجل VM:
evidence/ubuntu-acceptance-20261207T204420Z.log

## GitHub Actions

- Push run #44: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47934625025 — SUCCESS.
- PR run #45: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47934634849 — SUCCESS.
- Source ZIP Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47934625025/artifacts/16111621220.
- Ubuntu Acceptance Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47934625025/artifacts/16110712245.

## Manual Academic Demonstrations and Evidence

| ID | السيناريو | النتيجة والدليل | الحالة |
|---|---|---|---|
| MAN-001 | إنشاء موظف عرض مؤقت، إسناد Primary Group وHome 0700، واختبار السماح والمنع | إنشاء `it_newhire` ونجاح IT access ورفض Finance؛ `07-new-employee-onboarding.png` | PASS — VM screenshot |
| MAN-001-CLEANUP | حذف حساب العرض المؤقت ومجلده المنزلي | `supplementary/07-employee-cleanup.png` | PASS — VM screenshot |
| MAN-002 | العثور على ملف اصطناعي في قسم غير صحيح ونقله للمكان الصحيح والتحقق من المحتوى والوجهة | `08-misplaced-file-recovery.png` | PASS — VM screenshot |
| EVD-001 | Screenshots أصلية من نافذة Ubuntu VM | 8 صور أساسية و3 تكميلية محفوظة في `evidence/screenshots/`؛ الفهرس في `evidence/screenshots/README.md` | PASS — committed evidence |
| DEF-001 | شرح وتنفيذ وتعديل مستقل أثناء المناقشة | استعداد كل طالب يُقيّم فرديًا ولا يُثبت باختبار آلي | مسؤولية أكاديمية فردية |

اجتازت الاختبارات الآلية والقبول الإداري. كما تم تنفيذ السيناريوهات اليدوية المحددة وحفظ الأدلة الأصلية لها؛ لا توجد صور أو سيناريوهات من هذه القائمة بانتظار التنفيذ.
