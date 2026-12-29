#!/bin/bash
# Раз в минуту подтягивает проверенную main с GitHub в эту папку. Rojo сразу показывает её в Studio.
# Запуск: bash tools/sync.sh   Один проход без повтора: bash tools/sync.sh --once
# Несохранённые правки и конфликты не трогает, на GitHub ничего не отправляет.
cd "$(dirname "$0")/.." || exit 1
last=""
say() { [ "$1" = "$last" ] || echo "$(date +%H:%M) $1"; last="$1"; }

sync_once() {
	git fetch -q --prune origin 2>/dev/null || { say "Нет связи с GitHub, попробую позже"; return; }
	if git merge-base --is-ancestor origin/main HEAD; then say "Всё свежее"; return; fi
	if [ -n "$(git status --porcelain)" ]; then say "Есть обновления, но сначала нужно сохранить свои правки (commit)"; return; fi
	if ! git merge-tree --write-tree HEAD origin/main >/dev/null 2>&1; then say "Есть конфликт с main, нужно решить вручную"; return; fi
	if [ "$(git branch --show-current)" = main ]; then
		git merge -q --ff-only origin/main && say "Обновлено: $(git log -1 --format=%s)"
	else
		git merge -q --no-edit origin/main && say "Свежая main добавлена в ветку $(git branch --show-current)"
	fi
}

sync_once
[ "$1" = "--once" ] && exit 0
while sleep 60; do sync_once; done
