# دليل التشغيل — TechNova Solutions

## 1. فصل Fedora عن Ubuntu المستهدف

جهاز التطوير الأساسي Fedora. استخدميه لمراجعة الكود وGit وقراءة النتائج فقط. المشروع بيرفض التشغيل الإداري خارج Ubuntu 26.04 LTS ومعمارية AMD64. ما تشغّليش `sudo bash scripts/setup.sh` ولا `tests/ubuntu_acceptance.sh` على Fedora.

أنشئي Ubuntu Server 26.04.1 LTS AMD64 في VM مستقلة، ويفضل Server Minimal، مع Snapshot نظيف قبل الاختبار. مواصفات التكليف المقترحة 2 vCPU و4 GB RAM و30 GB Dynamic Disk وNAT.

## 2. تجهيز Ubuntu

داخل الـVM فقط:

```bash
sudo apt update
sudo apt install --yes acl shellcheck
. /etc/os-release
printf '%s\n' "$PRETTY_NAME"
uname -m
```

المتوقع `Ubuntu 26.04.1 LTS` و`x86_64`. أي نتيجة مختلفة توقف اختبار القبول.

## 3. جلب المستودع

```bash
git clone https://github.com/inspire2029-sudo/-TechNova-Solutions.git technova
cd technova
git switch feat/technova-implementation
```

لو المستودع اتقفل Private، لازم تكون جلسة GitHub المصرح بيها متاحة للـVM. ما تضمّنيش Token أو Password داخل URL أو ملف المشروع.

## 4. مراجعة الإعدادات

راجعي `config/company.conf` قبل التشغيل. الإعدادات الافتراضية هي:

- `/srv/technova`
- `/var/backups/technova`
- `/var/tmp/technova-restore`
- `/var/log/technova`
- `/home`

ملف الإعدادات Bash موثوق وبيتم تحميله باستخدام `source`؛ ما تشغليش نسخة معدلة من مصدر غير موثوق.

## 5. تشغيل Setup

```bash
sudo bash scripts/technova.sh setup
```

الواجهة بتتحقق من Ubuntu 26.04 وAMD64، وSetup بيحتاج root. التهيئة بتم بالترتيب: Groups/Users، بعدين Directories/Files، بعدين Permissions/ACL. السجل بيتكتب في `/var/log/technova/setup.log`.

لو ظهر تعارض في حساب موجود، Home Directory أو مجموعة إضافية، Setup بيقف برسالة واضحة. ما تعالجيش التعارض بحذف الحساب أو ملفاته. راجعي الحالة يدويًا الأول.

## 6. كلمات مرور الموظفين

الحسابات الجديدة بتكون مقفولة بكلمة مرور لحد ما مسؤول النظام يعيّن كلمة مرور فريدة لكل موظف:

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

ما تستخدميش كلمة مرور واحدة لكل الحسابات، وما تحفظيش كلمات المرور في Git أو Screenshots.

## 7. تشغيل الوظائف

```bash
bash scripts/technova.sh search files it inventory
bash scripts/technova.sh search extension it .csv
bash scripts/technova.sh search text finance budget
bash scripts/technova.sh search missing hr records/missing-file.csv
bash scripts/technova.sh files demo
sudo bash scripts/technova.sh backup create finance
sudo bash scripts/technova.sh backup list
sudo bash scripts/technova.sh monitor
```

## 8. Verify وRestore

خدي اسم الأرشيف من ناتج أمر الإنشاء، ثم:

```bash
sudo bash scripts/technova.sh backup verify ARCHIVE_NAME
sudo bash scripts/technova.sh backup restore ARCHIVE_NAME
```

الاستعادة بتتم في مجلد جديد تحت `/var/tmp/technova-restore`. الملفات المستعادة بتكون root-only، ومش بتكتب فوق `/srv/technova`.

## 9. الاختبارات

الاختبارات الآمنة:

```bash
bash tests/run.sh
```

اختبار القبول الإداري:

```bash
sudo env TECHNOVA_ALLOW_SYSTEM_TESTS=YES bash tests/ubuntu_acceptance.sh
```

الاختبار الإداري بيُنشئ حسابات ومجموعات وبيانات وBackup، فلا يتنفذش إلا داخل VM تجريبية قابلة للاسترجاع. احتفظي بسجل الاختبار الناتج في `evidence/` وبـScreenshots واضحة من نفس الـVM بعد التأكد من عدم ظهور بيانات حساسة.

## 10. تنظيف بيئة التجربة

مفيش سكريبت إزالة تلقائي. حذف الحسابات أو المجموعات ممكن يزيل بيانات خارج نطاق المشروع. بعد المناقشة، ارجعي إلى Snapshot نظيف أو احذفي الـVM نفسها بعد مراجعة أي بيانات مطلوب الاحتفاظ بيها.


## 11. تجهيز ZIP من Fedora

بعد ما التعديلات تكون محفوظة في Commit والـWorking Tree نظيف:

~~~bash
bash scripts/package.sh
~~~

السكريبت بيعمل Archive من Git HEAD، وبيتحقق من سلامة الملف، وبيمنع استبدال ZIP موجود. الاختبار الآمن tests/test_package.sh بيراجع المحتويات وسياسة الاستبعاد. GitHub Actions كمان بيرفع Source ZIP كـArtifact بعد نجاح الاختبارات وShellCheck.

ده إجراء تغليف للملفات المتتبعة في Git؛ ما بيضيفش Evidence محلية غير محفوظة أو ملفات Backup Runtime. أي Evidence من Ubuntu VM لازم تتراجع وتتضاف للمستودع بصورة مقصودة قبل إعداد حزمة التسليم.
