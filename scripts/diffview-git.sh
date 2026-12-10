#!/bin/sh

state=command
for argument do
  shift
  case "$state:$argument" in
    command:-c|command:-C) state=global_value ;;
    global_value:*) state=command ;;
    command:log) state=log ;;
    command:-*) ;;
    command:*|log:--) state=passthrough ;;
    log:--all) set -- "$@" '--exclude=refs/notes/*' '--exclude=refs/agents/*' ;;
  esac
  set -- "$@" "$argument"
done

exec git "$@"
