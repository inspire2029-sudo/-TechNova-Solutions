# خطة وضمان الجودة والاختبارات

## 1. فلسفة الاختبار

الاختبارات متقسمة حسب مستوى الخطر والبيئة:

- Safe Local: اختبارات لا تنشئ حسابات ولا تعدل `/etc` أو بيانات الشركة.
- Static Analysis: `bash -n` وShellCheck.
- Functional: البحث وعمليات الملفات وقراءة مؤشرات النظام.
- Ubuntu Administrative Acceptance: إنشاء المستخدمين والمجموعات والملفات وتعديل ACL والنسخ الاحتياطي؛ دي لا تتنفذ إلا داخل Ubuntu Server VM أو Container مخصص للاختبار.
- Manual VM Review: مراجعة تشغيل النظام والـScreenshots الفعلية.

## 2. جدول الاختبارات

| Test ID | الوصف | Expected Result | Actual Result الحالي | الحالة | الدليل |
|---|---|---|---|---|---|
| TC-CFG-01 | تحميل الإعدادات والأقسام والحسابات | 4 مجموعات و8 حسابات فريدة | الاختبار الآمن نجح على بيئة التطوير المعزولة | PASS | `tests/test_config.sh` |
| TC-SEC-01 | رفض Company Root يساوي `/` | رفض الإعداد | رُفض الإعداد | PASS | `tests/test_security.sh` |
| TC-SEC-02 | رفض `..` داخل المسار | رفض الإعداد | رُفض الإعداد | PASS | `tests/test_security.sh` |
| TC-SEC-03 | رفض المسار عبر Symlink | رفض الإعداد | رُفض الإعداد | PASS | `tests/test_security.sh` |
| TC-SEC-04 | رفض تداخل Company وBackup Roots | رفض الإعداد | رُفض الإعداد | PASS | `tests/test_security.sh` |
| TC-USER-01 | إنشاء الأربع Groups | كل مجموعة موجودة مرة واحدة | نُفذ في Ubuntu Container على Commit سابق | PARTIAL — إعادة CI مطلوبة | `ubuntu_acceptance.sh` وArtifact السابق |
| TC-USER-02 | حسابات Home/Primary Group/Shell | 8 حسابات بالمواصفات | نُفذ في Ubuntu Container على Commit سابق | PARTIAL — إعادة CI وVM مطلوبة | `ubuntu_acceptance.sh` |
| TC-SEC-05 | عدم وجود مجموعات إضافية/إدارية | المجموعة الوحيدة لكل موظف هي قسمه | أضيف الفحص لآخر نسخة من الاختبار | IN PROGRESS — ينتظر CI | `ubuntu_acceptance.sh` |
| TC-SEC-06 | عدم وجود أعضاء إضافيين في Groups الأقسام | حقل الأعضاء الإضافيين في كل Group فارغ | أضيف الفحص في Setup وAcceptance | IN PROGRESS — ينتظر CI | `01_users_groups.sh`, `ubuntu_acceptance.sh` |
| TC-FS-01 | إنشاء هيكل الأقسام | وجود الأقسام الأربعة | نُفذ في Ubuntu Container على Commit سابق | PARTIAL — إعادة CI مطلوبة | `02_directories_files.sh` |
| TC-FS-02 | إعادة Setup من غير تغيير ملف موجود | المحتوى يفضل مطابقًا | أضيف سيناريو الحفاظ على الملف | IN PROGRESS — ينتظر CI | `ubuntu_acceptance.sh` |
| TC-FS-03 | Create/Copy/Move/Rename/Delete | كل عملية تنجح ومجلد الاختبار يتنضف | الاختبار الوظيفي نجح | PASS | `tests/test_file_operations.sh` |
| TC-FS-04 | إنشاء ملف بيانات من غير استبدال مسار موجود | النشر الذري يرفض اسمًا موجودًا ويحافظ على الملف | أضيف temp-file/Hard-Link publish | IN PROGRESS — ينتظر CI/VM | `02_directories_files.sh`, `ubuntu_acceptance.sh` |
| TC-PERM-01 | Owner/Group/Mode | root:group و2770/0660 | نُفذ في Ubuntu Container على Commit سابق | PARTIAL — إعادة CI مطلوبة | `03_permissions.sh` |
| TC-PERM-02 | SetGID وDefault ACL | الملف الجديد يرث المجموعة والوضع | نُفذ في Ubuntu Container على Commit سابق | PARTIAL — إعادة CI مطلوبة | `ubuntu_acceptance.sh` |
| TC-PERM-03 | منع العبور بين الأقسام | مستخدم كل قسم لا يدخل الأقسام الأخرى | توسع اختبار كل التقاطعات في آخر نسخة | IN PROGRESS — ينتظر CI | `ubuntu_acceptance.sh` |
| TC-SRCH-01 | البحث عن اسم/امتداد | إظهار المطابقات | البحث بالاسم والامتداد `.csv` نجح في الاختبار المحلي | PASS محليًا / CI pending | `tests/test_search.sh` |
| TC-SRCH-02 | البحث بالنص وعدم وجود نتيجة | نص مطابق أو Exit Code غير صفري عند غياب نتيجة | الاختبار الوظيفي نجح | PASS | `tests/test_search.sh` |
| TC-BKP-01 | إنشاء Backup Finance | أرشيف gzip غير مستبدل | نجح في مساحة اختبار Debian مؤقتة بعد عزل شرط Ubuntu | PARTIAL — إعادة Ubuntu CI مطلوبة | اختبار التطوير و`04_backup.sh` |
| TC-BKP-02 | تغيير الأرشيف بعد Checksum | التحقق يرفض النسخة التالفة | رُفضت النسخة المعدلة في اختبار التطوير | PASS في اختبار تطوير غير مستهدف | اختبار التطوير و`04_backup.sh` |
| TC-BKP-03 | أرشيف يحتوي على Symlink | التحقق يرفضه | رُفض أرشيف Symlink في اختبار التطوير | PASS في اختبار تطوير غير مستهدف | اختبار التطوير و`04_backup.sh` |
| TC-BKP-04 | Restore معزول ومقارنة | استعادة منفصلة ومطابقة bytes | نجحت المقارنة في اختبار التطوير؛ ونجح Acceptance سابق على Ubuntu Container | PARTIAL — إعادة CI/VM مطلوبة | `04_backup.sh` |
| TC-MON-01 | مؤشرات النظام | مخرجات حية ومنظمة | الاختبار الوظيفي نجح على بيئة التطوير | PASS | `tests/test_monitor.sh` |
| TC-INT-02 | واجهة CLI موحدة | Help يشتغل من غير آثار جانبية | اختبار Help نجح محليًا؛ تشغيل الأوامر الفعلية مضاف للقبول | PARTIAL — CI pending | `tests/test_cli.sh`, `ubuntu_acceptance.sh` |
| TC-QA-01 | Bash Syntax | كل السكريبتات سليمة تركيبيًا | نجح في جولة التطوير؛ CI السابق نجح قبل التعديلات الحالية | PARTIAL — CI جديد مطلوب | `tests/run.sh` |
| TC-QA-02 | ShellCheck | لا تحذيرات بمستوى warning | لم يتوفر ShellCheck في بيئة التطوير الحالية؛ CI السابق نجح قبل التعديلات الحالية | BLOCKED محليًا / CI pending | GitHub Actions |
| TC-ENV-01 | Ubuntu Server VM | الإصدار 26.04.1 وAMD64 | لم تُشغّل VM في جلسة التطوير | BLOCKED | مطلوب دليل `evidence/vm/` |

## 3. تنفيذ الاختبارات الآمنة على Fedora

ممكن تشغيل اختبارات الإعدادات والبحث وعمليات الملفات والمراقبة على جهاز التطوير من غير تشغيل Setup الإداري:

```bash
bash tests/run.sh
```

لو ShellCheck مش مثبت، المرحلة بتظهر `BLOCKED` مع بقاء الاختبارات الآمنة منفصلة. لتشغيل كل الفحوص في CI، لازم تكون الحزمة متاحة ويُستخدم:

```bash
REQUIRE_SHELLCHECK=1 bash tests/run.sh
```

ما تشغليش `tests/ubuntu_acceptance.sh` على Fedora.

## 4. اختبار القبول الإداري داخل Ubuntu فقط

```bash
sudo env TECHNOVA_ALLOW_SYSTEM_TESTS=YES bash tests/ubuntu_acceptance.sh
```

الاختبار بيغطي:

- تأكيد Ubuntu 26.04.1 وAMD64.
- Setup وإعادة تشغيله مع الحفاظ على ملف موجود.
- مجموعات وأسماء المستخدمين وPrimary/Supplementary Groups وHome وShell.
- السماح داخل القسم ومنع الوصول للأقسام الأخرى.
- SetGID وDefault ACL ووضع الملف الجديد.
- البحث وعمليات الملفات.
- Backup/Checksum/Restore ومقارنة الملف المستعاد.
- اكتشاف ملف Backup تالف ورفض Symlink في شجرة المصدر.
- Monitoring.

## 5. نتائج موثقة سابقًا

GitHub Actions run `47790049149` على Commit `d704503e4146c9ed9c0a8fe4360e02c11a34043d` انتهى بنجاح. الاختبار الإداري كان داخل Ubuntu 26.04.1 Container، وشمل Setup مرتين، والصلاحيات، وعزل Finance، وBackup/Restore والمقارنة. ده دليل حقيقي على النسخة دي، لكنه سابق على التعديلات الأمنية الحالية.

روابط:
- https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47790049149
- https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47790049149/artifacts/16044504867

## 6. سياسة إعلان PASS

- الكود الموجود مش دليل اختبار.
- اختبار Fedora مش دليل قبول Ubuntu.
- اختبار Container مش دليل VM.
- أي Test Case لم يُنفذ يفضل `BLOCKED` أو `NOT EXECUTED`.
- بعد تغيير كود متعلق باختبار، لازم الاختبار المرتبط يتعاد قبل إعادة اعتماد نتيجته.
