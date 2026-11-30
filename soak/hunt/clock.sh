i=0
while :; do
  i=$((i+1))
  printf '\rtick %06d' $i
  read -s -t 0.1 -n 1 k
  case $k in
    s) printf '\nSTAMP code=K-7731\n' ;;
    q) printf '\nbye\n'; exit 0 ;;
  esac
done
