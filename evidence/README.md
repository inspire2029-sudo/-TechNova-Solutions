# فهرس أدلة التنفيذ

كل دليل لازم يوضح المصدر والبيئة والتاريخ والـCommit. ممنوع عرض نتيجة متوقعة على إنها نتيجة فعلية أو اعتبار صورة من Fedora دليلًا على Ubuntu.

## سجل CI سابق

آخر قبول إداري موثق قبل التعديلات الحالية كان على Ubuntu 26.04.1 Container:
- Run: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47790049149
- Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47790049149/artifacts/16044504867
- Commit: d704503e4146c9ed9c0a8fe4360e02c11a34043d
- النتيجة وقتها: ACCEPTANCE RESULT: PASS

ده إثبات لاختبار Container على النسخة السابقة فقط، ومش دليل على التعديلات الأمنية الحالية أو على Ubuntu Server VM.

## أدلة Ubuntu Server VM المطلوبة

بعد تجهيز Ubuntu Server 26.04.1 LTS AMD64 داخل VM مخصصة، احفظي الأدلة الفعلية في:
- evidence/vm/environment/: /etc/os-release وuname -m ونسخة Bash.
- evidence/vm/users-groups/: getent وid وبيانات Home.
- evidence/vm/permissions/: stat وgetfacl ونتائج السماح والمنع.
- evidence/vm/backup-restore/: اسم الأرشيف ونتيجة SHA-256 وملف cmp.
- evidence/vm/monitoring/: مخرجات المراقبة.
- evidence/vm/screenshots/: Screenshots فعلية من Ubuntu Server VM.

مفيش أدلة VM فعلية محفوظة حتى الآن. ما تعمليش ملفات شكلية مكان الأدلة وما تنقليش Logs الـContainer على إنها Logs VM.

## سياسة الأدلة
- ما تخزنيش كلمات مرور أو Tokens أو مفاتيح SSH.
- ما ترفعيش Backup حقيقي يحتوي على بيانات حساسة إلى Git.
- كل Log لازم يحتوي على الوقت والبيئة والـCommit قدر الإمكان.
- الـArtifacts مؤقتة حسب مدة الاحتفاظ في GitHub Actions؛ احتفظي بنسخة منها قبل انتهاء الصلاحية.


## آخر أدلة CI على الكود الحالي

- Commit: `ab40989e57ed94cfd998ee8c6e9f939dd76e442b`
- Push run: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47810902653
- PR run: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47810913311
- Acceptance Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47810902653/artifacts/16056350033
- النتيجة: ShellCheck PASS وUbuntu 26.04.1 Container Acceptance PASS.

الأدلة دي تخص Container وCI فقط. لسه مفيش Ubuntu Server VM logs أو Screenshots محفوظة.


## أحدث قبول — Commit 5505135

- Push Workflow: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812598133
- PR Workflow: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812609269
- Push Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812598133/artifacts/16056766221
- PR Artifact: https://github.com/inspire2029-sudo/-TechNova-Solutions/actions/runs/47812609269/artifacts/16054709334
- Commit: `5505135fc52ac027726fa0b4a037507962629a9e`
- النتيجة: Push وPR CI SUCCESS؛ ShellCheck وUbuntu Container Acceptance PASS.

أضيفت للحالات المثبتة: رفض حساب بعضوية إضافية، ورفض عضو إضافي في Group قسم، ورفض Hard Link archive. لا توجد حتى الآن أدلة Ubuntu Server VM.
