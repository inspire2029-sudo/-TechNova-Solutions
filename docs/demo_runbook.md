# سيناريو المناقشة العملي — TechNova Solutions

## قواعد قبل العرض

- العرض يتنفذ على Ubuntu Server 26.04.1 LTS AMD64 داخل VM، مش على Fedora Host.
- خدي Snapshot قبل العرض، واتأكدي إن مفيش بيانات شخصية أو كلمات مرور ظاهرة.
- كل أمر إداري بيبدأ بـ`sudo`، ويتنفذ من حساب مسؤول Ubuntu. الموظفين نفسهم مش أعضاء في `sudo`.
- اشرحي الفرق بين النتيجة الفعلية والنتيجة المتوقعة، وما تعرضيش Screenshot تجريبي على إنه من الـVM.

## 1. إثبات بيئة التشغيل

```bash
. /etc/os-release
printf 'OS: %s (%s)\n' "$PRETTY_NAME" "$VERSION_ID"
printf 'Architecture: '; uname -m
printf 'Kernel: '; uname -r
```

المتوقع Ubuntu 26.04.1 LTS و`x86_64`. ده بيثبت إننا مش بنعرض نتائج Fedora على إنها Ubuntu.

## 2. مراجعة المستخدمين والمجموعات

```bash
for group in it hr finance marketing; do getent group "$group"; done
for user in haneen abrar amina esraa aya ahmed adham yahya; do
  id "$user"
  getent passwd "$user"
done
```

اشرح إن كل مستخدم ليه Primary Group للقسم، والـHome Directory مستقل، وكلمة المرور بتتحدد بمعرفة مسؤول النظام.

## 3. مراجعة الهيكل والملكية

```bash
find /srv/technova -maxdepth 3 -type d -printf '%M %u:%g %p\n'
find /srv/technova -maxdepth 3 -type f -printf '%M %u:%g %p\n'
stat -c '%U:%G %a %n' /srv/technova /srv/technova/finance
getfacl /srv/technova/finance
```

المفروض جذر الشركة `root:root 711`، ومجلد Finance `root:finance 2770`. وضّحي SetGID والـDefault ACL.

## 4. اختبار السماح والمنع

```bash
sudo runuser -u aya -- test -w /srv/technova/finance
printf 'Finance write allowed: %s\n' "$?"
sudo runuser -u adham -- test -x /srv/technova/finance
printf 'Marketing access to Finance (non-zero is expected): %s\n' "$?"
sudo runuser -u haneen -- test -x /srv/technova/hr
printf 'IT access to HR (non-zero is expected): %s\n' "$?"
```

اشرح إن Exit Code `0` معناه السماح، وExit Code غير صفر معناه الرفض المتوقع.

## 5. عرض البحث وعمليات الملفات

```bash
bash scripts/technova.sh search files it inventory
bash scripts/technova.sh search files hr .csv
bash scripts/technova.sh search text finance budget
bash scripts/technova.sh files demo
```

اشرحي إن `find` بيحدد الملفات بالاسم أو جزء من الاسم، و`grep --fixed-strings` بيدور على نص حرفي، وسيناريو الملفات بينفذ Create/Copy/Move/Rename/Delete داخل مساحة مؤقتة مستقلة.

## 6. Backup وRestore

```bash
sudo bash scripts/technova.sh backup create finance
sudo bash scripts/technova.sh backup list
```

خدي اسم الأرشيف الفعلي من الناتج، ثم استخدميه بدل `ARCHIVE_NAME`:

```bash
sudo bash scripts/technova.sh backup verify ARCHIVE_NAME
sudo bash scripts/technova.sh backup restore ARCHIVE_NAME
sudo find /var/tmp/technova-restore -maxdepth 5 -printf '%M %u:%g %p\n'
```

بعد تحديد الملف المستعاد الفعلي، اعملي مقارنة:

```bash
sudo cmp /srv/technova/finance/reports/q4-budget.csv /var/tmp/technova-restore/RESTORE_DIRECTORY/finance/reports/q4-budget.csv
printf 'cmp exit code: %s\n' "$?"
```

لازم نستخدم المسار الحقيقي اللي ظهر من Restore؛ `cmp` بيرجع صفر عند تطابق محتوى الملفين.

## 7. مراقبة النظام

```bash
sudo bash scripts/technova.sh monitor
```

اشرحي Uptime وCPU sample وLoad Average والذاكرة والـDisk وجلسات المستخدمين المسجلين واستهلاك مجلدات الأقسام وأعلى العمليات. استخدام sudo مطلوب لقراءة استهلاك مجلدات الأقسام المحمية.

## 8. الاختبارات وحفظ Evidence

```bash
bash tests/run.sh
sudo env TECHNOVA_ALLOW_SYSTEM_TESTS=YES bash tests/ubuntu_acceptance.sh
```

احتفظي بسجل الاختبار الناتج في `evidence/`، وصوري شاشة إصدار Ubuntu، ونتائج الصلاحيات، والبحث، والنسخ والاستعادة، والمراقبة. راجعي الصور قبل رفعها لإخفاء أي معلومات حساسة.

## 9. أسئلة مناقشة متوقعة

- ليه استخدمنا Groups للأقسام بدل ما ندي صلاحيات لكل مستخدم بشكل منفصل؟ لتسهيل الإدارة وربط الوصول بالوحدة التنظيمية.
- ليه مجلد القسم `2770`؟ SetGID بيثبت Group Ownership، و`770` بيعزل Other.
- ليه Home Directory `0700`؟ عشان كل موظف يبقى له وصول خاص لبيانات Home بتاعته.
- ليه الحسابات مقفولة في البداية؟ عشان مفيش Password افتراضي أو مشترك داخل الكود.
- ليه Backup Root `0700`؟ لأن الأرشيفات ممكن تحتوي على بيانات مالية.
- ليه SHA-256؟ عشان نتحقق إن الأرشيف ما اتغيرش مقارنة بالقيمة اللي اتسجلت وقت إنشائه؛ لكنه مش بديل عن حماية ملف الـChecksum نفسه.
- ليه Restore في مسار منفصل؟ عشان اختبار الاستعادة ما يكتبش فوق بيانات الشركة الأصلية.
- ليه بنرفض Symlinks داخل مصدر Backup؟ عشان نمنع أرشيف يضم مسارات أو عناصر غير متوقعة.
- ليه مندمجناش الـPR في `main`؟ عشان مراجعة النسخة النهائية تسبق اعتمادها.

كل نتيجة عملية في المناقشة لازم تكون من الـVM الفعلية، مش من النصوص الموجودة في الدليل.


## عرض البحث الموسع وحزمة المصدر

~~~bash
bash scripts/technova.sh search extension it .csv
bash scripts/technova.sh search missing hr records/missing.csv
~~~

من Fedora، بعد حفظ التغييرات في Commit، شغّلي bash scripts/package.sh لإنشاء Source ZIP. ما تعرضيش ZIP على إنه Evidence لتشغيل Ubuntu VM؛ ده أرشيف للكود والمستندات المتتبعة فقط.
