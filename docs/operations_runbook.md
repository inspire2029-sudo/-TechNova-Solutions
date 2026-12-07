# دليل التشغيل

## 1. تجهيز Ubuntu

استخدم Ubuntu Server 26.04.1 LTS بنسخة AMD64 داخل Virtual Machine منفصلة. بعد تثبيت النظام وتحديث الحزم، ثبّت الأدوات:

~~~bash
sudo apt update
sudo apt install -y acl shellcheck
~~~

اتأكد من الإصدار والمعمارية:

~~~bash
cat /etc/os-release
uname -m
~~~

المتوقع ID=ubuntu وVERSION_ID=26.04 ومعمارية x86_64.

## 2. جلب المشروع

~~~bash
git clone https://github.com/inspire2029-sudo/-TechNova-Solutions.git technova
cd technova
git switch feat/technova-implementation
~~~

## 3. مراجعة الإعدادات

راجع config/company.conf قبل التنفيذ. المسارات الافتراضية مناسبة لبيئة الـVM. ما تضيفش كلمات مرور أو أسرار للملف.

## 4. تشغيل Setup

~~~bash
sudo bash scripts/setup.sh
~~~

السكريبت بيرفض التشغيل لو النظام مش Ubuntu 26.04 أو لو مش شغال بصلاحيات root. وبيسجل مخرجات Setup في /var/log/technova/setup.log.

## 5. تحديد كلمات المرور

بعد مراجعة الحسابات، مسؤول النظام يحدد كلمات مرور منفصلة عند الحاجة:

~~~bash
sudo passwd haneen
sudo passwd abrar
sudo passwd amina
sudo passwd esraa
sudo passwd aya
sudo passwd ahmed
sudo passwd adham
sudo passwd yahya
~~~

ما تستخدمش كلمة مرور واحدة لكل الحسابات، وما تحفظش كلمات المرور في Git.

## 6. تشغيل العمليات

~~~bash
bash scripts/modules/05_search.sh files it inventory
bash scripts/modules/05_search.sh text finance budget
bash scripts/modules/06_file_operations.sh demo
sudo bash scripts/modules/04_backup.sh create finance
sudo bash scripts/modules/04_backup.sh list
bash scripts/system_monitor.sh
~~~

## 7. الاختبارات

~~~bash
bash tests/run.sh
~~~

اختبار القبول الإداري مسموح به فقط داخل VM تجريبية قابلة للاسترجاع، لأنه بيضيف حسابات ومجموعات ويغير ملفات نظام:

~~~bash
sudo env TECHNOVA_ALLOW_SYSTEM_TESTS=YES bash tests/ubuntu_acceptance.sh
~~~

الاختبار بيعيد تشغيل Setup مرتين لاختبار إعادة التنفيذ، وبيختبر الملفات الجديدة وميراث المجموعة والصلاحيات، ومنع الوصول لقسم Finance، والنسخ والاستعادة ومقارنة الملف المستعاد.

## 8. تنظيف بيئة التجربة

مافيش سكريبت إزالة تلقائي في النسخة دي؛ حذف الحسابات أو المجموعات ممكن يمسح بيانات خارج نطاق المشروع. بعد انتهاء المناقشة، ارجع إلى Snapshot نظيف أو احذف الـVM نفسها من برنامج المحاكاة بعد التأكد من عدم وجود بيانات مطلوبة.
