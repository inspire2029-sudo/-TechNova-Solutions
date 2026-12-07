# فهرس الأدلة — TechNova Solutions

يحتوي هذا المجلد على سجل قبول Ubuntu VM الفعلي، بينما توجد لقطات الشاشة الأصلية في `evidence/screenshots/`. أدلة الـVM والـContainer منفصلة، ولا يتم تقديم أحدهما على أنه الآخر.

## 1. Ubuntu VM acceptance

- التاريخ: 7 ديسمبر 2026.
- النظام: Ubuntu 26.04.1 LTS، AMD64/x86_64.
- Hostname: `technova`.
- Kernel: `7.0.0-48-generic`.
- السجل الفعلي: [`ubuntu-acceptance-20261207T204420Z.log`](ubuntu-acceptance-20261207T204420Z.log).
- النتيجة: `ACCEPTANCE RESULT: PASS`.

غطّى سجل القبول إنشاء المستخدمين والمجموعات، وHome directories، وعزل الأقسام، وSetGID وDefault ACL، والبحث وعمليات الملفات، وFinance Backup/Verify/Restore و`cmp`، ورفض الأرشيفات غير الآمنة، ومراقبة النظام، وFault Injection، واختبارات التزامن.

## 2. Screenshots الأصلية

تم التقاط 8 صور أساسية و3 صور تكميلية من نافذة جلسة Ubuntu VM الفعلية. الملفات بصيغة PNG ومحفوظة في [`evidence/screenshots/`](screenshots/).

يتضمن الفهرس:
- `01-ubuntu-environment.png` — إصدار Ubuntu وhostname والمعمارية والـKernel.
- `02-users-groups.png` و`supplementary/02-users-groups-continued.png` — مجموعات الأقسام وحسابات الموظفين.
- `03-permissions-access.png` — الملكية والصلاحيات وACL.
- `04-file-search-operations.png` — عمليات البحث والملفات.
- `05-finance-backup-restore.png` — النسخ الاحتياطي والتحقق والاستعادة.
- `06-system-monitoring.png` و` supplementary/06-system-monitoring-details.png` — مراقبة النظام.
- `07-new-employee-onboarding.png` و` supplementary/07-employee-cleanup.png` — إنشاء موظف العرض المؤقت واختبار الوصول ثم حذف الحساب.
- `08-misplaced-file-recovery.png` — العثور على الملف التجريبي ونقله والتحقق من الوجهة والمحتوى.

القائمة الرسمية وأوصاف الصور موجودة في [`evidence/screenshots/README.md`](screenshots/README.md).

## 3. GitHub Actions

تُحفظ نتائج اختبارات Bash وShellCheck والقبول الإداري كـActions artifacts مؤقتة. راجعي الروابط الأحدث في `README.md` و`docs/testing_qa.md`، واحتفظي بنسخة قبل انتهاء صلاحية الـArtifacts.

## 4. سياسة الأدلة

- لا تخزّني كلمات مرور أو Tokens أو مفاتيح SSH.
- لا ترفعي Backup حقيقي يحتوي على بيانات حساسة إلى Git.
- كل Log يجب أن يوضح الوقت والبيئة والـCommit قدر الإمكان.
- لا تقدمي نتائج متوقعة أو صورًا تجريبية على أنها Evidence فعلية.
- صور الـVM والسجلات الأصلية تظل منفصلة بوضوح عن أدلة CI التي تستخدم Ubuntu container.
