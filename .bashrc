# ---- kubectl colors ----
__KC_RED='[Uu]nbound|NotBound|[A-Za-z]*Err[A-Za-z]*|[A-Za-z]*BackOff|Back-off|[A-Za-z]*Failed[A-Za-z]*|failed|[Ff]ailure|[A-Za-z]*Exceeded|OOMKill[a-z]*|SystemOOM|OutOf[a-z]+|Evicted|Lost|NodeLost|NodeAffinity|NodeShutdown|Shutdown|Unschedulable|InvalidImageName|ContainerCannotRun|ContainerStatusUnknown|Unhealthy|Insufficient|NodeNotReady|KubeletNotReady|NetworkNotReady|False|error|ERROR|FATAL|[Ff]atal|PANIC|[Pp]anic|CRITICAL|refused|denied|[Ff]orbidden|[Uu]nauthorized|[Tt]imeout|timed out'
__KC_YELLOW='Pending[A-Za-z]*|ContainerCreating|PodInitializing|Init:[0-9]+/[0-9]+|Terminating|Terminated|Waiting[A-Za-z]*|WaitForFirstConsumer|NotReady|Unknown|SchedulingDisabled|NodeNotSchedulable|Released|Stopped|Stopping|Starting|Provisioning|Paused|Migrating|Scheduling|[A-Za-z]*Scheduled|[A-Za-z]*InProgress|PVCBound|PreparingTarget|TargetReady|UploadReady|Killing|Preempting|EvictionThresholdMet|Rebooted|Warning|WARNING|WARN|warning|warn'
__KC_GREEN='Running|Ready|Completed|Succeeded|[Bb]ound|Available|Active|True|Normal'

__kcolor() {
  sed -u -E \
    -e 's/^(\s+)(Ready|ContainersReady|PodScheduled|PodReadyToStartContainers)(\s+(True|False)\b)/\1\x1b[0m\2\3/' \
    -e 's/^(\s*)Ready:/\1\x1b[0mReady:/' \
    -e 's/^(\s*(MemoryPressure|DiskPressure|PIDPressure|NetworkUnavailable)\s+)True\b/\1\x1b[31mTrue\x1b[0m/' \
    -e 's/^(\s*(MemoryPressure|DiskPressure|PIDPressure|NetworkUnavailable)\s+)False\b/\1\x1b[32mFalse\x1b[0m/' \
    -e 's/(Exit Code:\s+)0\b/\1\x1b[32m0\x1b[0m/' \
    -e 's/(Exit Code:\s+)([1-9][0-9]*)/\1\x1b[31m\2\x1b[0m/' \
    -e "s#\b(${__KC_RED})\b#\x1b[31m&\x1b[0m#g" \
    -e "s#\b(${__KC_YELLOW})\b#\x1b[33m&\x1b[0m#g" \
    -e "s#\b(${__KC_GREEN})\b#\x1b[32m&\x1b[0m#g"
}

kubectl() {
  local a
  if [[ -t 1 ]]; then
    for a in "$@"; do
      case $a in
        exec|attach|edit|port-forward|proxy|debug|run|cp|console|vnc|ssh|scp) command kubectl "$@"; return ;;
      esac
    done
    command kubectl "$@" | __kcolor
    return "${PIPESTATUS[0]}"
  fi
  command kubectl "$@"
}

# ---- k alias + tab completion ----
alias k=kubectl
if ! declare -F __start_kubectl >/dev/null; then
  source <(command kubectl completion bash 2>/dev/null)
fi
complete -o default -F __start_kubectl k
