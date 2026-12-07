# إدارة المستخدمين والمجموعات

## التوزيع المعتمد

| الموظف | Username | Primary Group | القسم |
|---|---|---|---|
| حنين | `haneen` | `it` | IT |
| أبرار | `abrar` | `it` | IT |
| أمينة | `amina` | `hr` | HR |
| إسراء | `esraa` | `hr` | HR |
| آية | `aya` | `finance` | Finance |
| أحمد | `ahmed` | `finance` | Finance |
| أدهم | `adham` | `marketing` | Marketing |
| يحيى | `yahya` | `marketing` | Marketing |

## طريقة التنفيذ

`01_users_groups.sh` بيقرأ القائمة من `config/company.conf`، وبيعمل Groups قبل Accounts. الحساب الجديد بيتعمل باستخدام `useradd` مع Home مستقل تحت `/home`، وShell `/bin/bash`، وPrimary Group للقسم. كلمة المرور بتتقفل في البداية باستخدام `passwd -l` لحد ما مسؤول النظام يعيّن كلمة مرور منفصلة للحساب باستخدام `passwd username`.

## مبدأ Least Privilege

- كل حساب موظف مرتبط بمجموعة قسمه فقط.
- مفيش منح تلقائي لصلاحيات `sudo` لموظفي IT أو أي قسم.
- السكريبت بيرفض عضوية إضافية غير معتمدة بدل مسحها تلقائيًا أو تجاهلها.
- Home Directory لازم يكون Directory عادي مش Symbolic Link، وملكيته `username:department` وصلاحيته `0700`.

## التعامل مع الحسابات الموجودة

السكريبت لا يحذف حسابًا، ولا ينقل Home Directory. لو الحساب موجود وHome أو Primary Group أو Shell مختلفة عن المتفق عليه، بيوقف ويطلب مراجعة يدوية. السبب إن تعديل حساب موجود ممكن يأثر على بيانات أو صلاحيات سابقة.

لو الحساب موجود بعضوية `sudo` أو `adm` أو أي مجموعة إضافية، السكريبت بيعرض المجموعة المتعارضة ويقف. مسؤول النظام لازم يراجع سبب العضوية ويقرر الإجراء بشكل منفصل. السكريبت مش بيزيل عضوية موجودة بنفسه.

## مراجعة النتيجة داخل Ubuntu

```bash
getent group it
id haneen
getent passwd haneen
id -nG haneen
stat -c '%U:%G %a %n' /home/haneen
```

النتيجة المستهدفة: `id -nG haneen` يعرض `it` فقط، والـHome مملوك لـ`haneen:it` بوضع `700`. لازم الأوامر دي تتنفذ داخل Ubuntu VM، مش على Fedora Host.
