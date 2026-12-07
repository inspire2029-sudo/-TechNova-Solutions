# TechNova Solutions — Linux Systems Administration

مشروع إدارة بيئة شركة افتراضية على Ubuntu Linux، ضمن تكليف Linux لطلاب IT — المستوى الثاني، جامعة برج العرب التكنولوجية.

> **الحالة الحالية:** التنفيذ والاختبارات التقنية وأدلة العرض المصورة اكتملت واجتازت التحقق المحلي وGitHub Actions. Pull Request رقم 1 ما زال Draft ومفتوحًا للمراجعة، ولم يُدمج في `main`.

## آخر نسخة تم التحقق منها

- Branch: feat/technova-implementation
- Commit الأدلة المصورة: `fad3be96ab2e17a806e9aed6c667bb0636c17318`.
- بيئة التشغيل الفعلية: Ubuntu 26.04.1 LTS VM، hostname: technova، AMD64/x86_64.
- Kernel في سجل القبول: 7.0.0-48-generic.
- Ubuntu Acceptance المحلي: ACCEPTANCE RESULT: PASS.
- Safe local test suite: Exit Code 0.
- Push CI run #44 وPR CI run #45 على Commit الأدلة: كل الوظائف نجحت.
- Pull Request: https://github.com/inspire2029-sudo/-TechNova-Solutions/pull/1

## الأقسام والحسابات

| القسم | Linux Group | حسابات الموظفين |
|---|---|---|
| IT | it | haneen, abrar |
| HR | hr | amina, esraa |
| Finance | finance | aya, ahmed |
| Marketing | marketing | adham, yahya |

لكل موظف Home Directory مستقل وPrimary Group للقسم. الحسابات تبدأ بكلمة مرور مقفولة، ويعيّن مسؤول النظام كلمة مرور منفصلة لكل موظف عند الحاجة. لا يحصل الموظفون على sudo تلقائيًا.

## مسارات النظام

| الاستخدام | المسار |
|---|---|
| بيانات الشركة | /srv/technova |
| النسخ الاحتياطية | /var/backups/technova |
| مساحة الاستعادة | /var/tmp/technova-restore |
| سجلات التطبيق | /var/log/technova |
| Home directories | /home |

## الوظائف الرئيسية

- إنشاء أربع مجموعات وثمانية حسابات موظفين.
- إنشاء هيكل الأقسام والملفات التجريبية مع الحفاظ على الملفات الموجودة.
- إدارة Owner وGroup وMode باستخدام chown/chgrp/chmod.
- عزل الأقسام باستخدام 2770 وSetGID وDefault ACL.
- عمليات Create/Copy/Move/Rename/Delete داخل مساحة اختبار معزولة.
- البحث باستخدام find وgrep، بما يشمل الاسم والامتداد والنص والملف المفقود.
- Finance Backup بصيغة tar.gz، مع SHA-256 وVerify وRestore في مسار منفصل.
- مراقبة النظام والجلسات والعمليات والذاكرة والقرص واستهلاك مجلدات الأقسام.
- واجهة Bash موحدة واختبارات آلية.

## بيئة التشغيل

جهاز التطوير قد يكون Fedora، لكن جميع العمليات الإدارية واختبارات القبول الخاصة بالمشروع يجب تنفيذها داخل Ubuntu 26.04.1 LTS VM فقط. لا تشغّل Setup أو Ubuntu Acceptance على Fedora Host.

تحقق من البيئة داخل Ubuntu:

~~~bash
. /etc/os-release
printf 'OS: %s (%s)\n' "$PRETTY_NAME" "$VERSION_ID"
printf 'Hostname: '; hostname
printf 'Architecture: '; uname -m
printf 'Kernel: '; uname -r
~~~

## التشغيل

تجهيز الحزم داخل Ubuntu:

~~~bash
sudo apt update
sudo apt install --yes acl shellcheck
~~~

تهيئة الشركة:

~~~bash
sudo bash scripts/technova.sh setup
~~~

تحديد كلمات مرور مستقلة، عند الحاجة للـLogin التفاعلي:

~~~bash
sudo passwd haneen
sudo passwd abrar
sudo passwd amina
sudo passwd esraa
sudo passwd aya
sudo passwd ahmed
sudo passwd adham
sudo passwd yahya
~~~

واجهة الوظائف:

~~~bash
bash scripts/technova.sh search files it inventory
bash scripts/technova.sh search extension it .csv
bash scripts/technova.sh search text finance budget
bash scripts/technova.sh search missing hr records/missing-file.csv
bash scripts/technova.sh files demo
sudo bash scripts/technova.sh backup create finance
sudo bash scripts/technova.sh backup list
sudo bash scripts/technova.sh backup verify ARCHIVE_NAME
sudo bash scripts/technova.sh backup restore ARCHIVE_NAME
sudo bash scripts/technova.sh monitor
~~~

## الاختبارات

اختبارات Bash syntax والوظائف الآمنة والحزمة وShellCheck:

~~~bash
bash tests/run.sh
~~~

اختبار القبول الإداري يغيّر حالة النظام وينشئ حسابات ومجلدات ونسخًا احتياطية؛ يُشغّل داخل Ubuntu VM قابلة للاسترجاع فقط:

~~~bash
sudo env TECHNOVA_ALLOW_SYSTEM_TESTS=YES bash tests/ubuntu_acceptance.sh
~~~

سجل القبول المحلي الناجح في:
evidence/ubuntu-acceptance-20261207T204420Z.log

## مستندات المشروع

- docs/command_reference.md — مرجع موحد للأوامر وأغراضها.
- docs/requirements_traceability.md — مطابقة بنود التكليف وحالة كل بند.
- docs/final_engineering_report.md — التقرير الهندسي.
- docs/operations_runbook.md — التشغيل والإدارة.
- docs/demo_runbook.md — خطوات العرض والمناقشة.
- docs/practical_challenges.md — التحديات العملية المطلوبة.
- docs/users_groups.md — الحسابات والمجموعات.
- docs/file_management.md — الملفات والمجلدات.
- docs/permissions_security.md — الصلاحيات والعزل.
- docs/search_backup.md — البحث والنسخ الاحتياطي والاستعادة.
- docs/security_review.md — الضوابط والمخاطر المتبقية.
- docs/testing_qa.md وdocs/test_case_matrix.md — نتائج الاختبار.

## أدلة GitHub Actions

Push checks — run #44:
https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47934625025

Pull Request checks — run #45:
https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47934634849

Artifacts:
- Source ZIP: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47934625025/artifacts/16111621220
- Ubuntu acceptance evidence: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47934625025/artifacts/16110712245

## أدلة الصور العملية

تم التقاط **8 صور أساسية و3 صور تكميلية** من نافذة جلسة Ubuntu VM، وحُفظت في `evidence/screenshots/`. فهرس الصور ووصف كل ملف موجود في [Screenshot Evidence README](evidence/screenshots/README.md).

- `07-new-employee-onboarding.png` يثبت إنشاء الموظف المؤقت والتحقق من وصوله إلى قسم IT ومنع وصوله إلى Finance.
- `supplementary/07-employee-cleanup.png` يثبت حذف الحساب المؤقت ومجلده المنزلي.
- `08-misplaced-file-recovery.png` يثبت العثور على الملف التجريبي ونقله إلى القسم الصحيح والتحقق من المحتوى والوجهة.
- `01-ubuntu-environment.png` يثبت إصدار Ubuntu الفعلي واسم المضيف والمعمارية والـKernel.

## حالة التسليم الأكاديمي

- سيناريو إضافة موظف جديد وتعيين مجموعته وصلاحياته وتنظيف حساب العرض: مكتمل وموثق بالصور.
- سيناريو العثور على ملف تجريبي في مسار خاطئ ونقله إلى الوجهة الصحيحة والتحقق من محتواه: مكتمل وموثق بالصورة.
- التقاط صور Ubuntu VM وفهرستها وإضافتها إلى Git: مكتمل.
- يظل على كل عضو مراجعة الأوامر والسكريبتات والاستعداد للمناقشة الفردية، وعلى الفريق التأكد من استيفاء شرط عدد الأعضاء في التكليف. هذه مسؤوليات استعداد أكاديمي وليست عناصر تنفيذ برمجي متبقية.

## حدود الأمان

المشروع مصمم لبيئة تعليمية معزولة، وليس شهادة تدقيق أمني أو اختبار اختراق شاملًا. يوجد خطر TOCTOU نظري موثق عند فحص أسماء المسارات قبل تنفيذ عمليات التغيير؛ راجع docs/security_review.md. لا تستخدمه لإدارة بيانات إنتاج حقيقية دون مراجعة أمنية مستقلة.

GitHub Actions ونجاح الاختبارات لا يغنيان عن قدرة كل طالب على شرح الأوامر والسكربتات وتنفيذ تعديلات عملية بنفسه.
