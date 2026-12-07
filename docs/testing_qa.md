# خطة وضمان الجودة والاختبارات — TechNova Solutions

## 1. النسخة والبيئة المرجعية

- آخر Commit تم اختباره: 5fd1ee711f786b480713fe2ae9e205b8f369e745.
- التاريخ: 7 ديسمبر 2026.
- بيئة VM المحلية: Ubuntu 26.04.1 LTS، hostname technova، AMD64/x86_64، Kernel 7.0.0-48-generic.
- CI يستخدم Ubuntu 26.04.1 Container لاختبار القبول، بالإضافة إلى Ubuntu runner لاختبارات Bash والوظائف وShellCheck.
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

Push run #40:
https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47919976448

PR run #41:
https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47919989659

النتيجة في التشغيلين: الوظيفتان التاليتان انتهتا SUCCESS:
- Bash syntax, functional checks and ShellCheck.
- Ubuntu 26.04 administrative acceptance.

Artifacts:
- Source ZIP: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47919976448/artifacts/16102908847
- Ubuntu Acceptance Evidence: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47919976448/artifacts/16105720789

تنتهي صلاحية Artifacts في 6 يناير 2027 حسب إعداد الاحتفاظ لمدة 30 يومًا.

## 6. الأعمال المتبقية خارج الاختبارات الآلية

| ID | العمل | الحالة |
|---|---|---|
| MAN-01 | تنفيذ عرض إضافة موظف جديد وتعيين صلاحياته | PENDING |
| MAN-02 | تنفيذ عرض العثور على ملف اصطناعي في مسار خاطئ واستعادته للمكان الصحيح | PENDING |
| EVD-01 | التقاط Screenshots أصلية من نافذة SSH التي تعرض Ubuntu VM | PENDING |
| DEF-01 | تدريب كل عضو على تنفيذ الأوامر وشرح وتعديل السكريبتات | مسؤولية فريق المشروع |

لا يوجد ادعاء بأن الصور قد تم التقاطها؛ مجلد evidence/screenshots يحتوي تعليمات التسمية فقط حتى إضافة الصور الفعلية.

## 7. سياسة إعلان PASS

- وجود كود أو Runbook لا يثبت تنفيذ التحدي العملي.
- يجب أن يكون لكل PASS سجل أو مخرجات يمكن الرجوع إليها.
- الاختبارات الإدارية لا تُنفذ على Fedora Host.
- لا تُعرض نتائج متوقعة على أنها نتائج تشغيل.
- لا تُرفق كلمات مرور أو Tokens أو بيانات شخصية في Logs أو Screenshots.
