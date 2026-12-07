# التقرير الهندسي النهائي — TechNova Solutions

## 1. الملخص التنفيذي

تم بناء بيئة إدارة Linux لشركة افتراضية باسم TechNova Solutions على Ubuntu 26.04.1 LTS AMD64. يحقق التنفيذ فصل أربعة أقسام تنظيمية، وإدارة ثمانية حسابات موظفين، وبنية ملفات وصلاحيات قائمة على Least Privilege، إلى جانب البحث والنسخ الاحتياطي والاستعادة ومراقبة موارد النظام.

النسخة الحالية اجتازت الاختبارات الآمنة والوظيفية وShellCheck واختبار القبول الإداري داخل Ubuntu VM فعلية، كما نجحت وظيفتا GitHub Actions المرتبطتان بCommit الأدلة. اكتمل تنفيذ التحديين العمليين اليدويين والتقطت الصور الأصلية وأضيفت إلى المستودع؛ يظل الاستعداد للمناقشة الفردية مسؤولية كل عضو.

## 2. البيئة والنطاق

- OS: Ubuntu 26.04.1 LTS.
- VM hostname: technova.
- Architecture: AMD64 / x86_64.
- Kernel عند اختبار القبول: 7.0.0-48-generic.
- Hypervisor: KVM على جهاز تطوير Fedora.
- Project branch: feat/technova-implementation.
- Screenshot evidence commit: `fad3be96ab2e17a806e9aed6c667bb0636c17318`.

جميع عمليات Setup والاختبارات الإدارية نُفذت داخل Ubuntu VM، وليس على Fedora Host.

## 3. هيكل الشركة والحسابات

| Department | Group | Accounts |
|---|---|---|
| IT | it | haneen, abrar |
| HR | hr | amina, esraa |
| Finance | finance | aya, ahmed |
| Marketing | marketing | adham, yahya |

كل حساب مرتبط بمجموعة القسم كـPrimary Group وله Home مستقل وShell معتمد. الحسابات تبدأ بكلمة مرور مقفولة حتى يحدد مسؤول النظام كلمة مرور فردية عند الحاجة. لا يحصل الموظفون على صلاحيات sudo تلقائيًا.

## 4. هيكل الملفات

جذر الشركة هو /srv/technova، ويحتوي على مجلد مستقل لكل قسم وبيانات اصطناعية غير شخصية. تنشئ الوحدة الملفات الناقصة فقط، وتحافظ على الملفات الموجودة ولا تستبدل محتواها. عمليات الملفات الخمس متاحة في Workspace مؤقت خاص ويتم تنظيفه تلقائيًا.

## 5. نموذج الصلاحيات

| العنصر | Owner:Group | Mode | الغرض |
|---|---|---:|---|
| Company Root | root:root | 0711 | traversal دون listing |
| Department directories | root:department | 2770 | عزل القسم وSetGID |
| Department files | root:department | 0660 | قراءة/كتابة لأعضاء القسم |
| Employee Home | username:department | 0700 | عزل Home |
| Backup root | root:root | 0700 | حماية الأرشيفات |
| Backup/Checksum | root:root | 0600 | وصول إداري فقط |
| Restore staging | root:root | 0700 | استعادة معزولة |

Default ACL تضبط الوصول الموروث، واختبار القبول أنشأ ملفًا جديدًا تحت كل قسم وتحقق من Group وMode. كما اختبر منع الوصول بين الأقسام لكل موظف: ثمانية موظفين، وثلاثة أقسام غير مصرح بها لكل موظف.

## 6. البحث وإدارة البيانات

توفر الواجهة الموحدة بحث الملفات باستخدام find حسب الاسم والامتداد، والبحث النصي باستخدام grep مع fixed strings. يوجد مسار Missing Path يعلن غياب الملف المتوقع ويرفض المسارات المطلقة وPath Traversal وSymlink paths.

وحدة عمليات الملفات تعرض Create وCopy وMove وRename وDelete داخل مجلد مؤقت بصلاحية مقيدة، وتتحقق من النسخ باستخدام cmp.

## 7. النسخ الاحتياطي والاستعادة

ينشئ النظام Finance Backup مضغوطًا بصيغة tar.gz، مع ACL وExtended Attributes وNumeric Ownership. يتم توليد SHA-256، والتحقق من الأرشيف قبل النشر، ومنع استبدال اسم موجود. يرفض Verify الأرشيف التالف والروابط الرمزية والصلبة والعناصر الخاصة. تتم الاستعادة في مجلد منفصل تحت /var/tmp/technova-restore، ثم قورنت بيانات الملف المستعاد بالأصل باستخدام cmp.

## 8. مراقبة النظام

تقرير System Monitoring يعرض Hostname وUptime وCPU sample وLoad Average والذاكرة والقرص والجلسات التفاعلية عبر w وأعلى العمليات، إضافة إلى أحجام أقسام الشركة وتفصيل المجلدات باستخدام du وsort. قراءة استهلاك مجلدات الأقسام تتطلب root، أما العرض غير الإداري فيوضح هذا القيد بدل تجاوز الصلاحيات.

## 9. الاختبارات والنتائج

### Safe local test suite

تم تشغيل bash tests/run.sh داخل Ubuntu VM بتاريخ 7 ديسمبر 2026، وكانت النتيجة Exit Code 0. شملت Bash syntax وConfiguration وSecurity وSearch وFile Operations وSystem Monitoring وCLI وZIP Packaging وShellCheck.

### Ubuntu VM administrative acceptance

تم تشغيل:
sudo env TECHNOVA_ALLOW_SYSTEM_TESTS=YES bash tests/ubuntu_acceptance.sh

والنتيجة النهائية:
ACCEPTANCE RESULT: PASS

سجل القبول:
evidence/ubuntu-acceptance-20261207T204420Z.log

غطّى الاختبار Setup وإعادة تشغيله مع الحفاظ على Marker، هويات ومجموعات الموظفين الثمانية، العزل بين الأقسام، SetGID وDefault ACL، البحث وعمليات الملفات، Finance Backup/Verify/Restore/cmp، رفض الأرشيفات الخطرة، المراقبة، Fault Injection، والتزامن.

### GitHub Actions

- Push run #66: [47938624021](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47938624021) — SUCCESS.
- PR run #67: [47938633826](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47938633826) — SUCCESS.
- كلاهما شمل Bash syntax/functional checks/ShellCheck وUbuntu 26.04 administrative acceptance.
- Source ZIP وAcceptance Evidence تم رفعهما كـArtifacts.

## 10. الأتمتة والدرجة الإضافية

الواجهة scripts/technova.sh توفر setup لتشغيل وحدات Users/Groups وDirectories/Files وPermissions بالترتيب، كما توفر أوامر مستقلة للبحث والملفات والنسخ الاحتياطي والمراقبة. هذا يحقق تنفيذًا آليًا واسعًا لمهام التكليف. يجب أثناء المناقشة عرض Setup وBackup وشرح ترتيب الوحدات وسبب إيقاف Setup عند الفشل. قرار منح الخمس درجات الإضافية يظل للمحاضر وفق العرض والشرح.

## 11. المخاطر والحدود

- يوجد خطر TOCTOU نظري بين فحص مكونات المسار وتنفيذ التغيير؛ الحل الإنتاجي عالي الحساسية يحتاج واجهات file-descriptor-relative ومراجعة أمنية مستقلة.
- حساب root يتجاوز قيود Linux بطبيعة النظام ويجب حمايته.
- كلمات مرور الموظفين لا تُخزن في Git؛ تُحدد منفردة عند الحاجة.
- الاختبارات الحالية لا تمثل اختبار اختراق مستقلًا ولا اعتمادًا للإنتاج.

## 12. مطابقة التسليم الأكاديمي

تمت مراجعة ملف Linux – Course Project الأصلي، بما يشمل المتطلبات A–E والتحديات العملية وDeliverables ودرجات المشروع وسياسة استخدام AI.

اكتملت المتطلبات التشغيلية والتحديات العملية التي تحتاج Evidence:
1. **CH-01 — Employee onboarding:** تم إنشاء `it_newhire`، والتحقق من هوية الحساب وصلاحيات IT ورفض Finance، ثم حذف الحساب ومجلده المنزلي. الدليل: `07-new-employee-onboarding.png` و`supplementary/07-employee-cleanup.png`.
2. **CH-03 — Misplaced-file recovery:** تم العثور على الملف الاصطناعي في HR ونقله إلى مجلد IT الصحيح، مع التحقق من المحتوى والوجهة. الدليل: `08-misplaced-file-recovery.png`.
3. **Screenshots:** تم التقاط 8 صور أساسية و3 صور تكميلية من جلسة Ubuntu VM وإضافتها إلى `evidence/screenshots/`، مع فهرس يصف كل صورة.

قبل المناقشة، على الفريق تأكيد عدم تجاوز خمسة أعضاء، وعلى كل طالب مراجعة الأوامر والسكريبتات والاستعداد لتنفيذها وشرحها بصورة مستقلة. هذه مسؤوليات أكاديمية للفريق وليست عناصر تنفيذ أو صورًا ناقصة.

لا تُعرض أي نتيجة متوقعة أو صورة تجريبية على أنها Evidence فعلية.
