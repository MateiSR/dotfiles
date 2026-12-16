#!/usr/bin/env bash
# Claude Code status line:  ctx │ 5h │ 7d │ model effort │ cost │ branch (worktree)
#
# The agent-statusline mod beside this file rewrites the line while a subagent's
# transcript is open. It splits on " │ " and finds ctx, 5h, 7d and cost by their
# "ctx ", "5h ", "7d " and "$" prefixes; the unprefixed segments are, in order,
# model then branch. Keep that shape, and these colors, in step with the mod.

reset=$'\e[0m' bold=$'\e[1m' dim=$'\e[2m'
gray=$'\e[38;5;245m'    # labels, separators
warm=$'\e[38;5;216m'    # peach: branch, percentages
orange=$'\e[38;5;209m'  # salmon: model, low bar fill
terra=$'\e[38;5;173m'   # terra cotta: cost, mid bar fill
green=$'\e[38;5;108m' yellow=$'\e[38;5;179m' red=$'\e[38;5;167m'

# Every field in one jq pass; \x1f keeps empty fields in place for read.
IFS=$'\x1f' read -r cwd model effort ctx_pct ctx_used ctx_size \
    five_pct five_reset seven_pct seven_reset cost worktree < <(jq -r '
    def int: if type == "number" then floor else null end;
    def pct: if type == "number" then round else null end;
    [ .workspace.current_dir // .cwd,
      .model.display_name,
      .effort.level,
      (.context_window.used_percentage | pct),
      .context_window.total_input_tokens,
      .context_window.context_window_size,
      (.rate_limits.five_hour.used_percentage | pct),
      (.rate_limits.five_hour.resets_at | int),
      (.rate_limits.seven_day.used_percentage | pct),
      (.rate_limits.seven_day.resets_at | int),
      .cost.total_cost_usd,
      .workspace.git_worktree // .worktree.name
    ] | map(. // "" | tostring) | join("\u001f")')

# 950 → 950, 12345 → 12k, 1000000 → 1m, 1500000 → 1.5m
tokens() {
    local n=$1
    if (( n >= 999500 )); then
        local t=$(( (n + 50000) / 100000 ))
        if (( t % 10 )); then printf '%d.%dm' $(( t / 10 )) $(( t % 10 )); else printf '%dm' $(( t / 10 )); fi
    elif (( n >= 1000 )); then printf '%dk' $(( (n + 500) / 1000 ))
    else printf '%d' "$n"
    fi
}

# Seconds left → now, 42m, 3h12m, 2d5h
countdown() {
    local s=$1
    if   (( s <= 0 ));     then printf 'now'
    elif (( s >= 86400 )); then printf '%dd%dh' $(( s / 86400 )) $(( s % 86400 / 3600 ))
    elif (( s >= 3600 ));  then printf '%dh%dm' $(( s / 3600 )) $(( s % 3600 / 60 ))
    else                        printf '%dm' $(( s / 60 ))
    fi
}

# 8-cell bar, fill orange < 60%, terra < 85%, red above
bar() {
    local pct=$1 width=8 fill color out
    fill=$(( (pct * width + 50) / 100 )); (( fill > width )) && fill=$width
    if   (( pct < 60 )); then color=$orange
    elif (( pct < 85 )); then color=$terra
    else                      color=$red
    fi
    printf -v out '%*s' "$fill" ''; out=${out// /█}
    printf '%s%s%s' "$color" "$out" "$gray"
    printf -v out '%*s' $(( width - fill )) ''; out=${out// /░}
    printf '%s%s' "$out" "$reset"
}

# "5h ████░░░░ 52% 2h10m→18:40": the wall clock only within the last day
limit() {
    local label=$1 pct=$2 at=$3 left when=""
    if [ -n "$at" ]; then
        left=$(( at - $(date +%s) ))
        when=" ${dim}$(countdown "$left")"
        (( left > 0 && left < 86400 )) && when+="→$(date -d "@$at" +%H:%M)"
        when+=$reset
    fi
    printf '%s%s %s %s%s%%%s%s' "$gray" "$label" "$(bar "$pct")" "$warm" "$pct" "$reset" "$when"
}

branch="" dirty=""
if [ -n "$cwd" ] && status=$(git -C "$cwd" --no-optional-locks status --porcelain=v2 --branch --untracked-files=no 2>/dev/null); then
    while IFS= read -r line; do
        case $line in
            '# branch.oid '*)  oid=${line#'# branch.oid '} ;;
            '# branch.head '*) branch=${line#'# branch.head '} ;;
            '#'*) ;;
            *) dirty='*'; break ;;
        esac
    done <<< "$status"
    [ "$branch" = '(detached)' ] && branch=${oid:0:7}
fi

parts=()
if [ -n "$ctx_pct" ]; then
    if   (( ctx_pct < 50 )); then color=$green
    elif (( ctx_pct < 80 )); then color=$yellow
    else                          color=$red
    fi
    used="${ctx_pct}%"
    [ -n "$ctx_size" ] && used="$(tokens "${ctx_used:-0}")${reset}${gray}/$(tokens "$ctx_size")"
    parts+=("${gray}ctx ${reset}${color}${bold}${used}${reset}")
fi
[ -n "$five_pct" ]  && parts+=("$(limit 5h "$five_pct" "$five_reset")")
[ -n "$seven_pct" ] && parts+=("$(limit 7d "$seven_pct" "$seven_reset")")
[ -n "$model" ]     && parts+=("${orange}${model}${reset}${effort:+ ${gray}${effort}${reset}}")
[ -n "$cost" ]      && parts+=("${terra}$(printf '$%.2f' "$cost")${reset}")
[ -n "$branch" ]    && parts+=("${warm}${branch}${gray}${dirty}${worktree:+ (${worktree})}${reset}")

sep=" ${gray}│${reset} "
out=${parts[0]}
for part in "${parts[@]:1}"; do out+="${sep}${part}"; done
[ -n "$out" ] && printf '%s\n' "$out"
