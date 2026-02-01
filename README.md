# 🎵 Musik-Tagger Docker

Automatisches Musik-Tagging mit Fingerprint-Erkennung (AcoustID/MusicBrainz).

## Features

- 🔍 Fingerprint-basierte Musikerkennung
- 🔄 Automatische Konvertierung zu MP3
- 📁 Saubere Ordnerstruktur (Artist/Album/Track.mp3)
- 🗑️ Automatisches Löschen von Duplikaten
- ⚡ Parallelisierte Verarbeitung
- 🎨 Cover-Art Download
- 🏷️ Genre-Erkennung (optional via Last.fm)

## Schnellstart

```bash
docker run -v /pfad/zu/musik:/musik-input \
           -v /pfad/zu/output:/musik-output \
           -e ACOUSTID_API_KEY=dein-key \
           musik-tagger
```

## Umgebungsvariablen

### API Keys
| Variable | Standard | Beschreibung |
|----------|----------|--------------|
| `ACOUSTID_API_KEY` | - | **Erforderlich** - [Hier holen](https://acoustid.org/api-key) |
| `LASTFM_API_KEY` | - | Optional - Für Genre-Erkennung |

### Parallelisierung
| Variable | Standard | Beschreibung |
|----------|----------|--------------|
| `PARALLEL_JOBS` | 8 | Parallele Konvertierungen |
| `FFMPEG_THREADS` | 2 | Threads pro FFmpeg |

### Konvertierung
| Variable | Standard | Beschreibung |
|----------|----------|--------------|
| `AUDIO_BITRATE` | 320k | MP3 Bitrate |
| `AUDIO_CODEC` | libmp3lame | Audio Codec |
| `CONVERT_FORMATS` | m4a,flac,wav,ogg,wma,aac | Zu konvertierende Formate |

### Import-Verhalten
| Variable | Standard | Beschreibung |
|----------|----------|--------------|
| `DELETE_SKIPPED` | true | Übersprungene löschen |
| `DELETE_CORRUPTED` | true | Beschädigte löschen |
| `SKIP_DUPLICATES` | true | Duplikate überspringen |
| `MOVE_FILES` | true | Verschieben statt kopieren |

### Matching
| Variable | Standard | Beschreibung |
|----------|----------|--------------|
| `MATCH_THRESHOLD` | 0.04 | Erkennungs-Schwelle (0.01-0.25) |
| `QUIET_FALLBACK` | skip | Was bei Nicht-Erkennung (skip/asis) |

### Logging
| Variable | Standard | Beschreibung |
|----------|----------|--------------|
| `VERBOSE` | false | Detaillierte Ausgabe |

## Beispiele

### Maximale Parallelisierung (16 Kerne)
```bash
docker run -e PARALLEL_JOBS=16 -e FFMPEG_THREADS=1 ...
```

### Niedrigere Qualität, schneller
```bash
docker run -e AUDIO_BITRATE=192k -e PARALLEL_JOBS=12 ...
```

### Nur konvertieren, nicht löschen
```bash
docker run -e DELETE_SKIPPED=false -e DELETE_CORRUPTED=false ...
```

### Mit Last.fm Genre-Erkennung
```bash
docker run -e LASTFM_API_KEY=xxx ...
```

## Docker Compose

```yaml
services:
  musik-tagger:
    build: .
    environment:
      - ACOUSTID_API_KEY=xxx
      - PARALLEL_JOBS=12
    volumes:
      - /nas/musik:/musik-input
      - /nas/sortiert:/musik-output
```

## Lizenz

MIT
