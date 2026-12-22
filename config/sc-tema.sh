#!/bin/bash
# ============================================================================
#  sc-tema.sh — KOTAK & WARNA BERSAMA untuk seluruh menu SC
#
#  Semua skrip menu cukup:  source /etc/sc-1forcr/tema.sh
#  lalu pakai fungsi: g_top, g_sep, g_bot, g_box, ui_* (lihat di bawah).
#  Tidak perlu salin-tempel mesin gradasi di tiap file.
#
#  Palet: gradasi cyan -> pink (sama dengan welcome/cekssh/cekvmess).
# ============================================================================
# shellcheck shell=bash

UI_MODE="${SC_UI_MODE:-}"
UI_NC=""; UI_BOLD=""
UI_LABEL=""; UI_VAL=""; UI_MUTED=""; UI_OK=""; UI_WARN=""; UI_BAD=""
UI_ACC=""; UI_ACC2=""; UI_INK=""; UI_TXT=""
UI_W=0; UI_L=0; UI_N16=37
UI_GRAD=(); UI_GRAD_BG=(); UI_GRAD_KEY=""

UI_SR=(0 41 150 255)
UI_SG=(229 121 70 64)
UI_SB=(255 255 255 170)
UI_16_CODE=(31 32 33 34 35 36 37 90 91 92 93 94 95 96 97)
UI_16_R=(205 0 205 0 205 0 229 127 255 0 255 92 255 0 255)
UI_16_G=(0 205 205 0 0 205 229 127 0 255 255 92 0 255 255)
UI_16_B=(0 0 0 238 205 205 229 127 0 0 0 255 255 255 255)

# lebar isi kotak default (tanpa 2 sudut). Bisa dioverride per skrip.
: "${SC_W:=58}"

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
  if [[ -n "${SC_FORCE_MODE:-}" ]]; then printf '%s' "${SC_FORCE_MODE}"; return 0; fi
  if [[ -r /etc/sc-1forcr/menu-color ]]; then
    forced="$(tr -cd 'a-z0-9' < /etc/sc-1forcr/menu-color 2>/dev/null || true)"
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
  if [[ "${UI_MODE}" == "none" ]]; then
    UI_NC=""; UI_BOLD=""
  else
    UI_NC=$'\033[0m'; UI_BOLD=$'\033[1m'
  fi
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
  if [[ "${UI_GRAD_KEY}" == "${key}" ]]; then return 0; fi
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

# ==================== KOTAK =================================================
# $1 = indent, $2 = lebar isi.  Default: SC_W
g_top() {
  local ind="${1:-0}" inner="${2:-$SC_W}" i out
  ui_prepare "$(( inner + 2 ))"
  ui_pad "$ind"; out="${UI_TMP}${UI_GRAD[0]}┌"
  for ((i=1; i<=inner; i++)); do out+="${UI_GRAD[i]}─"; done
  out+="${UI_GRAD[inner+1]}┐${UI_NC}"
  printf '%s\n' "${out}"
}

g_bot() {
  local ind="${1:-0}" inner="${2:-$SC_W}" i out
  ui_prepare "$(( inner + 2 ))"
  ui_pad "$ind"; out="${UI_TMP}${UI_GRAD[0]}└"
  for ((i=1; i<=inner; i++)); do out+="${UI_GRAD[i]}─"; done
  out+="${UI_GRAD[inner+1]}┘${UI_NC}"
  printf '%s\n' "${out}"
}

g_sep() {
  local ind="${1:-0}" inner="${2:-$SC_W}" i out
  ui_prepare "$(( inner + 2 ))"
  ui_pad "$ind"; out="${UI_TMP}${UI_GRAD[0]}├"
  for ((i=1; i<=inner; i++)); do out+="${UI_GRAD[i]}─"; done
  out+="${UI_GRAD[inner+1]}┤${UI_NC}"
  printf '%s\n' "${out}"
}

# $1 indent  $2 lebar isi  $3 isi (boleh berwarna)
g_box() {
  local ind="${1:-0}" inner="${2:-$SC_W}" content="$3" pad
  ui_prepare "$(( inner + 2 ))"
  ui_pad "$ind"; local lead="${UI_TMP}"
  ui_width " ${content} "
  pad=$(( inner - UI_W ))
  (( pad < 0 )) && pad=0
  ui_pad "${pad}"
  printf '%s%s│%s %s %s%s│%s\n' \
    "${lead}" "${UI_GRAD[0]}" "${UI_NC}" "${content}" "${UI_TMP}" "${UI_GRAD[inner+1]}" "${UI_NC}"
}

# baris rata tengah
g_center() {
  local ind="${1:-0}" inner="${2:-$SC_W}" content="$3" left right
  ui_prepare "$(( inner + 2 ))"
  ui_width "${content}"
  left=$(( (inner - UI_W) / 2 ))
  (( left < 0 )) && left=0
  right=$(( inner - UI_W - left ))
  (( right < 0 )) && right=0
  ui_pad "$ind"; local lead="${UI_TMP}"
  ui_pad "${left}";  local lpad="${UI_TMP}"
  ui_pad "${right}"; local rpad="${UI_TMP}"
  printf '%s%s│%s%s%s%s%s│%s\n' \
    "${lead}" "${UI_GRAD[0]}" "${UI_NC}" "${lpad}" "${content}" "${rpad}" "${UI_GRAD[inner+1]}" "${UI_NC}"
}

# warna teks per baris mengikuti gradasi bingkai
row_ink() {
  local idx="${1:-0}" total="${2:-5}" pos r g b
  (( total < 2 )) && total=2
  pos=$(( idx * 1000 / (total - 1) ))
  ui_grad_rgb "${pos}"
  r=$(( UI_R + (255 - UI_R) * 62 / 100 ))
  g=$(( UI_G + (255 - UI_G) * 62 / 100 ))
  b=$(( UI_B + (255 - UI_B) * 62 / 100 ))
  ui_color_to UI_TXT "${r}" "${g}" "${b}"
}

# ==================== HEADER / MENU SIAP PAKAI ==============================
# sc_banner "<JUDUL>" [lebar]
sc_banner() {
  local title="${1:-}" w="${2:-$SC_W}" i ch
  ui_init
  ui_prepare "$(( w + 2 ))"
  local inner
  inner="$(printf '%*s' $(( w - 2 )) '')"
  local pad=$(( (w - 2 - ${#title}) / 2 ))
  (( pad < 0 )) && pad=0
  local line="$(printf "%*s%s%*s" "$pad" "" "$title" $(( w - 2 - pad - ${#title} )) "")"
  local banner=""
  local k
  for ((i=0; i<w-2; i++)); do
    ch="${line:i:1}"; [[ -z "${ch}" ]] && ch=" "
    banner+="${UI_GRAD_BG[$((i+1))]}${UI_INK}${UI_BOLD}${ch}"
  done
  g_top 0 "$w"
  g_box 0 "$w" "${banner}${UI_NC}"
  g_bot 0 "$w"
}

# sc_line "<nomor>" "<label>" [lebar]
sc_line() {
  local num="$1" label="$2" w="${3:-$SC_W}" body
  body=$(printf '  [%s] %-*s' "$num" $(( w - 12 )) "$label")
  g_box 0 "$w" "${UI_ACC}${body}${UI_NC}"
}

# sc_menu_open [lebar]  -> buka kotak daftar menu
sc_menu_open() {
  local w="${1:-$SC_W}"
  g_top 0 "$w"
}
sc_menu_close() {
  local w="${1:-$SC_W}"
  g_bot 0 "$w"
}

# sc_input "<label>" -> read, hasil di $SC_INPUT
sc_input() {
  local label="$1"
  ui_prepare $(( SC_W + 2 ))
  printf ' %s│%s %s%-14s%s : ' "$UI_GRAD[0]" "$UI_NC" "$UI_LABEL" "$label" "$UI_NC"
}

# garis pemisah tipis bergradasi (pengganti garis ─── gaya lama)
sc_hr() {
  local w="${1:-$SC_W}" i
  ui_prepare "$(( w + 2 ))"
  local out=" "
  for ((i=1; i<=w; i++)); do out+="${UI_GRAD[i]}─"; done
  printf '%s%s\n' "${out}" "${UI_NC}"
}

# ==================== TABEL =================================================
# Lebar kolom tabel standar (pengganti printf manual yang tidak sejajar)
: "${SC_T_USER:=15}"
: "${SC_T_EXP:=12}"
: "${SC_T_STAT:=10}"
# total = 15+12+10 = 37 + 2 spasi pemisah = 39; sisa padding ke lebar isi kotak

# sc_tbl_head "<kol1>" "<kol2>" "<kol3>" [lebar]
sc_tbl_head() {
  local a="$1" b="$2" c="$3" w="${4:-$SC_W}" body
  body="$(printf "%-${SC_T_USER}s %-${SC_T_EXP}s %-${SC_T_STAT}s" "$a" "$b" "$c")"
  g_box 0 "$w" "${UI_LABEL}${body}${UI_NC}"
  g_sep 0 "$w"
}

# sc_tbl_row "<kol1>" "<kol2>" "<kol3>" "<warna>" [lebar]
sc_tbl_row() {
  local a="$1" b="$2" c="$3" col="${4:-$UI_VAL}" w="${5:-$SC_W}" body
  body="$(printf "%-${SC_T_USER}s %-${SC_T_EXP}s %-${SC_T_STAT}s" "${a:0:$SC_T_USER}" "${b:0:$SC_T_EXP}" "${c:0:$SC_T_STAT}")"
  g_box 0 "$w" "${col}${body}${UI_NC}"
}

# sc_foot "<teks>" [lebar]
sc_foot() {
  local t="$1" w="${2:-$SC_W}"
  g_bot 0 "$w"
  printf ' %s%s%s\n' "${UI_MUTED}" "$t" "${UI_NC}"
}

# --- tabel dengan nomor urut ---
: "${SC_T_NO:=4}"
sc_tbl_row_num() {  # $1 no  $2 user  $3 exp  $4 status  $5 warna  [lebar]
  local no="$1" a="$2" b="$3" c="$4" col="${5:-$UI_VAL}" w="${6:-$SC_W}" body
  body="$(printf "%-${SC_T_NO}s %-${SC_T_USER}s %-${SC_T_EXP}s %-${SC_T_STAT}s" \
    "$no" "${a:0:$SC_T_USER}" "${b:0:$SC_T_EXP}" "${c:0:$SC_T_STAT}")"
  g_box 0 "$w" "${col}${body}${UI_NC}"
}
sc_tbl_head_num() {  # lebar
  local w="${1:-$SC_W}" body
  body="$(printf "%-${SC_T_NO}s %-${SC_T_USER}s %-${SC_T_EXP}s %-${SC_T_STAT}s" \
    "NO" "USERNAME" "EXP DATE" "STATUS")"
  g_box 0 "$w" "${UI_LABEL}${body}${UI_NC}"
  g_sep 0 "$w"
}
