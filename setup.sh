#!/bin/bash
# ████████╗░█████╗░██╗░░██╗░█████╗░██╗░░░██╗██████╗░███╗░░██╗
# ╚══██╔══╝██╔══██╗██║░██╔╝██╔══██╗██║░░░██║██╔══██╗████╗░██║
# ░░░██║░░░██║░░██║█████═╝░██║░░██║╚██╗░██╔╝██████╔╝██╔██╗██║
# ░░░██║░░░██║░░██║██╔═██╗░██║░░██║░╚████╔╝░██╔═══╝░██║╚████║
# ░░░██║░░░╚█████╔╝██║░╚██╗╚█████╔╝░░╚██╔╝░░██║░░░░░██║░╚███║
# ░░░╚═╝░░░░╚════╝░╚═╝░░╚═╝░╚════╝░░░░╚═╝░░░╚═╝░░░░░╚═╝░░╚══╝

rm -rf "$0" 2>/dev/null


# ==================== MESIN WARNA (tema SC, sama dengan welcome) =============
UI_MODE=""
UI_NC=""; UI_BOLD=""
UI_LABEL=""; UI_VAL=""; UI_MUTED=""; UI_OK=""; UI_WARN=""; UI_BAD=""; UI_ACC=""; UI_ACC2=""; UI_INK=""; UI_TXT=""
UI_BW=0; UI_W=0
UI_R=0; UI_G=0; UI_B=0; UI_L=0; UI_N16=37
UI_TMP=""; UI_GRAD=(); UI_GRAD_BG=(); UI_GRAD_KEY=""

UI_SR=(0 41 150 255)
UI_SG=(229 121 70 64)
UI_SB=(255 255 255 170)
UI_16_CODE=(31 32 33 34 35 36 37 90 91 92 93 94 95 96 97)
UI_16_R=(205 0 205 0 205 0 229 127 255 0 255 92 255 0 255)
UI_16_G=(0 205 205 0 0 205 229 127 0 255 255 92 0 255 255)
UI_16_B=(0 0 0 238 205 205 229 127 0 0 0 255 255 255 255)

SETUP_COLOR_MODE=""
for _arg in "$@"; do
  case "${_arg}" in truecolor|256|16|none) SETUP_COLOR_MODE="${_arg}" ;; esac
done
unset _arg

ui_color_mode_auto() {
  if [[ -n "${NO_COLOR:-}" ]]; then printf 'none'; return 0; fi
  case "${TERM:-}" in
    ''|dumb|linux|vt100|vt102|vt220|ansi|cons25) printf '16' ;;
    screen*) if [[ -n "${TMUX:-}" ]]; then printf 'truecolor'; else printf '256'; fi ;;
    *) printf 'truecolor' ;;
  esac
}

ui_color_mode() {
  local forced=""
  if [[ -n "${SETUP_COLOR_MODE}" ]]; then printf '%s' "${SETUP_COLOR_MODE}"; return 0; fi
  if [[ -r /etc/sc-1forcr/menu-color ]]; then
    forced="$(tr -cd 'a-z0-9' < /etc/sc-1forcr/menu-color || true)"
  fi
  case "${forced}" in
    truecolor|256|16|none) printf '%s' "${forced}" ;;
    *) ui_color_mode_auto ;;
  esac
}

ui_cube_level() {
  local v="$1"
  if (( v < 48 )); then UI_L=0; elif (( v < 115 )); then UI_L=1; else UI_L=$(( (v - 35) / 40 )); fi
}

ui_nearest16() {
  local r="$1" g="$2" b="$3" i d dr dg db best=0 bestd=-1
  for ((i=0; i<${#UI_16_CODE[@]}; i++)); do
    dr=$(( r - UI_16_R[i] )); dg=$(( g - UI_16_G[i] )); db=$(( b - UI_16_B[i] ))
    d=$(( dr * dr + dg * dg + db * db ))
    if (( bestd < 0 || d < bestd )); then bestd="${d}"; best="${i}"; fi
  done
  UI_N16="${UI_16_CODE[best]}"
}

ui_color_to() {
  local __var="$1" r="$2" g="$3" b="$4" layer="${5:-38}" lr lg lb
  case "${UI_MODE}" in
    truecolor) printf -v "${__var}" '\033[%d;2;%d;%d;%dm' "${layer}" "${r}" "${g}" "${b}" ;;
    256)
      ui_cube_level "${r}"; lr="${UI_L}"
      ui_cube_level "${g}"; lg="${UI_L}"
      ui_cube_level "${b}"; lb="${UI_L}"
      printf -v "${__var}" '\033[%d;5;%dm' "${layer}" "$(( 16 + 36 * lr + 6 * lg + lb ))" ;;
    16)
      ui_nearest16 "${r}" "${g}" "${b}"
      if [[ "${layer}" == "48" ]]; then
        printf -v "${__var}" '\033[%dm' "$(( UI_N16 + 10 ))"
      else
        printf -v "${__var}" '\033[%dm' "${UI_N16}"
      fi ;;
    *) printf -v "${__var}" '%s' '' ;;
  esac
}

ui_grad_rgb() {
  local pos="$1" nseg seg f
  nseg=$(( ${#UI_SR[@]} - 1 ))
  seg=$(( pos * nseg / 1000 ))
  if (( seg >= nseg )); then seg=$(( nseg - 1 )); fi
  f=$(( pos * nseg - seg * 1000 ))
  UI_R=$(( UI_SR[seg] + (UI_SR[seg + 1] - UI_SR[seg]) * f / 1000 ))
  UI_G=$(( UI_SG[seg] + (UI_SG[seg + 1] - UI_SG[seg]) * f / 1000 ))
  UI_B=$(( UI_SB[seg] + (UI_SB[seg + 1] - UI_SB[seg]) * f / 1000 ))
}

ui_init() {
  UI_MODE="$(ui_color_mode)"
  if [[ "${UI_MODE}" == "none" ]]; then UI_NC=""; UI_BOLD=""; else UI_NC=$'\033[0m'; UI_BOLD=$'\033[1m'; fi
  ui_color_to UI_LABEL 128 146 178
  ui_color_to UI_VAL 236 242 255
  ui_color_to UI_MUTED 88 100 128
  ui_color_to UI_OK 0 230 118
  ui_color_to UI_WARN 255 196 0
  ui_color_to UI_BAD 255 82 82
  ui_color_to UI_ACC 0 229 255
  ui_color_to UI_ACC2 190 110 255
  ui_color_to UI_INK 12 14 32
  if [[ "${UI_MODE}" == "16" ]]; then UI_INK=$'\033[30m'; fi
  UI_GRAD_KEY=""
  return 0
}

ui_prepare() {
  local bw="$1" i pos key
  if (( bw < 12 )); then bw=12; fi
  if [[ -z "${UI_MODE}" ]]; then ui_init; fi
  UI_BW="${bw}"
  key="${UI_MODE}:${bw}"
  [[ "${UI_GRAD_KEY}" == "${key}" ]] && return 0
  UI_GRAD=(); UI_GRAD_BG=()
  for ((i=0; i<bw; i++)); do
    pos=$(( i * 1000 / (bw - 1) ))
    ui_grad_rgb "${pos}"
    ui_color_to "UI_GRAD[${i}]" "${UI_R}" "${UI_G}" "${UI_B}"
    ui_color_to "UI_GRAD_BG[${i}]" "${UI_R}" "${UI_G}" "${UI_B}" 48
  done
  UI_GRAD_KEY="${key}"
  return 0
}

ui_width() {
  local LC_ALL=C s="$1" re=$'\033''\[[0-9;]*m' cont
  while [[ "${s}" =~ ${re} ]]; do s="${s//"${BASH_REMATCH[0]}"/}"; done
  cont="${s//[^$'\x80'-$'\xbf']/}"
  UI_W=$(( ${#s} - ${#cont} ))
}

ui_pad() {
  local n="$1"
  if (( n < 0 )); then n=0; fi
  printf -v UI_TMP '%*s' "${n}" ''
}

# --- gaya kotak (lebar 51, sudut ╭╮╰╯, gradasi cyan->pink) ---
W=48
g_top() {
  local title="${1:-}" i out tcol tlen=0
  ui_prepare "$(( W + 2 ))"
  out=" ${UI_GRAD[0]}╭"
  if [[ -n "${title}" ]]; then
    local seg=" ${title} "; tlen=${#seg}; tcol=2
    for ((i=1; i<=W; i++)); do
      if (( i >= tcol && i < tcol + tlen )); then
        out+="${UI_GRAD[i]}${UI_BOLD}${seg:i-tcol:1}${UI_NC}"
      else
        out+="${UI_GRAD[i]}─"
      fi
    done
  else
    for ((i=1; i<=W; i++)); do out+="${UI_GRAD[i]}─"; done
  fi
  out+="${UI_GRAD[W+1]}╮${UI_NC}"
  printf '%s\n' "${out}"
}
g_bot() {
  local i out
  ui_prepare "$(( W + 2 ))"
  out=" ${UI_GRAD[0]}╰"
  for ((i=1; i<=W; i++)); do out+="${UI_GRAD[i]}─"; done
  out+="${UI_GRAD[W+1]}╯${UI_NC}"
  printf '%s\n' "${out}"
}
g_sep() {
  local i out
  ui_prepare "$(( W + 2 ))"
  out=" ${UI_GRAD[0]}├"
  for ((i=1; i<=W; i++)); do out+="${UI_GRAD[i]}─"; done
  out+="${UI_GRAD[W+1]}┤${UI_NC}"
  printf '%s\n' "${out}"
}
# potong teks supaya lebar tampak tidak melebihi max (ANSI-aware)
ui_crop() {  # $1 teks, $2 max -> UI_OUT
  local max="$2" s="$1"
  ui_width "$s"
  if (( UI_W <= max )); then UI_OUT="$s"; return 0; fi
  s="$(printf '%s' "$s" | sed 's/\x1b\[[0-9;]*m//g')"
  # potong per KARAKTER (bukan byte) supaya karakter UTF-8 seperti ─ aman
  local LC_ALL=C.UTF-8
  if (( ${#s} > max )); then
    if (( max > 2 )); then UI_OUT="${s:0:max-2}.."; else UI_OUT="${s:0:max}"; fi
  else
    UI_OUT="$s"
  fi
}

g_box() {
  local content ui_prepare_dummy pad
  ui_prepare "$(( W + 2 ))"
  ui_crop "${1# }" $(( W - 2 ))
  content="${UI_OUT}"
  ui_width " ${content} "
  pad=$(( W - UI_W ))
  (( pad < 0 )) && pad=0
  ui_pad "${pad}"
  printf ' %s│%s %s %s%s│%s\n' "${UI_GRAD[0]}" "${UI_NC}" "${content}" "${UI_TMP}" "${UI_GRAD[W+1]}" "${UI_NC}"
}
g_box_center() {
  local content left right
  ui_prepare "$(( W + 2 ))"
  ui_crop "${1# }" $(( W - 2 ))
  content="${UI_OUT}"
  ui_width " ${content} "
  left=$(( (W - UI_W) / 2 ))
  (( left < 0 )) && left=0
  right=$(( W - UI_W - left ))
  (( right < 0 )) && right=0
  ui_pad "${left}"; local lpad="${UI_TMP}"
  ui_pad "${right}"; local rpad="${UI_TMP}"
  printf ' %s│%s%s %s %s%s│%s\n' "${UI_GRAD[0]}" "${UI_NC}" "${lpad}" "${content}" "${rpad}" "${UI_GRAD[W+1]}" "${UI_NC}"
}
# baris "LABEL : nilai" rata kolom; $1 label, $2 nilai, $3 lebar label,
# $4 indeks row_ink (opsional), $5 total row_ink (opsional)
kv_box() {
  local lab
  local w="${3:-9}"
  printf -v lab "%-${w}s" "$1"
  if [[ -n "${4:-}" ]]; then row_ink "$4" "${5:-1}"; fi
  g_box " ${UI_LABEL}${lab}${UI_NC}${UI_MUTED}:${UI_NC} ${UI_TXT}${2}${UI_NC}"
}

row_ink() {
  local idx="$1" total="$2" pos r g b
  (( total < 2 )) && total=2
  pos=$(( idx * 1000 / (total - 1) ))
  ui_grad_rgb "${pos}"
  r=$(( UI_R + (255 - UI_R) * 62 / 100 ))
  g=$(( UI_G + (255 - UI_G) * 62 / 100 ))
  b=$(( UI_B + (255 - UI_B) * 62 / 100 ))
  ui_color_to UI_TXT "${r}" "${g}" "${b}"
}
g_rule_footer() {
  # garis 51 kolom: spasi + 49 ─ + spasi (sejajar bingkai kotak W=48)
  local i out
  ui_prepare "$(( W + 2 ))"
  out=" ${UI_GRAD[0]}─"
  for ((i=2; i<=W+1; i++)); do out+="${UI_GRAD[i]}─"; done
  out+=" ${UI_NC}"
  printf '%s\n' "${out}"
}
ui_init

apt install figlet -y
apt install curl
apt install at
IP=$( curl -sS ipv4.icanhazip.com )
clear
ui_prepare "$(( 48 + 2 ))"
g_top
row_ink 0 3
g_box_center "${UI_TXT}${UI_BOLD}AUTOSCRIPT PREMIUM${UI_NC}"
row_ink 1 3
g_box_center "${UI_MUTED}installer${UI_NC} ${UI_MUTED}•${UI_NC} ${UI_VAL}v2.4-tokovpn${UI_NC}"
g_sep
g_box " ${UI_LABEL}Developer ${UI_NC}${UI_MUTED}:${UI_NC} ${UI_VAL}${UI_BOLD}Gemilang Kinasih | ${UI_OK}Latest Edition${UI_NC}"
g_box " ${UI_LABEL}Copyright ${UI_NC}${UI_MUTED}:${UI_NC} ${UI_VAL}(C) $(date +%Y)${UI_NC}"
g_box " ${UI_LABEL}OS Support${UI_NC}${UI_MUTED}:${UI_NC} ${UI_VAL}Debian & Ubuntu${UI_NC}"
g_bot
printf '\n'

if [[ $( uname -m | awk '{print $1}' ) == "x86_64" ]]; then
    printf ' %s✓%s Supports your OS ( %s%s%s )\n' "${UI_OK}" "${UI_NC}" "${UI_OK}" "$( uname -m )" "${UI_NC}"
else
    printf ' %s✗ Does not Support your OS ( %s%s%s )%s\n' "${UI_WARN}" "${UI_WARN}" "$( uname -m )" "${UI_NC}"
    exit 1
fi

_osid=$(cat /etc/os-release | grep -w ID | head -n1 | sed 's/=//g' | sed 's/"//g' | sed 's/ID//g')
_ospretty=$(cat /etc/os-release | grep -w PRETTY_NAME | head -n1 | sed 's/=//g' | sed 's/"//g' | sed 's/PRETTY_NAME//g')
if [[ "$_osid" == "ubuntu" || "$_osid" == "debian" ]]; then
    printf ' %s✓%s Supports your OS ( %s%s%s )\n' "${UI_OK}" "${UI_NC}" "${UI_OK}" "${_ospretty}" "${UI_NC}"
else
    printf ' %s✗ Does not Support your OS ( %s%s%s )%s\n' "${UI_BAD}" "${UI_WARN}" "${_ospretty}" "${UI_NC}"
    exit 1
fi

if [[ $IP == "" ]]; then
    print_error "IP Address ( Not Detected )"
else
    printf ' %s✓%s IP Address ( %s%s%s )\n' "${UI_OK}" "${UI_NC}" "${UI_OK}" "$IP" "${UI_NC}"
fi

g_rule_footer
printf ' %s▸%s %sInstallation starts in 3 seconds...%s\n\n' "${UI_ACC}" "${UI_NC}" "${UI_MUTED}" "${UI_NC}"
sleep 3

if [ "${EUID}" -ne 0 ]; then
		echo "Need root permission for script installation"
		exit 1
fi

if [ "$(systemd-detect-virt)" == "openvz" ]; then
		echo "OpenVZ is not supported"
		exit 1
fi

MYIP=$(curl -sS ipv4.icanhazip.com)
apt install ruby -y
gem install lolcat
apt install wondershaper -y

REPO="https://raw.githubusercontent.com/gemilangkinasih/autoscript/main/"
start=$(date +%s)

# ==================== LOG & KONFIRMASI ERROR ===============================
# Model: output perintah TETAP tampil di layar (tidak ada yang disembunyikan).
# Setiap langkah juga menyalin outputnya ke /root/install.log memakai
#   perintah 2>&1 | tee -a LOG
# sehingga tidak ada rekursi (tidak mengubah stdout global).
# Bila langkah gagal: potongan log dibungkus kotak, user diminta Enter / q.
SETUP_LOG="/root/install.log"
STEP_NAME=""
STEP_FAILED=0
STEP_START=0
STEP_TMP="/tmp/sc-step.$$"

log_open() {
  STEP_NAME="$1"
  STEP_FAILED=0
  printf '\n===== [%s] %s =====\n' "$(date '+%F %T')" "${STEP_NAME}" >> "${SETUP_LOG}"
  STEP_START=$(( $(wc -l < "${SETUP_LOG}" 2>/dev/null || echo 0) + 1 ))
}

# tulis kepala log: waktu, host, OS, kernel, arsitektur, IP, domain
log_header() {
  # rotasi: log run sebelumnya disimpan sebagai install.log.1
  [ -s "${SETUP_LOG}" ] && mv -f "${SETUP_LOG}" "${SETUP_LOG}.1" 2>/dev/null
  : > "${SETUP_LOG}"
  # header cuma informasi -> matikan trap ERR selama menulis (domain/xray
  # belum ada di titik ini; cat/grep yang gagal bukan kegagalan instalasi)
  local _et
  _et="$(trap -p ERR)"
  trap - ERR
  {
    printf '========== AUTOSCRIPT INSTALL LOG ==========\n'
    printf 'Start    : %s\n' "$(date '+%F %T %Z' 2>/dev/null || echo '-')"
    printf 'Host     : %s\n' "$(hostname 2>/dev/null || echo '-')"
    printf 'OS       : %s\n' "${OS_Name:-$(grep -w PRETTY_NAME /etc/os-release 2>/dev/null | head -1 | cut -d= -f2- | tr -d '"' || true)}"
    printf 'Kernel   : %s\n' "${Kernel:-$(uname -r 2>/dev/null || true)}"
    printf 'Arch     : %s\n' "${Arch:-$(uname -m 2>/dev/null || true)}"
    printf 'IP       : %s\n' "${IP:-$(curl -sS ipv4.icanhazip.com 2>/dev/null || true)}"
    printf 'Domain   : %s\n' "${domain:-$(cat /etc/xray/domain 2>/dev/null || true)}"
    printf 'Timezone : Asia/Jakarta\n'
    printf '============================================\n'
  } >> "${SETUP_LOG}"
  [ -n "${_et}" ] && eval "${_et}"
  RUN_START=$(( $(wc -l < "${SETUP_LOG}" 2>/dev/null || echo 0) + 1 ))
}

# isi ulang baris Domain di header log setelah domain diketahui (set_domain)
log_set_domain() {
  local d="${1:-}"
  [ -z "${d}" ] && [ -r /etc/xray/domain ] && d="$(cat /etc/xray/domain 2>/dev/null || true)"
  [ -z "${d}" ] && return 0
  local _et
  _et="$(trap -p ERR)"
  trap - ERR
  sed -i "s|^Domain   :.*|Domain   : ${d}|" "${SETUP_LOG}" 2>/dev/null || true
  [ -n "${_et}" ] && eval "${_et}"
  return 0
}

log_fail() {
  [[ "${STEP_FAILED}" == "1" ]] && return 0
  STEP_FAILED=1
  printf '[GAGAL] %s%s\n' "${STEP_NAME}" "${1:+: $1}" >> "${SETUP_LOG}"
}

# perintah yang outputnya dicatat ke log sekaligus tampil
run_log() {  # $1.. = perintah
  local _rc _etrapped
  _etrapped="$(trap -p ERR)"
  trap - ERR
  "$@" 2>&1 | tee -a "${SETUP_LOG}"
  _rc=${PIPESTATUS[0]}
  [ -n "${_etrapped}" ] && eval "${_etrapped}"
  return "${_rc}"
}

# jalankan satu langkah: output tetap tampil DAN tercatat ke log
run_step() {  # $1 = nama, $2 = fungsi, sisa = argumen
  local name="$1"; shift
  local fn="$1"; shift
  STEP_NAME="${name}"
  STEP_FAILED=0
  STEP_START=$(( $(wc -l < "${SETUP_LOG}" 2>/dev/null || echo 0) + 1 ))
  LOG_PIPE=1 "$fn" "$@" 2>&1 | tee -a "${SETUP_LOG}"
  local rc=${PIPESTATUS[0]} bad=0
  # catatan: fungsi berjalan di subshell (karena pipe), jadi STEP_FAILED di
  # dalamnya tidak terbaca di sini -> status gagal dibaca dari log langkah ini.
  if tail -n +"${STEP_START}" "${SETUP_LOG}" 2>/dev/null | grep -q '^\[GAGAL\]'; then
    bad=1
  elif (( rc != 0 )); then
    bad=1
    printf '[GAGAL] %s (exit %s)\n' "${name}" "${rc}" >> "${SETUP_LOG}"
  fi
  if (( bad )); then
    STEP_FAILED=1
    log_show_error 25 "${name}"
  else
    printf '[OK] %s\n' "${STEP_NAME}" >> "${SETUP_LOG}"
  fi
  return 0
}

log_show_error() {
  local tail_lines="${1:-25}" name="$2" l
  [[ "${STEP_FAILED}" == "1" ]] || return 0

  # non-TTY: ringkas saja (kotak berpotensi masuk log kalau dipipe)
  if [[ ! -t 1 ]]; then
    printf '✗ %s GAGAL (log: %s)\n' "${name:-${STEP_NAME}}" "${SETUP_LOG}"
    return 0
  fi

  ui_prepare "$(( W + 2 ))"
  g_top "LOG ERROR"
  row_ink 0 1
  g_box " ${UI_BAD}${UI_BOLD}✗ ${name:-${STEP_NAME}} gagal${UI_NC}"
  g_sep
  local _n=0 _body
  # bersihkan: kode warna, penanda langkah, dan baris dekoratif dari skrip
  # lain (mis. garis ───── dari bbr.sh yang lebarnya beda -> bikin kotak
  # tidak lurus). Spasi depan/belakang juga dirapikan.
  _body="$(tail -n +"${STEP_START}" "${SETUP_LOG}" 2>/dev/null \
    | sed -e 's/\x1b\[[0-9;]*m//g' \
          -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' \
    | grep -v -e '^$' \
            -e '^=====' -e '^\[GAGAL\]' -e '^\[OK\]' \
            -e '^[▸✓✗]' \
    | tail -n "${tail_lines}")"
  if [[ -n "${_body//[[:space:]]/}" ]]; then
    while IFS= read -r l; do
      [[ -z "${l//[[:space:]]/}" ]] && continue
      # buang garis dekoratif dari skrip lain (────, ====, ----, dll)
      case "${l}" in
        *[!─=*~._-]*) ;;   # ada karakter lain -> tampilkan
        *) continue ;;      # hanya simbol dekoratif -> lewati
      esac
      ui_crop "${l}" 45
      g_box " ${UI_MUTED}${UI_OUT}${UI_NC}"
      (( ++_n >= tail_lines )) && break
    done <<< "${_body}"
  else
    g_box " ${UI_MUTED}(tidak ada keluaran)${UI_NC}"
  fi
  g_sep
  g_box " ${UI_LABEL}log lengkap${UI_NC}${UI_MUTED}:${UI_NC} ${UI_VAL}${SETUP_LOG}${UI_NC}"
  g_sep
  g_box " ${UI_ACC}▸${UI_NC} ${UI_MUTED}Enter${UI_NC} ${UI_MUTED}=${UI_NC} ${UI_VAL}lanjut${UI_NC}   ${UI_MUTED}q${UI_NC} ${UI_MUTED}=${UI_NC} ${UI_BAD}berhenti${UI_NC}"
  g_bot
  printf ' %s›%s ' "${UI_ACC}" "${UI_NC}"
  local ans=""
  read -r ans || ans=""
  if [[ "${ans,,}" == "q" ]]; then
    printf '\n %s✗%s %sBerhenti. Periksa log: %s%s%s\n' \
      "${UI_BAD}" "${UI_NC}" "${UI_MUTED}" "${UI_VAL}" "${SETUP_LOG}" "${UI_NC}"
    exit 1
  fi
}

# --- tampilkan error yang terjadi (tidak menghentikan script) ---
set -o errtrace
trap 'sc_err=$?; if (( sc_err != 0 )); then printf " %s✗%s %s%s%s (baris %s, exit %s)\n" "${UI_BAD}" "${UI_NC}" "${UI_MUTED}" "${BASH_COMMAND}" "${UI_NC}" "${LINENO}" "${sc_err}" >&2; log_fail "${BASH_COMMAND} (baris ${LINENO}, exit ${sc_err})"; fi' ERR

# durasi saja (tanpa label) -> dipakai di kotak finish_install
function secs_to_human() {
  printf '%s hours %s minute(s) %s seconds' "$(( ${1} / 3600 ))" "$(( (${1} / 60) % 60 ))" "$(( ${1} % 60 ))"
}

# ringkasan hasil: berapa langkah sukses/gagal (dibaca dari log)
function install_summary() {
  local from="${RUN_START:-1}" total=0 bad=0 ok=0
  # grep -c mengembalikan exit 1 kalau 0 baris -> jangan sampai trap ERR ikut
  # mencatatnya sebagai kegagalan langkah
  total="$( { tail -n +"${from}" "${SETUP_LOG}" 2>/dev/null | grep -c '^===== \['; } || true )"
  bad="$( { tail -n +"${from}" "${SETUP_LOG}" 2>/dev/null | grep -c '^\[GAGAL\]'; } || true )"
  ok=$(( total - bad ))
  (( ok < 0 )) && ok=0
  printf '%s langkah, %s ok, %s gagal' "${total}" "${ok}" "${bad}"
}

function print_install() {
  log_open "$1"
  [[ "${LOG_PIPE:-0}" == "1" ]] || printf '%s\n' " ▸ $1" >> "${SETUP_LOG}"
  printf ' %s▸%s %s%s%s\n' "${UI_ACC}" "${UI_NC}" "${UI_VAL}${UI_BOLD}" "$1" "${UI_NC}"
}

function print_error() {
  log_fail "$1"
  printf ' %s✗%s %s%s%s\n' "${UI_BAD}" "${UI_NC}" "${UI_BAD}" "$1" "${UI_NC}"
}

function print_success() {
  if [[ "${STEP_FAILED}" == "1" ]]; then
    printf ' %s✗%s %s%s GAGAL%s\n' "${UI_BAD}" "${UI_NC}" "${UI_BAD}" "$1" "${UI_NC}"
    # run_step juga akan menampilkan; hindari dobel saat di dalam pipeline
    [[ "${LOG_PIPE:-0}" == "1" ]] || log_show_error 25 "$1"
  else
    printf ' %s✓%s %s%s Success%s\n' "${UI_OK}" "${UI_NC}" "${UI_OK}" "$1" "${UI_NC}"
  fi
}

# spinner untuk perintah senyap (debconf/chrony): keluaran dicatat ke log,
# tidak dibuang
spin() {  # $1 teks, $2 detik, $3.. perintah
  local text="$1"; shift 2
  printf ' %s⠿%s %s%s%s\n' "${UI_ACC}" "${UI_NC}" "${UI_MUTED}" "${text}" "${UI_NC}"
  # kembalikan exit code ke pemanggil; pemanggil boleh '|| true' untuk
  # perintah opsional (chronyd sering gagal bila NTP tidak terjangkau)
  run_log "$@"
}

function prepare_system() {
print_install "Create Direktori Xray"
mkdir -p /etc/xray
curl -s ipv4.icanhazip.com > /etc/xray/ipvps
touch /etc/xray/domain
mkdir -p /var/log/xray
touch /var/log/xray/access.log /var/log/xray/error.log
# file dibuat dulu, baru chown/chmod -> user service (www-data) bisa menulis
chown -R www-data:www-data /var/log/xray
chmod 755 /var/log/xray
chmod 644 /var/log/xray/access.log /var/log/xray/error.log
mkdir -p /var/lib/kyt
tanggal=`date -d "0 days" +"%d-%m-%Y - %X" `
OS_Name=$( cat /etc/os-release | grep -w PRETTY_NAME | head -n1 | sed 's/PRETTY_NAME//g' | sed 's/=//g' | sed 's/"//g' )
Kernel=$( uname -r )
Arch=$( uname -m )
IP=$( curl -s ipv4.icanhazip.com )
timedatectl set-timezone Asia/Jakarta
cat > /etc/sysctl.d/99-disable-ipv6.conf << EOF
net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1
net.ipv6.conf.lo.disable_ipv6 = 1
EOF
sysctl -p /etc/sysctl.d/99-disable-ipv6.conf
echo iptables-persistent iptables-persistent/autosave_v4 boolean true | debconf-set-selections
echo iptables-persistent iptables-persistent/autosave_v6 boolean true | debconf-set-selections
ui_prepare "$(( 48 + 2 ))"
g_top "SYSTEM"
kv_box "OS"       "${OS_Name}"     9 0 5
kv_box "Kernel"   "${Kernel}"      9 1 5
kv_box "Arch"     "${Arch}"        9 2 5
kv_box "IP"       "${IP}"          9 3 5
kv_box "Timezone" "Asia/Jakarta"   9 4 5
g_bot
printf '\n'
print_success "Create Direktori Xray"
}

function install_nginx_package() {
    local policy_file="/usr/sbin/policy-rc.d"

    if [[ -e "$policy_file" ]]; then
        apt-get install -y nginx
        return $?
    fi

    (
        trap 'rm -f "$policy_file"' EXIT
        cat > "$policy_file" <<'EOF' || exit 1
#!/bin/sh
case "$1" in
    nginx|nginx.service) exit 101 ;;
esac
exit 0
EOF
        chmod 755 "$policy_file" || exit 1
        apt-get install -y nginx
    )
}

function install_nginx() {
    local os_id
    local os_name
    os_id=$(grep -w ID /etc/os-release | cut -d'=' -f2 | tr -d '"')
    os_name=$(grep -w PRETTY_NAME /etc/os-release | cut -d'=' -f2 | tr -d '"')

    if [[ "$os_id" == "ubuntu" || "$os_id" == "debian" ]]; then
        print_install "Setup nginx For OS Is $os_name"
        install_nginx_package
    else
        print_error "Your OS ($os_name) is not supported."
    fi
}

function install_haproxy() {
OS_ID=$(grep -w ID /etc/os-release | cut -d'=' -f2 | tr -d '"')
OS_NAME=$(grep -w PRETTY_NAME /etc/os-release | cut -d'=' -f2 | tr -d '"')

if [[ "$OS_ID" == "ubuntu" ]]; then
print_install "Setup Haproxy For $OS_NAME"
sudo apt update
sudo apt install haproxy -y
rm -rf /usr/sbin/haproxy
wget -O /usr/sbin/haproxy "https://raw.githubusercontent.com/gemilangkinasih/autoscript/main/files/haproxy"
chmod +x /usr/sbin/haproxy

LIBLUA_DEB="liblua5.3-0_5.3.3-1.1ubuntu2_amd64.deb"
LIBLUA_URL="http://archive.ubuntu.com/ubuntu/pool/main/l/lua5.3/$LIBLUA_DEB"

if ! dpkg -s liblua5.3-0 &>/dev/null; then
[ ! -f "$LIBLUA_DEB" ] && wget "$LIBLUA_URL"
sudo dpkg -i "$LIBLUA_DEB"
rm -rf "$LIBLUA_DEB"
fi

LIBSSL_DEB="libssl1.1_1.1.1f-1ubuntu2_amd64.deb"
LIBSSL_URL="http://archive.ubuntu.com/ubuntu/pool/main/o/openssl/$LIBSSL_DEB"

if ! dpkg -s libssl1.1 &>/dev/null; then
[ ! -f "$LIBSSL_DEB" ] && wget "$LIBSSL_URL"
sudo dpkg -i "$LIBSSL_DEB"
rm -rf "$LIBSSL_DEB"
fi

LIBPCRE_DEB="libpcre3_8.39-12ubuntu0.1_amd64.deb"
LIBPCRE_URL="http://archive.ubuntu.com/ubuntu/pool/main/p/pcre3/$LIBPCRE_DEB"

if ! dpkg -s libpcre3 &>/dev/null; then
[ ! -f "$LIBPCRE_DEB" ] && wget "$LIBPCRE_URL"
sudo dpkg -i "$LIBPCRE_DEB"
rm -rf "$LIBPCRE_DEB"
fi

sudo ldconfig
print_success "Haproxy For OS $OS_NAME"

elif [[ "$OS_ID" == "debian" ]]; then
print_install "Setup Haproxy For $OS_NAME"
sudo apt update
sudo apt install haproxy -y
rm -rf /usr/sbin/haproxy
wget -O /usr/sbin/haproxy "https://raw.githubusercontent.com/gemilangkinasih/autoscript/main/files/haproxy"
chmod +x /usr/sbin/haproxy

LIBLUA_DEB="liblua5.3-0_5.3.6-1+deb11u1_amd64.deb"
LIBLUA_URL="http://archive.debian.org/debian/pool/main/l/lua5.3/$LIBLUA_DEB"

if ! dpkg -s liblua5.3-0 &>/dev/null; then
[ ! -f "$LIBLUA_DEB" ] && wget "$LIBLUA_URL"
sudo dpkg -i "$LIBLUA_DEB"
rm -rf "$LIBLUA_DEB"
fi

LIBSSL_DEB="libssl1.1_1.1.1n-0+deb10u6_amd64.deb"
LIBSSL_URL="http://archive.debian.org/debian-security/pool/updates/main/o/openssl/$LIBSSL_DEB"

if ! dpkg -s libssl1.1 &>/dev/null; then
[ ! -f "$LIBSSL_DEB" ] && wget "$LIBSSL_URL"
sudo dpkg -i "$LIBSSL_DEB"
rm -rf "$LIBSSL_DEB"
fi

LIBPCRE_DEB="libpcre3_8.39-12_amd64.deb"
LIBPCRE_URL="http://archive.debian.org/debian/pool/main/p/pcre3/$LIBPCRE_DEB"

if ! dpkg -s libpcre3 &>/dev/null; then
[ ! -f "$LIBPCRE_DEB" ] && wget "$LIBPCRE_URL"
sudo dpkg -i "$LIBPCRE_DEB"
rm -rf "$LIBPCRE_DEB"
fi

sudo ldconfig
print_success "Haproxy For OS $OS_NAME"
else
print_error "Your OS ($OS_NAME) is not supported."
exit 0
fi
}

function configure_debconf() {
print_install "Settings Debconf Configurations"
export DEBIAN_FRONTEND=noninteractive
spin "debconf + iptables-persistent" 1 true
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/layout select English"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/variant select English"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/optionscode string"
debconf-set-selections <<<"console-setup console-setup/charmap47 select UTF-8"
debconf-set-selections <<<"console-setup console-setup/codeset47 select Guess optimal character set"
debconf-set-selections <<<"dropbear dropbear/enable_syslog boolean true"
debconf-set-selections <<<"cryptsetup cryptsetup/confirm boolean true"
debconf-set-selections <<<"cryptsetup cryptsetup/compat boolean true"
echo iptables-persistent iptables-persistent/autosave_v4 boolean true | debconf-set-selections
echo iptables-persistent iptables-persistent/autosave_v6 boolean true | debconf-set-selections
print_success "Debconf Configurations Settings Successfully"
}

function install_packages() {
print_install "Install Required Packages"
apt update -y
apt install sudo -y
sudo apt-get clean all
apt install -y debconf-utils
apt install p7zip-full at -y
apt-get remove --purge ufw firewalld -y
apt-get remove --purge exim4 -y
apt-get autoremove -y
apt install -y --no-install-recommends software-properties-common
echo iptables-persistent iptables-persistent/autosave_v4 boolean true | debconf-set-selections
echo iptables-persistent iptables-persistent/autosave_v6 boolean true | debconf-set-selections
sudo DEBIAN_FRONTEND=noninteractive apt-get -y install iptables iptables-persistent netfilter-persistent libxml-parser-perl squid screen curl jq bzip2 gzip coreutils zip unzip net-tools sed bc apt-transport-https build-essential dirmngr libxml-parser-perl lsof openvpn easy-rsa fail2ban tmux squid dropbear socat cron bash-completion ntpdate xz-utils apt-transport-https chrony pkg-config bison make git speedtest-cli p7zip-full zlib1g-dev python-is-python3 python3-pip build-essential nginx p7zip-full squid libcurl4-openssl-dev
sudo apt-get autoclean -y
sudo apt-get -y --purge remove unscd
sudo apt-get -y --purge remove samba*
sudo apt-get -y --purge remove bind9*
sudo apt-get -y remove sendmail*
apt autoremove -y
print_success "Install Required Packages"
}

function set_domain() {
    print_install "Install Subdomain Server"
    if [[ -n "${1:-}" ]]; then
        dom="$1"
        echo "$dom" > /root/scdomain
        echo "$dom" > /etc/xray/scdomain
        echo "$dom" > /etc/xray/domain
        echo "$dom" > /root/domain
        print_success "Install Subdomain Server"
        return
    fi

    g_top "DOMAIN"
    row_ink 0 1
    g_box " ${UI_TXT}▒█▀▀▄ ▒█▀▀▀█ ▒█▀▄▀█ ░█▀▀█ ▀█▀ ▒█▄░▒█ ░░ ▒█░▒█ ▒█▀▀█${UI_NC}"
    g_box " ${UI_TXT}▒█░▒█ ▒█░░▒█ ▒█▒█▒█ ▒█▄▄█ ▒█░ ▒█▒█▒█ ▀▀ ▒█░▒█ ▒█▄▄█${UI_NC}"
    g_box " ${UI_TXT}▒█▄▄▀ ▒█▄▄▄█ ▒█░░▒█ ▒█░▒█ ▄█▄ ▒█░░▀█ ░░ ░▀▄▄▀ ▒█░░░${UI_NC}"
    g_sep
    g_box " ${UI_LABEL}1. Use Your Domain${UI_NC} ${UI_MUTED}-${UI_NC} ${UI_VAL}Gunakan Domain Sendiri${UI_NC}"
    g_box " ${UI_LABEL}2. Use Domain Otomatis${UI_NC} ${UI_MUTED}-${UI_NC} ${UI_VAL}Gunakan Domain Otomatis${UI_NC}"
    g_bot
    printf '\n'

    while true; do
        read -rp "Input 1 or 2 / Pilih 1 atau 2 : " dns
        if [[ -z "$dns" ]]; then
            echo "Input kosong, harap pilih yang benar."
            continue
        fi

        if [[ "$dns" -eq 1 ]]; then
            while true; do
                read -rp "Enter Your Domain / masukan domain : " dom
                if [[ -z "$dom" ]]; then
                    echo "Domain tidak boleh kosong, masukkan domain yang valid."
                else
                    echo "$dom" > /root/scdomain 
                    echo "$dom" > /etc/xray/scdomain 
                    echo "$dom" > /etc/xray/domain 
                    echo "$dom" > /root/domain 
                    print_success "Install Subdomain Server"
                    break
                fi
            done
            break

        elif [[ "$dns" -eq 2 ]]; then
            apt install jq curl -y
            wget -O /root/cf "${REPO}files/cf"
            chmod +x /root/cf
            bash /root/cf
            print_success "Install Subdomain Server"
            break
        else
            echo "Input tidak valid, harap pilih 1 atau 2."
            continue 
        fi
    done
}


function set_ssl() {
print_install "Install SSL Subdomain Server"
rm -rf /etc/xray/xray.key
rm -rf /etc/xray/xray.crt
domain=$(cat /root/domain)
STOPWEBSERVER=$(lsof -i:80 | cut -d' ' -f1 | awk 'NR==2 {print $1}')
rm -rf /root/.acme.sh
mkdir /root/.acme.sh
if [[ -n "$STOPWEBSERVER" ]]; then
    systemctl stop "$STOPWEBSERVER"
fi
systemctl stop nginx
curl https://acme-install.netlify.app/acme.sh -o /root/.acme.sh/acme.sh
chmod +x /root/.acme.sh/acme.sh
/root/.acme.sh/acme.sh --upgrade --auto-upgrade
/root/.acme.sh/acme.sh --set-default-ca --server letsencrypt
/root/.acme.sh/acme.sh --issue -d $domain --standalone -k ec-384
~/.acme.sh/acme.sh --installcert -d $domain --fullchainpath /etc/xray/xray.crt --keypath /etc/xray/xray.key --ecc
chmod 777 /etc/xray/xray.key
print_success "Install SSL Subdomain Server"
}

function prepare_directories() {
rm -rf /etc/vmess/.vmess.db
rm -rf /etc/vless/.vless.db
rm -rf /etc/trojan/.trojan.db
rm -rf /etc/shadowsocks/.shadowsocks.db
rm -rf /etc/ssh/.ssh.db
rm -rf /etc/bot/.bot.db
rm -rf /etc/user-create/user.log
mkdir -p /etc/bot
mkdir -p /etc/xray
mkdir -p /usr/local/share/xray
mkdir -p /etc/vmess
mkdir -p /etc/vless
mkdir -p /etc/trojan
mkdir -p /etc/shadowsocks
mkdir -p /etc/ssh
mkdir -p /usr/bin/xray/
mkdir -p /var/log/xray/
mkdir -p /var/www/html
mkdir -p /etc/kyt/limit/vmess/ip
mkdir -p /etc/kyt/limit/vless/ip
mkdir -p /etc/kyt/limit/trojan/ip
mkdir -p /etc/kyt/limit/ssh/ip
mkdir -p /etc/limit/vmess
mkdir -p /etc/limit/vless
mkdir -p /etc/limit/trojan
mkdir -p /etc/limit/ssh
mkdir -p /etc/user-create
touch /etc/xray/domain
touch /var/log/xray/access.log
touch /var/log/xray/error.log
# izin log harus bisa ditulis user service (www-data) -> hindari xray exit 23
chown -R www-data:www-data /var/log/xray
chmod 755 /var/log/xray
chmod 644 /var/log/xray/access.log /var/log/xray/error.log
touch /etc/vmess/.vmess.db
touch /etc/vless/.vless.db
touch /etc/trojan/.trojan.db
touch /etc/shadowsocks/.shadowsocks.db
touch /etc/ssh/.ssh.db
touch /etc/bot/.bot.db
echo "& plughin Account" >> /etc/vmess/.vmess.db
echo "& plughin Account" >> /etc/vless/.vless.db
echo "& plughin Account" >> /etc/trojan/.trojan.db
echo "& plughin Account" >> /etc/shadowsocks/.shadowsocks.db
echo "& plughin Account" >> /etc/ssh/.ssh.db
echo "Database Log Create User Account" >> /etc/user-create/user.log
}

function install_xray() {
print_install "Install Xray"
domainSock_dir="/run/xray";! [ -d $domainSock_dir ] && mkdir  $domainSock_dir
chown www-data:www-data $domainSock_dir
latest_version="$(curl -s https://api.github.com/repos/XTLS/Xray-core/releases | grep tag_name | sed -E 's/.*"v(.*)".*/\1/' | head -n 1)"
# install-release.sh terbaru tidak menerima "-u <user>" (user xray dibuat sendiri)
if ! bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install --version "$latest_version"; then
  echo "[WARN] install-release.sh gagal, lanjut pakai binary dari repo"
fi
wget -O /etc/xray/config.json "${REPO}config/config.json"
systemctl stop xray 2>/dev/null || true
wget -O /usr/local/bin/xray "${REPO}files/xray"
chmod +x /usr/local/bin/xray
# izin log & runtime dir: kalau tidak, xray exit 23 (gagal buka access.log)
mkdir -p /var/log/xray /run/xray
touch /var/log/xray/access.log /var/log/xray/error.log
chown -R www-data:www-data /var/log/xray /run/xray
chmod 755 /var/log/xray /run/xray
chmod 644 /var/log/xray/access.log /var/log/xray/error.log
systemctl restart xray 2>/dev/null || true
wget -O /etc/systemd/system/runn.service "${REPO}files/runn.service"
print_success "Install Xray"

print_install "Install Package Configuration"
domain=$(cat /etc/xray/domain)
curl -s ipinfo.io/city > /etc/xray/city
curl -s ipinfo.io/org | cut -d " " -f 2-10 > /etc/xray/isp
wget -O /etc/haproxy/haproxy.cfg "${REPO}config/haproxy.cfg"
sed -i -e '$a\' /etc/haproxy/haproxy.cfg
wget -O /etc/nginx/conf.d/xray.conf "${REPO}config/xray.conf"
sed -i "s/xxx/${domain}/g" /etc/haproxy/haproxy.cfg
sed -i "s/xxx/${domain}/g" /etc/nginx/conf.d/xray.conf
curl ${REPO}config/nginx.conf > /etc/nginx/nginx.conf
cat /etc/xray/xray.crt /etc/xray/xray.key | tee /etc/haproxy/hap.pem
chmod +x /etc/systemd/system/runn.service
rm -rf /etc/systemd/system/xray.service.d

cat > /etc/systemd/system/xray.service << EOF
[Unit]
Description=Xray Service
Documentation=https://t.me/gemilangkinasih
After=network.target nss-lookup.target

[Service]
User=www-data
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
NoNewPrivileges=true
ExecStart=/usr/local/bin/xray run -config /etc/xray/config.json
Restart=on-failure
RestartPreventExitStatus=23
LimitNPROC=10000
LimitNOFILE=1000000

[Install]
WantedBy=multi-user.target
EOF
print_success "Install Package Configuration"
}

function configure_ssh() {
print_install "Install Password SSH"
wget -O /etc/pam.d/common-password "${REPO}files/password"
chmod +x /etc/pam.d/common-password
DEBIAN_FRONTEND=noninteractive dpkg-reconfigure keyboard-configuration
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/altgr select The default for the keyboard layout"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/compose select No compose key"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/ctrl_alt_bksp boolean false"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/layoutcode string de"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/layout select English"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/modelcode string pc105"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/model select Generic 105-key (Intl) PC"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/optionscode string"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/store_defaults_in_debconf_db boolean true"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/switch select No temporary switch"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/toggle select No toggling"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/unsupported_config_layout boolean true"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/unsupported_config_options boolean true"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/unsupported_layout boolean true"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/unsupported_options boolean true"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/variantcode string"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/variant select English"
debconf-set-selections <<<"keyboard-configuration keyboard-configuration/xkb-keymap select"

cd
cat > /etc/systemd/system/rc-local.service <<-END
[Unit]
Description=Rc Local Service
Documentation=https://t.me/gemilangkinasih
ConditionPathExists=/etc/rc.local

[Service]
Type=forking
ExecStart=/etc/rc.local start
TimeoutSec=0
StandardOutput=tty
RemainAfterExit=yes
SysVStartPriority=99

[Install]
WantedBy=multi-user.target
END

cat > /etc/rc.local <<-END
#!/bin/sh -e
# rc.local
# By default this script does nothing.
exit 0
END

chmod +x /etc/rc.local
systemctl enable rc-local
systemctl start rc-local.service

ln -fs /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
sed -i 's/AcceptEnv/#AcceptEnv/g' /etc/ssh/sshd_config
print_success "Install Password SSH"
}

function install_udp_limit() {
print_install "Install Service Limit IP & Quota"
wget -O /root/fv-tunnel ${REPO}config/fv-tunnel
chmod +x /root/fv-tunnel
bash /root/fv-tunnel
mkdir -p /usr/local/kyt/
wget -O /usr/local/kyt/udp-mini "${REPO}files/udp-mini"
chmod +x /usr/local/kyt/udp-mini
wget -O /etc/systemd/system/udp-mini-1.service "${REPO}files/udp-mini-1.service"
wget -O /etc/systemd/system/udp-mini-2.service "${REPO}files/udp-mini-2.service"
wget -O /etc/systemd/system/udp-mini-3.service "${REPO}files/udp-mini-3.service"
systemctl disable udp-mini-1
systemctl stop udp-mini-1
systemctl enable udp-mini-1
systemctl start udp-mini-1
systemctl disable udp-mini-2
systemctl stop udp-mini-2
systemctl enable udp-mini-2
systemctl start udp-mini-2
systemctl disable udp-mini-3
systemctl stop udp-mini-3
systemctl enable udp-mini-3
systemctl start udp-mini-3
print_success "Install Service Limit IP & Quota" 
}

function install_sshd() {
print_install "Install SSHD"
# pastikan paket server tersedia (image minimal kadang belum punya)
apt-get install -y openssh-server >/dev/null 2>&1 || true
# simpan konfigurasi asli sekali (untuk rollback bila sshd -t gagal)
if [ -f /etc/ssh/sshd_config ] && [ ! -f /etc/ssh/sshd_config.bak ]; then
  cp -f /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
fi
wget -O /etc/ssh/sshd_config "${REPO}files/sshd"
chmod 700 /etc/ssh/sshd_config
# validasi dulu: kalau konfigurasi tidak valid, jangan restart (bisa terkunci)
if /usr/sbin/sshd -t 2>/dev/null; then
  # Ubuntu 24 kadang tidak membuat alias sshd.service -> buat bila belum ada
  if [ ! -e /etc/systemd/system/sshd.service ] && [ -f /lib/systemd/system/ssh.service ]; then
    ln -sf /lib/systemd/system/ssh.service /etc/systemd/system/sshd.service
    systemctl daemon-reload
  fi
  systemctl enable ssh  >/dev/null 2>&1 || true
  systemctl enable sshd >/dev/null 2>&1 || true
  systemctl restart ssh 2>/dev/null || /etc/init.d/ssh restart || true
  /etc/init.d/ssh status 2>/dev/null || systemctl status ssh --no-pager -l || true
else
  echo "[WARN] sshd_config dari repo tidak lolos 'sshd -t'; pakai konfigurasi lama"
  [ -f /etc/ssh/sshd_config.bak ] && cp -f /etc/ssh/sshd_config.bak /etc/ssh/sshd_config
  systemctl restart ssh 2>/dev/null || true
fi
print_success "Install SSHD" 
}

function install_dropbear() {
print_install "Install Dropbear"
apt-get install dropbear -y
# banner diperlukan dropbear (-b /etc/kyt.txt); dulu baru dibuat di install_swap
wget -O /etc/kyt.txt "${REPO}files/issue.net"
chmod 644 /etc/kyt.txt
wget -O /etc/default/dropbear "${REPO}config/dropbear.conf"
chmod +x /etc/default/dropbear
wget -O /usr/sbin/dropbear "${REPO}files/dropbear"
chmod +x /usr/sbin/dropbear
/etc/init.d/dropbear restart || true
/etc/init.d/dropbear status || true
print_success "Install Dropbear"
}

function install_vnstat() {
print_install "Install Vnstat"
apt -y install vnstat
/etc/init.d/vnstat restart
apt -y install libsqlite3-dev
wget ${REPO}files/vnstat-2.6.tar.gz
tar zxvf vnstat-2.6.tar.gz
cd vnstat-2.6
./configure --prefix=/usr --sysconfdir=/etc && make && make install
cd
# NET sebelumnya tidak pernah diisi -> kosong
NET="$(ip -4 route show default 2>/dev/null | awk '/^default/ {for (i=1;i<=NF;i++) if ($i=="dev") {print $(i+1); exit}}')"
[ -z "$NET" ] && NET="eth0"
# vnstat 2.x tidak punya opsi -u; pakai --initdb bila tersedia
if vnstat --help 2>&1 | grep -q -- '--initdb'; then
  vnstat --initdb 2>/dev/null || true
elif command -v vnstatd >/dev/null 2>&1; then
  vnstatd --initdb 2>/dev/null || true
fi
sed -i "s|Interface \"eth0\"|Interface \"${NET}\"|g" /etc/vnstat.conf
chown vnstat:vnstat /var/lib/vnstat -R || true
systemctl enable vnstat
/etc/init.d/vnstat restart
/etc/init.d/vnstat status
rm -f /root/vnstat-2.6.tar.gz
rm -rf /root/vnstat-2.6
print_success "Install Vnstat"
}

function install_openvpn() {
print_install "Install OpenVPN"
wget ${REPO}files/openvpn &&  chmod +x openvpn && ./openvpn
/etc/init.d/openvpn restart
print_success "Install OpenVPN" 
}

function install_backup() {
print_install "Install Backup Server"
apt install rclone -y
printf "q\n" | rclone config
wget -O /root/.config/rclone/rclone.conf "${REPO}config/rclone.conf"
cd /bin
git clone  https://github.com/magnific0/wondershaper.git
cd wondershaper
sudo make install
cd
rm -rf wondershaper
rm -rf /usr/local/sbin/wondershaper
echo > /home/limit
apt install msmtp-mta ca-certificates bsd-mailx -y
cat > /etc/msmtprc << EOF
defaults
tls on
tls_starttls on
tls_trust_file /etc/ssl/certs/ca-certificates.crt
account default
host smtp.gmail.com
port 587
auth on
user teohazzam@gmail.com
from teohazzam@gmail.com
password ikoo rxjw dnzc mhxg
logfile ~/.msmtp.log
EOF
chown -R www-data:www-data /etc/msmtprc
wget -O /etc/ipserver "${REPO}files/ipserver"
chmod +x /etc/ipserver
bash /etc/ipserver
print_success "Install Backup Server" 
}

function install_swap() {
print_install "Install Swap 2 G"
gotop_latest="$(curl -s https://api.github.com/repos/xxxserxxx/gotop/releases | grep tag_name | sed -E 's/.*"v(.*)".*/\1/' | head -n 1)"
gotop_link="https://github.com/xxxserxxx/gotop/releases/download/v$gotop_latest/gotop_v"$gotop_latest"_linux_amd64.deb"
curl -sL "$gotop_link" -o /tmp/gotop.deb
dpkg -i /tmp/gotop.deb

dd if=/dev/zero of=/swapfile bs=1024 count=2097152
chown root:root /swapfile
chmod 0600 /swapfile
mkswap /swapfile
swapon /swapfile
sed -i '$ i\/swapfile swap swap defaults 0 0' /etc/fstab

spin "sinkronisasi waktu (chrony)" 2 chronyd -q 'server 0.id.pool.ntp.org iburst' || true
chronyc sourcestats -v || true
chronyc tracking -v || true

wget ${REPO}files/bbr.sh || true
if [ -f bbr.sh ]; then chmod +x bbr.sh && ./bbr.sh || true; fi
echo "Banner /etc/kyt.txt" >> /etc/ssh/sshd_config
sed -i 's@DROPBEAR_BANNER=""@DROPBEAR_BANNER="/etc/kyt.txt"@g' /etc/default/dropbear
[ -f /etc/kyt.txt ] || wget -O /etc/kyt.txt "${REPO}files/issue.net"
print_success "Install Swap 2 G" 
}

function install_ws_proxy() {
print_install "Install ePro WebSocket Proxy"
wget -O /usr/bin/ws "${REPO}files/ws"
wget -O /usr/bin/tun.conf "${REPO}config/tun.conf"
wget -O /etc/systemd/system/ws.service "${REPO}files/ws.service"
chmod +x /etc/systemd/system/ws.service
chmod +x /usr/bin/ws
chmod 644 /usr/bin/tun.conf
systemctl disable ws
systemctl stop ws
systemctl enable ws
systemctl start ws
systemctl restart ws
wget -O /usr/local/share/xray/geosite.dat "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat"
wget -O /usr/local/share/xray/geoip.dat "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat"
wget -O /usr/sbin/ftvpn "${REPO}files/ftvpn"
chmod +x /usr/sbin/ftvpn
netfilter-persistent save
netfilter-persistent reload

cd
apt autoclean -y
apt autoremove -y
print_success "Install ePro WebSocket Proxy" 
}

function install_udp_custom() {
print_install "Install UDP-Custom"
cd
mkdir -p /root/udp

echo "change to time GMT+7"
ln -fs /usr/share/zoneinfo/Asia/Jakarta /etc/localtime

echo downloading udp-custom
wget --show-progress --load-cookies /tmp/cookies.txt "https://docs.google.com/uc?export=download&confirm=$(wget --quiet --save-cookies /tmp/cookies.txt --keep-session-cookies --no-check-certificate 'https://docs.google.com/uc?export=download&id=1ixz82G_ruRBnEEp4vLPNF2KZ1k8UfrkV' -O- | sed -rn 's/.*confirm=([0-9A-Za-z_]+).*/\1\n/p')&id=1ixz82G_ruRBnEEp4vLPNF2KZ1k8UfrkV" -O /root/udp/udp-custom && rm -rf /tmp/cookies.txt
chmod +x /root/udp/udp-custom

echo downloading default config
wget --show-progress --load-cookies /tmp/cookies.txt "https://docs.google.com/uc?export=download&confirm=$(wget --quiet --save-cookies /tmp/cookies.txt --keep-session-cookies --no-check-certificate 'https://docs.google.com/uc?export=download&id=1klXTiKGUd2Cs5cBnH3eK2Q1w50Yx3jbf' -O- | sed -rn 's/.*confirm=([0-9A-Za-z_]+).*/\1\n/p')&id=1klXTiKGUd2Cs5cBnH3eK2Q1w50Yx3jbf" -O /root/udp/config.json && rm -rf /tmp/cookies.txt
chmod 644 /root/udp/config.json

if [ -z "$1" ]; then
cat > /etc/systemd/system/udp-custom.service << EOF
[Unit]
Description=UDP Custom Service
Documentation=https://t.me/gemilangkinasih

[Service]
User=root
Type=simple
ExecStart=/root/udp/udp-custom server
WorkingDirectory=/root/udp/
Restart=always
RestartSec=2s

[Install]
WantedBy=default.target
EOF
else

cat > /etc/systemd/system/udp-custom.service << EOF
[Unit]
Description=UDP Custom Service
Documentation=https://t.me/gemilangkinasih

[Service]
User=root
Type=simple
ExecStart=/root/udp/udp-custom server -exclude $1
WorkingDirectory=/root/udp/
Restart=always
RestartSec=2s

[Install]
WantedBy=default.target
EOF
fi

echo start service udp-custom
systemctl start udp-custom

echo enable service udp-custom
systemctl enable udp-custom
print_success "Install UDP-Custom"
}

function restart_service() {
print_install "Restarting All Service"
ui_prepare "$(( 48 + 2 ))"
g_top "SERVICE"
row_ink 0 2
g_box " ${UI_LABEL}restart${UI_NC} ${UI_MUTED}:${UI_NC} ${UI_TXT}nginx openvpn ssh dropbear vnstat${UI_NC}"
row_ink 1 2
g_box " ${UI_LABEL}restart${UI_NC} ${UI_MUTED}:${UI_NC} ${UI_TXT}haproxy cron xray ws udp-custom${UI_NC}"
g_bot
printf '\n'
/etc/init.d/nginx restart
/etc/init.d/openvpn restart
/etc/init.d/ssh restart
/etc/init.d/dropbear restart
/etc/init.d/vnstat restart
systemctl restart haproxy
/etc/init.d/cron restart
systemctl daemon-reload
systemctl start netfilter-persistent
systemctl enable --now nginx
systemctl enable --now xray
systemctl enable --now rc-local
systemctl enable --now dropbear
systemctl enable --now openvpn
systemctl enable --now cron
systemctl enable --now haproxy
systemctl enable --now netfilter-persistent
systemctl enable --now ws
systemctl enable --now udp-custom
history -c
echo "unset HISTFILE" >> /etc/profile

cd
rm -f /root/openvpn
rm -f /root/key.pem
rm -f /root/cert.pem
print_success "Restarting All Service"
}

function install_menu() {
print_install "Install Menu Packages"
wget ${REPO}menu/menu.zip
unzip menu.zip
chmod +x menu/*
mv menu/* /usr/local/sbin
rm -rf menu
rm -rf menu.zip
}

function configure_profile() {
clear
cat > /root/.profile << EOF
# ~/.profile: executed by Bourne-compatible login shells.
if [ "$BASH" ]; then
    if [ -f ~/.bashrc ]; then
        . ~/.bashrc
    fi
fi
mesg n || true
welcome
EOF

chmod 644 /root/.profile
cat > /etc/cron.d/xp <<-END
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
30 23 * * * root /usr/local/sbin/xp
END
	
cat > /etc/cron.d/dailyreboot <<-END
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
0 3 * * * root reboot
END

echo "*/1 * * * * root echo -n > /var/log/nginx/access.log" > /etc/cron.d/log.nginx
echo "*/1 * * * * root echo -n > /var/log/xray/access.log" >> /etc/cron.d/log.xray
service cron restart

echo "/bin/false" >> /etc/shells
echo "/usr/sbin/nologin" >> /etc/shells
print_success "Install Menu Packages"
}

function enable_service() {
print_install "Enable Service"
ui_prepare "$(( 48 + 2 ))"
g_top "ENABLE SERVICE"
row_ink 0 2
g_box " ${UI_OK}●${UI_NC} ${UI_TXT}netfilter-persistent rc-local cron${UI_NC}"
row_ink 1 2
g_box " ${UI_OK}●${UI_NC} ${UI_TXT}nginx xray haproxy${UI_NC}"
g_bot
printf '\n'
systemctl daemon-reload
systemctl start netfilter-persistent
systemctl enable --now rc-local
systemctl enable --now cron
systemctl enable --now netfilter-persistent
systemctl restart nginx
systemctl restart xray
systemctl restart cron
systemctl restart haproxy
print_success "Enable Service" 
}

function install() {
  # --- fase 1: siapkan sistem & paket
  run_step "Create Direktori Xray"        prepare_system
  run_step "Settings Debconf"             configure_debconf
  run_step "Install Required Packages"    install_packages

  # --- fase 2: web server & proxy
  run_step "Setup nginx"                  install_nginx
  run_step "Setup haproxy"                install_haproxy

  # --- fase 3: direktori, domain & sertifikat
  run_step "Prepare Directories"          prepare_directories
  run_step "Install Subdomain Server"     set_domain "${1:-}"
  log_set_domain "${1:-}"
  run_step "Install SSL Subdomain Server" set_ssl

  # --- fase 4: core service
  run_step "Install Xray"                 install_xray
  run_step "Install Password SSH"         configure_ssh
  run_step "Install SSHD"                 install_sshd
  run_step "Install Dropbear"             install_dropbear
  run_step "Install Vnstat"               install_vnstat
  run_step "Install OpenVPN"              install_openvpn

  # --- fase 5: tunnel, limit & utilitas
  run_step "Install Limit IP & Quota"     install_udp_limit
  run_step "Install Backup Server"        install_backup
  run_step "Install Swap 2 G"             install_swap
  run_step "Install ePro WebSocket"       install_ws_proxy
  run_step "Install UDP-Custom"           install_udp_custom

  # --- fase 6: menu, profil, service
  run_step "Install Menu Packages"        install_menu
  run_step "Install Profile & Cron"       configure_profile
  run_step "Enable Service"               enable_service

  # --- fase 7: restart layanan
  run_step "Restarting All Service"       restart_service

  # --- fase 8: bersih-bersih, ringkasan & reboot
  finish_install
}

function finish_install() {
rm -rf /root/menu
rm -rf /root/*.zip
rm -rf /root/*.sh
rm -f /root/domain
rm -f /root/scdomain
rm -f /root/nsdomain

clear
ui_prepare "$(( 48 + 2 ))"
local _dur _sum
_dur="$(secs_to_human "$(($(date +%s) - ${start}))")"
_sum="$(install_summary)"
g_top
row_ink 0 4
g_box_center "${UI_ACC2}${UI_BOLD}AUTOSCRIPT ${UI_VAL}v2.4-tokovpn${UI_NC}"
g_sep
kv_box "Duration " "${_dur}" 9 1 4
kv_box "Summary"  "${_sum}" 9 2 4
kv_box "Status "  "Script Successfull Installed" 9 3 4
g_sep
g_box_center "${UI_WARN}${UI_BOLD}Press Enter For Reboot${UI_NC}"
g_bot
g_rule_footer
printf '        %saccess all features %smenu %scommand%s\n' "${UI_WARN}" "${UI_OK}" "${UI_VAL}" "${UI_NC}"
g_rule_footer
printf '\n'
# catat ringkasan akhir ke log
{
  printf '===== [%s] FINISH =====\n' "$(date '+%F %T')"
  printf 'Install time : %s\n' "${_dur}"
  printf 'Summary      : %s\n' "${_sum}"
} >> "${SETUP_LOG}"
read -p "$( printf ' %s▸%s Tekan %s[ Enter ]%s untuk reboot (atau Ctrl+C untuk batal) ' "${UI_ACC}" "${UI_NC}" "${UI_WARN}" "${UI_NC}" )"
reboot
}


log_header
install "$@"

# --- akhir: beri kesempatan user membaca log / error ---
printf '\n %s▸%s %sTekan Enter untuk lanjut (atau selesai)...%s ' "${UI_ACC}" "${UI_NC}" "${UI_MUTED}" "${UI_NC}"
read -r _
