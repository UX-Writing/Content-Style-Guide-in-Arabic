# النشر التلقائي

يجري النشر على مرحلتين، ولا يحتاج GitHub إلى الدخول إلى الخادم:

١. **GitHub يبني الموقع:** كل دمج (merge) في الفرع `main` يشغّل الـ workflow [`Deploy`](.github/workflows/deploy.yml). يبني الموقع بـ Hugo، ثم يضع النسخة الجاهزة في الفرع [`site`](https://github.com/UX-Writing/Content-Style-Guide-in-Arabic/tree/site).
٢. **الخادم يسحب التحديث:** كل 5 دقائق يشغّل الخادم السكربت [`deploy/csg-deploy.sh`](deploy/csg-deploy.sh). إذا وجد تحديثًا في الفرع `site` نسخه إلى مجلد الموقع، وحذف الملفات التي لم تعد مستخدمة. لا يلمس السكربت `.htaccess` ولا مجلد `.well-known/` (شهادة SSL).

يظهر أي تحديث على [csg.uxwritingar.com](https://csg.uxwritingar.com) خلال 5 إلى 7 دقائق من الدمج.

## الإعداد على الخادم (مرة واحدة)

ادخل إلى Webmin، وافتح **Tools ← Terminal**، ثم الصق الكود التالي كاملًا واضغط Enter:

```bash
install -d -o uxwriting -g uxwriting /home/uxwriting/bin /home/uxwriting/logs
curl -fsSL https://raw.githubusercontent.com/UX-Writing/Content-Style-Guide-in-Arabic/main/deploy/csg-deploy.sh -o /home/uxwriting/bin/csg-deploy.sh
chown uxwriting:uxwriting /home/uxwriting/bin/csg-deploy.sh
chmod 755 /home/uxwriting/bin/csg-deploy.sh
command -v rsync >/dev/null || apt-get install -y rsync
(crontab -u uxwriting -l 2>/dev/null | grep -v csg-deploy; echo '*/5 * * * * /home/uxwriting/bin/csg-deploy.sh >> /home/uxwriting/logs/csg-deploy.log 2>&1') | crontab -u uxwriting -
sudo -u uxwriting -H /home/uxwriting/bin/csg-deploy.sh --force
```

إذا ظهر في النهاية سطر يبدأ بالتاريخ ثم كلمة `deployed`، فقد اكتمل الإعداد ونُشرت آخر نسخة.

## التخزين المؤقت في المتصفح (مرة واحدة)

يحفظ المتصفح ملفات التصميم والخطوط والصور، فلا يعيد تنزيلها في كل زيارة، وتفتح الصفحات أسرع. القواعد في الملف [`deploy/cache-headers.conf`](deploy/cache-headers.conf):

| الملفات | مدة الحفظ في المتصفح | السبب |
| --- | --- | --- |
| الصفحات | يتحقق المتصفح من الخادم في كل زيارة | يظهر أي تعديل في الدليل فور نشره |
| ملفات التصميم والبرمجة والخطوط وفهرس البحث | سنة | في اسم كل ملف بصمة تتغير مع كل تعديل، فالنسخة الجديدة تُنزَّل فورًا باسم جديد |
| الصور والأيقونات | يوم، ثم أسبوع يُعرض فيه المحفوظ مع التحقق من التحديث في الخلفية | اسم الصورة لا يتغير عند تعديلها، فتظهر الصورة الجديدة خلال يوم |

وتُضاف إلى ملف `.htaccess` في مجلد الموقع. سكربت النشر لا يلمس `.htaccess`، فتبقى القواعد كما هي بعد كل نشر.

افتح **Tools ← Terminal** في Webmin، والصق الكود التالي واضغط Enter. يحفظ الكود نسخة احتياطية من `.htaccess` أولًا، ويستبدل القواعد إن كانت موجودة من قبل، فيمكن تشغيله أكثر من مرة:

```bash
cd /home/uxwriting/domains/csg.uxwritingar.com/public_html/public
touch .htaccess && cp .htaccess .htaccess.bak-$(date +%F)
sed -i '/# BEGIN csg-cache/,/# END csg-cache/d' .htaccess
curl -fsSL https://raw.githubusercontent.com/UX-Writing/Content-Style-Guide-in-Arabic/main/deploy/cache-headers.conf >> .htaccess
chown uxwriting:uxwriting .htaccess
curl -sI https://csg.uxwritingar.com/social-share.png | grep -i -e '^HTTP' -e cache-control
```

يجب أن يظهر في النهاية `200` ثم سطر `cache-control: public, max-age=86400, stale-while-revalidate=604800`.

**إذا ظهر خطأ 500 في الموقع** بعد ذلك، فأعد النسخة الاحتياطية فورًا:

```bash
cd /home/uxwriting/domains/csg.uxwritingar.com/public_html/public
sed -i '/# BEGIN csg-cache/,/# END csg-cache/d' .htaccess
```

## التحويل الدائم وصفحة 404 (مرة واحدة)

يضبط السكربت [`deploy/csg-apache-setup.sh`](deploy/csg-apache-setup.sh) أمرين في إعدادات Apache:

- **التحويل من http إلى https:** يجعله دائمًا (301) بدلًا من مؤقت (302)، ولا يغيّر إلا قواعد هذا الموقع.
- **صفحة 404:** يعرض صفحة الدليل `/404.html` عند فتح رابط غير موجود، بدلًا من صفحة Apache الافتراضية.

افتح **Tools ← Terminal** في Webmin، والصق الكود التالي واضغط Enter. يمكن تشغيله أكثر من مرة:

```bash
curl -fsSL https://raw.githubusercontent.com/UX-Writing/Content-Style-Guide-in-Arabic/main/deploy/csg-apache-setup.sh -o /root/csg-apache-setup.sh && bash /root/csg-apache-setup.sh
```

يجب أن يظهر في النهاية سطران يبدآن بالعلامة ✅. يحفظ السكربت نسخة احتياطية من كل ملف قبل تعديله، ويعيدها تلقائيًا إذا رفض Apache الإعدادات الجديدة أو توقفت الصفحة الرئيسية عن العمل.

## متابعة النشر

- **في GitHub:** افتح تبويب **Actions ← Deploy**. العلامة ✅ تعني أن الموقع بُني ووُضع في الفرع `site`.
- **على الخادم:** كل نشر يُسجَّل في الملف `/home/uxwriting/logs/csg-deploy.log`. لعرض آخر العمليات:

```bash
tail /home/uxwriting/logs/csg-deploy.log
```

- **لنشر فوري** دون انتظار الدقائق الخمس:

```bash
sudo -u uxwriting -H /home/uxwriting/bin/csg-deploy.sh --force
```

## التراجع عن نشر

- الطريقة الأسهل: افتح صفحة الـ PR الذي سبب المشكلة، واضغط **Revert**، ثم ادمج طلب التراجع. سيُنشر الموقع السابق تلقائيًا.
- أو افتح **Actions ← Deploy**، واختر آخر تشغيل ناجح قبل التعديل الخاطئ، ثم اضغط **Re-run all jobs**.

## إيقاف النشر التلقائي مؤقتًا

```bash
crontab -u uxwriting -l | grep -v csg-deploy | crontab -u uxwriting -
```

ولإعادة تشغيله، كرّر سطر `crontab` من قسم الإعداد.

## النشر اليدوي (للطوارئ)

إذا احتجت إلى بناء الموقع على الخادم نفسه وكان Hugo مثبتًا عليه:

```bash
git clone --recurse-submodules https://github.com/UX-Writing/Content-Style-Guide-in-Arabic /tmp/csg
cd /tmp/csg && hugo --gc --minify --destination /home/uxwriting/domains/csg.uxwritingar.com/public_html/public
```
