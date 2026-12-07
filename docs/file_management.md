# إدارة الملفات والمجلدات — TechNova Solutions

## هيكل البيانات

جذر الشركة هو `/srv/technova`، ويتضمن أربعة مجلدات مستقلة

```text
/srv/technova/
├── it/
│   ├── assets/
│   └── operations/
├── hr/
│   ├── policies/
│   └── records/
├── finance/
│   ├── policies/
│   └── reports/
└── marketing/
    ├── campaigns/
    └── analytics/
```

يتضمن كل قسم ملفات تجريبية مرتبطة بنشاطه، ومنها inventory وaccess review وonboarding policy وstaffing summary وq4 budget وexpense policy وcampaign plan وchannel summary.

## إنشاء الملفات

الوحدة `scripts/modules/02_directories_files.sh` تنشئ الملفات الناقصة فقط. الملف الموجود يظل بمحتواه الأصلي، وتتم مقارنة نوعه وملكيته ومجموعته وصلاحيته بالإعدادات المعتمدة.

تستخدم الوحدة إنشاءً مؤقتًا ثم نشرًا ذريًا للملف، مع رفض استبدال المسارات الموجودة أو غير المتوقعة.

## الملكية والصلاحيات

| العنصر | Owner:Group | Mode |
|---|---|---:|
| جذر الشركة | root:root | 0711 |
| مجلد القسم | root:department | 2770 |
| ملفات القسم | root:department | 0660 |
| Home الموظف | username:department | 0700 |

## عمليات الملفات

الوحدة `scripts/modules/06_file_operations.sh` تنفذ العمليات التالية داخل Workspace مؤقت

| العملية | النتيجة |
|---|---|
| Create | إنشاء ملف تجريبي |
| Copy | نسخ الملف ومقارنة المحتوى باستخدام cmp |
| Move | نقل النسخة |
| Rename | تغيير اسم الملف |
| Delete | حذف ملف الاختبار |

يتم تنظيف مساحة الاختبار بعد انتهاء التنفيذ.

## التحقق

تشمل اختبارات الملفات سلامة المحتوى بعد النسخ والنقل، ووجود الملف في الوجهة المحددة، واختفاء المسار السابق بعد النقل أو إعادة التسمية، وتنظيف مساحة الاختبار.
