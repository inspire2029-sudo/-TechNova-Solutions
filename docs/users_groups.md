# إدارة المستخدمين والمجموعات — TechNova Solutions

## مجموعات الأقسام

| القسم | Linux Group | GID الظاهر في بيئة الاختبار |
|---|---|---:|
| IT | it | 1002 |
| HR | hr | 1003 |
| Finance | finance | 1004 |
| Marketing | marketing | 1005 |

## حسابات الموظفين

| الموظف | القسم | Primary Group | Home Directory |
|---|---|---|---|
| haneen | IT | it | /home/haneen |
| abrar | IT | it | /home/abrar |
| amina | HR | hr | /home/amina |
| esraa | HR | hr | /home/esraa |
| aya | Finance | finance | /home/aya |
| ahmed | Finance | finance | /home/ahmed |
| adham | Marketing | marketing | /home/adham |
| yahya | Marketing | marketing | /home/yahya |

كل حساب له UID مستقل وShell محدد وHome Directory بصلاحية `0700` وملكية `username:department`.

## آلية الإنشاء

الوحدة `scripts/modules/01_users_groups.sh` تنشئ مجموعات الأقسام ثم حسابات الموظفين، وتتحقق من Primary Group وHome Directory وShell والعضويات الفعلية.

الحساب الموجود ببيانات متعارضة لا يتم تعديل Primary Group أو Shell الخاصة به تلقائيًا. والعضوية الإضافية غير المتوقعة تؤدي إلى توقف الوحدة برسالة خطأ محددة.

## أوامر الإدارة المستخدمة

| الأمر | الوظيفة |
|---|---|
| `groupadd` | إنشاء مجموعة |
| `useradd` | إنشاء حساب |
| `id` | عرض UID وGID والمجموعات |
| `getent passwd` | عرض سجل الحساب |
| `getent group` | عرض سجل المجموعة |
| `passwd -l` | قفل كلمة المرور |
| `stat` | عرض ملكية وصلاحية Home |

## نتيجة اختبار القبول

أثبت اختبار Ubuntu وجود أربع مجموعات وثمانية حسابات، وتطابق Primary Group وHome Directory وShell لكل حساب، وعدم وجود عضويات إدارية غير معتمدة في حسابات الموظفين.
