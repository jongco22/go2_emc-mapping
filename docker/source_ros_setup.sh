#!/bin/bash

# This script is sourced from interactive shell startup files inside the dev
# container, so it must leave the caller's shell options unchanged.
__ros_setup_had_errexit=0
__ros_setup_had_nounset=0
__ros_setup_had_pipefail=0

case $- in
  *e*) __ros_setup_had_errexit=1 ;;
esac
case $- in
  *u*) __ros_setup_had_nounset=1 ;;
esac
if shopt -qo pipefail; then
  __ros_setup_had_pipefail=1
fi

set -euo pipefail

restore_shell_options() {
  if [ "${__ros_setup_had_nounset}" -eq 1 ]; then
    set -u
  else
    set +u
  fi

  if [ "${__ros_setup_had_errexit}" -eq 1 ]; then
    set -e
  else
    set +e
  fi

  if [ "${__ros_setup_had_pipefail}" -eq 1 ]; then
    set -o pipefail
  else
    set +o pipefail
  fi
}

source_candidate() {
  local candidate="$1"
  local had_errexit=0
  local had_nounset=0
  local had_pipefail=0
  local status=0

  case $- in
    *e*)
      had_errexit=1
      set +e
      ;;
  esac
  case $- in
    *u*)
      had_nounset=1
      set +u
      ;;
  esac
  if shopt -qo pipefail; then
    had_pipefail=1
    set +o pipefail
  fi

  # shellcheck disable=SC1090
  source "${candidate}"
  status=$?

  if [ "${had_pipefail}" -eq 1 ]; then
    set -o pipefail
  fi
  if [ "${had_nounset}" -eq 1 ]; then
    set -u
  fi
  if [ "${had_errexit}" -eq 1 ]; then
    set -e
  fi

  return "${status}"
}

if [ -n "${ROS_SETUP_BASH:-}" ] && [ -f "${ROS_SETUP_BASH}" ]; then
  source_candidate "${ROS_SETUP_BASH}"
  restore_shell_options
  unset -f source_candidate
  unset -f restore_shell_options
  return 0 2>/dev/null || exit 0
fi

declare -a candidates=()

if [ -n "${ROS_DISTRO:-}" ]; then
  candidates+=("/opt/ros/${ROS_DISTRO}/setup.bash")
fi

candidates+=(
  "/opt/ros/humble/setup.bash"
  "/ros2_ws/install/setup.bash"
  "/opt/ros2_ws/install/setup.bash"
  "/workspace/install/setup.bash"
)

for candidate in "${candidates[@]}"; do
  if [ -f "${candidate}" ]; then
    source_candidate "${candidate}"
    restore_shell_options
    unset -f source_candidate
    unset -f restore_shell_options
    return 0 2>/dev/null || exit 0
  fi
done

found="$(find /opt /ros2_ws /opt/ros2_ws /workspace -maxdepth 4 -name setup.bash 2>/dev/null | head -n 1 || true)"
if [ -n "${found}" ] && [ -f "${found}" ]; then
  source_candidate "${found}"
  restore_shell_options
  unset -f source_candidate
  unset -f restore_shell_options
  return 0 2>/dev/null || exit 0
fi

restore_shell_options
unset -f source_candidate
unset -f restore_shell_options

echo "Could not locate a ROS setup.bash file. Set ROS_SETUP_BASH explicitly." >&2
return 1 2>/dev/null || exit 1
