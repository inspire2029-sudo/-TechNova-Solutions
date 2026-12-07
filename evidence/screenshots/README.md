# Screenshots — Ubuntu VM Evidence

احفظي هنا Screenshots أصلية من نافذة الطرفية المتصلة بجلسة Ubuntu VM (hostname: technova). ظهور مخرجات Ubuntu داخل نافذة SSH على Fedora Host مقبول ما دام المصدر واضحًا ولم يتم تعديل الصورة أو تركيب مخرجات.

## القائمة المطلوبة

1. 01-ubuntu-environment.png — /etc/os-release وhostname وuname -m.
2. 02-users-groups.png — المجموعات الأربع وid/getent للحسابات الثمانية على أكثر من لقطة عند الحاجة.
3. 03-permissions-access.png — stat وgetfacl ونجاح الوصول المصرح ورفض الوصول غير المصرح.
4. 04-file-search-operations.png — find وgrep وعمليات Create/Copy/Move/Rename/Delete.
5. 05-finance-backup-restore.png — Backup وVerify وRestore وcmp.
6. 06-system-monitoring.png — الجلسات والعمليات والذاكرة والقرص واستهلاك الأقسام.
7. 07-new-employee-onboarding.png — إنشاء حساب العرض المؤقت واختبار صلاحياته.
8. 08-misplaced-file-recovery.png — العثور على الملف الاصطناعي ونقله للمسار الصحيح والتحقق من محتواه.

## قواعد حفظ الدليل

- التقطي الصورة من جلسة التنفيذ الفعلية، من غير تعديل أو تركيب النصوص.
- لا تظهري أي Password أو Personal Access Token أو بيانات شخصية.
- خلي الـPrompt أو مخرجات البيئة واضحة بما يثبت إن المصدر Ubuntu VM.
- لا تحفظي صورًا متوقعة أو صورًا من CI على إنها Screenshots من VM.
- أضيفي الصور الفعلية بصيغة PNG بهذه الأسماء بعد تنفيذ الخطوات.
