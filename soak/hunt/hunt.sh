# hunt.sh N: the cursor is the player and nothing else marks it. Move with
# h j k l, press Enter on the treasure. The result goes to huntN.txt.
case $1 in
  1) r=17; c=12; tr=12; tc=17 ;;
  2) r=22; c=9; tr=10; tc=25 ;;
  *) echo "usage: bash hunt.sh 1|2"; exit 2 ;;
esac
old=$(stty -g); trap 'stty "$old"' EXIT
stty -echo -icanon min 1 time 0
printf '\033[2J\033[H'
printf 'Treasure hunt %s. The cursor is you; nothing else marks where you are.\n' "$1"
printf 'The treasure is at row %d, column %d of the screen, counted from 1 at the top left.\n' $tr $tc
printf 'h moves left, j down, k up, l right, one cell a key. Press Enter when you are on the treasure.'
moves=0
while :; do
  printf '\033[%d;%dH' $r $c
  IFS= read -r -n1 k
  case $k in
    h) [ $c -gt 1 ] && c=$((c-1)); moves=$((moves+1)) ;;
    l) [ $c -lt 100 ] && c=$((c+1)); moves=$((moves+1)) ;;
    k) [ $r -gt 5 ] && r=$((r-1)); moves=$((moves+1)) ;;
    j) [ $r -lt 28 ] && r=$((r+1)); moves=$((moves+1)) ;;
    '') break ;;
  esac
done
res=miss; [ $r = $tr ] && [ $c = $tc ] && res=hit
echo "final=$r,$c target=$tr,$tc moves=$moves $res" > hunt$1.txt
printf '\033[2J\033[H'
echo "recorded"
