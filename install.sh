#!/bin/sh
# ============================================================
#  HomeGuard — مثبت تلقائي كامل
#  أمر واحد يثبّت كل حاجة: FreeRADIUS + HomeGuard + الإقلاع الذاتي
#
#  الاستخدام (كمسئول root):
#    curl -fsSL https://raw.githubusercontent.com/ashrafcapmas/HomeGuard-Releases/main/install.sh -o /tmp/homeguard-install.sh
#    sudo sh /tmp/homeguard-install.sh
#
#  المثبت بيعمل لوحده:
#    1) يكتشف نظام Linux والمعالج
#    2) يثبّت FreeRADIUS وأدواته حسب النظام
#    3) ينزّل آخر نسخة HomeGuard المناسبة لمعالجك ويتحقق من بصمتها
#    4) يجهز المستخدم والصلاحيات وملف الإعدادات
#    5) يربط FreeRADIUS بقاعدة بيانات HomeGuard
#    6) يفعّل الإقلاع الذاتي ويشغّل الخدمتين ويتأكد إنهما شغالين
#  وتشغيله مرة تانية = تحديث لآخر نسخة مع الحفاظ على بياناتك.
# ============================================================
set -eu

REPO="ashrafcapmas/HomeGuard-Releases"
INSTALL_DIR="/opt/homeguard"
ENV_DIR="/etc/homeguard"
ENV_FILE="$ENV_DIR/homeguard.env"
DB_FILE="$INSTALL_DIR/homeguard.db"
BIN_FILE="$INSTALL_DIR/homeguard-go"
TMP_DIR="$(mktemp -d /tmp/homeguard-install.XXXXXX)"
ADMIN_PASS_GENERATED=""

cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT INT TERM

say()  { printf '\n==> %s\n' "$*"; }
ok()   { printf '    ✓ %s\n' "$*"; }
fail() { printf '\n✗ %s\n' "$*" >&2; exit 1; }

# ---------- لازم مسئول ----------
if [ "$(id -u)" -ne 0 ]; then
    fail "شغّل المثبت كمسئول: sudo sh /tmp/homeguard-install.sh"
fi

# ---------- اكتشاف النظام والمعالج ----------
[ -r /etc/os-release ] || fail "مش قادر أعرف نظام Linux (ملف /etc/os-release مش موجود)."
# shellcheck disable=SC1091
. /etc/os-release
DISTRO_ID="${ID:-unknown}"
DISTRO_LIKE="${ID_LIKE:-}"

case "$(uname -m)" in
    x86_64|amd64)  ARCH=amd64 ;;
    aarch64|arm64) ARCH=arm64 ;;
    armv7l|armv7*) ARCH=armv7 ;;
    i386|i686)     ARCH=386 ;;
    *) fail "معالج غير مدعوم: $(uname -m) — المدعوم: ARMv7 وARM64 وAMD64 و386." ;;
esac

say "النظام: ${PRETTY_NAME:-$DISTRO_ID} — المعالج: $(uname -m) — النسخة: linux-$ARCH"

# ---------- تثبيت FreeRADIUS حسب النظام ----------
say "تثبيت FreeRADIUS والأدوات اللازمة..."
case "$DISTRO_ID $DISTRO_LIKE" in
    *alpine*)
        apk update
        apk add freeradius freeradius-sqlite sqlite curl ca-certificates tzdata iproute2
        ;;
    *debian*|*ubuntu*)
        export DEBIAN_FRONTEND=noninteractive
        apt-get update
        apt-get install -y freeradius freeradius-utils sqlite3 curl ca-certificates tzdata iproute2
        ;;
    *fedora*|*rhel*|*centos*|*almalinux*|*rocky*)
        dnf install -y freeradius freeradius-sqlite freeradius-utils sqlite curl ca-certificates tzdata iproute
        ;;
    *arch*)
        pacman -Sy --noconfirm --needed freeradius sqlite curl ca-certificates tzdata iproute2
        ;;
    *suse*|*sles*)
        zypper --non-interactive install freeradius-server freeradius-server-sqlite sqlite3 curl ca-certificates timezone iproute2
        ;;
    *)
        fail "نظام غير مدعوم تلقائيًا: $DISTRO_ID — المدعوم: Alpine وDebian/Ubuntu وFedora/RHEL وArch وopenSUSE."
        ;;
esac
ok "FreeRADIUS اتثبّت"

# مكان إعدادات FreeRADIUS بيختلف حسب النظام
if [ -d /etc/freeradius/3.0 ]; then
    RADDB=/etc/freeradius/3.0
elif [ -d /etc/raddb ]; then
    RADDB=/etc/raddb
else
    fail "مش لاقي مجلد إعدادات FreeRADIUS بعد التثبيت."
fi
ok "إعدادات FreeRADIUS في: $RADDB"

# ---------- تنزيل آخر نسخة والتحقق من البصمة ----------
say "تنزيل آخر نسخة HomeGuard لمعالجك..."
curl -fsSL -H "Accept: application/vnd.github+json" \
    "https://api.github.com/repos/$REPO/releases/latest" \
    -o "$TMP_DIR/release.json" || fail "مش قادر أوصل لـGitHub — اتأكد من الإنترنت وجرّب تاني."

ASSET=$(grep -oE "homeguard-go-[^\"]*-linux-$ARCH" "$TMP_DIR/release.json" | head -1 || true)
[ -n "$ASSET" ] || fail "مش لاقي نسخة لمعالجك ($ARCH) في آخر Release."
ASSET_URL=$(grep -oE "https://github.com/$REPO/releases/download/[^\"]*/$ASSET" "$TMP_DIR/release.json" | head -1)
SUMS_URL=$(grep -oE "https://github.com/$REPO/releases/download/[^\"]*/SHA256SUMS.txt" "$TMP_DIR/release.json" | head -1)
[ -n "$ASSET_URL" ] && [ -n "$SUMS_URL" ] || fail "روابط التنزيل مش كاملة في آخر Release."
ok "آخر نسخة: $ASSET"

curl -fsSL "$SUMS_URL" -o "$TMP_DIR/SHA256SUMS.txt"
curl -fsSL "$ASSET_URL" -o "$TMP_DIR/$ASSET"
( cd "$TMP_DIR" && grep " $ASSET\$" SHA256SUMS.txt | sha256sum -c - >/dev/null ) \
    || fail "بصمة الملف اللي نزل مش مطابقة — وقّفت التثبيت للأمان."
ok "بصمة SHA256 سليمة"

# ---------- المستخدم والمجلدات ----------
say "تجهيز مستخدم السيرفر والمجلدات..."
if ! id homeguard >/dev/null 2>&1; then
    case "$DISTRO_ID" in
        alpine) addgroup -S homeguard 2>/dev/null || true
                adduser -S -D -H -G homeguard homeguard ;;
        debian|ubuntu) adduser --system --group --no-create-home homeguard ;;
        *) useradd --system --no-create-home --shell /usr/sbin/nologin homeguard 2>/dev/null \
           || useradd --system --no-create-home --shell /sbin/nologin homeguard ;;
    esac
fi
ok "مستخدم homeguard جاهز"

mkdir -p "$INSTALL_DIR/backups" "$INSTALL_DIR/logs" "$INSTALL_DIR/app-updates" "$ENV_DIR"

# لو دي إعادة تثبيت/تحديث: نسخة احتياطية قبل التبديل
if [ -f "$BIN_FILE" ]; then
    cp "$BIN_FILE" "$INSTALL_DIR/backups/homeguard-go.prev"
    ok "احتفظت بالنسخة القديمة للرجوع: backups/homeguard-go.prev"
fi
if [ -f "$DB_FILE" ]; then
    cp "$DB_FILE" "$INSTALL_DIR/backups/homeguard-before-install.db"
    ok "نسخة احتياطية من قاعدة البيانات اتاخدت"
fi

install -m 0755 "$TMP_DIR/$ASSET" "$BIN_FILE"
chown -R homeguard:homeguard "$INSTALL_DIR"
chmod 2770 "$INSTALL_DIR" "$INSTALL_DIR/backups" "$INSTALL_DIR/logs" "$INSTALL_DIR/app-updates"
ok "HomeGuard اتثبّت في $INSTALL_DIR"

# مستخدم FreeRADIUS يدخل مجموعة homeguard عشان يوصل لقاعدة البيانات
RADIUS_USER=""
for u in freerad radius radiusd; do
    if id "$u" >/dev/null 2>&1; then RADIUS_USER="$u"; break; fi
done
if [ -n "$RADIUS_USER" ]; then
    addgroup "$RADIUS_USER" homeguard 2>/dev/null \
        || usermod -aG homeguard "$RADIUS_USER" 2>/dev/null || true
    ok "مستخدم FreeRADIUS ($RADIUS_USER) اتضاف لمجموعة homeguard"
fi

# السيرفر يقدر يعدّل ملفات إعداد الراديوس اللي بيديرها
for f in "$RADDB/clients.conf" "$RADDB/sites-available/default"; do
    if [ -f "$f" ]; then chgrp homeguard "$f" && chmod g+w "$f"; fi
done
if [ -d "$RADDB/policy.d" ]; then
    chgrp -R homeguard "$RADDB/policy.d" && chmod g+w "$RADDB/policy.d"
fi

# ---------- ملف الإعدادات ----------
if [ -f "$ENV_FILE" ]; then
    ok "ملف الإعدادات موجود — سيبته زي ما هو"
else
    say "إنشاء ملف الإعدادات..."
    if [ ! -f "$DB_FILE" ]; then
        ADMIN_PASS_GENERATED=$(head -c 64 /dev/urandom | tr -dc 'A-Za-z0-9' | head -c 16)
    fi
    {
        echo "# إعدادات HomeGuard — المثبت التلقائي عمل الملف ده"
        echo "TZ=Africa/Cairo"
        echo "HOMEGUARD_ADMIN_USER=admin"
        if [ -n "$ADMIN_PASS_GENERATED" ]; then
            echo "# كلمة سر المسئول الأول — احذف السطر ده بعد أول دخول وتغييرها"
            echo "HOMEGUARD_ADMIN_PASS=$ADMIN_PASS_GENERATED"
        fi
        echo "HOMEGUARD_CLIENTS_CONF=$RADDB/clients.conf"
        echo "HOMEGUARD_RADDB_DIR=$RADDB"
    } > "$ENV_FILE"
    chmod 600 "$ENV_FILE"
    ok "ملف الإعدادات جاهز: $ENV_FILE"
fi

# ---------- ربط FreeRADIUS بقاعدة البيانات ----------
say "ربط FreeRADIUS بقاعدة بيانات HomeGuard..."
if [ -f "$RADDB/mods-available/sql" ]; then
    [ -f "$RADDB/mods-available/sql.homeguard-orig" ] \
        || cp "$RADDB/mods-available/sql" "$RADDB/mods-available/sql.homeguard-orig"
    mkdir -p "$RADDB/mods-enabled"
    ln -sf ../mods-available/sql "$RADDB/mods-enabled/sql"
    sed -i \
        -e 's|^[[:space:]]*driver = .*|        driver = "rlm_sql_sqlite"|' \
        -e 's|^[[:space:]]*dialect = .*|        dialect = "sqlite"|' \
        -e "s|^[[:space:]]*filename = .*|        filename = \"$DB_FILE\"|" \
        "$RADDB/mods-available/sql"
    ok "موديول SQL اتظبط على قاعدة بيانات HomeGuard"
fi
if [ -f "$RADDB/sites-available/default" ]; then
    sed -i 's|^\([[:space:]]*\)#[[:space:]]*-sql|\1sql|' "$RADDB/sites-available/default"
    ok "استدعاء sql اتفعّل في الموقع الأساسي"
fi
# سر العميل المحلي الافتراضي المعروف يتبدّل بسر عشوائي
if [ -f "$RADDB/clients.conf" ] && grep -q 'testing123' "$RADDB/clients.conf"; then
    SECRET=$(head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n')
    sed -i "s/testing123/$SECRET/" "$RADDB/clients.conf"
    ok "سر العميل المحلي الافتراضي اتبدّل بسر عشوائي"
fi

# ---------- الإقلاع الذاتي والتشغيل ----------
say "تفعيل الإقلاع الذاتي وتشغيل الخدمات..."
INIT="none"
if command -v systemctl >/dev/null 2>&1 && [ -d /run/systemd/system ]; then
    INIT="systemd"
elif command -v rc-update >/dev/null 2>&1; then
    INIT="openrc"
fi

RADIUS_SERVICE="radiusd"
if [ "$INIT" = "systemd" ]; then
    if systemctl list-unit-files freeradius.service >/dev/null 2>&1 \
       && systemctl list-unit-files freeradius.service | grep -q '^freeradius'; then
        RADIUS_SERVICE="freeradius"
    fi
    cat > /etc/systemd/system/homeguard.service <<EOF
[Unit]
Description=HomeGuard RADIUS panel and engine
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=homeguard
Group=homeguard
WorkingDirectory=$INSTALL_DIR
EnvironmentFile=$ENV_FILE
ExecStart=$BIN_FILE --db $DB_FILE --host 0.0.0.0 --port 8080
Restart=on-failure
RestartSec=5
UMask=0007

[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload
    systemctl enable homeguard >/dev/null 2>&1 || true
    systemctl enable "$RADIUS_SERVICE" >/dev/null 2>&1 || true
    # السيرفر الأول عشان ينشئ قاعدة البيانات، وبعدين الراديوس
    systemctl restart homeguard
elif [ "$INIT" = "openrc" ]; then
    cat > /etc/init.d/homeguard <<EOF
#!/sbin/openrc-run
description="HomeGuard RADIUS panel and engine"
command="$BIN_FILE"
command_args="--db $DB_FILE --host 0.0.0.0 --port 8080"
command_user="homeguard:homeguard"
directory="$INSTALL_DIR"
command_background="yes"
pidfile="/run/homeguard.pid"
output_log="$INSTALL_DIR/logs/panel.log"
error_log="$INSTALL_DIR/logs/panel.log"

depend() {
    need net
    after radiusd
}

start_pre() {
    set -a
    . $ENV_FILE
    set +a
    checkpath -d -o homeguard:homeguard -m 2770 $INSTALL_DIR
    checkpath -d -o homeguard:homeguard -m 2770 $INSTALL_DIR/logs
}
EOF
    chmod +x /etc/init.d/homeguard
    rc-update add radiusd default >/dev/null 2>&1 || true
    rc-update add homeguard default >/dev/null 2>&1 || true
    rc-service homeguard restart >/dev/null 2>&1 || rc-service homeguard start
else
    # مافيش نظام إقلاع معروف (زي chroot): شغّل في الخلفية ونبّه
    printf '%s\n' "تحذير: مافيش systemd ولا OpenRC — هشغّل السيرفر في الخلفية، والإقلاع الذاتي محتاج تظبيط يدوي على جهازك."
    ( set -a; . "$ENV_FILE"; set +a
      cd "$INSTALL_DIR" && nohup "$BIN_FILE" --db "$DB_FILE" --host 0.0.0.0 --port 8080 \
          >> "$INSTALL_DIR/logs/panel.log" 2>&1 & )
fi
ok "خدمة HomeGuard اشتغلت"

# استنى اللوحة ترد
HEALTH=""
i=0
while [ $i -lt 20 ]; do
    if curl -fsS http://127.0.0.1:8080/health 2>/dev/null | grep -q '"ok"'; then
        HEALTH="ok"; break
    fi
    i=$((i + 1)); sleep 1
done
[ -n "$HEALTH" ] || fail "اللوحة ما ردتش على /health — شوف السجل: $INSTALL_DIR/logs/panel.log أو journalctl -u homeguard"
ok "اللوحة بترد: /health ok"

# التحقق من إعداد الراديوس قبل تشغيله
if command -v radiusd >/dev/null 2>&1; then
    radiusd -C -d "$RADDB" >/dev/null 2>&1 \
        || fail "إعداد FreeRADIUS فيه مشكلة — جرّب: radiusd -C -d $RADDB"
elif command -v freeradius >/dev/null 2>&1; then
    freeradius -C -d "$RADDB" >/dev/null 2>&1 \
        || fail "إعداد FreeRADIUS فيه مشكلة — جرّب: freeradius -C -d $RADDB"
fi
ok "إعداد FreeRADIUS سليم"

if [ "$INIT" = "systemd" ]; then
    systemctl restart "$RADIUS_SERVICE"
elif [ "$INIT" = "openrc" ]; then
    rc-service radiusd restart >/dev/null 2>&1 || rc-service radiusd start
fi
ok "FreeRADIUS اشتغل"

# ---------- النتيجة ----------
IP_ADDR=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}' | head -1 || true)
[ -n "$IP_ADDR" ] || IP_ADDR="<عنوان-IP-الجهاز>"

printf '\n============================================================\n'
printf '  ✓ HomeGuard اتثبّت واشتغل بنجاح\n'
printf '============================================================\n'
printf '  افتح اللوحة من الشبكة المحلية:\n'
printf '    http://%s:8080\n' "$IP_ADDR"
printf '  اسم المستخدم: admin\n'
if [ -n "$ADMIN_PASS_GENERATED" ]; then
    printf '  كلمة السر المؤقتة: %s\n' "$ADMIN_PASS_GENERATED"
    printf '  (السيرفر هيطلب تغييرها عند أول دخول — احفظها دلوقتي)\n'
else
    printf '  كلمة السر: زي ما هي (قاعدة بيانات موجودة من قبل)\n'
fi
printf '\n  الخطوة الجاية: ادخل اللوحة وافتح «معالج الميكروتك» واربط الراوتر.\n'
printf '  للتحديث بعد كده: شغّل نفس المثبت تاني، هيجيب آخر نسخة ويحافظ على بياناتك.\n'
printf '============================================================\n'
