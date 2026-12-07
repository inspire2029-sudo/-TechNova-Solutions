# التقرير الهندسي النهائي — TechNova Solutions

> حالة النسخة: مراجعة هندسية موسعة على فرع التطوير. التقرير بيفصل بين الكود الموجود والاختبارات اللي اتنفذت بالفعل، وبين اختبارات VM والمطابقة الأكاديمية اللي لسه مطلوبة. ملف التكليف الأصلي وRubric الدكتور غير متاحين في الملفات اللي اتراجعت؛ لذلك مفيش ادعاء بمطابقة ورقة غير مقروءة.

## 1. فهم المشروع

TechNova Solutions شركة افتراضية فيها IT وHR وFinance وMarketing. المطلوب إعداد بيئة Linux إدارية لكل قسم فيها Group مستقلة وحسابين، وبيانات محفوظة في مجلد معزول، مع صلاحيات مبنية على Least Privilege. المشروع كمان بيوفر البحث، عمليات الملفات، Backup/Restore، ومراقبة النظام.

الهدف مش كتابة أوامر متفرقة، لكن تكوين نظام قابل لإعادة التشغيل والاختبار، وتكون صلاحياته ونتائجه قابلة للإثبات.

## 2. تحليل المتطلبات

المتطلبات اتقسمت لمجموعات: بيئة التشغيل، الحسابات والمجموعات، إدارة الملفات، الصلاحيات، النسخ والاستعادة، المراقبة، التكامل، الأمن، الاختبارات والتسليم. كل مجموعة مربوطة بمعرف Test ID ومكان التنفيذ في docs/requirements_traceability.md، بينما docs/testing_qa.md فيها النتيجة الحالية وبيئة الاختبار.

المصدر المتاح للمصفوفة هو نص التكليف اللي اتبعت في المحادثة. لازم ورقة الدكتور الأصلية وRubric يتراجعوا حرفيًا قبل اعتماد المطابقة الأكاديمية.

## 3. التصميم المعماري

الأقسام والحسابات:

| القسم | Group | الحسابات |
|---|---|---|
| IT | it | haneen, abrar |
| HR | hr | amina, esraa |
| Finance | finance | aya, ahmed |
| Marketing | marketing | adham, yahya |

المسارات المركزية في config/company.conf:
- Company Root: /srv/technova
- Backup Root: /var/backups/technova
- Restore Staging: /var/tmp/technova-restore
- Log Root: /var/log/technova
- Home Root: /home

المكتبة scripts/lib/common.sh بتراجع القيم والأقسام والحسابات والمسارات، وترفض مسارات الجذر وPath Traversal والروابط الرمزية والتداخل بين الجذور. أما scripts/technova.sh فهي الواجهة الموحدة لتشغيل الوظائف.

## 4. تجهيز Ubuntu

الهدف Ubuntu Server 26.04.1 LTS — AMD64، ويفضل Server Minimal لأن الوظائف بتدار من Terminal. لازم التحقق من /etc/os-release وuname -m وBash قبل التهيئة.

جهاز التطوير الأساسي Fedora، لكنه مش بيئة قبول. نستخدمه لمراجعة الكود وGit والاختبارات الآمنة فقط. ممنوع تشغيل Setup الإداري أو اختبار القبول على Fedora. اختبار Container مبني على Ubuntu مفيد لاختبار Userspace، لكنه مش بديل عن Ubuntu Server VM كاملة بنظامها وKernel وإعداداتها.

الحزم المطلوبة داخل Ubuntu VM هي acl وShellCheck، بجانب أدوات النظام الأساسية.

## 5. Users & Groups

الوحدة scripts/modules/01_users_groups.sh بتعمل الأربع Groups أولًا، ثم الحسابات الثمانية باستخدام useradd. يتم تحديد Home Directory وLogin Shell وPrimary Group والاسم الظاهر. الحسابات الجديدة بتبدأ بكلمة مرور مقفولة باستخدام passwd -l، ومسؤول النظام يحدد كلمة مرور منفصلة لكل حساب باستخدام passwd.

النسخة الحالية بتتعامل مع الحساب الموجود بشكل محافظ: لو Home أو Primary Group أو Shell مختلفة، التنفيذ بيقف بدل تغيير بيانات حساب محتمل إنه مستخدم بالفعل. بتراجع كمان عضوية id -nG، وترفض أي مجموعة إضافية غير Group القسم. ومراجعة الأعضاء الإضافيين في كل Group بتوقف التهيئة لو فيه عضوية غير معتمدة. مفيش منح تلقائي لـsudo.

## 6. إدارة المجلدات والملفات

الوحدة scripts/modules/02_directories_files.sh بتنشئ جذر الشركة والأقسام وملفات تجريبية اصطناعية. الملف الموجود لا بيتكتب فوقه، ولو ملكيته أو صلاحياته غير متوافقة التنفيذ بيقف بدل تعديل بيانات سابقة.

الملف الجديد بيتجهز في ملف مؤقت داخل نفس مجلد الوجهة، وبعد ضبط المالك والمجموعة والوضع بيتم نشره باسم نهائي عن طريق Hard Link؛ وده بيمنع استبدال اسم ظهر بالفعل وقت النشر.

الوحدة scripts/modules/06_file_operations.sh بتنفذ Create وCopy وMove وRename وDelete في مساحة مؤقتة خاصة بصلاحية 0700، وبتقارن النسخة بالأصل باستخدام cmp، وبعدها بتنظف مساحة الاختبار.

## 7. الصلاحيات والأمان

سياسة الوصول:
- /srv/technova: root:root بصلاحية 0711.
- مجلد كل قسم: root:group بصلاحية 2770.
- ملفات الأقسام: root:group بصلاحية 0660.
- Home لكل مستخدم: user:group بصلاحية 0700.
- Backup Root: root:root بصلاحية 0700.
- Backup وChecksum files: root:root بصلاحية 0600.
- Restore staging: root:root، والمجلدات المستعادة 0700 والملفات 0600.

الرقم 2 في 2770 هو SetGID، وبيخلي العناصر الجديدة ترث مجموعة مجلد القسم. Default ACL بتحدد الصلاحيات الافتراضية، واختبار القبول بيعمل ملفًا جديدًا بحساب موظف ويتحقق من المجموعة والوضع الفعلي.

الوحدة scripts/modules/03_permissions.sh بتستخدم chown وchgrp وchmod وsetfacl وgetfacl. قبل التغيير بتراجع وجود Symlink أو عناصر خاصة داخل الشجرة. مراجعة الأمان موثقة في docs/security_review.md، وتشمل كمان حدود TOCTOU؛ ففحص المسار قبل الأمر يقلل الخطر لكنه مش بديل عن عمليات file-descriptor-relative في بيئة إنتاج عالية الحساسية.

## 8. البحث والنسخ الاحتياطي والاستعادة

الوحدة scripts/modules/05_search.sh بتستخدم find للبحث في أسماء الملفات والامتدادات، وgrep --recursive --fixed-strings للبحث عن نص حرفي. أمر missing بيتحقق من غياب مسار نسبي متوقع، ويرفض المسارات المطلقة وPath Traversal والـSymbolic Links. الاختبارات بتغطي الاسم والامتداد والنص وغياب الملفات والمسارات غير الآمنة.

الوحدة scripts/modules/04_backup.sh بتدعم أرشيف tar.gz لقسم واحد أو لكل الأقسام. النسخة بتتعمل في مساحة مؤقتة محمية، وبتتراجع قبل النشر. SHA-256 بيتحسب ويتخزن في ملف مستقل، والاسم النهائي ما بيتستبدلش لو موجود.

التحقق بيراجع اسم الأرشيف، والـChecksum، وأسماء ومسارات المحتويات، ونوع كل عنصر. الملفات العادية والمجلدات فقط مسموح بيها؛ Symlink وHard Link والعناصر الخاصة مرفوضة. Restore بيتم في مجلد منفصل، ولا بيكتب فوق بيانات الشركة الأصلية، والمجلد الجزئي بيتنضف لو الاستعادة فشلت.

## 9. مراقبة النظام

scripts/system_monitor.sh بيقرأ وقت التشغيل:
- Uptime من uptime.
- CPU utilization من عينتين في /proc/stat.
- Load Average من /proc/loadavg.
- Memory من free.
- Disk usage من df.
- Logged-in terminal sessions من w.
- استهلاك مجلدات الأقسام والتفاصيل الداخلية باستخدام du.
- Running processes من ps.

قراءة استهلاك مجلدات الأقسام المحمية تحتاج تشغيل المراقبة بصلاحيات root. قياس CPU عينة قصيرة مدتها ثانية، فلازم نفسرها باعتبارها لقطة لحظية مش متوسط أداء ممتد.

## 10. التكامل والتشغيل

scripts/setup.sh بيتحقق من Root وUbuntu 26.04 وAMD64 والاعتماديات، ثم يشغل Users/Groups وبعدها المجلدات والملفات ثم الصلاحيات وACL. فشل وحدة أساسية بيوقف السلسلة. السجل بيتكتب في /var/log/technova/setup.log بعد مراجعة المسار والملف.

scripts/technova.sh بيوفر مدخلًا موحدًا لـsetup والبحث وعمليات الملفات والنسخ الاحتياطي والمراقبة والاختبارات. فصل Backup والبحث عن Setup مقصود؛ عشان ما يحصلش تشغيل عمليات جانبية في كل مرة نعيد فيها تهيئة الحسابات.

## 11. الاختبارات

الاختبارات المنظمة في tests:
- test_config.sh: إعدادات وأقسام وحسابات.
- test_security.sh: رفض الجذر وTraversal والروابط وتداخل المسارات.
- test_search.sh: الاسم والامتداد والنص والنتيجة الفارغة.
- test_file_operations.sh: Create/Copy/Move/Rename/Delete وتنظيف Workspace.
- test_monitor.sh: وجود مؤشرات النظام الحقيقية في المخرجات.
- test_cli.sh: Help للواجهة الموحدة.
- ubuntu_acceptance.sh: اختبارات إدارية مشروطة ببيئة Ubuntu 26.04.1 AMD64 وRoot وإقرار بيئي صريح.

الاختبارات الآمنة في جولة التطوير نجحت في بيئة Debian معزولة: Bash Syntax، Configuration، Security، Search، File Operations، Monitoring وCLI Help. ShellCheck لم يكن مثبتًا في بيئة التطوير وقت الفحص، فحالته المحلية BLOCKED. اختبارات Backup/Restore السلبية اتعملت في مساحة Debian مؤقتة بعد تجاوز شرط Ubuntu في نسخة اختبار محلية فقط؛ ولا تعتبر اختبار Ubuntu.

النسخة السابقة اجتازت CI على Ubuntu 26.04.1 Container في تشغيل GitHub Actions 47790049149، لكن ده سابق على التعديلات الأمنية الحالية. لازم CI يعاد بعد التحديث، ثم اختبار Ubuntu Server VM.

## 12. المشاكل والحلول

المراجعة البرمجية كشفت فجوات في فحص العضويات الإضافية، وحماية Home، ومسارات الإعدادات، وعدم استبدال الملفات، والتحقق من أنواع عناصر الأرشيف. التعديلات الحالية بتوقف عند تعارض الحساب أو المجموعة، وترفض المسارات الخطرة والروابط، وتنشر ملفات البيانات الجديدة بطريقة no-overwrite، وتتحقق من الأرشيف قبل Restore.

دي نتائج مراجعة للكود واختبارات سلبية؛ مش كلها حوادث تشغيل ظهرت في بيئة المستخدم. أي عطل جديد لازم يتسجل بالـLog والسبب الجذري وإعادة الاختبار، من غير اختراع وقائع.

## 13. المراجعة النهائية والقيود

المكونات الأساسية موجودة، والنسخة السابقة نجحت في اختبار قبول إداري داخل Ubuntu Container. تعديلات الأمان والتكامل الحالية محتاجة CI جديد للتحقق من ShellCheck واختبار القبول، وبعده Ubuntu Server VM فعلية.

المتبقي قبل التسليم:
1. نجاح CI على آخر Commit.
2. تثبيت وتشغيل Ubuntu Server 26.04.1 LTS AMD64 في VM.
3. تنفيذ اختبار القبول داخل الـVM وحفظ Logs وScreenshots حقيقية.
4. مراجعة ملف التكليف الأصلي وRubric.
5. تحديث مصفوفة الامتثال بالنتائج النهائية.
6. تجهيز ZIP نهائي وفحص SHA-256.
7. مراجعة README وGit Status والأسرار والخصوصية.

المستودع كان Public في آخر قراءة؛ لا نعتبره Private إلا بعد التحقق من GitHub.

## 14. التحضير للمناقشة

ابدأوا بإثبات البيئة من /etc/os-release وuname -m. بعدها اعرضوا getent group وid وgetent passwd وstat للـHome. ثم اعرضوا هيكل /srv/technova وملكية الأقسام باستخدام stat وgetfacl.

لاختبار السماح والمنع:
- استخدموا runuser بحساب Finance لاختبار الكتابة في Finance.
- استخدموا runuser بحساب Marketing أو IT لاختبار رفض العبور إلى Finance أو قسم آخر.
- سجلوا Exit Code الفعلي؛ الصفر يعني نجاح الاختبار، وغير الصفر يعني الرفض المتوقع.

بعدها اعرضوا البحث بالاسم والامتداد والنص، ثم ديمو عمليات الملفات. اعملوا Backup لـFinance، واعرضوا list وverify وrestore، واستخدموا cmp لإثبات تطابق الملف المستعاد مع الأصل. أخيرًا شغّلوا Monitoring والاختبارات الآمنة.

كل النتائج المعروضة لازم تكون من Ubuntu Server VM الفعلية أو من Logs موصوفة بمصدرها؛ ما نعرضش نتيجة متوقعة على إنها تشغيل حقيقي.


## تحديث نتائج المراجعة — 7 ديسمبر 2026

بعد التعديلات الأمنية، تم تنفيذ Commit `ab40989e57ed94cfd998ee8c6e9f939dd76e442b` على فرع التطوير. Push run `47810902653` وPR run `47810913311` انتهيا بنجاح.

- Bash Syntax: PASS.
- ShellCheck: PASS مع `--severity=warning`.
- Ubuntu 26.04.1 Container acceptance: PASS.
- User/Group/Home/Primary Group/Shell وغياب العضويات الإدارية: PASS في fresh test environment.
- Setup rerun وحفظ محتوى ملف موجود: PASS.
- الأقسام الأربعة وSetGID وDefault ACL ومنع الوصول المتقاطع: PASS.
- Search وFile Operations وBackup وChecksum وRestore وcmp: PASS.
- رفض أرشيف تالف وSymlink archive/source: PASS.

روابط التشغيل:
- https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47810902653
- https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47810913311
- https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47810902653/artifacts/16056350033

الاختبار ده على Ubuntu 26.04.1 Container، مش Ubuntu Server VM. بالتالي المتبقي الأساسي: تنفيذ VM فعلية، توثيق مخرجاتها وScreenshots، مراجعة ملف التكليف الأصلي وRubric، وإغلاق اختبارات التعارضات والحالات المتزامنة المحددة في مصفوفة QA. لا يتم إعلان التسليم النهائي قبل الخطوات دي.


## تحديث نهائي لاختبارات التعارضات — 7 ديسمبر 2026

على Commit `5505135fc52ac027726fa0b4a037507962629a9e` نجح Push run `47812598133` وPR run `47812609269` بالكامل.

الـAcceptance log أكد PASS للحالات التالية:
1. الحسابات الثمانية ومجموعاتها وHome وShell.
2. Setup/Re-run مع الحفاظ على محتوى ملف موجود.
3. رفض حساب موظف موجود بعضوية Supplementary غير معتمدة.
4. رفض مجموعة قسم فيها عضو إضافي.
5. عزل الأقسام الأربعة وميراث SetGID وDefault ACL.
6. Backup/Checksum/Restore/مقارنة cmp.
7. رفض أرشيف تالف وSymlink archive وHard Link archive.
8. رفض إنشاء Backup من مصدر يحتوي على Symlink.
9. تشغيل Search وFile Operations وMonitoring.
10. Bash Syntax وShellCheck نجحوا في CI.

الأدلة:
- https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812598133
- https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812609269
- https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812598133/artifacts/16056766221

النتيجة دي لسه خاصة بـUbuntu 26.04.1 Container. ما زال اعتماد VM، واختبار التزامن وFault Injection، ومراجعة Rubric الدكتور، وScreenshots/ZIP النهائي مطلوبين.


## ملحق: حزمة التسليم ZIP

scripts/package.sh بيجهز ZIP من الملفات المتتبعة في آخر Commit باستخدام git archive. قبل الإنشاء بيتأكد إن مفيش تعديلات tracked أو Staged غير محفوظة، وبيتحقق من سلامة ZIP باستخدام Python zipfile، ويرفض استبدال ملف موجود. الاختبار tests/test_package.sh بيراجع وجود ملفات المشروع الأساسية واستبعاد Backups والملفات الحساسة، وبيختبر رفض الكتابة فوق Archive موجود. GitHub Actions بيرفع نفس النسخة كـArtifact باسم technova-solutions-source-archive.

الحزمة دي Source Archive للـCommit؛ مش بتضمّن ملفات Evidence محلية غير متتبعة أو Screenshots من VM غير موجودة داخل Git.

## تحديث تنفيذ واختبارات البحث والتغليف — 7 ديسمبر 2026

أضيفت عمليتا extension وmissing لوحدة البحث. البحث بالامتداد بيستخدم find على الملفات العادية داخل القسم. عملية missing بتتحقق من مسار نسبي داخل القسم، وترفض Absolute Paths وPath Traversal والمكونات اللي بتعدي على Symbolic Links.

اتضاف scripts/package.sh لتجهيز ZIP من Git HEAD فقط، بعد التأكد من نظافة tracked/staged changes. السكريبت بيتحقق من سلامة ZIP، ويرفض استبدال ملف موجود. الاختبار tests/test_package.sh بيختبر محتوى الأرشيف وسياسة الاستبعاد وسلوك no-overwrite. GitHub Actions بيرفع Source ZIP كـArtifact مستقل.

Commit cdb831d8ca63bc0194c8f8b5b99e3ad61fbfed93 اجتاز:
- Push CI run 47817363163.
- Pull Request CI run 47817369783.
- Bash syntax وConfiguration وSecurity وSearch وFile Operations وMonitoring وCLI وZIP tests وShellCheck.
- Ubuntu 26.04.1 Container Acceptance بنتيجة ACCEPTANCE RESULT: PASS.

Artifacts:
- Source ZIP: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817363163/artifacts/16059375142
- Ubuntu acceptance log: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817363163/artifacts/16057897966

لسه مطلوب اختبار التزامن وFault Injection، وتجربة Ubuntu Server VM كاملة، وEvidence فعلية منها، ومراجعة ورقة التكليف الأصلية وRubric. نجاح CI مش بديل عن أي من دول.

## تحديث اختبارات التزامن وFault Injection — 7 ديسمبر 2026

اتضاف اختبار مستقل لسيناريو فشل Module داخل Setup. الاختبار بيجهز نسخة مؤقتة من سكريبتات المشروع، وبيستبدل أول Module بسكريبت اختبار بيرجع Exit Code 42. النتيجة المثبتة: Setup رجع 42 وما شغلش Module الثانية. مساحة الاختبار كلها مؤقتة واتنظفت بعده.

اتضاف كمان اختبارين للتزامن:
- Backup متزامن مرتين بنفس Timestamp ثابت: نسخة واحدة فقط اتنشرت، وSHA-256 نجح، ومفيش ملفات مؤقتة متروكة.
- إنشاء ملفات الأقسام من عمليتين بالتوازي: بعد إعادة التحقق، الملفات الثمانية كانت كاملة وبملكية root ومجموعة القسم وMode 0660، من غير Symlinks أو Temporary Files.

Commit e39055712b9b9be31a97337e69bc914ae01914af اجتاز Push CI run 47818800573 وPR CI run 47818810209. اختبارات Bash syntax وShellCheck والاختبارات الوظيفية وUbuntu Container Acceptance كلها انتهت بنجاح. Acceptance سجلت PASS صريحًا لاختبارات Fail-Fast والتزامن.

- Source ZIP: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818800573/artifacts/16059007224
- Acceptance Evidence: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818800573/artifacts/16059038963

ما زال اختبار Ubuntu Server VM الكاملة ومراجعة Rubric الدكتور مطلوبين؛ لم يتم ادعاء تنفيذهما.
