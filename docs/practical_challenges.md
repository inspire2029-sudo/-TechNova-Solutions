# التحديات العملية — TechNova Solutions

كل الأوامر الإدارية في هذا المستند تُنفذ داخل Ubuntu VM فقط. استخدمي ملفات وأسماء Demo محددة، ولا تعدّلي ملفات الشركة الأصلية.

## 1. إضافة موظف جديد وتعيين صلاحياته

السيناريو ينشئ حساب عرض مؤقتًا باسم it_newhire، ويضعه في Primary Group الخاص بقسم IT. Home Directory يكون مملوكًا له وبوضع 0700. لا تُمنح له صلاحيات sudo.

~~~bash
NEW_USER="it_newhire"

if getent passwd "$NEW_USER" >/dev/null 2>&1 || sudo test -e "/home/$NEW_USER"; then
  echo "STOP: اسم الحساب أو Home موجود بالفعل."
  exit 1
fi

sudo useradd --create-home --home-dir "/home/$NEW_USER" \
  --shell /bin/bash --gid it \
  --comment "Temporary IT onboarding demonstration" "$NEW_USER"

sudo chown "$NEW_USER:it" "/home/$NEW_USER"
sudo chmod 0700 "/home/$NEW_USER"

echo "===== NEW EMPLOYEE IDENTITY ====="
id "$NEW_USER"
stat -c '%U:%G %a %n' "/home/$NEW_USER"
sudo passwd -S "$NEW_USER"

echo "===== OWN DEPARTMENT ACCESS ====="
sudo runuser -u "$NEW_USER" -- test -r /srv/technova/it
sudo runuser -u "$NEW_USER" -- test -w /srv/technova/it
echo "PASS: IT access allowed"

echo "===== OTHER DEPARTMENT DENIAL ====="
if sudo runuser -u "$NEW_USER" -- test -x /srv/technova/finance; then
  echo "FAIL: unexpected Finance access"
  exit 1
else
  echo "PASS: Finance access denied"
fi
~~~

بعد حفظ Screenshot للنتيجة، احذفي حساب العرض المؤقت فقط:

~~~bash
sudo userdel --remove it_newhire
getent passwd it_newhire || echo "PASS: temporary employee removed"
sudo test ! -e /home/it_newhire && echo "PASS: temporary Home removed"
~~~

لا تستخدمي اسم حساب موجود، ولا تحذفي أي موظف من الحسابات الثمانية المعتمدة.

## 2. منع الوصول غير المصرح إلى Finance

~~~bash
sudo runuser -u aya -- test -r /srv/technova/finance/reports/q4-budget.csv
echo "Finance employee read exit code: $?"

if sudo runuser -u adham -- test -r /srv/technova/finance/reports/q4-budget.csv; then
  echo "FAIL: Marketing reached Finance"
else
  echo "PASS: Marketing denied from Finance"
fi
~~~

اختبار القبول الشامل يختبر كل موظف مقابل الأقسام الثلاثة الأخرى؛ هذا المثال مختصر للعرض أمام المحاضر.

## 3. العثور على ملف تجريبي في مسار خاطئ واستعادته

السيناريو التالي ينشئ ملفًا اصطناعيًا في HR، يعثر عليه باستخدام find، ينقله إلى مجلد IT الصحيح، ثم يضبط Group وMode ويتحقق من تطابق المحتوى. يتم تنظيف ملف العرض تلقائيًا.

~~~bash
sudo bash -s <<'ROOT'
set -Eeuo pipefail

SOURCE="/srv/technova/hr/records/.demo-misplaced-asset.txt"
DEST="/srv/technova/it/operations/.demo-recovered-asset.txt"
CONTENT="TechNova synthetic misplaced-file recovery demonstration"

[[ ! -e "$SOURCE" && ! -L "$SOURCE" ]] || {
  echo "STOP: source demo path already exists"; exit 1;
}
[[ ! -e "$DEST" && ! -L "$DEST" ]] || {
  echo "STOP: destination demo path already exists"; exit 1;
}

cleanup() {
  rm -f -- "$SOURCE" "$DEST"
}
trap cleanup EXIT

install -o root -g hr -m 0660 /dev/null "$SOURCE"
printf '%s\n' "$CONTENT" > "$SOURCE"

echo "===== LOCATE MISPLACED FILE ====="
FOUND="$(find /srv/technova -xdev -type f -name '.demo-misplaced-asset.txt' -print -quit)"
[[ "$FOUND" == "$SOURCE" ]] || {
  echo "FAIL: unexpected source path"; exit 1;
}
printf 'Found: %s\n' "$FOUND"

echo "===== MOVE TO CORRECT DEPARTMENT ====="
mv -- "$FOUND" "$DEST"
chown root:it "$DEST"
chmod 0660 "$DEST"

echo "===== VERIFY RECOVERED FILE ====="
printf '%s\n' "$CONTENT" | cmp - "$DEST"
stat -c '%U:%G %a %n' "$DEST"
echo "PASS: content and destination verified"
ROOT
~~~

## 4. Finance Backup وRestore

~~~bash
sudo bash scripts/technova.sh backup create finance
sudo bash scripts/technova.sh backup list
sudo bash scripts/technova.sh backup verify ARCHIVE_NAME
sudo bash scripts/technova.sh backup restore ARCHIVE_NAME
~~~

استبدلي ARCHIVE_NAME بالاسم الفعلي الناتج. حددي ملفًا مستعادًا من مجلد Restore الأخير ثم قارنيه بالأصل باستخدام cmp. اختبار القبول الفعلي نفذ Finance Backup وVerify وRestore والمقارنة بنجاح.

## 5. تحديد المجلدات الأعلى استهلاكًا

~~~bash
df -h /
sudo du -h --max-depth=2 /srv/technova | sort -h
sudo bash scripts/technova.sh monitor
~~~

اشرحي الفرق بين مساحة نظام الملفات في df وحجم شجرة مجلدات الشركة في du.

## 6. البحث عن الملفات والنصوص

~~~bash
bash scripts/technova.sh search files it inventory
bash scripts/technova.sh search extension it .csv
bash scripts/technova.sh search text finance budget
bash scripts/technova.sh search missing hr records/missing-file.csv
~~~

الأول والثاني يستخدمان find، والثالث يستخدم grep، والرابع يتحقق من غياب ملف متوقع ويرفض المسارات غير الآمنة.

## 7. عمليات إدارة الملفات

~~~bash
bash scripts/technova.sh files demo
~~~

الواجهة تنفذ Create/Copy/Move/Rename/Delete داخل Workspace مؤقت معزول ثم تنظفه.

## 8. حفظ أدلة العرض

التقطي Screenshots أصلية من نافذة SSH التي تعرض مخرجات Ubuntu VM، واحفظيها وفق الأسماء في evidence/screenshots/README.md. لا تعرضي كلمات مرور أو Tokens أو بيانات شخصية.
