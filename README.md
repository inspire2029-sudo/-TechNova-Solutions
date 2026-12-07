# TechNova Solutions — Linux Systems Administration

مشروع لإعداد وإدارة بيئة شركة افتراضية على Ubuntu Server 26.04.1 LTS (AMD64)، مع فصل الأقسام وحسابات الموظفين وإدارة الملفات والصلاحيات والبحث والنسخ الاحتياطي والاستعادة ومراقبة النظام.

> **حدود البيئة مهمة:** جهاز التطوير الأساسي Fedora. ده مش معناه إن Fedora بيئة اختبار للمشروع. أوامر إعداد الحسابات والصلاحيات والنسخ الاحتياطي الإداري لازم تتنفذ داخل Ubuntu Server VM مخصصة فقط. ما تشغّليش `setup.sh` أو اختبار القبول الإداري على Fedora أو على النظام الأساسي.

## الأقسام والحسابات

| القسم | Linux Group | الحسابات |
|---|---|---|
| IT | `it` | `haneen`, `abrar` |
| HR | `hr` | `amina`, `esraa` |
| Finance | `finance` | `aya`, `ahmed` |
| Marketing | `marketing` | `adham`, `yahya` |

كل حساب له Home Directory مستقل وPrimary Group للقسم و`/bin/bash`. الحسابات الجديدة بتبدأ بكلمة مرور مقفولة؛ مسؤول النظام بيحدد كلمة مرور مستقلة لكل حساب. السكريبت بيرفض وجود عضويات إضافية غير معتمدة بدل ما يمسحها أو يسيب عضوية إدارية من غير مراجعة.

## المسارات المعتمدة

- Company Root: `/srv/technova`
- Backup Root: `/var/backups/technova`
- Restore Staging: `/var/tmp/technova-restore`
- Log Root: `/var/log/technova`

## المتطلبات

- Ubuntu Server 26.04.1 LTS — AMD64 (`x86_64`).
- Bash 5.x وصلاحيات مسؤول النظام للعمليات الإدارية.
- أدوات النظام الأساسية، وحزمة `acl` لدعم POSIX ACL.
- ShellCheck لفحص جودة Bash.

## التشغيل داخل Ubuntu Server VM فقط

بعد تثبيت Ubuntu Server وتحديث الحزم:

```bash
sudo apt update
sudo apt install --yes acl shellcheck
```

تحقق من البيئة:

```bash
. /etc/os-release
printf '%s (%s)\n' "$PRETTY_NAME" "$VERSION_ID"
uname -m
```

المتوقع `Ubuntu 26.04.1 LTS` و`26.04` و`x86_64`.

شغّل مرحلة التهيئة:

```bash
sudo bash scripts/technova.sh setup
```

واجهة التشغيل الموحدة:

```bash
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
```

كلمات المرور بتتحدد بشكل منفصل من مسؤول النظام، وممنوع تخزينها في Git:

```bash
sudo passwd haneen
sudo passwd abrar
sudo passwd amina
sudo passwd esraa
sudo passwd aya
sudo passwd ahmed
sudo passwd adham
sudo passwd yahya
```

## الاختبارات

الاختبارات الآمنة لا تنشئ مستخدمين أو مجموعات على النظام:

```bash
bash tests/run.sh
```

لو ShellCheck مش مثبت، الاختبار بيعلن مرحلة الـlint على إنها `BLOCKED` بدل ما يدّعي نجاحها. على Fedora، ممكن تثبيته كأداة مراجعة محلية باستخدام مدير حزم Fedora، أو الاعتماد على CI بعد نجاح تشغيله. وجود ShellCheck لا يحوّل Fedora إلى بيئة قبول للمشروع.

اختبار القبول الإداري بيغيّر حالة النظام وبيُنشئ حسابات ومجلدات ونسخًا احتياطية. شغّله فقط داخل Ubuntu VM قابلة للاسترجاع:

```bash
sudo env TECHNOVA_ALLOW_SYSTEM_TESTS=YES bash tests/ubuntu_acceptance.sh
```

## بنية المشروع

- `config/company.conf`: الإعدادات الموحدة للأقسام والحسابات والمسارات.
- `scripts/setup.sh`: تهيئة الحسابات والمجلدات والصلاحيات بالترتيب.
- `scripts/technova.sh`: واجهة موحدة لتشغيل الوظائف.
- `scripts/modules/`: وحدات الإدارة المستقلة.
- `scripts/lib/common.sh`: التحقق المشترك والإعدادات والسجلات.
- `tests/`: اختبارات إعدادات آمنة واختبار قبول إداري منفصل.
- `docs/`: التصميم والتشغيل ومصفوفة الصلاحيات والمراجعة الأمنية والاختبارات والتقرير الهندسي.
- `evidence/`: فهرس أدلة الاختبار الفعلية وروابط GitHub Actions Artifacts.

## الأمان وحدود النسخة

- لا توجد كلمات مرور افتراضية أو أسرار في المستودع.
- لا يحصل أي موظف على `sudo` تلقائيًا.
- الحساب الموجود بعضوية إضافية غير متوقعة يوقف Setup ويطلب مراجعة إدارية صريحة.
- المسارات المطلقة وPath Traversal والـSymlinks في الجذور الحساسة بتترفض.
- مجلدات الأقسام `root:group` و`2770`، والملفات `0660`، مع Default ACL.
- النسخ الاحتياطية `root:root`، ومجلدها `0700` وملفاتها `0600`.
- التحقق من Backup بيشمل SHA-256 ومسارات الأرشيف وأنواع العناصر؛ الـLinks والعناصر الخاصة مرفوضة.
- Restore بيتم في مجلد منفصل بصلاحيات `0700` للمجلدات و`0600` للملفات، من غير الكتابة فوق بيانات الشركة الأصلية.

راجع `docs/security_review.md` و`docs/requirements_traceability.md` و`docs/testing_qa.md` لمعرفة اللي اتنفذ واللي لسه محتاج إثباتًا داخل Ubuntu Server VM أو مطابقة مع ورقة الدكتور الأصلية.


## آخر حالة تحقق

Commit الحالي على فرع التطوير اجتاز Push CI وPR CI بتاريخ 7 ديسمبر 2026، بما يشمل ShellCheck واختبار القبول داخل Ubuntu 26.04.1 Container. سجل التشغيل والقيود الحالية موثقين في `docs/testing_qa.md` و`docs/requirements_traceability.md` و`docs/security_review.md`.

ده مش بديل عن تشغيل Ubuntu Server 26.04.1 LTS داخل VM فعلية، ولسه محتاجين ملف التكليف الأصلي وRubric الدكتور للمطابقة النهائية.


## سجل القبول الأخير

Commit `5505135fc52ac027726fa0b4a037507962629a9e` اجتاز Push وPR CI بتاريخ 7 ديسمبر 2026، بما يشمل ShellCheck واختبار القبول داخل Ubuntu 26.04.1 Container واختبارات تعارض العضويات ورفض Hard Link archive.

راجع روابط التشغيل والقيود المتبقية في `docs/testing_qa.md` و`docs/requirements_traceability.md`. اختبار Ubuntu Server VM وملف التكليف الأصلي وRubric الدكتور لسه مطلوبين قبل التسليم النهائي.


## البحث عن الملفات المفقودة

~~~bash
bash scripts/technova.sh search extension it .csv
bash scripts/technova.sh search missing hr records/missing-file.csv
~~~

أمر missing بياخد مسارًا نسبيًا داخل القسم ويعلن MISSING لما الملف غير موجود. بيرفض المسارات المطلقة وPath Traversal وأي جزء بيمر من خلال Symbolic Link.

## تجهيز حزمة ZIP

بعد Commit للتعديلات، تقدري تجهزي نسخة من الملفات المتتبعة في Git من Fedora:

~~~bash
bash scripts/package.sh
~~~

السكريبت بيتأكد إن مفيش تعديلات tracked غير محفوظة، وبيختبر سلامة ZIP، ومش بيستبدل ملف موجود. GitHub Actions بينتج كمان Artifact باسم technova-solutions-source-archive من آخر Commit ناجح. الحزمة بتحتوي على ملفات المصدر الملتزم بها فقط، ومش بتضمّن Backup Archives أو أسرار أو ملفات تشغيل محلية.

## آخر تحقق مثبت — 7 ديسمبر 2026

Commit cdb831d8ca63bc0194c8f8b5b99e3ad61fbfed93 اجتاز Push CI وPR CI، بما يشمل Bash syntax وShellCheck والاختبارات الآمنة واختبار القبول داخل Ubuntu 26.04.1 Container.

- Push checks: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817363163
- Pull Request checks: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817369783
- Source ZIP artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817363163/artifacts/16059375142
- Ubuntu acceptance evidence: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47817363163/artifacts/16057897966

ده اختبار Container وليس Ubuntu Server VM كاملة. اختبار الـVM ومراجعة Rubric الدكتور ما زالوا مطلوبين قبل الاعتماد الأكاديمي النهائي.

## أحدث تحقق هندسي — 7 ديسمبر 2026

آخر Commit مختبر حاليًا: e39055712b9b9be31a97337e69bc914ae01914af.

- [Push CI — SUCCESS](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818800573)
- [Pull Request CI — SUCCESS](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818810209)
- [Source ZIP Artifact](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818800573/artifacts/16059007224)
- [Ubuntu Acceptance Evidence](https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47818800573/artifacts/16059038963)

الاختبار شمل Bash/ShellCheck والوظائف الأساسية والقبول الإداري داخل Ubuntu 26.04.1 Container، ومعاه Fault Injection واختبارات التزامن. لم يتم اختبار Ubuntu Server VM كاملة في هذه المرحلة.
