#!/bin/sh
# ============================================================
#  HomeGuard — مثبت تلقائي كامل
#  أمر واحد يثبّت كل حاجة: FreeRADIUS + HomeGuard + الإقلاع الذاتي
#
#  الاستخدام (كمسئول root):
#    curl -fsSL https://raw.githubusercontent.com/ashrafcapmas/HomeGuard-Releases/main/install.sh -o /tmp/homeguard-install.sh
#    sudo sh /tmp/homeguard-install.sh
#
#  القناة (النسخة): الافتراضي Home — هي النسخة العامة.
#    sudo sh /tmp/homeguard-install.sh home    # أو HOMEGUARD_EDITION=home
#    sudo sh /tmp/homeguard-install.sh full    # النسخة الكاملة
#  المثبت بيبحث قائمة الـReleases كلها عن أحدث نسخة من قناته
#  لمعالجك (مش releases/latest، عشان القناتين عايشين في نفس
#  الريبو وlatest هي آخر واحدة اتنشرت أيًا كانت قناتها).
#  HOMEGUARD_DRY_RUN=1 = يعرض اللي هيختاره ويخرج من غير تثبيت.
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
ADMIN_FIRST_LOGIN=""

cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT INT TERM

# ---------- شكل احترافي: ألوان لو التيرمنال يدعمها ----------
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    C_GREEN=$(printf '\033[1;32m'); C_GOLD=$(printf '\033[1;33m')
    C_RED=$(printf '\033[1;31m');   C_DIM=$(printf '\033[2m')
    C_BOLD=$(printf '\033[1m');     C_OFF=$(printf '\033[0m')
else
    C_GREEN=""; C_GOLD=""; C_RED=""; C_DIM=""; C_BOLD=""; C_OFF=""
fi
STEP_N=0
banner() {
    printf '\n%s============================================================%s\n' "$C_GREEN" "$C_OFF"
    printf '  %sHome%sGuard%s  %s— مثبت تلقائي كامل%s\n' "$C_BOLD" "$C_GREEN" "$C_OFF" "$C_DIM" "$C_OFF"
    printf '  %sRADIUS وهوت سبوت احترافي — أمر واحد وكل حاجة تجهز%s\n' "$C_DIM" "$C_OFF"
    printf '%s============================================================%s\n' "$C_GREEN" "$C_OFF"
}
step() {
    STEP_N=$((STEP_N + 1))
    printf '\n%s[%s/8]%s %s%s%s\n' "$C_GOLD" "$STEP_N" "$C_OFF" "$C_BOLD" "$*" "$C_OFF"
}
info() { printf '      %s\n' "$*"; }
ok()   { printf '      %s✓%s %s\n' "$C_GREEN" "$C_OFF" "$*"; }
warn() { printf '      %s⚠ %s%s\n' "$C_GOLD" "$*" "$C_OFF"; }
fail() { printf '\n%s✗ %s%s\n' "$C_RED" "$*" "$C_OFF" >&2; exit 1; }

# ---------- القناة: home (العامة، الافتراضي) أو full ----------
EDITION="${HOMEGUARD_EDITION:-}"
[ $# -ge 1 ] && EDITION="$1"
[ -n "$EDITION" ] || EDITION="home"
case "$EDITION" in
    home) ASSET_PREFIX="homeguard-home"; EDITION_LABEL="Home (المنزل)" ;;
    full) ASSET_PREFIX="homeguard-go";   EDITION_LABEL="Full (الكاملة)" ;;
    *) fail "قناة غير معروفة: $EDITION — المتاح: home (الافتراضي) أو full. مثال: HOMEGUARD_EDITION=full sudo sh /tmp/homeguard-install.sh" ;;
esac

# select_release <releases.json>: يطبع أحدث Release من القناة
# الحالية لمعالج $ARCH: ASSET<TAB>ASSET_URL<TAB>SUMS_URL
# (SUMS_URL فاضي لو الـRelease مافيهوش SHA256SUMS.txt).
# بيتجاهل draft/prerelease وقناة النسخة التانية، وبيختار أعلى
# إصدار بين المرشحين مش آخر واحد اتنشر. مافيش مرشح = مافيش طباعة.
select_release() {
    awk -v prefix="$ASSET_PREFIX" -v arch="$ARCH" '
        function vercmp(a, b,   na, nb, pa, pb, i, x, y) {
            na = split(a, pa, "."); nb = split(b, pb, ".")
            for (i = 1; i <= na || i <= nb; i++) {
                x = (i <= na) ? pa[i] + 0 : 0
                y = (i <= nb) ? pb[i] + 0 : 0
                if (x != y) return (x > y) ? 1 : -1
            }
            return 0
        }
        function flush() {
            if (cur_ver != "" && !cur_bad && \
                (best_ver == "" || vercmp(cur_ver, best_ver) > 0)) {
                best_ver = cur_ver; best_asset = cur_asset
                best_url = cur_url; best_sums = cur_sums
            }
            cur_ver = ""; cur_asset = ""; cur_url = ""
            cur_sums = ""; cur_bad = 0
        }
        /"tag_name":/ { flush() }
        /"draft": true/ || /"prerelease": true/ { cur_bad = 1 }
        /"browser_download_url":/ {
            url = $0
            sub(/.*"browser_download_url": "/, "", url)
            sub(/".*/, "", url)
            if (url ~ ("/" prefix "-v[0-9]+(\\.[0-9]+)*-linux-" arch "$")) {
                asset = url; sub(/.*\//, "", asset)
                ver = asset
                sub("^" prefix "-v", "", ver)
                sub("-linux-" arch "$", "", ver)
                cur_ver = ver; cur_asset = asset; cur_url = url
            } else if (url ~ /\/SHA256SUMS\.txt$/) {
                cur_sums = url
            }
        }
        END {
            flush()
            if (best_ver != "")
                printf "%s\t%s\t%s\n", best_asset, best_url, best_sums
        }
    ' "$1"
}
banner

# ---------- لازم مسئول (إلا في dry-run: عرض اختيار بس) ----------
if [ -z "${HOMEGUARD_DRY_RUN:-}" ] && [ "$(id -u)" -ne 0 ]; then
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
    *) ARCH="" ;;
esac
# تجاوز صريح للمعالج (مفيد في dry-run لجهاز تاني)
if [ -n "${HOMEGUARD_ARCH:-}" ]; then
    case "$HOMEGUARD_ARCH" in
        armv7|arm64|amd64|386) ARCH="$HOMEGUARD_ARCH" ;;
        *) fail "HOMEGUARD_ARCH غير مدعوم: $HOMEGUARD_ARCH — المدعوم: armv7 وarm64 وamd64 و386." ;;
    esac
fi
[ -n "$ARCH" ] || fail "معالج غير مدعوم: $(uname -m) — المدعوم: ARMv7 وARM64 وAMD64 و386."

step "اكتشاف النظام والمعالج"
info "النظام: ${PRETTY_NAME:-$DISTRO_ID}"
info "المعالج: $(uname -m) — نسخة HomeGuard المناسبة: linux-$ARCH"
info "القناة: $EDITION_LABEL ($ASSET_PREFIX-v<الإصدار>-linux-$ARCH)"

# ---------- dry-run: اعرض الاختيار واخرج من غير أي تثبيت ----------
if [ -n "${HOMEGUARD_DRY_RUN:-}" ]; then
    command -v curl >/dev/null 2>&1 || fail "dry-run محتاج curl."
    curl -fsSL -H "Accept: application/vnd.github+json" \
        "https://api.github.com/repos/$REPO/releases?per_page=100" \
        -o "$TMP_DIR/releases.json" || fail "مش قادر أوصل لـGitHub — اتأكد من الإنترنت وجرّب تاني."
    SELECTED=$(select_release "$TMP_DIR/releases.json")
    [ -n "$SELECTED" ] || fail "مش لاقي Release لنسخة $EDITION_LABEL ($ASSET_PREFIX) لمعالجك ($ARCH) في قائمة الـReleases."
    printf 'DRY-RUN edition=%s arch=%s asset=%s\n' "$EDITION" "$ARCH" \
        "$(printf '%s' "$SELECTED" | cut -f1)"
    printf 'DRY-RUN asset_url=%s\n' "$(printf '%s' "$SELECTED" | cut -f2)"
    printf 'DRY-RUN sums_url=%s\n' "$(printf '%s' "$SELECTED" | cut -f3)"
    exit 0
fi

# ---------- تثبيت FreeRADIUS حسب النظام ----------
step "تثبيت FreeRADIUS والأدوات اللازمة"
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

# ---------- تنزيل أحدث نسخة من القناة والتحقق من البصمة ----------
step "تنزيل أحدث نسخة HomeGuard $EDITION_LABEL والتحقق من بصمتها"
curl -fsSL -H "Accept: application/vnd.github+json" \
    "https://api.github.com/repos/$REPO/releases?per_page=100" \
    -o "$TMP_DIR/releases.json" || fail "مش قادر أوصل لـGitHub — اتأكد من الإنترنت وجرّب تاني."

SELECTED=$(select_release "$TMP_DIR/releases.json")
[ -n "$SELECTED" ] || fail "مش لاقي Release لنسخة $EDITION_LABEL ($ASSET_PREFIX) لمعالجك ($ARCH) في قائمة الـReleases — اتأكد من القناة (home أو full) وجرّب تاني."
ASSET=$(printf '%s' "$SELECTED" | cut -f1)
ASSET_URL=$(printf '%s' "$SELECTED" | cut -f2)
SUMS_URL=$(printf '%s' "$SELECTED" | cut -f3)
[ -n "$ASSET" ] && [ -n "$ASSET_URL" ] || fail "روابط التنزيل مش كاملة في الـRelease المختار."
ok "أحدث نسخة $EDITION_LABEL: $ASSET"

curl -fsSL "$ASSET_URL" -o "$TMP_DIR/$ASSET"
if [ -n "$SUMS_URL" ]; then
    curl -fsSL "$SUMS_URL" -o "$TMP_DIR/SHA256SUMS.txt"
    ( cd "$TMP_DIR" && grep " $ASSET\$" SHA256SUMS.txt | sha256sum -c - >/dev/null ) \
        || fail "بصمة الملف اللي نزل مش مطابقة — وقّفت التثبيت للأمان."
    ok "بصمة SHA256 سليمة"
else
    warn "الـRelease ده مافيهوش SHA256SUMS.txt — كمّلت من غير تحقق بصمة (النسخ الجديدة بتنزل ببصمة)."
fi

# ---------- المستخدم والمجلدات ----------
step "تجهيز مستخدم السيرفر والمجلدات"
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

# ---------- اختيار بورت اللوحة ----------
step "اختيار بورت اللوحة وتجهيز الإعدادات"
port_busy() {
    if command -v ss >/dev/null 2>&1; then
        ss -tln 2>/dev/null | awk '{print $4}' | grep -q ":$1$"
    elif command -v netstat >/dev/null 2>&1; then
        netstat -tln 2>/dev/null | awk '{print $4}' | grep -q ":$1$"
    else
        return 1
    fi
}
PORT=""
# إعادة تثبيت/تحديث: خليك على البورت الحالي عشان الرابط ما يتغيرش
if [ -f "$ENV_FILE" ]; then
    PORT=$(sed -n 's/^HOMEGUARD_PORT=//p' "$ENV_FILE" | head -1)
fi
if [ -z "$PORT" ]; then
    for f in /etc/systemd/system/homeguard.service /etc/init.d/homeguard; do
        if [ -f "$f" ]; then
            PORT=$(grep -oE '[-]-port [0-9]+' "$f" | head -1 | awk '{print $2}')
            [ -n "$PORT" ] && break
        fi
    done
fi
PORT_CHANGED=""
if [ -n "$PORT" ]; then
    ok "إعادة تثبيت/تحديث — اللوحة هتفضل على بورت $PORT"
elif ! port_busy 8080; then
    PORT=8080
    ok "بورت 8080 فاضي — اللوحة هتشتغل عليه"
else
    for p in 8081 8082 8083 8084 8085 8086 8087 8088 8089 8090 18080 18081 28080; do
        if ! port_busy "$p"; then PORT=$p; break; fi
    done
    [ -n "$PORT" ] || fail "بورت 8080 وكل البدائل مشغولة — فضّي بورت وجرّب تاني."
    PORT_CHANGED=1
    warn "بورت 8080 مشغول ببرنامج تاني — اخترت بورت $PORT الفاضي للوحة HomeGuard"
fi

# ---------- ملف الإعدادات ----------
if [ -f "$ENV_FILE" ]; then
    grep -q '^HOMEGUARD_PORT=' "$ENV_FILE" || echo "HOMEGUARD_PORT=$PORT" >> "$ENV_FILE"
    ok "ملف الإعدادات موجود — سيبته زي ما هو"
else
    info "إنشاء ملف الإعدادات..."
    if [ ! -f "$DB_FILE" ]; then
        ADMIN_FIRST_LOGIN=1
    fi
    {
        echo "# إعدادات HomeGuard — المثبت التلقائي عمل الملف ده"
        echo "TZ=Africa/Cairo"
        echo "HOMEGUARD_ADMIN_USER=admin"
        if [ -n "$ADMIN_FIRST_LOGIN" ]; then
            echo "# أول دخول: admin / admin — السيرفر هيجبرك تغيّر كلمة السر، واحذف السطر ده بعدها"
            echo "HOMEGUARD_ADMIN_PASS=admin"
        fi
        echo "HOMEGUARD_PORT=$PORT"
        echo "HOMEGUARD_CLIENTS_CONF=$RADDB/clients.conf"
        echo "HOMEGUARD_RADDB_DIR=$RADDB"
    } > "$ENV_FILE"
    chmod 600 "$ENV_FILE"
    ok "ملف الإعدادات جاهز: $ENV_FILE"
fi

# ---------- ربط FreeRADIUS بقاعدة البيانات ----------
step "ربط FreeRADIUS بقاعدة بيانات HomeGuard"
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
step "تفعيل الإقلاع الذاتي وتشغيل الخدمات"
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
ExecStart=$BIN_FILE --db $DB_FILE --host 0.0.0.0 --port $PORT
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
command_args="--db $DB_FILE --host 0.0.0.0 --port $PORT"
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
      cd "$INSTALL_DIR" && nohup "$BIN_FILE" --db "$DB_FILE" --host 0.0.0.0 --port $PORT \
          >> "$INSTALL_DIR/logs/panel.log" 2>&1 & )
fi
ok "خدمة HomeGuard اشتغلت"

step "التحقق النهائي"
# استنى اللوحة ترد
HEALTH=""
i=0
while [ $i -lt 20 ]; do
    if curl -fsS http://127.0.0.1:$PORT/health 2>/dev/null | grep -q '"ok"'; then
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

INIT_LABEL="يدوي (مافيش systemd ولا OpenRC)"
[ "$INIT" = "systemd" ] && INIT_LABEL="systemd — بيشتغل لوحده بعد الريستارت"
[ "$INIT" = "openrc" ] && INIT_LABEL="OpenRC — بيشتغل لوحده بعد الريستارت"

printf '\n%s============================================================%s\n' "$C_GREEN" "$C_OFF"
printf '  %s✓ HomeGuard اتثبّت واشتغل بنجاح%s\n' "$C_BOLD" "$C_OFF"
printf '%s------------------------------------------------------------%s\n' "$C_DIM" "$C_OFF"
printf '  رابط اللوحة : %shttp://%s:%s%s\n' "$C_BOLD" "$IP_ADDR" "$PORT" "$C_OFF"
if [ -n "$PORT_CHANGED" ]; then
    printf '  البورت      : %s  %s(8080 كان مشغولًا، فاخترنا البورت الفاضي ده)%s\n' "$PORT" "$C_GOLD" "$C_OFF"
else
    printf '  البورت      : %s\n' "$PORT"
fi
printf '  اسم المستخدم: admin\n'
if [ -n "$ADMIN_FIRST_LOGIN" ]; then
    printf '  كلمة السر   : admin  %s(أول دخول — السيرفر هيجبرك تغيّرها فورًا)%s\n' "$C_GOLD" "$C_OFF"
else
    printf '  كلمة السر   : زي ما هي (قاعدة بيانات موجودة من قبل)\n'
fi
printf '  القناة      : %s (%s)\n' "$EDITION_LABEL" "$EDITION"
printf '  النسخة      : %s\n' "$ASSET"
printf '  النظام      : %s — %s\n' "${PRETTY_NAME:-$DISTRO_ID}" "$(uname -m)"
printf '  الإقلاع الذاتي: %s\n' "$INIT_LABEL"
printf '  السجل       : %s/logs/panel.log\n' "$INSTALL_DIR"
printf '%s------------------------------------------------------------%s\n' "$C_DIM" "$C_OFF"
printf '  الخطوة الجاية: ادخل اللوحة وافتح «معالج الميكروتك» واربط الراوتر.\n'
printf '  للتحديث بعد كده: شغّل نفس المثبت تاني، هيجيب آخر نسخة ويحافظ على بياناتك.\n'
printf '%s============================================================%s\n' "$C_GREEN" "$C_OFF"
