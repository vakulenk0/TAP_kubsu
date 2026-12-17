#!/usr/bin/env bash
# ЛР1, вариант 3. Пример для локального запуска на учебных данных.
# Текущие файлы пользователя и системные журналы не затрагиваются.
set -euo pipefail
umask 077
export LC_ALL=C
run_dir=$(mktemp -d "${TMPDIR:-/tmp}/tap-lab1.XXXXXXXX")
cd "$run_dir"
mkdir -p srv/domains/mysite.com/{html,logs}
touch srv/domains/mysite.com/{html/site.html,logs/apache.log}

# Номера слева позволяют проверить, где начинается и заканчивается выборка.
cat > auth.log <<'AUTH'
01 start
02 pam: user login
03 ssh: open
04 pam: root login
05 ssh: close
06 pam: user logout
07 ssh: open
08 root logout
AUTH
cat > syslog <<'SYS'
01 boot
02 net: ready
03 cron: check
04 time: sync
05 disk: ready
06 cron: cleanup
07 service: start
08 service: ready
09 cron: backup
10 shutdown
SYS
printf '%s\n' '=== 16 ==='
printf '%s\n' '$ tail -n 6 auth.log > last6; head -n 9 syslog > first9'
tail -n 6 auth.log > last6; head -n 9 syslog > first9
printf '%s\n' '$ paste last6 first9 | expand -t 24' 'auth.log                syslog'
paste last6 first9 | expand -t 24
printf '%s\n' '$ grep -F root auth.log | wc -l'
grep -F root auth.log | wc -l
[[ $(wc -l < last6) -eq 6 && $(wc -l < first9) -eq 9 ]]
[[ $(head -1 last6) == '03 ssh: open' && $(tail -1 first9) == '09 cron: backup' ]]
[[ $(grep -Fc root auth.log) -eq 2 ]]

printf '%s\n' '=== 17 ==='
printf '%s\n' '$ grep -F pam auth.log > pam.txt; cat pam.txt'
grep -F pam auth.log > pam.txt; cat pam.txt
printf '%s\n' '$ grep -F cron syslog > cron.txt; cat cron.txt'
grep -F cron syslog > cron.txt; cat cron.txt
[[ $(wc -l < pam.txt) -eq 3 && $(wc -l < cron.txt) -eq 3 ]]
printf '%s\n' '$ sleep 2 & a=$!; sleep 3 & b=$!'
sleep 2 & a=$!; sleep 3 & b=$!
# Для отчёта выбираем только два созданных здесь процесса.
# Логин заменён на demo; пробелы между колонками нормализованы.
cat <<'PROMPT'
$ ps aux | awk -v a="$a" -v b="$b" '
  NR==1 { $1="USER"; print; next }
  ($2==a || $2==b) && $11 ~ /sleep$/ { $1="demo"; print }' | column -t
PROMPT
ps aux | awk -v a="$a" -v b="$b" '
  NR==1 { $1="USER"; print; next }
  ($2==a || $2==b) && $11 ~ /sleep$/ { $1="demo"; print }
' | column -t | tee demo-processes.txt
[[ $(wc -l < demo-processes.txt) -eq 3 ]]
wait "$a"; wait "$b"

printf '%s\n' '=== 18 ==='
printf '%s\n' '$ find . -type f -name '\''*log*'\'' > find_output.txt &' '$ job=$!; echo "PID=$job"; wait "$job"; echo "exit=$?"'
find . -type f -name '*log*' > find_output.txt &
job=$!; echo "PID=$job"; wait "$job"; echo "exit=$?"
printf '%s\n' '$ sort find_output.txt'
sort find_output.txt
[[ $(wc -l < find_output.txt) -eq 3 ]]
printf '%s\n' '$ find ./srv -type d | sort > before' '$ find ./srv -type f -print -delete'
find ./srv -type d | sort > before
find ./srv -type f -print -delete
printf '%s\n' '$ find ./srv -type d | sort > after' '$ cmp before after && echo "dirs OK"; find ./srv -type f | wc -l'
find ./srv -type d | sort > after
cmp before after && echo "dirs OK"
find ./srv -type f | wc -l
[[ $(wc -l < after) -eq 5 && -z $(find ./srv -type f -print) ]]
cmp before after
