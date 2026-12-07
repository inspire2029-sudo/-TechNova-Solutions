# مصفوفة تتبع المتطلبات والامتثال

## 1. مصدر النطاق

المصفوفة دي مبنية على نص المتطلبات اللي اتوفر أثناء تطوير المستودع. ملف التكليف الأصلي وRubric الدكتور مش موجودين ضمن الملفات اللي اتراجعت؛ بالتالي مفيش ادعاء بمطابقة حرفية لورقة غير متاحة. بعد إرفاقها، لازم نراجعها سطرًا بسطر ونضيف أي بنود خاصة مش موجودة هنا.

## 2. حالات الامتثال

- `IMPLEMENTED`: الكود أو المستند المسؤول موجود.
- `TESTED`: فيه اختبار فعلي موثق للمتطلب في البيئة المحددة.
- `PARTIAL`: جزء من المتطلب متنفذ أو الاختبار غير مكتمل.
- `BLOCKED`: محتاج بيئة أو مصدر خارجي مش متاح.
- `NOT STARTED`: لسه مفيش تنفيذ.

وجود ملف مسؤول عن متطلب مش معناه إن المتطلب اجتاز الاختبار.

## 3. مصفوفة المتطلبات

| ID | المتطلب | التنفيذ المسؤول | الاختبار/الدليل | الحالة الحالية |
|---|---|---|---|---|
| ENV-01 | Ubuntu Server 26.04.1 LTS AMD64 | `common.sh`, `setup.sh` | `TC-ENV-01`, CI Ubuntu Container | PARTIAL — Container نجح؛ VM غير منفذة |
| ENV-02 | رفض Fedora أو توزيعة مختلفة كبيئة إدارية | `require_ubuntu_target` | `TC-ENV-01` على Ubuntu؛ يلزم negative test على Fedora | IMPLEMENTED / PARTIAL |
| GIT-01 | العمل على فرع مستقل وحفظ main | Git branch وPR #1 | مراجعة GitHub PR | TESTED — PR Draft غير مدموج |
| CFG-01 | إعدادات مركزية والتحقق من القيم | `config/company.conf`, `common.sh` | `TC-CFG-01`, `TC-SEC-01..04` | IMPLEMENTED / TESTED في الاختبارات الآمنة |
| USER-01 | أربع مجموعات بأسمائها المعتمدة | `01_users_groups.sh` | `TC-USER-01` | TESTED داخل Ubuntu Container سابقًا؛ إعادة اختبار التعديلات الجديدة مطلوبة |
| USER-02 | ثمانية حسابات مع Home وPrimary Group وShell | `01_users_groups.sh` | `TC-USER-02` | TESTED داخل Ubuntu Container سابقًا؛ VM مطلوبة |
| USER-03 | لا توجد كلمات مرور مشتركة أو افتراضية | `passwd -l` في الإنشاء و`passwd` في Runbook | فحص حالة الحساب وسياسة تعيين كلمة المرور | PARTIAL — التعيين المنفصل موثق؛ كلمات المرور ليست ضمن الكود |
| USER-04 | عدم منح sudo لموظفي IT أو غيرهم تلقائيًا | `01_users_groups.sh` | `TC-SEC-05` | IMPLEMENTED؛ يلزم CI وVM بعد آخر تعديل |
| USER-05 | عدم تمرير عضويات إضافية غير معتمدة بصمت | `01_users_groups.sh` | `TC-SEC-05` | IMPLEMENTED؛ اختبار التعارض على حساب موجود يحتاج VM |
| USER-06 | عدم وجود أعضاء Supplementary غير معتمدين في مجموعات الأقسام | `01_users_groups.sh` | `TC-SEC-06` | IMPLEMENTED؛ تحقق القبول مضاف وينتظر CI/VM |
| FS-01 | بناء جذر الشركة وأقسامها | `02_directories_files.sh` | `TC-FS-01` | TESTED داخل Ubuntu Container سابقًا؛ إعادة CI مطلوبة |
| FS-02 | بيانات تجريبية غير شخصية وحماية الملفات الموجودة | `02_directories_files.sh` | `TC-FS-02` | IMPLEMENTED؛ اختبار الحفاظ على ملف موجود مضاف للقبول |
| FS-04 | إنشاء ملف جديد من غير الكتابة فوق مسار موجود أو Symlink | `02_directories_files.sh` | `TC-FS-04` | IMPLEMENTED باستخدام temp file وHard Link للنشر الذري؛ ينتظر CI/VM |
| FS-03 | Create/Copy/Move/Rename/Delete | `06_file_operations.sh` | `TC-FS-03` | TESTED في الاختبارات الوظيفية |
| PERM-01 | Owner/Group/Mode للأقسام | `03_permissions.sh` | `TC-PERM-01` | TESTED داخل Ubuntu Container سابقًا؛ إعادة CI مطلوبة |
| PERM-02 | SetGID وDefault ACLs | `03_permissions.sh` | `TC-PERM-02` | TESTED داخل Ubuntu Container سابقًا؛ إعادة CI مطلوبة |
| PERM-03 | عزل الأقسام ومنع الوصول لـFinance | `03_permissions.sh` | `TC-PERM-03` | TESTED داخل Ubuntu Container سابقًا؛ مطلوب توسيع تغطية التقاطعات |
| PERM-04 | اختبار IT/HR/Finance/Marketing بمستخدمين حقيقيين | `ubuntu_acceptance.sh` | `TC-PERM-03` | PARTIAL — توسعت الاختبارات، إعادة CI وVM مطلوبة |
| SEC-01 | رفض المسارات المطلقة الخطرة وTraversal | `common.sh` | `TC-SEC-01..02` | TESTED في الاختبارات الآمنة |
| SEC-02 | رفض Symlink في الجذور ومسارات البيانات | `common.sh`, Modules 02/03/04 | `TC-SEC-03`, `TC-SEC-07` | IMPLEMENTED؛ بعض الحالات محتاجة VM |
| SEC-03 | فحص chown/chgrp/chmod وعدم اتباع روابط | Module 03 | `TC-SEC-07` | IMPLEMENTED؛ مراجعة Race/TOCTOU موثقة كحد متبقٍ |
| SEC-04 | رفض الروابط والأنواع الخاصة ومسارات الأرشيف غير الآمنة | `04_backup.sh` | `TC-BKP-03` | IMPLEMENTED؛ اختبارات سلبية محلية على Debian؛ CI/VM pending |
| BKP-01 | Backup مضغوط بأسماء زمنية | `04_backup.sh` | `TC-BKP-01` | TESTED في مساحة مؤقتة على Debian؛ إعادة Ubuntu CI مطلوبة |
| BKP-02 | SHA-256 واكتشاف التلف | `04_backup.sh` | `TC-BKP-02` | TESTED في مساحة مؤقتة على Debian؛ إعادة Ubuntu CI مطلوبة |
| BKP-03 | منع الاستبدال والتحقق من مسارات/أنواع الأرشيف | `04_backup.sh` | `TC-BKP-03` | IMPLEMENTED؛ اختبارات التزامن والـVM مطلوبة |
| BKP-04 | Restore لمكان منفصل دون الكتابة على الأصل | `04_backup.sh` | `TC-BKP-04` | TESTED في مساحة مؤقتة على Debian؛ إعادة Ubuntu CI مطلوبة |
| SRCH-01 | البحث عن الاسم والامتداد | `05_search.sh` | `TC-SRCH-01` | TESTED محليًا — البحث بالاسم والامتداد `.csv`؛ إعادة CI مطلوبة |
| SRCH-02 | البحث عن نص وغياب النتائج | `05_search.sh` | `TC-SRCH-02` | TESTED في الاختبارات الوظيفية |
| MON-01 | Uptime/CPU/Load/Memory/Disk/Processes/Logged-in sessions/Department directory usage | `system_monitor.sh` | `TC-MON-01` | Extended implementation; Ubuntu VM verification pending |
| INT-01 | تشغيل Modules الأساسية بالترتيب وإيقاف الفشل | `setup.sh` | `TC-INT-01` | IMPLEMENTED؛ مطلوب إعادة القبول بعد التحديث |
| INT-02 | واجهة تشغيل موحدة لباقي الوظائف | `scripts/technova.sh` | Smoke tests وUbuntu CI | IMPLEMENTED؛ إعادة CI مطلوبة |
| QA-01 | Bash syntax وShellCheck | `tests/run.sh`, workflow | `TC-QA-01` | ShellCheck نجح في CI السابق؛ التعديلات الجديدة تنتظر CI |
| QA-02 | اختبارات وحدات ووظائف وتكامل وأخطاء | `tests/` | جدول `testing_qa.md` | PARTIAL — اختبارات فشل أضيفت، والتغطية لسه تتوسع |
| DOC-01 | تقرير هندسي كامل بالعامية | `docs/final_engineering_report.md` | مراجعة اتساق المستندات | PARTIAL — النسخة الحالية موسعة وتحتاج تحديث نتائج CI/VM |
| DOC-02 | دليل تشغيل ومناقشة | `docs/operations_runbook.md`, `demo_runbook.md` | مراجعة الأوامر | PARTIAL — تجربة VM مطلوبة |
| EVD-01 | أدلة فعلية وعدم تلفيق Screenshots | `evidence/` | GitHub Artifacts وVM logs | PARTIAL — Artifact CI موجود؛ VM evidence غير موجودة |
| DEL-01 | ZIP كامل وقائمة الملفات | حزمة التسليم | فحص SHA-256 للـZIP | NOT STARTED |
| RUB-01 | مطابقة Rubric الدكتور بندًا بندًا | هذه المصفوفة | ملف التكليف الأصلي | BLOCKED — الملف غير متاح |

## 4. قيود الاعتماد النهائي

1. اختبار Ubuntu Container لا يثبت إن Ubuntu Server VM الكاملة اتجهزت واتجربت.
2. Fedora هي جهاز التطوير الأساسي، وليست بيئة قبول لهذا التكليف.
3. لا يتم إعلان المطابقة الأكاديمية قبل مراجعة ملف التكليف الأصلي وRubric الدكتور.
4. أي اختبار لم يُنفذ على بيئته المطلوبة يفضل `BLOCKED` أو `PARTIAL`، ولا يتحول إلى `PASS` بسبب وجود سكريبت أو مستند فقط.


## 5. آخر تحديث امتثال — Commit ab40989

الجدول الأصلي بيوثق وقت إعداد المصفوفة، والملحق ده بيحدث حالة التنفيذ بعد نجاح Push CI وPR CI على Commit `ab40989e57ed94cfd998ee8c6e9f939dd76e442b`.

| مجموعة المتطلبات | أحدث نتيجة مثبتة | الحالة |
|---|---|---|
| Users/Groups وHome وShell وعضويات الأقسام | اجتازت اختبار القبول على Ubuntu 26.04.1 Container | PASS داخل Container |
| عدم منح صلاحيات إدارية | حسابات القبول لم تحمل sudo/wheel/adm أو عضويات أخرى | PASS للـfresh state؛ اختبار تعارض حساب قائم مطلوب |
| File System وPreservation | بناء الأقسام وإعادة Setup مع الحفاظ على Marker نجحا | PASS داخل Container |
| Atomic File Publish | آلية temp-file وHard-Link نُفذت واجتاز Setup؛ لم يتم اختبار سباق متزامن متعمد | PARTIAL |
| Permissions/SetGID/Default ACL/Isolation | اختبارات الوصول لكل قسم وميراث المجموعة والوضع نجحت | PASS داخل Container |
| Backup/Checksum/Restore | إنشاء نسخة Finance والتحقق والاستعادة والمقارنة نجحت | PASS داخل Container |
| رفض الأرشيفات غير الآمنة | أرشيف تالف وSymlink source/archive اترفضوا | PASS للسيناريوهات المنفذة؛ اختبارات Hard-Link/TOCTOU أوسع مطلوبة |
| Monitoring وCLI | وظائف المراقبة والبحث والنسخ عبر الواجهة الموحدة اشتغلت | PASS داخل Container |
| Bash Syntax وShellCheck | جميع ملفات Bash اجتازت الفحص وShellCheck | PASS في Push وPR CI |
| Ubuntu Server VM Evidence | لم تُنفذ VM فعلية بعد | BLOCKED |
| ورقة الدكتور الأصلية وRubric | الملف غير متاح للمراجعة | BLOCKED |
| ZIP وEvidence الخاصة بالـVM | لم يتم تجهيزها قبل الاختبار الفعلي | NOT STARTED |

روابط الإثبات:
- Push CI: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47810902653
- PR CI: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47810913311
- Acceptance Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47810902653/artifacts/16056350033

ما زال الاعتماد النهائي متوقفًا على Ubuntu Server VM وملف التكليف الأصلي وRubric الدكتور.


## 6. آخر تحديث امتثال — Commit 5505135

تشغيل GitHub Actions على Commit `5505135fc52ac027726fa0b4a037507962629a9e` اكتمل بنجاح في Push run `47812598133` وPR run `47812609269`.

| البند | النتيجة المثبتة | الحالة |
|---|---|---|
| حساب موجود بعضوية إضافية غير معتمدة | تم إضافة مجموعة إضافية مؤقتًا لحساب haneen؛ وحدة Users رفضت التشغيل، ثم أزيلت العضوية المؤقتة | PASS في Ubuntu Container |
| عضو غير معتمد داخل Group قسم | تم إنشاء حساب مؤقت وإضافته إلى it؛ وحدة Users رفضت التشغيل، ثم أزيل الحساب والعضوية | PASS في Ubuntu Container |
| أرشيف Hard Link | تم إنشاء أرشيف بصيغة tar يحتوي على Hard Link مع SHA-256 صحيح؛ Verify رفضه | PASS في Ubuntu Container |
| أرشيف Symbolic Link | Verify رفض أرشيفًا يحتوي على Symlink | PASS في Ubuntu Container |
| Backup Source Symlink | إنشاء النسخة اترفض عند وجود Symlink في مصدر البيانات | PASS في Ubuntu Container |
| Archive corruption | تعديل نسخة بعد Checksum أدى إلى رفض التحقق | PASS في Ubuntu Container |
| Bash Syntax وShellCheck | كل ملفات Bash سليمة، وShellCheck نجح بمستوى warning | PASS في Push وPR CI |
| Ubuntu Server VM | لم يتم تشغيل VM فعلية حتى الآن | BLOCKED |
| اختبار التزامن وFault Injection | لم يتم تنفيذهما بعد | NOT EXECUTED |
| ملف التكليف الأصلي وRubric | غير متاحين ضمن الملفات المستلمة | BLOCKED |
| Screenshots وZIP النهائي | ينتظران تنفيذ VM والمراجعة النهائية | NOT STARTED |

الأدلة:
- Push: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812598133
- PR: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812609269
- Push Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812598133/artifacts/16056766221

الاختبار الإداري داخل Container لا يحل محل VM كاملة ولا يثبت المطابقة مع Rubric غير متاح.


## 6. توسيع البحث وحزمة التسليم

| ID | المتطلب | التنفيذ المسؤول | الاختبار/الدليل | الحالة قبل CI الجديد |
|---|---|---|---|---|
| SRCH-03 | البحث عن الملفات حسب الامتداد | scripts/modules/05_search.sh extension | TC-SRCH-03 في tests/test_search.sh وUbuntu acceptance | IMPLEMENTED / NOT EXECUTED |
| SRCH-04 | تحديد مسار ملف مفقود ورفض المسارات غير الآمنة | scripts/modules/05_search.sh missing | TC-SRCH-04 في tests/test_search.sh وUbuntu acceptance | IMPLEMENTED / NOT EXECUTED |
| PKG-01 | تجهيز ZIP صالح من ملفات المشروع المتتبعة | scripts/package.sh | TC-PKG-01 في tests/test_package.sh | IMPLEMENTED / NOT EXECUTED |
| PKG-02 | عدم استبدال ZIP موجود وعدم تضمين Backups/Secrets | scripts/package.sh و.gitignore | TC-PKG-02 في tests/test_package.sh | IMPLEMENTED / NOT EXECUTED |
| PKG-03 | توفير ZIP كـCI Artifact | .github/workflows/ci.yml | Artifact technova-solutions-source-archive | IMPLEMENTED / NOT EXECUTED |

## 7. تحقق فعلي على Commit cdb831d — 7 ديسمبر 2026

Push CI run 47817363163 وPR CI run 47817369783 اجتازا كل الـJobs على Commit cdb831d8ca63bc0194c8f8b5b99e3ad61fbfed93.

| المتطلب | نتيجة التنفيذ الفعلية | الحالة |
|---|---|---|
| البحث بالاسم والامتداد والنص وMissing Path | اختبارات tests/test_search.sh نجحت، وتم استدعاء extension وmissing من Acceptance | TESTED — CI PASS |
| رفض Path Traversal وAbsolute Path وSymlink Path | اختبارات البحث الآمنة نجحت | TESTED — CI PASS |
| ZIP source archive | إنشاء ZIP والتحقق من محتوياته وسلامته نجح | TESTED — CI PASS |
| عدم استبدال ZIP موجود | اختبار المحاولة الثانية رفض الكتابة فوق الملف | TESTED — CI PASS |
| عدم تضمين Backups/Secrets أو .git داخل ZIP | اختبار سياسة الاستبعاد نجح | TESTED — CI PASS |
| Bash Syntax وShellCheck | كل السكريبتات عدت bash -n وShellCheck warning level | TESTED — CI PASS |
| Ubuntu 26.04.1 administrative acceptance | الحسابات والمجموعات والصلاحيات والعزل وBackup/Restore والاختبارات السلبية نجحت داخل Container | TESTED — CI PASS |
| Ubuntu Server VM | لم تُشغّل VM فعلية | BLOCKED |
| مطابقة ورقة الدكتور وRubric | المصدر الأصلي غير متاح | BLOCKED |
| اختبار سباق متزامن وFault Injection | لم ينفذا في هذا الـCommit | NOT EXECUTED |

روابط الأدلة:
- Push run: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817363163
- PR run: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817369783
- ZIP: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817363163/artifacts/16059375142
- Acceptance log: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817363163/artifacts/16057897966

النتائج دي تخص Ubuntu 26.04.1 Container. لا يتم تحويل حالة VM أو Rubric إلى PASS بناءً عليها.

## 8. اختبار التزامن وFail-Fast — Commit e390557

في 7 ديسمبر 2026، اجتاز Commit e39055712b9b9be31a97337e69bc914ae01914af:

| Test ID | المتطلب | الاختبار | النتيجة |
|---|---|---|---|
| INT-FAIL-001 | وقف التكامل عند فشل Module | استبدال أول Module بنسخة اختبار ترجع 42، ثم التحقق أن Setup لا يشغل Module التالية | PASS — Ubuntu Container |
| RACE-001 | منع استبدال Archive عند التزامن | تشغيل عمليتي Finance Backup بنفس Timestamp ثابت والتحقق من وجود نسخة واحدة سليمة وChecksum صحيح | PASS — Ubuntu Container |
| RACE-002 | سلامة إنشاء بيانات الأقسام بالتوازي | تشغيل Module إنشاء الملفات مرتين في نفس الوقت ثم فحص عدد الملفات والمحتوى والملكية وMode | PASS — Ubuntu Container |

الأدلة:
- Push run: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818800573
- PR run: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818810209
- Acceptance evidence: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818800573/artifacts/16059038963

لسه Ubuntu Server VM الكاملة ومراجعة Rubric الدكتور هما العنصرين المعطلين للاعتماد الأكاديمي النهائي.
