#!/usr/bin/env bash
# Make the video and the poster that layouts/_default/_markup/render-image.html
# shows instead of a GIF: images/foo.gif -> images/foo.mp4 + images/foo.jpg.
# Keep the GIF: its address still works, and the Markdown copy of a post links it.
# Not for GIFs with transparency (H.264 has none).
#
#   scripts/gif-to-video.sh images/foo.gif...     needs ffmpeg
set -euo pipefail

# Browsers show a GIF frame marked shorter than 0.02 s for 0.1 s, so the video does too.
timing="settb=1/100,setpts='if(N,PREV_OUTPTS+if(lt(PTS-PREV_INPTS,2),10,PTS-PREV_INPTS),0)'"
# A slight blur melts the GIF's dither dots back into the colour they stand for.
# They are invisible at normal size and would make the file twice as big.
picture="gblur=sigma=0.7,scale=trunc(iw/2)*2:trunc(ih/2)*2:out_color_matrix=bt709:out_range=tv,format=yuv420p"

for gif in "$@"; do
  out="${gif%.gif}"
  ffmpeg -v error -y -i "$gif" -vf "$timing,$picture" -fps_mode passthrough -an \
    -c:v libx264 -preset veryslow -crf 25 -x264-params force-cfr=1 -movflags +faststart \
    -colorspace bt709 -color_primaries bt709 -color_trc bt709 "$out.mp4"
  ffmpeg -v error -y -i "$out.mp4" -frames:v 1 -q:v 5 "$out.jpg"
  ls -l "$gif" "$out.mp4" "$out.jpg"
done
