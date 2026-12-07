# مرجع أوامر Linux — TechNova Solutions

هذا المستند يجمع الأوامر الأساسية المستخدمة في التنفيذ والعرض، مع الغرض منها وأمثلة مرتبطة بمسارات المشروع. الأوامر الإدارية تُنفذ داخل Ubuntu VM فقط.

## 1. التحقق من البيئة

| الأمر | الغرض |
|---|---|
| . /etc/os-release | تحميل معلومات التوزيعة والإصدار |
| uname -m | معرفة المعمارية |
| uname -r | معرفة إصدار Kernel |
| hostname | اسم الجهاز |
| uptime | مدة التشغيل ومتوسط الحمل |

~~~bash
. /etc/os-release
printf '%s\n' "$PRETTY_NAME"
hostname
uname -m
uname -r
uptime
~~~

## 2. المستخدمون والمجموعات

| الأمر | الغرض |
|---|---|
| groupadd | إنشاء مجموعة Linux |
| useradd | إنشاء حساب مستخدم |
| usermod -g | تعيين Primary Group |
| id | عرض UID/GID والمجموعات الفعلية |
| getent passwd | قراءة سجل الحساب من NSS |
| getent group | قراءة سجل المجموعة |
| passwd -l | قفل كلمة مرور الحساب |
| passwd username | تعيين كلمة مرور منفصلة |
| userdel --remove | حذف حساب عرض مؤقت مع Home الخاص به |

~~~bash
getent group it
id haneen
getent passwd haneen
id -nG haneen
stat -c '%U:%G %a %n' /home/haneen
~~~

في المشروع، scripts/modules/01_users_groups.sh ينشئ المجموعات أولًا، ثم الحسابات الثمانية ويضبط Home وShell وPrimary Group.

## 3. الملفات والمجلدات

| الأمر | الغرض |
|---|---|
| mkdir -p | إنشاء مجلدات متداخلة |
| install -d | إنشاء مجلد مع ضبط المالك والمجموعة والـMode |
| touch | إنشاء ملف فارغ أو تحديث timestamp |
| cp | نسخ ملف |
| mv | نقل ملف أو تغيير اسمه |
| rm | حذف ملف محدد |
| find | البحث عن الملفات حسب الاسم أو النوع أو المسار |
| grep -Rni | البحث داخل محتوى الملفات |
| cmp | مقارنة محتوى ملفين أو stdin مع ملف |

~~~bash
find /srv/technova -type f -name '*.csv' -print
grep -Rni --fixed-strings 'budget' /srv/technova/finance
cmp original.csv restored.csv
~~~

عمليات Create/Copy/Move/Rename/Delete في المشروع تُعرض داخل Workspace مؤقت، ولا تحذف ملفات الأقسام الأصلية.

## 4. الملكية والصلاحيات

| الأمر | الغرض |
|---|---|
| chown user:group | تغيير المالك والمجموعة |
| chgrp group | تغيير المجموعة |
| chmod | تغيير Permission Mode |
| setfacl | تعيين POSIX ACL |
| getfacl | قراءة ACL الفعلية |
| stat | عرض المالك والمجموعة والـMode |

~~~bash
stat -c '%U:%G %a %n' /srv/technova/finance
getfacl /srv/technova/finance
id -nG aya
sudo runuser -u aya -- test -w /srv/technova/finance
~~~

معنى الـModes المستخدمة:
- 0711 لجذر الشركة: root يستطيع إدارة وعرض المحتويات، والآخرون لديهم Execute للعبور دون Read للقائمة.
- 2770 لمجلد القسم: SetGID مع صلاحيات كاملة للمالك والمجموعة ومنع Other.
- 0660 لملفات القسم: قراءة وكتابة للمالك والمجموعة فقط.
- 0700 لـHome: المالك فقط.
- 0600 للأرشيف وملف Checksum: قراءة وكتابة للمالك فقط.

## 5. البحث والنسخ الاحتياطي

~~~bash
bash scripts/technova.sh search files it inventory
bash scripts/technova.sh search extension it .csv
bash scripts/technova.sh search text finance budget
sudo bash scripts/technova.sh backup create finance
sudo bash scripts/technova.sh backup list
sudo bash scripts/technova.sh backup verify ARCHIVE_NAME
sudo bash scripts/technova.sh backup restore ARCHIVE_NAME
~~~

- find يحدد الملفات حسب الاسم أو النوع.
- grep يبحث داخل المحتوى.
- tar ينشئ الأرشيف المضغوط.
- sha256sum ينشئ أو يتحقق من SHA-256.
- cmp يثبت تطابق المحتوى بعد Restore.

وحدة Backup تضيف فحوصًا للأرشيف والروابط وأنواع العناصر، ولا تعتمد على SHA-256 وحده.

## 6. مراقبة النظام

| الأمر | الغرض |
|---|---|
| w | عرض الجلسات التفاعلية والمستخدمين |
| ps | عرض العمليات |
| free -h | الذاكرة وSwap |
| df -h | المساحة المتاحة على Filesystems |
| du -h | استهلاك مجلد أو شجرة مجلدات |
| sort -h | ترتيب أحجام المسارات حسب الحجم |

~~~bash
sudo bash scripts/technova.sh monitor
df -h /
sudo du -h --max-depth=2 /srv/technova | sort -h
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head
~~~

قراءة أحجام الأقسام المحمية تتطلب صلاحيات root.

## 7. الاختبارات والتغليف

~~~bash
bash tests/run.sh
sudo env TECHNOVA_ALLOW_SYSTEM_TESTS=YES bash tests/ubuntu_acceptance.sh
bash scripts/package.sh
~~~

- bash -n يفحص Syntax دون تشغيل السكريبت.
- ShellCheck يكتشف مشكلات Bash الشائعة.
- tests/run.sh يشغّل الاختبارات الآمنة واختبار ZIP.
- ubuntu_acceptance.sh يغيّر حالة VM؛ لا يُشغّل إلا داخل Ubuntu VM مخصصة.
- package.sh ينشئ Source ZIP من الملفات المتتبعة في Git HEAD، ويتطلب Working Tree نظيفة.

راجع docs/practical_challenges.md لسيناريو الموظف الجديد واستعادة الملف المفقود، وdocs/demo_runbook.md لتحضير المناقشة.
