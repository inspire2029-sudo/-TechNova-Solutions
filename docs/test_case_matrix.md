# مصفوفة حالات الاختبار — TechNova Solutions

**تاريخ آخر مراجعة** 8 ديسمبر 2026  
**Commit الدمج** `b21145196461141779c76582dc3710cf2d2c6898`

## الاختبارات المحلية

| ID | مجموعة الاختبار | نطاق التحقق | النتيجة |
|---|---|---|---|
| TST-01 | Bash Syntax | سلامة صياغة ملفات Bash | PASS |
| TST-02 | Configuration | الأقسام والحسابات والمسارات | PASS |
| TST-03 | Security | الإعدادات والصلاحيات والمسارات | PASS |
| TST-04 | Search | الاسم والامتداد والمحتوى والمسارات | PASS |
| TST-05 | File Operations | Create وCopy وMove وRename وDelete | PASS |
| TST-06 | Monitoring | CPU وMemory وSessions وFilesystem وProcesses | PASS |
| TST-07 | CLI | واجهة الأوامر الموحدة | PASS |
| TST-08 | ZIP Packaging | سلامة الحزمة ومحتوياتها واستبعاد الملفات غير المطلوبة | PASS |
| TST-09 | ShellCheck | تحليل Bash static checks | PASS |

## اختبارات Ubuntu Administrative Acceptance

| ID | مجموعة الاختبار | نطاق التحقق | النتيجة |
|---|---|---|---|
| ACC-01 | Environment | Ubuntu 26.04.1 LTS وx86_64 | PASS |
| ACC-02 | Users and Groups | ثمانية حسابات وأربع مجموعات | PASS |
| ACC-03 | Home Directories | الملكية و0700 وPrimary Group | PASS |
| ACC-04 | Department Isolation | السماح بالقسم الأساسي ورفض الأقسام الأخرى | PASS |
| ACC-05 | SetGID and ACL | Group inheritance وDefault ACL و0660 | PASS |
| ACC-06 | Search | بحث الاسم والامتداد والمحتوى والملف المفقود | PASS |
| ACC-07 | File Operations | عمليات الملفات التجريبية | PASS |
| ACC-08 | Finance Backup | إنشاء الأرشيف وSHA-256 وVerify | PASS |
| ACC-09 | Restore | استعادة منفصلة ومقارنة cmp | PASS |
| ACC-10 | Archive Security | رفض الأرشيفات التالفة والروابط والعناصر الخاصة | PASS |
| ACC-11 | Monitoring | تقرير موارد النظام | PASS |
| ACC-12 | Fault Injection | توقف Setup بعد فشل وحدة | PASS |
| ACC-13 | Concurrency | نشر Backup وإنشاء الملفات تحت التزامن | PASS |

## العروض العملية

| ID | السيناريو | الدليل | النتيجة |
|---|---|---|---|
| MAN-001 | إنشاء موظف IT مؤقت واختبار وصول IT ورفض Finance | 07-new-employee-onboarding.png | PASS |
| MAN-001-CLEANUP | حذف الحساب المؤقت ومجلده المنزلي | supplementary/07-employee-cleanup.png | PASS |
| MAN-002 | العثور على ملف في HR ونقله إلى IT والتحقق من المحتوى | 08-misplaced-file-recovery.png | PASS |
| EVD-001 | صور Ubuntu VM | 8 صور أساسية و3 تكميلية | PASS |

## تشغيلات GitHub Actions

- [Push CI Run #70](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47939198183) — SUCCESS
- Pull Request #1 — Closed and Merged
- Merge Commit — `b21145196461141779c76582dc3710cf2d2c6898`
