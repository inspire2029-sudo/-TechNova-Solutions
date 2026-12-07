# مرجع أوامر Linux — TechNova Solutions

المرجع ده بيوضح أوامر Linux المستخدمة في تنفيذ المشروع والغرض الفني من كل مجموعة.

## 1. معلومات النظام

| الأمر | الوظيفة |
|---|---|
| `. /etc/os-release` | قراءة بيانات التوزيعة والإصدار |
| `uname -m` | عرض المعمارية |
| `uname -r` | عرض إصدار Kernel |
| `hostname` | عرض اسم الجهاز |
| `uptime` | مدة التشغيل ومتوسط الحمل |
| `nproc` | عدد أنوية المعالج المنطقية |

## 2. المستخدمون والمجموعات

| الأمر | الوظيفة |
|---|---|
| `groupadd` | إنشاء مجموعة Linux |
| `useradd` | إنشاء حساب مستخدم |
| `usermod -g` | تحديد Primary Group |
| `id` | عرض UID وGID والمجموعات |
| `getent passwd` | قراءة بيانات الحساب |
| `getent group` | قراءة بيانات المجموعة |
| `passwd -l` | قفل كلمة مرور الحساب |
| `passwd username` | إدارة كلمة مرور الحساب |
| `userdel --remove` | حذف حساب تجريبي ومجلده المنزلي |

مثال على مخرجات تعريف الحسابات والمجموعات

```bash
getent group it
id haneen
getent passwd haneen
id -nG haneen
stat -c '%U:%G %a %n' /home/haneen
```

## 3. الملفات والمجلدات

| الأمر | الوظيفة |
|---|---|
| `mkdir -p` | إنشاء مجلدات متداخلة |
| `install -d` | إنشاء مجلد مع تحديد المالك والمجموعة والصلاحية |
| `touch` | إنشاء ملف فارغ |
| `cp` | نسخ ملف |
| `mv` | نقل ملف أو تغيير اسمه |
| `rm` | حذف ملف محدد |
| `find` | البحث حسب الاسم أو النوع أو المسار |
| `grep -Rni` | البحث داخل محتوى الملفات |
| `cmp` | مقارنة محتوى ملفين |

```bash
find /srv/technova -type f -name '*.csv' -print
grep -Rni --fixed-strings 'budget' /srv/technova/finance
cmp original.csv restored.csv
```

عمليات Create وCopy وMove وRename وDelete في المشروع بتتم داخل Workspace مؤقت معزول.

## 4. الملكية والصلاحيات

| الأمر | الوظيفة |
|---|---|
| `chown user:group` | تغيير المالك والمجموعة |
| `chgrp group` | تغيير المجموعة |
| `chmod` | ضبط Permission Mode |
| `setfacl` | ضبط POSIX ACL |
| `getfacl` | عرض ACL |
| `stat` | عرض المالك والمجموعة والصلاحيات |

الصلاحيات الأساسية في المشروع

| Mode | الاستخدام |
|---|---|
| `0711` | جذر الشركة |
| `2770` | مجلدات الأقسام مع SetGID |
| `0660` | ملفات الأقسام |
| `0700` | Home Directory ومجلدات الاستعادة |
| `0600` | ملفات النسخ الاحتياطي وSHA-256 |

## 5. البحث والنسخ الاحتياطي

```bash
bash scripts/technova.sh search files it inventory
bash scripts/technova.sh search extension it .csv
bash scripts/technova.sh search text finance budget
sudo bash scripts/technova.sh backup create finance
sudo bash scripts/technova.sh backup list
sudo bash scripts/technova.sh backup verify ARCHIVE_NAME
sudo bash scripts/technova.sh backup restore ARCHIVE_NAME
```

- `find` لتحديد الملفات حسب الاسم أو الامتداد
- `grep` للبحث داخل محتوى الملفات
- `tar` لإنشاء الأرشيف المضغوط
- `sha256sum` لحساب بصمة SHA-256 والتحقق منها
- `cmp` لمقارنة الملف الأصلي بالملف المستعاد

## 6. مراقبة النظام

| الأمر | الوظيفة |
|---|---|
| `w` | عرض الجلسات التفاعلية |
| `ps` | عرض العمليات |
| `free -h` | عرض الذاكرة وSwap |
| `df -h` | عرض مساحة أنظمة الملفات |
| `du -h` | عرض أحجام المجلدات |
| `sort -h` | ترتيب الأحجام |

```bash
sudo bash scripts/technova.sh monitor
df -h /
sudo du -h --max-depth=2 /srv/technova | sort -h
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head
```

## 7. الاختبارات والتغليف

| الأمر | الوظيفة |
|---|---|
| `bash -n` | فحص Syntax لملفات Bash |
| `bash tests/run.sh` | تشغيل الاختبارات المحلية |
| `shellcheck` | تحليل سكريبتات Bash |
| `sudo env TECHNOVA_ALLOW_SYSTEM_TESTS=YES bash tests/ubuntu_acceptance.sh` | اختبار القبول الإداري |
| `bash scripts/package.sh` | إنشاء Source ZIP والتحقق من سلامته |
