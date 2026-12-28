<div align="center">

<img src="assets/homeguard-banner.svg" alt="HomeGuard" width="720">

# HomeGuard

### ⁧نظام RADIUS وهوت سبوت احترافي للمنزل والشركات⁩

[![أحدث إصدار](https://img.shields.io/github/v/release/ashrafcapmas/HomeGuard-Releases?label=Latest%20Release&color=18a957)](https://github.com/ashrafcapmas/HomeGuard-Releases/releases/latest)
![المنصة](https://img.shields.io/badge/Platform-Linux-111827)
![المعالجات](https://img.shields.io/badge/Arch-ARMv7%20%7C%20ARM64%20%7C%20AMD64%20%7C%20386-18a957)

⁧[**⬇️ تنزيل أحدث إصدار**](https://github.com/ashrafcapmas/HomeGuard-Releases/releases/latest) ·⁩
⁧[**📦 كل الإصدارات**](https://github.com/ashrafcapmas/HomeGuard-Releases/releases) ·⁩
⁧[**🚀 التثبيت التلقائي**](#التثبيت-التلقائي--أمر-واحد-بس) · [**🛠️ الشرح اليدوي**](#شرح-التثبيت-اليدوي-للمتقدمين)⁩

</div>

<div dir="rtl">

> ⁧📌 **ملحوظة:** هذه الصفحة مخصصة لعرض المشروع وتنزيل الإصدارات الجاهزة وشرح التثبيت فقط، ولا تحتوي على الكود المصدري.⁩

## ⁧🚀 التثبيت التلقائي — أمر واحد بس⁩

⁧مش محتاج تفهم الشرح الطويل اللي تحت. لو عندك جهاز عليه Linux شغال⁩
⁧(Alpine أو Debian/Ubuntu أو Fedora/RHEL أو Arch أو openSUSE)،⁩
⁧انسخ الأمر ده والصقه في التيرمنال واضغط Enter:⁩

```sh
# نزّل المثبت التلقائي وشغّله كمسئول — وهو هيعمل كل حاجة لوحده
curl -fsSL https://raw.githubusercontent.com/ashrafcapmas/HomeGuard-Releases/main/install.sh -o /tmp/homeguard-install.sh && sudo sh /tmp/homeguard-install.sh
```

> ⁧💡 **ملحوظة:** على Alpine غالبًا أنت داخل root أصلًا، فشيل كلمة `sudo` من الأمر.⁩


⁧ولو بورت `8080` مشغول ببرنامج تاني على جهازك، المثبت هيختار أول بورت فاضي لوحده ويعلنه لك في رابط اللوحة في الآخر.⁩

### ⁧المثبت هيعمل إيه لوحده؟⁩

| # | ⁧الخطوة التلقائية⁩ |
|---|---|
| 1 | ⁧يكتشف نظام Linux والمعالج بتاع جهازك⁩ |
| 2 | ⁧يثبّت **FreeRADIUS** وأدواته حسب نظامك⁩ |
| 3 | ⁧ينزّل **آخر نسخة HomeGuard** المناسبة لمعالجك ويتحقق من بصمتها SHA256⁩ |
| 4 | ⁧يجهز مستخدم السيرفر والصلاحيات وملف الإعدادات⁩ |
| 5 | ⁧يربط FreeRADIUS بقاعدة بيانات HomeGuard⁩ |
| 6 | ⁧يفعّل **الإقلاع الذاتي** بعد الريستارت ويشغّل الخدمتين⁩ |
| 7 | ⁧يتأكد إن اللوحة والراديوس شغالين، ويطبع لك رابط اللوحة وبيانات أول دخول⁩ |

### ⁧بعد ما يخلص⁩

1. ⁧افتح الرابط اللي هيطبعه المثبت، شكله كده: `http://<عنوان-IP-الجهاز>:8080`⁩
2. ⁧ادخل باسم `admin` وكلمة سر `admin`، والسيرفر هيجبرك تغيّر كلمة السر فورًا قبل أي حاجة.⁩
3. ⁧من اللوحة افتح **معالج الميكروتك** واربط الراوتر بضغطة واحدة.⁩

### ⁧التحديث بعد كده⁩

⁧شغّل نفس أمر التثبيت تاني في أي وقت: هيجيب آخر نسخة، وياخد نسخة احتياطية،⁩
⁧ويحافظ على قاعدة بياناتك وإعداداتك زي ما هي.⁩

---

## ⁧ما هو HomeGuard؟⁩

⁧**HomeGuard** سيرفر RADIUS كامل لإدارة شبكة الهوت سبوت والمشتركين، بواجهة عربية وإنجليزية، يعمل على Linux بملف تنفيذي واحد خفيف بلغة Go، بجانب خدمة **FreeRADIUS** على نفس الجهاز.⁩

| ⁧الإمكانية⁩ | ⁧الوصف⁩ |
|---|---|
| ⁧👥 المشتركون والضيوف⁩ | ⁧حسابات بأسماء، كروت ضيوف، وطباعة كروت⁩ |
| ⁧📊 Quota وسرعات⁩ | ⁧كوتة شهرية ويومية ومرحّلة، Burst، وتخفيض أو فصل عند النفاد⁩ |
| ⁧📱 الأجهزة⁩ | ⁧عدد أجهزة متزامنة وMAC Binding ودخول تلقائي بالماك⁩ |
| ⁧🏠 وضعان منفصلان⁩ | ⁧**HomeGuard** للمنزل و**BusinessGuard** للتجارة والفواتير⁩ |
| ⁧⚡ تحكم لحظي⁩ | ⁧فصل وتفعيل وتعديل سرعة الجلسات فورًا عبر CoA⁩ |
| ⁧🛡️ الحارس الذكي⁩ | ⁧حارس باقة الشهر، قفل السفر، ووضع الألعاب⁩ |
| ⁧🔔 تنبيهات وتقارير⁩ | ⁧Telegram وتقارير Excel وPDF وتحليلات استهلاك⁩ |
| ⁧💾 نسخ احتياطي⁩ | ⁧نسخ محلي ومشفر ومزامنة سحابية⁩ |

---

## ⁧المعالجات المدعومة⁩

⁧اختر الملف المناسب لمعالج جهازك، أو دع كود التثبيت يختاره تلقائيًا من `uname -m`:⁩

| ⁧ناتج `uname -m`⁩ | ⁧المعالج⁩ | ⁧ملف الإصدار⁩ |
|---|---|---|
| `armv7l` | ARMv7 — 32-bit | `homeguard-go-v2.32.3-linux-armv7` |
| `aarch64` | ARM64 — 64-bit | `homeguard-go-v2.32.3-linux-arm64` |
| `x86_64` | AMD64 — 64-bit | `homeguard-go-v2.32.3-linux-amd64` |
| `i386` / `i686` | x86 — 32-bit | `homeguard-go-v2.32.3-linux-386` |

> ⁧⚠️ **مهم:** معالجات **MIPS** غير مدعومة في هذا الإصدار. لو طلع لك `Exec format error` فالنسخة اللي نزلت مش لمعالج جهازك.⁩

---

## ⁧شرح التثبيت اليدوي (للمتقدمين)⁩

> ⁧📌 **ملحوظة:** الشرح اليدوي ده للي عايز يعمل كل خطوة بإيده أو يفهم اللي بيحصل. لو عايز الأسهل، ارجع لـ[التثبيت التلقائي](#التثبيت-التلقائي--أمر-واحد-بس) فوق — أمر واحد وخلاص.⁩

⁧الشرح لسيناريو واحد بالظبط: **عندك جهاز عليه Linux شغال** — Alpine أو Debian/Ubuntu أو Fedora/RHEL أو Arch أو openSUSE — **وما عليهوش سيرفر ولا راديوس**. هنثبّت FreeRADIUS، وننزّل **آخر Release** تلقائيًا حسب المعالج، ونربطهم، ونشغّلهم بإقلاع ذاتي بعد الريستارت. انسخ كل كود زي ما هو في محرر الأكواد، وكل أمر فوقه تعليق بالعربي.⁩

| ⁧الخطوة⁩ | ⁧الموضوع⁩ |
|---|---|
| 1 | ⁧اعرف جهازك وادخل كمسئول⁩ |
| 2 | ⁧ثبّت FreeRADIUS حسب نظامك⁩ |
| 3 | ⁧نزّل آخر Release تلقائيًا حسب المعالج⁩ |
| 4 | ⁧مستخدم السيرفر والصلاحيات⁩ |
| 5 | ⁧ملف الإعدادات وكلمة سر المسئول⁩ |
| 6 | ⁧اربط FreeRADIUS بقاعدة بيانات السيرفر⁩ |
| 7 | ⁧الإقلاع الذاتي بعد الريستارت⁩ |
| 8 | ⁧شغّل واتأكد⁩ |
| 9 | ⁧أول دخول وربط الميكروتك⁩ |
| 10 | ⁧اختبار الريستارت⁩ |

### ⁧الخطوة 1: اعرف جهازك وادخل كمسئول⁩

```sh
# اعرف نوع نظام Linux اللي عندك وإصداره
cat /etc/os-release

# اعرف معمارية المعالج، وكود التثبيت هيختار النسخة المناسبة تلقائيًا
uname -m
# x86_64  = كمبيوتر/سيرفر عادي 64-bit
# aarch64 = ARM 64-bit
# armv7l  = ARM 32-bit
# i686    = كمبيوتر قديم 32-bit

# اعرف عنوان IP الجهاز على الشبكة المحلية، ده اللي هتفتح بيه اللوحة
ip -4 addr show
```

```sh
# على Debian/Ubuntu/Fedora/Arch/openSUSE: ادخل كمسئول وكمّل من نفس الشاشة
sudo -i
# على Alpine غالبًا أنت داخل root أصلًا، فمش محتاج الأمر اللي فات
```

### ⁧الخطوة 2: ثبّت FreeRADIUS⁩

⁧اختار قسم نظامك **بس** ونفّذ أوامره، وسيب الباقي.⁩

**Alpine:**

```sh
# حدّث قائمة الحزم
apk update
# ثبّت FreeRADIUS وموديول SQLite وأدوات التنزيل والفحص
apk add freeradius freeradius-sqlite sqlite curl ca-certificates tzdata iproute2
```

**Debian / Ubuntu:**

```sh
# حدّث قائمة الحزم
apt update
# ثبّت FreeRADIUS وأدوات التنزيل والفحص
apt install -y freeradius freeradius-utils sqlite3 curl ca-certificates tzdata iproute2
```

**Fedora / RHEL / AlmaLinux / Rocky:**

```sh
# ثبّت FreeRADIUS وموديول SQLite وأدوات التنزيل والفحص
dnf install -y freeradius freeradius-sqlite freeradius-utils sqlite curl ca-certificates tzdata iproute
```

**Arch:**

```sh
# حدّث النظام وثبّت FreeRADIUS وأدوات التنزيل والفحص
pacman -Syu --noconfirm freeradius sqlite curl ca-certificates tzdata iproute2
```

**openSUSE:**

```sh
# ثبّت FreeRADIUS وموديول SQLite وأدوات التنزيل والفحص
zypper install -y freeradius-server freeradius-server-sqlite sqlite3 curl ca-certificates timezone iproute2
```

### ⁧الخطوة 3: نزّل آخر Release تلقائيًا حسب المعالج⁩

⁧الكود ده بيقرأ معالج جهازك بنفسه، وينزّل النسخة المناسبة من آخر إصدار، ويتحقق من بصمتها قبل التثبيت:⁩

```sh
# اعمل مجلد السيرفر ومجلدات النسخ الاحتياطية والسجلات وتحديثات التطبيق
mkdir -p /opt/homeguard/backups /opt/homeguard/logs /opt/homeguard/app-updates

# اعرف نسخة المعالج المناسبة لجهازك تلقائيًا
case "$(uname -m)" in
  x86_64|amd64)   ARCH=amd64 ;;  # كمبيوتر/سيرفر عادي 64-bit
  aarch64|arm64)  ARCH=arm64 ;;  # ARM 64-bit
  armv7l|armv7*)  ARCH=armv7 ;;  # ARM 32-bit
  i386|i686)      ARCH=386 ;;    # كمبيوتر قديم 32-bit
  *) echo "معالج غير مدعوم: $(uname -m)"; exit 1 ;;
esac
echo "معالج الجهاز: $(uname -m) — النسخة المختارة: linux-$ARCH"

# هات بيانات آخر Release من GitHub
curl -fsSL -H "Accept: application/vnd.github+json" \
  https://api.github.com/repos/ashrafcapmas/HomeGuard-Releases/releases/latest \
  -o /tmp/homeguard-release.json

# اعرف اسم ملف نسخة معالجك ورابط تنزيله ورابط ملف البصمات
ASSET=$(grep -oE "homeguard-go-[^\"]*-linux-$ARCH" /tmp/homeguard-release.json | head -1)
ASSET_URL=$(grep -oE "https://github.com/ashrafcapmas/HomeGuard-Releases/releases/download/[^\"]*/$ASSET" /tmp/homeguard-release.json | head -1)
SUMS_URL=$(grep -oE "https://github.com/ashrafcapmas/HomeGuard-Releases/releases/download/[^\"]*/SHA256SUMS.txt" /tmp/homeguard-release.json | head -1)
echo "آخر نسخة: $ASSET"

# نزّل ملف البصمات وملف النسخة نفسه
curl -fsSL "$SUMS_URL" -o /tmp/SHA256SUMS.txt
curl -fsSL "$ASSET_URL" -o "/tmp/$ASSET"

# اتأكد إن بصمة الملف اللي نزل مطابقة للبصمة المنشورة
# لازم يطبع OK، ولو طبع FAILED وقّف وما تكمّلش
cd /tmp && grep " $ASSET\$" SHA256SUMS.txt | sha256sum -c -

# حط الملف في مجلد السيرفر باسمه النهائي وادّيه صلاحية التشغيل
install -m 0755 "/tmp/$ASSET" /opt/homeguard/homeguard-go

# امسح الملفات المؤقتة، خلاص مش محتاجينها
rm -f /tmp/homeguard-release.json /tmp/SHA256SUMS.txt "/tmp/$ASSET"

# اتأكد إن الملف موجود وحجمه حوالي 15 ميجا
ls -lh /opt/homeguard/homeguard-go
```

### ⁧الخطوة 4: مستخدم السيرفر والصلاحيات⁩

⁧السيرفر مش هيشتغل بصلاحية root، هنعمل له مستخدم خاص اسمه `homeguard`. اختار سطر نظامك بس:⁩

```sh
# Alpine:
addgroup -S homeguard && adduser -S -D -H -G homeguard homeguard
# Debian/Ubuntu:
adduser --system --group --no-create-home homeguard
# Fedora/RHEL/Arch/openSUSE:
useradd --system --no-create-home --shell /usr/sbin/nologin homeguard
```

⁧حدّد مكان مجلد إعدادات FreeRADIUS حسب نظامك، نفّذ سطر واحد بس من الاتنين:⁩

```sh
# Debian/Ubuntu مكان الإعدادات هنا:
RADDB=/etc/freeradius/3.0
# Alpine وFedora وArch وopenSUSE مكان الإعدادات هنا:
# RADDB=/etc/raddb

# اتأكد إن المجلد موجود فعلًا
ls "$RADDB"
```

```sh
# خلي مجلد السيرفر ملك مستخدم السيرفر
chown -R homeguard:homeguard /opt/homeguard
# صلاحيات مقيدة، والملفات الجديدة ترث نفس المجموعة
chmod 2770 /opt/homeguard

# اعرف اسم مستخدم FreeRADIUS على نظامك
getent passwd | grep -iE 'radius|freerad'
# النتيجة هتكون واحد من دول: radius أو freerad أو radiusd

# ضيف مستخدم FreeRADIUS لمجموعة homeguard عشان يقرأ ويكتب في قاعدة البيانات
# بدّل كلمة radius في الأمر اللي جاي بالاسم اللي طلع لك في الأمر اللي فات
addgroup radius homeguard 2>/dev/null || usermod -aG homeguard radius

# ادّي مجموعة homeguard صلاحية كتابة في ملفات إعداد الراديوس اللي السيرفر بيعدّلها
chgrp homeguard "$RADDB/clients.conf" && chmod g+w "$RADDB/clients.conf"
chgrp -R homeguard "$RADDB/policy.d" && chmod g+w "$RADDB/policy.d"
chgrp homeguard "$RADDB/sites-available/default" && chmod g+w "$RADDB/sites-available/default"
```

### ⁧الخطوة 5: ملف الإعدادات وكلمة سر المسئول⁩

```sh
# اعمل مجلد إعدادات السيرفر
mkdir -p /etc/homeguard

# اكتب ملف الإعدادات — أول دخول admin/admin والسيرفر هيجبرك تغيّر كلمة السر
cat > /etc/homeguard/homeguard.env <<EOF
# المنطقة الزمنية، مهمة لحساب الكوتة اليومية والتجديد
TZ=Africa/Cairo
# اسم مستخدم المسئول الأول
SABERNET_ADMIN_USER=admin
# كلمة سر المسئول الأول، هتتستخدم مرة واحدة عند إنشاء القاعدة
# والسيرفر هيجبرك تغيّرها عند أول دخول قبل أي حاجة
HOMEGUARD_ADMIN_PASS=admin
# مكان ملف عملاء FreeRADIUS
SABERNET_CLIENTS_CONF=$RADDB/clients.conf
# مكان مجلد إعدادات FreeRADIUS
SABERNET_RADDB_DIR=$RADDB
EOF

# اقفل ملف الإعدادات، root بس يقدر يقرأه لأنه فيه كلمة سر
chmod 600 /etc/homeguard/homeguard.env
```

### ⁧الخطوة 6: اربط FreeRADIUS بقاعدة بيانات السيرفر⁩

⁧الراديوس هيقرأ الحسابات والجلسات من نفس قاعدة بيانات السيرفر `/opt/homeguard/homeguard.db`، اللي هتتنشئ لوحدها أول ما السيرفر يشتغل:⁩

```sh
# خد نسخة احتياطية من إعداد موديول SQL قبل ما نعدّله
cp "$RADDB/mods-available/sql" "$RADDB/mods-available/sql.homeguard-orig"

# فعّل موديول SQL بربطه في مجلد الموديولات المفعّلة
ln -sf ../mods-available/sql "$RADDB/mods-enabled/sql"

# ظبط الموديول على SQLite وعلى قاعدة بيانات سيرفرنا نفسها
sed -i \
  -e 's|^[[:space:]]*driver = .*|        driver = "rlm_sql_sqlite"|' \
  -e 's|^[[:space:]]*dialect = .*|        dialect = "sqlite"|' \
  -e 's|^[[:space:]]*filename = .*|        filename = "/opt/homeguard/homeguard.db"|' \
  "$RADDB/mods-available/sql"

# فعّل استدعاء sql في الموقع الأساسي، للدخول والمحاسبة والجلسات
sed -i 's|^\([[:space:]]*\)#[[:space:]]*-sql|\1sql|' \
  "$RADDB/sites-available/default"

# بدّل سر العميل المحلي الافتراضي المعروف بسر عشوائي
SECRET=$(head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n')
sed -i "s/testing123/$SECRET/" "$RADDB/clients.conf"
```

### ⁧الخطوة 7: الإقلاع الذاتي بعد الريستارت⁩

⁧اختار قسم نظامك بس: **Alpine** بيستخدم OpenRC، وباقي الأنظمة بتستخدم systemd.⁩

**Alpine (OpenRC):**

```sh
# اكتب سكربت خدمة السيرفر
cat > /etc/init.d/homeguard <<'EOF'
#!/sbin/openrc-run
# وصف الخدمة
description="HomeGuard RADIUS panel and engine"
# أمر تشغيل ملف Go
command="/opt/homeguard/homeguard-go"
# وسائط التشغيل: قاعدة البيانات والعنوان والبورت
command_args="--db /opt/homeguard/homeguard.db --host 0.0.0.0 --port 8080"
# اشتغل بمستخدم السيرفر مش root
command_user="homeguard:homeguard"
# مجلد التشغيل
directory="/opt/homeguard"
# شغّل في الخلفية واحفظ رقم العملية
command_background="yes"
pidfile="/run/homeguard.pid"
# ملف السجل
output_log="/opt/homeguard/logs/panel.log"
error_log="/opt/homeguard/logs/panel.log"

depend() {
    # اشتغل بعد الشبكة وبعد FreeRADIUS
    need net
    after radiusd
}

start_pre() {
    # حمّل الإعدادات: المنطقة الزمنية وكلمة سر المسئول الأول ومسارات الراديوس
    set -a
    . /etc/homeguard/homeguard.env
    set +a
    # اتأكد إن مجلدات التشغيل موجودة وبصلاحيات صح
    checkpath -d -o homeguard:homeguard -m 2770 /opt/homeguard
    checkpath -d -o homeguard:homeguard -m 2770 /opt/homeguard/logs
}
EOF

# ادّي سكربت الخدمة صلاحية التشغيل
chmod +x /etc/init.d/homeguard

# فعّل الإقلاع الذاتي للراديوس والسيرفر مع تشغيل الجهاز
rc-update add radiusd default
rc-update add homeguard default
```

**Debian/Ubuntu/Fedora/Arch/openSUSE (systemd):**

```sh
# اكتب ملف خدمة السيرفر
cat > /etc/systemd/system/homeguard.service <<'EOF'
[Unit]
# وصف الخدمة
Description=HomeGuard RADIUS panel and engine
# اشتغل بعد الشبكة
After=network-online.target
Wants=network-online.target

[Service]
# عملية واحدة في المقدمة
Type=simple
# اشتغل بمستخدم السيرفر مش root
User=homeguard
Group=homeguard
# مجلد التشغيل
WorkingDirectory=/opt/homeguard
# ملف الإعدادات: المنطقة الزمنية وكلمة سر المسئول الأول ومسارات الراديوس
EnvironmentFile=/etc/homeguard/homeguard.env
# أمر التشغيل: قاعدة البيانات والعنوان والبورت
ExecStart=/opt/homeguard/homeguard-go --db /opt/homeguard/homeguard.db --host 0.0.0.0 --port 8080
# لو وقع، رجّعه تلقائيًا بعد 5 ثواني
Restart=on-failure
RestartSec=5
# صلاحيات الملفات الجديدة: المالك والمجموعة بس
UMask=0007

[Install]
# فعّل الإقلاع الذاتي مع تشغيل الجهاز
WantedBy=multi-user.target
EOF

# حدّث قائمة الخدمات بعد إضافة ملف خدمة جديد
systemctl daemon-reload

# فعّل الإقلاع الذاتي للراديوس
# Debian/Ubuntu اسم خدمة الراديوس freeradius، وباقي الأنظمة radiusd
systemctl enable freeradius 2>/dev/null || systemctl enable radiusd

# فعّل الإقلاع الذاتي للسيرفر
systemctl enable homeguard
```

### ⁧الخطوة 8: شغّل واتأكد⁩

⁧شغّل السيرفر الأول، لأنه هو اللي بينشئ قاعدة البيانات والجداول والمسئول أول مرة، وبعدين شغّل الراديوس.⁩

**Alpine:**

```sh
# شغّل السيرفر دلوقتي
rc-service homeguard start
# استنى ثواني وبعدين اتأكد إنه بيرد، لازم يطلع ok و implementation: go
sleep 3
curl http://127.0.0.1:8080/health

# شغّل الراديوس
rc-service radiusd start
# اتأكد إن الخدمتين شغالين
rc-service homeguard status
rc-service radiusd status
```

**Debian/Ubuntu/Fedora/Arch/openSUSE:**

```sh
# شغّل السيرفر دلوقتي
systemctl start homeguard
# استنى ثواني وبعدين اتأكد إنه بيرد، لازم يطلع ok و implementation: go
sleep 3
curl http://127.0.0.1:8080/health

# شغّل الراديوس، الاسم بيختلف حسب النظام
systemctl start freeradius 2>/dev/null || systemctl start radiusd
# اتأكد إن السيرفر شغال
systemctl status homeguard --no-pager
```

```sh
# اتأكد إن المنافذ بتسمع: 8080 للوحة و1812 و1813 للراديوس
ss -tulnp | grep -E '8080|1812|1813'
```

### ⁧الخطوة 9: أول دخول وربط الميكروتك⁩

1. ⁧افتح اللوحة من أي جهاز على الشبكة المحلية: `http://<عنوان-IP-الجهاز>:8080`⁩
2. ⁧ادخل باسم `admin` وكلمة سر `admin`، والسيرفر هيجبرك تغيّر كلمة السر فورًا قبل أي حاجة.⁩
3. ⁧بعد أول دخول وتغيير كلمة السر، احذف سطر كلمة السر من ملف الإعدادات:⁩

   ```sh
   # احذف كلمة سر المسئول الأول من ملف الإعدادات بعد أول دخول
   sed -i '/^HOMEGUARD_ADMIN_PASS=/d' /etc/homeguard/homeguard.env
   ```

4. ⁧من اللوحة افتح **معالج الميكروتك** واربط الراوتر: اكتشاف قراءة فقط، مراجعة، وبعدين تطبيق بضغطة صريحة. المعالج بياخد لقطة استعادة قبل أي تعديل، وكل كتابة على الراوتر بتعليق `GuardHome:`، وبيسجل الراوتر كعميل راديوس بالسر المشترك لوحده.⁩
5. ⁧جرّب دخول ضيف وكارت ومستخدم بالماك، واتأكد إن السرعة والفصل اللحظي بيطبقوا فعلًا قبل ما تعتمد النظام.⁩

### ⁧الخطوة 10: اختبار الريستارت⁩

```sh
# ريستارت الجهاز، ده الاختبار النهائي للإقلاع الذاتي
reboot
```

```sh
# بعد ما الجهاز يقوم، لازم يرد ok من غير ما تشغّل حاجة بإيدك
curl http://<عنوان-IP-الجهاز>:8080/health
```

---

## ⁧تحديث السيرفر بعد كده⁩

⁧التحديث دايمًا لآخر Release تلقائيًا حسب المعالج، بنفس طريقة الخطوة 3. على Alpine بدّل أوامر `systemctl` بـ `rc-service homeguard`:⁩

```sh
# خد نسخة احتياطية من قاعدة البيانات قبل التبديل
cp /opt/homeguard/homeguard.db /opt/homeguard/backups/homeguard-before-update.db
# احتفظ بالملف القديم للرجوع السريع
cp /opt/homeguard/homeguard-go /opt/homeguard/homeguard-go.prev

# اعرف نسخة المعالج المناسبة لجهازك تلقائيًا
case "$(uname -m)" in
  x86_64|amd64)   ARCH=amd64 ;;
  aarch64|arm64)  ARCH=arm64 ;;
  armv7l|armv7*)  ARCH=armv7 ;;
  i386|i686)      ARCH=386 ;;
  *) echo "معالج غير مدعوم: $(uname -m)"; exit 1 ;;
esac

# هات بيانات آخر Release واسم ملف معالجك وروابط التنزيل والبصمات
curl -fsSL -H "Accept: application/vnd.github+json" \
  https://api.github.com/repos/ashrafcapmas/HomeGuard-Releases/releases/latest \
  -o /tmp/homeguard-release.json
ASSET=$(grep -oE "homeguard-go-[^\"]*-linux-$ARCH" /tmp/homeguard-release.json | head -1)
ASSET_URL=$(grep -oE "https://github.com/ashrafcapmas/HomeGuard-Releases/releases/download/[^\"]*/$ASSET" /tmp/homeguard-release.json | head -1)
SUMS_URL=$(grep -oE "https://github.com/ashrafcapmas/HomeGuard-Releases/releases/download/[^\"]*/SHA256SUMS.txt" /tmp/homeguard-release.json | head -1)
echo "آخر نسخة: $ASSET"

# نزّل البصمات والنسخة واتأكد من البصمة قبل ما توقّف السيرفر
curl -fsSL "$SUMS_URL" -o /tmp/SHA256SUMS.txt
curl -fsSL "$ASSET_URL" -o "/tmp/$ASSET"
cd /tmp && grep " $ASSET\$" SHA256SUMS.txt | sha256sum -c -

# وقّف السيرفر وحط النسخة الجديدة مكان القديمة وادّيها صلاحية تشغيل
systemctl stop homeguard
install -m 0755 "/tmp/$ASSET" /opt/homeguard/homeguard-go
chown homeguard:homeguard /opt/homeguard/homeguard-go

# امسح الملفات المؤقتة
rm -f /tmp/homeguard-release.json /tmp/SHA256SUMS.txt "/tmp/$ASSET"

# شغّل واتأكد
systemctl start homeguard
curl http://127.0.0.1:8080/health
```

---

## ⁧لو حاجة وقفت⁩

| ⁧المشكلة⁩ | ⁧الحل⁩ |
|---|---|
| `Exec format error` | ⁧النسخة مش لمعالجك، كرر الخطوة 3 وهي هتختار نسخة معالجك تلقائيًا⁩ |
| ⁧اللوحة مش بتفتح⁩ | ⁧شوف حالة الخدمة والسجل: Alpine بـ `rc-service homeguard status` و`tail -n 100 /opt/homeguard/logs/panel.log`، وsystemd بـ `systemctl status homeguard` و`journalctl -u homeguard -n 100 --no-pager`⁩ |
| ⁧الراديوس مش بيقلع⁩ | ⁧اتأكد من إعداداته: Debian/Ubuntu بـ `freeradius -C -d /etc/freeradius/3.0`، وباقي الأنظمة بـ `radiusd -C -d /etc/raddb`، ولازم يطبع `Configuration appears to be OK`⁩ |
| ⁧الدخول بيترفض⁩ | ⁧غالبًا عنوان مصدر طلبات الراوتر مش مسجل أو السر المشترك مختلف، أعد تطبيق معالج الميكروتك من اللوحة⁩ |
| ⁧ما رجعش بعد الريستارت⁩ | ⁧اتأكد إن الإقلاع الذاتي مفعّل في الخطوة 7 وإن ملف الإعدادات موجود⁩ |

> ⁧⚠️ **تحذير:** اللوحة والراديوس على **الشبكة المحلية أو نفق خاص بس**، وما يتفتحوش على الإنترنت أبدًا. وما ترفعش على GitHub كلمات سر أو توكنات أو قاعدة بيانات أو بيانات مستخدمين. وخد نسخة احتياطية من `/opt/homeguard/homeguard.db` ومجلد `backups` وملف الإعدادات بره الجهاز.⁩

---

<div align="center">

⁧**HomeGuard** — بواسطة **Ashraf Saber**⁩

</div>

</div>
