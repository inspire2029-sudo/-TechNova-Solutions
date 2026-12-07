# الاختبارات وضمان الجودة — TechNova Solutions

## بيئة الاختبار

جهاز التطوير Fedora Workstation 44 — الاختبارات في بيئة Ubuntu 26.04.1 LTS VM

## الاختبارات المحلية

نجحت حزمة `tests/run.sh` بنتيجة Exit Code 0، وشملت

1. Bash Syntax
2. Configuration
3. Security
4. Search
5. File Operations
6. System Monitoring
7. CLI
8. ZIP Packaging
9. ShellCheck

## Ubuntu Administrative Acceptance

تم تنفيذ اختبار القبول الإداري على Ubuntu 26.04.1 LTS VM. وظهرت النتيجة النهائية

`ACCEPTANCE RESULT: PASS`

شمل الاختبار إعداد الحسابات والمجموعات، والتحقق من Home Directory، وعزل الأقسام، وSetGID وDefault ACL، والبحث وعمليات الملفات، وFinance Backup وSHA-256 وVerify وRestore وcmp، ومراقبة النظام، وFault Injection، وConcurrency.

## العروض العملية

| ID | السيناريو | النتيجة |
|---|---|---|
| MAN-01 | إضافة موظف IT مؤقت والتحقق من IT access وFinance denial ثم حذف الحساب والـHome | PASS |
| MAN-02 | العثور على ملف تجريبي ونقله من HR إلى IT والتحقق من المحتوى والوجهة | PASS |
| EVD-01 | التقاط وفهرسة صور Ubuntu VM | 8 أساسية و3 تكميلية |

## GitHub Actions

تشغيل GitHub Actions رقم 72 على Merge Commit اكتمل بنجاح

| الوظيفة | النتيجة |
|---|---|
| Bash syntax وFunctional checks وShellCheck | PASS |
| Ubuntu 26.04 administrative acceptance | PASS |
| Build project ZIP | PASS |
| Upload source archive | PASS |
| Upload Ubuntu acceptance evidence | PASS |

روابط التشغيل والنتائج

- [GitHub Actions Run #72](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47947473303)
- [Source ZIP Artifact](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47947473303/artifacts/16115104563)
- [Ubuntu Acceptance Evidence Artifact](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47947473303/artifacts/16115424083)
