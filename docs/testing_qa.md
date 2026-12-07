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


## 7. إعادة تقييم النسخة الحالية — Commit ab40989

الجدول السابق بيوثق مراحل الاختبار وقت كتابة كل سجل. الملحق ده هو المرجع الأحدث للحالة بعد تشغيل GitHub Actions على Commit `ab40989e57ed94cfd998ee8c6e9f939dd76e442b`.

| Test ID | Actual Result في أحدث تشغيل | Status |
|---|---|---|
| TC-USER-01/02 | أربع Groups وثمانية حسابات، Home وShell وPrimary/Supplementary Groups اتراجعوا في Ubuntu 26.04.1 Container | PASS في Container |
| TC-SEC-05/06 | حسابات الاختبار خالية من sudo/wheel/adm والعضويات الإضافية، ومجموعات الأقسام بلا أعضاء إضافيين | PASS للـfresh state؛ اختبار تعارض حساب/مجموعة موجودة مسبقًا لسه مطلوب |
| TC-FS-01/02 | الأقسام اتعملت، وإعادة Setup حافظت على محتوى Marker موجود | PASS في Container |
| TC-FS-04 | إنشاء الملفات وإعادة التشغيل نجحا مع حماية الملفات الموجودة | PARTIAL؛ اختبار سباق متزامن متعمد لسه غير منفذ |
| TC-PERM-01/02/03 | Ownership و2770/0660 وSetGID/Default ACL ومنع الوصول بين كل الأقسام نجح | PASS في Container |
| TC-SRCH-01/02 | البحث بالاسم والامتداد والنص وسلوك عدم وجود نتيجة نجح | PASS |
| TC-BKP-01/02/04 | Backup وSHA-256 وRestore منفصل ومقارنة cmp وصلاحيات Restore نجحت | PASS في Container |
| TC-BKP-03 | أرشيف تالف وأرشيف يحتوي على Symlink ومصدر Backup يحتوي على Symlink اترفضوا | PASS للسيناريوهات المختبرة؛ Hard-Link injection وتزامن إنشاء نسختين pending |
| TC-INT-01/02 | Setup/Re-run والوظائف الأساسية عبر scripts/technova.sh نجحت | PASS في Container؛ Fault injection لوحدة فاشلة pending |
| TC-QA-01 | bash -n لكل ملفات Bash | PASS في Push وPR CI |
| TC-QA-02 | ShellCheck --severity=warning | PASS في Push وPR CI |
| TC-ENV-01 | Ubuntu 26.04.1 LTS وx86_64 تم التحقق منهما داخل Container | PARTIAL؛ Ubuntu Server VM الفعلية لسه مطلوبة |

**Runs الحالية:**
- Push: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47810902653
- PR: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47810913311
- Push Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47810902653/artifacts/16056350033

النتيجة العامة في التشغيلين SUCCESS. ده لا يثبت تنفيذ Ubuntu Server VM أو إعدادات الشبكة والـISO أو المطابقة مع ورقة الدكتور الأصلية.


## 8. أحدث قبول بعد اختبارات التعارضات — Commit 5505135

الـCommit الحالي `5505135fc52ac027726fa0b4a037507962629a9e` اجتاز Push CI وPR CI:

- Push run: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812598133
- PR run: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812609269
- Push Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812598133/artifacts/16056766221
- PR Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812609269/artifacts/16054709334

**النتيجة: كل الـJobs في التشغيلين SUCCESS.** Bash syntax وShellCheck بمستوى `--severity=warning` وUbuntu 26.04.1 Container Acceptance كلهم PASS.

اختبارات القبول الإضافية اللي ظهرت PASS في سجل Ubuntu:
- حساب موظف موجود بعضوية Supplementary غير معتمدة: Setup رفضه.
- وجود عضو إضافي في Group القسم: Setup رفضه.
- أرشيف تالف بعد تغيير محتواه: SHA-256 verification رفضه.
- أرشيف يحتوي على Symbolic Link: Verify رفضه.
- أرشيف يحتوي على Hard Link: Verify رفضه.
- مصدر Backup يحتوي على Symbolic Link: إنشاء Backup اترفض.

الاختبار ده يثبت الحالات دي في Ubuntu Container. لسه مش دليلًا على Ubuntu Server VM.

**المتبقي غير المنفذ:** اختبار سباق متزامن متعمد بين عمليتي Backup/إنشاء ملف، واختبار Fault Injection لوحدة أساسية تفشل، واختبار Ubuntu Server VM، وملف التكليف الأصلي وRubric الدكتور، وScreenshots/ZIP النهائية.


## 8. اختبارات البحث والتغليف المضافة

| Test ID | الوصف | Expected Result | Status قبل CI الجديد | Evidence |
|---|---|---|---|---|
| TC-SRCH-03 | البحث حسب امتداد محدد | إظهار ملفات القسم المطابقة للامتداد فقط | PASS في CI على Commit cdb831d | tests/test_search.sh, run 47817363163 |
| TC-SRCH-04 | التحقق من غياب ملف متوقع | MISSING مع Exit Code 0 عند الغياب، ورفض المسار غير الآمن | PASS في CI على Commit cdb831d | tests/test_search.sh, run 47817363163 |
| TC-PKG-01 | إنشاء ZIP من Git HEAD | Archive صالح ويحتوي ملفات المشروع المطلوبة | PASS في CI على Commit cdb831d | tests/test_package.sh, run 47817363163 |
| TC-PKG-02 | منع استبدال ZIP موجود واستبعاد Backups | رفض الاستبدال وعدم تضمين Runtime archives | PASS في CI على Commit cdb831d | tests/test_package.sh, run 47817363163 |

بعد تشغيل CI على Commit الإصلاحات، اتحدث الحالات دي حسب الـLogs الفعلية. الـZIP المرفوع في GitHub Actions Artifact هو نسخة مصدرية من Commit محدد، مش بديل عن Evidence الـVM المحلية.

## 9. إعادة التحقق على Commit cdb831d

في 7 ديسمبر 2026، اجتاز Commit cdb831d8ca63bc0194c8f8b5b99e3ad61fbfed93 تشغيل Push وPull Request بالكامل:

- Push: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817363163
- Pull Request: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817369783

نتائج الاختبارات الآمنة وStatic Analysis:
- كل ملفات Bash اجتازت bash -n.
- Configuration وSecurity path checks: PASS.
- Search بالاسم والامتداد والنص وMissing Path ورفض المسارات غير الآمنة: PASS.
- File Operations: PASS.
- System Monitoring: PASS.
- Unified CLI Help: PASS.
- ZIP integrity / required files / exclusions / no-overwrite: PASS.
- ShellCheck --severity=warning: PASS.

نتائج Ubuntu Acceptance داخل Container:
- تأكيد Ubuntu 26.04.1 LTS.
- إنشاء/مراجعة الحسابات والمجموعات وHome وShell والعضويات.
- رفض الحسابات ذات العضويات الإضافية غير المعتمدة.
- رفض المجموعة ذات العضو الإضافي غير المعتمد.
- منع الوصول المتبادل غير المصرح بين الأقسام.
- SetGID وDefault ACL وميراث Group/Mode.
- Finance Backup وSHA-256 وRestore ومقارنة Bytes.
- رفض Archive تالف وArchive به Symlink أو Hard Link.
- رفض إنشاء Backup من مصدر يحتوي Symlink.
- Monitoring.
- النتيجة النهائية: ACCEPTANCE RESULT: PASS.

Artifacts الناتجة عن Push run:
- Source ZIP: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817363163/artifacts/16059375142
- Ubuntu acceptance evidence: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817363163/artifacts/16057897966

الـArtifacts مؤقتة حتى 6 يناير 2027 وفق إعداد GitHub Actions الحالي. اختبار Ubuntu كان داخل Container، وليس Ubuntu Server VM كاملة. وبالتالي VM وRubric الدكتور واختبارات التزامن وFault Injection تظل منفصلة عن نتيجة CI دي.

## 10. إعادة التحقق الموسعة على Commit e390557

في 7 ديسمبر 2026، اجتاز Commit e39055712b9b9be31a97337e69bc914ae01914af تشغيل Push وتشغيل Pull Request بالكامل:

- Push: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818800573
- Pull Request: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818810209

### اختبارات Bash وShellCheck

- Bash syntax لجميع ملفات scripts وtests: PASS.
- Security configuration checks: PASS.
- Search بالاسم والامتداد والنص وMissing Path: PASS.
- File Operations: PASS.
- Monitoring: PASS.
- CLI help: PASS.
- ZIP integrity والمحتويات والاستبعاد ورفض الكتابة فوق ملف موجود: PASS.
- ShellCheck warning level: PASS.

### اختبارات Ubuntu Acceptance داخل Container

- إعداد الشركة وإنشاء الحسابات والمجموعات: PASS.
- Idempotency وحماية المحتوى الموجود عند إعادة Setup: PASS.
- Primary/Supplementary Groups وHome والـShell: PASS.
- منع sudo/wheel/adm وحالات التعارض: PASS.
- عزل الأقسام الأربعة: PASS.
- SetGID وDefault ACL: PASS.
- Finance Backup/Checksum/Restore/cmp: PASS.
- رفض Archive تالف أو يحتوي Symlink/Hard Link: PASS.
- رفض إنشاء Backup من Source يحتوي Symlink: PASS.
- System Monitoring: PASS.
- Fault Injection: فشل Module رجّع Exit Code 42، والـModule التالية لم تعمل: PASS.
- Concurrent Backup: Archive واحدة فقط اتنشرت، وChecksum نجح، ومفيش Temporary Files متروكة: PASS.
- Concurrent File Creation: الملفات الثمانية اكتملت، والملكية والصلاحيات صحيحة: PASS.

النتيجة النهائية في Ubuntu Acceptance: ACCEPTANCE RESULT: PASS.

### Artifacts الفعلية

- Source ZIP: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818800573/artifacts/16059007224
- Ubuntu acceptance evidence: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818800573/artifacts/16059038963

الـArtifacts دي مؤقتة وتنتهي في 6 يناير 2027 حسب إعداد GitHub Actions الحالي. الاختبار تم داخل Ubuntu 26.04.1 Container، مش Ubuntu Server VM كاملة.
