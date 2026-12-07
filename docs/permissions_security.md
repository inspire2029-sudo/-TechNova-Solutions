# الصلاحيات والأمان — TechNova Solutions

المستند ده بيجمع سياسة الوصول الفعلية ومبادئ الحماية اللي بتنفذها الوحدات. سجل المراجعة والقيود المتبقية موجود في `security_review.md`.

## 1. مصفوفة الملكية والصلاحيات

| المسار | Owner:Group | Mode | الغرض |
|---|---|---:|---|
| `/srv/technova` | `root:root` | `0711` | السماح بالعبور للمسار دون عرض قائمة الأقسام |
| `/srv/technova/it` | `root:it` | `2770` | أعضاء IT فقط يقرؤوا ويكتبوا ويعبروا |
| `/srv/technova/hr` | `root:hr` | `2770` | أعضاء HR فقط |
| `/srv/technova/finance` | `root:finance` | `2770` | أعضاء Finance فقط |
| `/srv/technova/marketing` | `root:marketing` | `2770` | أعضاء Marketing فقط |
| ملفات الأقسام | `root:group` | `0660` | قراءة وكتابة للمالك والمجموعة |
| `/home/username` | `username:group` | `0700` | عزل Home لكل مستخدم |
| `/var/backups/technova` | `root:root` | `0700` | منع الموظفين من قراءة الأرشيفات |
| Backup وChecksum files | `root:root` | `0600` | مسؤول النظام فقط |
| Restore staging | `root:root` | `0700` | مساحة استعادة خاصة بالمسؤول |

## 2. تفسير Mode Bits

- `0711`: مالك المسار يقرأ ويكتب ويعبر؛ باقي المستخدمين عندهم Execute للعبور فقط، بدون Read لعرض أسماء العناصر.
- `2770`: الرقم `2` بيفعل SetGID على المجلد، و`770` بيدي Owner وGroup قراءة وكتابة وتنفيذ، وبيمنع Other.
- `0660`: Owner وGroup عندهم قراءة وكتابة، ومفيش Execute للملف العادي.
- `0700`: المالك فقط عنده قراءة وكتابة وتنفيذ للمجلد.
- `0600`: المالك فقط عنده قراءة وكتابة للملف.

## 3. SetGID وDefault ACL

SetGID على مجلد القسم بيخلي العناصر الجديدة ترث Group Ownership الخاصة بالقسم. Default ACL بيحدد صلاحيات الوصول الموروثة:

- `default:user::rwx`
- `default:group::rwx`
- `default:other::---`
- `default:mask::rwx`

الـMode اللي التطبيق طلبه بيأثر على الصلاحيات الفعلية للملف الجديد؛ لذلك اختبار القبول بينشئ ملفًا بحساب موظف، ثم يراجع Group وMode فعليًا.

## 4. حدود العضويات

الموظف لازم يكون عضوًا في Group قسمه فقط. `01_users_groups.sh` بيراجع مجموعات الحساب الفعلية باستخدام `id -nG`، وبيرفض أي عضوية إضافية غير معتمدة. كمان بيراجع حقل الأعضاء الإضافيين في `getent group` لكل مجموعة قسم. أي تعارض بيوقف Setup للمراجعة الإدارية بدل حذف العضويات أو الاحتفاظ بها بصمت.

## 5. حدود الفصل

`/srv/technova` مملوك لـroot، وكل مجلد قسم مملوك لـroot ومجموعة القسم. مستخدمو القسم يقدروا يعملوا داخل قسمهم، لكن ما يقدروش يغيروا ملكية جذر القسم نفسه. مفيش ACLs اسمية بتمنح موظف من قسم تاني وصولًا إضافيًا.

حساب root يقدر يتجاوز قيود Linux، وده متوقع. مسؤول النظام هو الجهة الإدارية الوحيدة.

## 6. أوامر التحقق

```bash
stat -c '%U:%G %a %n' /srv/technova /srv/technova/finance
getfacl /srv/technova/finance
id -nG aya
sudo runuser -u aya -- test -w /srv/technova/finance
sudo runuser -u adham -- test -x /srv/technova/finance
```

المخرجات لازم تتسجل من Ubuntu Server VM الفعلية، مع الاحتفاظ بـExit Code لكل اختبار.
