#!/bin/bash
set -e

# ============ KONFIGURATION ============
echo "🎵 Musik-Tagger Docker v1.0"
echo "═══════════════════════════════════════"
echo ""
echo "📋 Konfiguration:"
echo "   Input:          $INPUT_DIR"
echo "   Output:         $OUTPUT_DIR"
echo "   Trash:          $TRASH_DIR"
echo ""
echo "   Parallele Jobs: $PARALLEL_JOBS"
echo "   FFmpeg Threads: $FFMPEG_THREADS"
echo "   Audio Bitrate:  $AUDIO_BITRATE"
echo "   Audio Codec:    $AUDIO_CODEC"
echo ""
echo "   Formate:        $CONVERT_FORMATS"
echo "   Match Schwelle: $MATCH_THRESHOLD"
echo "   Lösche Skipped: $DELETE_SKIPPED"
echo "   Lösche Corrupt: $DELETE_CORRUPTED"
echo ""

# Verzeichnisse erstellen
mkdir -p "$OUTPUT_DIR" "$TRASH_DIR" ~/.config/beets

# ============ BEETS CONFIG ============
cat > ~/.config/beets/config.yaml << CONF
directory: $OUTPUT_DIR
library: ~/.config/beets/library.db

import:
  write: yes
  move: ${MOVE_FILES}
  copy: no
  autotag: yes
  quiet: yes
  quiet_fallback: ${QUIET_FALLBACK}
  duplicate_action: $([ "$SKIP_DUPLICATES" = "true" ] && echo "skip" || echo "ask")

paths:
  default: \$albumartist/\$album%aunique{}/\$track - \$title
  singleton: \$artist/\$title
  comp: Compilations/\$album%aunique{}/\$track - \$title

plugins: chroma fetchart embedart$([ -n "$LASTFM_API_KEY" ] && echo " lastgenre")

chroma:
  auto: yes

acoustid:
  apikey: ${ACOUSTID_API_KEY}

fetchart:
  auto: yes
  sources: coverart itunes amazon

embedart:
  auto: yes

$([ -n "$LASTFM_API_KEY" ] && cat << LASTFM
lastgenre:
  auto: yes
  api_key: ${LASTFM_API_KEY}
LASTFM
)

match:
  strong_rec_thresh: ${MATCH_THRESHOLD}
CONF

# ============ KONVERTIERUNGS-FUNKTION ============
convert_file() {
    local file="$1"
    local newfile="${file%.*}.mp3"
    local filename=$(basename "$file")
    
    if ffmpeg -i "$file" \
        -acodec "$AUDIO_CODEC" \
        -ab "$AUDIO_BITRATE" \
        -threads "$FFMPEG_THREADS" \
        -y "$newfile" \
        -loglevel error 2>/dev/null; then
        
        rm "$file" 2>/dev/null
        [ "$VERBOSE" = "true" ] && echo "✅ $filename"
        return 0
    else
        if [ "$DELETE_CORRUPTED" = "true" ]; then
            rm "$file" 2>/dev/null
        fi
        [ "$VERBOSE" = "true" ] && echo "❌ $filename"
        return 1
    fi
}
export -f convert_file
export AUDIO_CODEC AUDIO_BITRATE FFMPEG_THREADS DELETE_CORRUPTED VERBOSE

# ============ PHASE 1: KONVERTIERUNG ============
echo "═══════════════════════════════════════"
echo "Phase 1: Konvertiere zu MP3 (${PARALLEL_JOBS}x parallel)"
echo "═══════════════════════════════════════"

# Format-Pattern bauen
FORMAT_PATTERN=$(echo "$CONVERT_FORMATS" | sed 's/,/\\|/g')

CONVERTED=0
FAILED=0

find "$INPUT_DIR" -type f -regextype posix-extended \
    -iregex ".*\.(${FORMAT_PATTERN})" \
    ! -path "$OUTPUT_DIR/*" ! -path "$TRASH_DIR/*" -print0 2>/dev/null | \
    xargs -0 -P "$PARALLEL_JOBS" -I {} bash -c 'convert_file "$@"' _ {} 2>/dev/null

echo ""
echo "═══════════════════════════════════════"
echo "Phase 2: Importiere und sortiere"
echo "═══════════════════════════════════════"

# ============ PHASE 2: IMPORT ============
IMPORTED=0
SKIPPED=0

find "$INPUT_DIR" -name "*.mp3" -type f ! -path "$OUTPUT_DIR/*" ! -path "$TRASH_DIR/*" 2>/dev/null | while read file; do
    filename=$(basename "$file")
    
    result=$(beet import -sq "$file" 2>&1)
    
    if echo "$result" | grep -qE "Skipping|already in the library|No files"; then
        if [ "$DELETE_SKIPPED" = "true" ]; then
            mv "$file" "$TRASH_DIR/" 2>/dev/null
        fi
        [ "$VERBOSE" = "true" ] && echo "🗑️ $filename"
    else
        [ "$VERBOSE" = "true" ] && echo "✅ $filename"
    fi
done

# ============ STATISTIK ============
echo ""
echo "═══════════════════════════════════════"
echo "✅ FERTIG!"
echo "═══════════════════════════════════════"
echo ""
beet stats 2>/dev/null || echo "Keine Statistik verfügbar"
echo ""
echo "📁 Sortiert:    $(find "$OUTPUT_DIR" -type f -name "*.mp3" 2>/dev/null | wc -l) Dateien"
echo "🗑️ Papierkorb:  $(find "$TRASH_DIR" -type f 2>/dev/null | wc -l) Dateien"
echo ""
echo "Zum Löschen des Papierkorbs:"
echo "  rm -rf $TRASH_DIR"
