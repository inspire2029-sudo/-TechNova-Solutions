# مصفوفة تتبع متطلبات تكليف Linux — TechNova Solutions

## 1. المصدر المعتمد

المصدر الأكاديمي هو ملف التكليف الأصلي: **Linux – Course Project**، قسم IT، المستوى الثاني، جامعة برج العرب التكنولوجية، د. إيمان شوقي. تمت مراجعة الصفحات الأربع، بما يشمل المتطلبات A–E والتحديات العملية والتسليم والدرجات والمناقشة.

الورقة تنص على 20 درجة للمشروع الأساسي و5 درجات إضافية لأتمتة Bash. لا يوجد ملف Rubric منفصل ضمن المواد التي تمت مراجعتها؛ معايير التقييم المتاحة موجودة في ملف التكليف نفسه.

## 2. تعريف الحالات

- PASS: نُفذ الاختبار في البيئة المحددة وظهر دليل فعلي.
- IMPLEMENTED: الكود أو المستند موجود، لكن الاختبار العملي لم يكتمل.
- PARTIAL: جزء من المطلوب تحقق، مع بقاء جزء آخر.
- PENDING: مطلوب تنفيذ أو Evidence إضافية.
- N/A: شرط أكاديمي خارجي لا ينفذه الكود.

وجود كود لا يكفي وحده لإعلان PASS.

## 3. مصفوفة المتطلبات الأساسية

| ID | نص المتطلب | التنفيذ / الدليل | الحالة |
|---|---|---|---|
| ENV-01 | بيئة Ubuntu Linux عملية | Ubuntu 26.04.1 LTS VM، hostname technova، AMD64، Kernel 7.0.0-48-generic | PASS — VM |
| USER-01 | إنشاء حسابات الموظفين | 8 حسابات في config/company.conf و01_users_groups.sh | PASS — VM Acceptance |
| USER-02 | مجموعات IT/HR/Finance/Marketing | 4 Groups وتوزيع Primary Group | PASS — VM Acceptance |
| USER-03 | عرض أوامر إدارة المستخدمين والمجموعات | docs/users_groups.md وdocs/command_reference.md | IMPLEMENTED |
| FS-01 | هيكل الأقسام والملفات | /srv/technova والأقسام الأربعة و8 ملفات بيانات | PASS — VM |
| FS-02 | Create/Copy/Move/Rename/Delete | scripts/modules/06_file_operations.sh واختبارات الملفات | PASS — VM/local tests |
| PERM-01 | chmod للملفات والمجلدات | 2770 للمجلدات و0660 للملفات و0700 للـHome | PASS — VM Acceptance |
| PERM-02 | chown وchgrp وتعيين الملكية | root:department للبيانات وuser:department للـHome | PASS — VM Acceptance |
| PERM-03 | اختبار الصلاحيات حسب دور الموظف | اختبار الوصول لقسمه ورفض الأقسام الثلاثة الأخرى لكل واحد من الموظفين الثمانية | PASS — VM Acceptance |
| SRCH-01 | find للبحث عن الملفات | بحث الاسم والامتداد والمفقود | PASS — tests + VM Acceptance |
| SRCH-02 | grep للبحث داخل الملفات | بحث نصي حرفي داخل القسم المحدد | PASS — tests + VM Acceptance |
| BKP-01 | Backup لملفات الشركة وضغطها | Finance tar.gz مع ACL وxattrs وownership | PASS — VM Acceptance |
| BKP-02 | Verify وSHA-256 | كشف تلف الأرشيف ورفضه | PASS — VM Acceptance |
| BKP-03 | Restore واستعادة البيانات | Restore منفصل ثم cmp للملف المستعاد والأصل | PASS — VM Acceptance |
| MON-01 | معلومات النظام والمستخدمون المسجلون | uptime وCPU وLoad وMemory وw | PASS — VM |
| MON-02 | العمليات والقرص واستهلاك المجلدات | ps وdf وdu وsort ضمن تقرير المراقبة | PASS — VM |
| AUTO-01 | Bash automation bonus | scripts/technova.sh setup يشغل إنشاء الحسابات والمجموعات والمجلدات والصلاحيات؛ واجهة CLI توفر backup create | IMPLEMENTED؛ العرض والشرح الفردي مطلوبان |

## 4. التحديات العملية المحددة في ورقة التكليف

| ID | التحدي | Evidence الحالية | الحالة |
|---|---|---|---|
| CH-01 | إنشاء حساب موظف جديد وتعيين الصلاحيات | `07-new-employee-onboarding.png`؛ حذف حساب العرض ومجلده في `supplementary/07-employee-cleanup.png` | PASS — VM screenshot evidence |
| CH-02 | منع وصول غير مصرح لملفات قسم سري | عزل الأقسام الثلاثة الأخرى لكل موظف من الموظفين الثمانية | PASS — VM Acceptance |
| CH-03 | العثور على ملف في مسار خاطئ واستعادته لمكانه | `08-misplaced-file-recovery.png`؛ العثور والنقل والتحقق من المحتوى والوجهة | PASS — VM screenshot evidence |
| CH-04 | Finance Department Backup | Backup/Verify/Restore ومقارنة بايتية ناجحة | PASS — VM Acceptance |
| CH-05 | تحديد المجلدات الأعلى استهلاكًا | du وsort وتقرير استخدام الأقسام الأربعة | PASS — VM |

## 5. Deliverables الواردة في التكليف

| التسليم المطلوب | مكانه | الحالة |
|---|---|---|
| Ubuntu environment configured | Ubuntu 26.04.1 LTS VM | PASS |
| الحسابات والمجموعات والمجلدات والصلاحيات | إعداد النظام وسجل القبول | PASS |
| مستند الأوامر وشرح الغرض | docs/command_reference.md وباقي أدلة التشغيل | IMPLEMENTED |
| Screenshots للتنفيذ والاختبار | `evidence/screenshots/` — 8 صور أساسية و3 تكميلية مع فهرس | PASS — committed PNG evidence |
| تقرير مختصر بالمهام والنتائج | docs/final_engineering_report.md | IMPLEMENTED — تمت مراجعته لهذه النسخة |

## 6. التقييم والمناقشة

- المشروع الأساسي: 20 درجة.
- أتمتة Bash: 5 درجات إضافية، بشرط تشغيل السكريبت بنجاح وشرح الكود وعرض عمله.
- التقييم فردي: يجب أن يكون كل طالب قادرًا على تنفيذ أوامر إدارة المستخدمين والمجموعات والصلاحيات والملفات والبحث والنسخ الاحتياطي والمراقبة، وأن يشرح ويعدّل الحل عمليًا.
- استخدام AI مسموح وفق الورقة، لكن لا يعفي الطالب من فهم الأوامر والسكربتات والقدرة على تنفيذها بشكل مستقل.
- الحد الأقصى للفريق خمسة طلاب؛ تأكيد roster الفريق مسؤولية الفريق وليس سكريبت المشروع.

## 7. الأدلة المثبتة لهذه النسخة

- Local test suite: tests/run.sh، Exit Code 0 بتاريخ 2026-12-07.
- Ubuntu VM acceptance: evidence/ubuntu-acceptance-20261207T204420Z.log، النتيجة ACCEPTANCE RESULT: PASS.
- Commit تنفيذ/أدلة اجتاز GitHub Actions: `fad3be96ab2e17a806e9aed6c667bb0636c17318`.
- Push CI: run #44 (`47934625025`) — SUCCESS.
- PR CI: run #45 (`47934634849`) — SUCCESS.
- GitHub Actions artifacts: [Source ZIP](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47934625025/artifacts/16111621220) و[Ubuntu acceptance evidence](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47934625025/artifacts/16110712245).

## 8. الإغلاق النهائي

اكتملت المتطلبات التشغيلية الأساسية والتحديات العملية التي تحتاج Evidence، وأضيفت الصور الأصلية إلى المستودع:
1. CH-01 — إنشاء موظف IT مؤقت، التحقق من وصوله للقسم الصحيح ومنع Finance، ثم حذف الحساب والـHome: PASS.
2. CH-03 — العثور على الملف التجريبي في HR ونقله إلى IT والتحقق من المحتوى والوجهة: PASS.
3. Screenshots — 8 صور أساسية و3 تكميلية داخل `evidence/screenshots/`: PASS.

يتبقى على الفريق مسؤولياته الأكاديمية المعتادة: تأكيد أن عدد الأعضاء لا يتجاوز خمسة، ومراجعة كل طالب للأوامر والسكريبتات والاستعداد للمناقشة الفردية. هذه ليست عناصر تنفيذ أو Evidence ناقصة في المستودع.
