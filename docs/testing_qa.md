# خطة وضمان الجودة والاختبارات — TechNova Solutions

## 1. النسخة والبيئة المرجعية

- آخر Commit تنفيذ/أدلة اجتاز CI: `fad3be96ab2e17a806e9aed6c667bb0636c17318`.
- التاريخ: 7 ديسمبر 2026.
- بيئة VM المحلية: Ubuntu 26.04.1 LTS، hostname technova، AMD64/x86_64، Kernel 7.0.0-48-generic.
- CI يتضمن وظيفة قبول إدارية على Ubuntu 26.04، بالإضافة إلى اختبارات Bash والوظائف وShellCheck. إصدار الـVM المحلية موثق بصورة البيئة `evidence/screenshots/01-ubuntu-environment.png`.
- Container acceptance وVM acceptance دليلان منفصلان؛ لا يتم استبدال أحدهما بالآخر.

## 2. النتائج الحالية

| Test Suite | Actual Result | الحالة | الدليل |
|---|---|---|---|
| Bash syntax validation | كل ملفات scripts وtests اجتازت bash -n | PASS | tests/run.sh وCI |
| Configuration | 4 أقسام و8 حسابات فريدة | PASS | tests/test_config.sh |
| Security configuration | رفض / وPath Traversal وSymlink والتداخل | PASS | tests/test_security.sh |
| Search | اسم/امتداد/نص/Missing Path ورفض المسارات غير الآمنة | PASS | tests/test_search.sh وUbuntu Acceptance |
| File operations | Create/Copy/Move/Rename/Delete وتنظيف Workspace | PASS | tests/test_file_operations.sh وVM |
| System monitoring | Metrics والجلسات والقرص واستهلاك مجلدات الأقسام والعمليات | PASS | tests/test_monitor.sh وVM |
| Unified CLI | help smoke test | PASS | tests/test_cli.sh |
| ZIP packaging | Integrity والملفات المطلوبة والاستثناءات وعدم overwrite | PASS | tests/test_package.sh |
| ShellCheck | --severity=warning بدون warnings أو errors | PASS | tests/run.sh وCI |
| Ubuntu administrative acceptance | إعداد المستخدمين والمجموعات والملفات والصلاحيات وBackup/Restore وNegative tests | PASS — VM | evidence/ubuntu-acceptance-20261207T204420Z.log |
| Fault Injection | Exit Code 42 وإيقاف Setup قبل الوحدة التالية | PASS — VM Acceptance | Acceptance log |
| Backup concurrency | أرشيف واحد منشور وChecksum صحيح ولا ملفات مؤقتة | PASS — VM Acceptance | Acceptance log |
| File creation concurrency | 8 ملفات كاملة بملكية وصلاحيات متوقعة | PASS — VM Acceptance | Acceptance log |

## 3. إعادة الاختبارات محليًا

من جذر المستودع داخل Ubuntu VM أو بيئة تطوير للاختبارات الآمنة:

~~~bash
bash tests/run.sh
~~~

النتيجة المسجلة بتاريخ 7 ديسمبر 2026: Exit Code 0، وشملت ZIP Packaging وShellCheck.

## 4. اختبار القبول الإداري

يُشغّل داخل Ubuntu VM مخصصة قابلة للاسترجاع فقط:

~~~bash
sudo env TECHNOVA_ALLOW_SYSTEM_TESTS=YES bash tests/ubuntu_acceptance.sh
~~~

النتيجة الفعلية في VM بتاريخ 7 ديسمبر 2026:

~~~text
ACCEPTANCE RESULT: PASS
Evidence: evidence/ubuntu-acceptance-20261207T204420Z.log
~~~

الاختبار فحص المستخدمين الثمانية ومجموعاتهم وHome وShell، عزل الأقسام، SetGID وDefault ACL، البحث، عمليات الملفات، Finance Backup/Verify/Restore/byte comparison، رفض الأرشيفات الخطرة، Monitoring، Fault Injection، وعمليات التزامن.

## 5. GitHub Actions

Push run #66:
https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47938624021

PR run #67:
https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47938633826

النتيجة في التشغيلين: الوظيفتان التاليتان انتهتا SUCCESS:
- Bash syntax, functional checks and ShellCheck.
- Ubuntu 26.04 administrative acceptance.

Artifacts:
- Source ZIP: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47938624021/artifacts/16113001766
- Ubuntu Acceptance Evidence: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47938624021/artifacts/16112227864

تنتهي صلاحية Artifacts في 6 يناير 2027 حسب إعداد الاحتفاظ لمدة 30 يومًا.

## 6. العروض العملية والمسؤوليات الأكاديمية غير الآلية

| ID | العمل | الحالة |
|---|---|---|
| MAN-01 | إضافة موظف IT مؤقت، والتحقق من IT access وFinance denial ثم حذف الحساب والـHome | PASS — screenshots 07 + supplementary cleanup |
| MAN-02 | العثور على الملف التجريبي ونقله إلى قسم IT والتحقق من المحتوى والوجهة | PASS — screenshot 08 |
| EVD-01 | التقاط وفهرسة ورفع صور Ubuntu VM الأصلية | PASS — 8 primary + 3 supplementary PNGs |
| DEF-01 | تدريب كل عضو على تنفيذ الأوامر وشرح وتعديل السكريبتات | مسؤولية فريق المشروع |

الصور الفعلية موجودة في `evidence/screenshots/`: 8 صور أساسية و3 صور تكميلية ملتقطة من نافذة Ubuntu VM، بما فيها دليل بيئة التشغيل، وOnboarding/cleanup، واستعادة الملف التجريبي. فهرسها: `evidence/screenshots/README.md`.

## 7. سياسة إعلان PASS

- وجود كود أو Runbook لا يثبت تنفيذ التحدي العملي.
- يجب أن يكون لكل PASS سجل أو مخرجات يمكن الرجوع إليها.
- الاختبارات الإدارية لا تُنفذ على Fedora Host.
- لا تُعرض نتائج متوقعة على أنها نتائج تشغيل.
- لا تُرفق كلمات مرور أو Tokens أو بيانات شخصية في Logs أو Screenshots.
