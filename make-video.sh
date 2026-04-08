#!/bin/bash

DIR="c:/Users/ronen/nano-banana"
OUT="$DIR/ronen-maccabi-haifa.mp4"

IMG1="$DIR/רונן- שחקן מכבי חיפה 2.png"
IMG2="$DIR/רונן- שחקן מכבי חיפה 3.png"
IMG3="$DIR/רונן- שחקן מכבי חיפה 4.png"
IMG4="$DIR/רונן- שחקן מכבי חיפה 5.png"
IMG5="$DIR/רונן- שחקן מכבי חיפה 6.png"

FPS=30
DUR=5         # seconds per image
FADE=1        # fade duration
TOTAL=$((DUR * FPS))
FADE_F=$((FADE * FPS))

echo "Creating cinematic video with Ken Burns effect..."

ffmpeg -y \
  -loop 1 -t $((DUR + FADE)) -i "$IMG1" \
  -loop 1 -t $((DUR + FADE)) -i "$IMG2" \
  -loop 1 -t $((DUR + FADE)) -i "$IMG3" \
  -loop 1 -t $((DUR + FADE)) -i "$IMG4" \
  -loop 1 -t $((DUR + FADE)) -i "$IMG5" \
  -filter_complex "
    [0:v]scale=8000:-1,zoompan=z='min(zoom+0.0015,1.5)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=${TOTAL}:s=1920x1080:fps=${FPS},trim=0:$((DUR+FADE)),setpts=PTS-STARTPTS,format=yuv420p[v0];
    [1:v]scale=8000:-1,zoompan=z='if(lte(zoom,1.0),1.5,max(1.001,zoom-0.0015))':x='iw/2-(iw/zoom/2)':y='ih/4-(ih/zoom/4)':d=${TOTAL}:s=1920x1080:fps=${FPS},trim=0:$((DUR+FADE)),setpts=PTS-STARTPTS,format=yuv420p[v1];
    [2:v]scale=8000:-1,zoompan=z='min(zoom+0.002,1.6)':x='iw/4-(iw/zoom/4)':y='ih/2-(ih/zoom/2)':d=${TOTAL}:s=1920x1080:fps=${FPS},trim=0:$((DUR+FADE)),setpts=PTS-STARTPTS,format=yuv420p[v2];
    [3:v]scale=8000:-1,zoompan=z='if(lte(zoom,1.0),1.4,max(1.001,zoom-0.002))':x='3*iw/4-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=${TOTAL}:s=1920x1080:fps=${FPS},trim=0:$((DUR+FADE)),setpts=PTS-STARTPTS,format=yuv420p[v3];
    [4:v]scale=8000:-1,zoompan=z='min(zoom+0.001,1.3)':x='iw/2-(iw/zoom/2)':y='3*ih/4-(ih/zoom/4)':d=${TOTAL}:s=1920x1080:fps=${FPS},trim=0:$((DUR+FADE)),setpts=PTS-STARTPTS,format=yuv420p[v4];
    [v0][v1]xfade=transition=fade:duration=${FADE}:offset=${DUR}[xf1];
    [xf1][v2]xfade=transition=fade:duration=${FADE}:offset=$((DUR*2))[xf2];
    [xf2][v3]xfade=transition=fade:duration=${FADE}:offset=$((DUR*3))[xf3];
    [xf3][v4]xfade=transition=fade:duration=${FADE}:offset=$((DUR*4))[out]
  " \
  -map "[out]" \
  -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p \
  -r ${FPS} \
  "$OUT"

echo "Done! Saved to: $OUT"
