# Test Case Matrix — TechNova Solutions

تاريخ آخر مراجعة: 7 ديسمبر 2026  
Commit المختبر: 5fd1ee711f786b480713fe2ae9e205b8f369e745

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

- Push run #40: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47919976448 — SUCCESS.
- PR run #41: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47919989659 — SUCCESS.
- Source ZIP Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47919976448/artifacts/16102908847.
- Ubuntu Acceptance Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47919976448/artifacts/16105720789.

## Manual Academic Demonstrations Still Pending

| ID | السيناريو | الحالة |
|---|---|---|
| MAN-001 | إنشاء حساب موظف عرض مؤقت، إسناد Primary Group، Home 0700، واختبار السماح والمنع | PENDING |
| MAN-002 | إنشاء ملف اصطناعي في قسم غير صحيح، العثور عليه بـfind، نقله للمكان الصحيح، تعديل group/mode، ومقارنة المحتوى | PENDING |
| EVD-001 | Screenshots أصلية من نافذة Ubuntu VM | PENDING |
| DEF-001 | شرح وتنفيذ وتعديل مستقل أثناء المناقشة | تقييم فردي — غير آلي |

الاختبارات الآلية اجتازت؛ البنود اليدوية لا تُعلن PASS قبل تنفيذها وحفظ دليلها.
